<?php
// This file is part of Moodle - http://moodle.org/
//
// Moodle is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Moodle is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Moodle.  If not, see <http://www.gnu.org/licenses/>.

namespace block_modlib;

use context_course;
use context_coursecat;
use context_system;
use moodle_exception;
use required_capability_exception;

/**
 * Tests for the checks made before a template is installed.
 *
 * @package    block_modlib
 * @copyright  2026 onwards Andrew Hancox
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 * @covers     \block_modlib\access
 */
final class access_test extends \advanced_testcase {
    /**
     * Only courses directly in the template category can be template courses.
     */
    public function test_is_template_course(): void {
        $this->resetAfterTest();
        $generator = $this->getDataGenerator();
        $templates = $generator->create_category();
        $child = $generator->create_category(['parent' => $templates->id]);
        $template = $generator->create_course(['category' => $templates->id]);
        $nested = $generator->create_course(['category' => $child->id]);
        $other = $generator->create_course();

        unset_config('templatecategory', 'block_modlib');
        $this->assertFalse(access::is_template_course($template->id));

        set_config('templatecategory', $templates->id, 'block_modlib');
        $this->assertTrue(access::is_template_course($template->id));
        $this->assertFalse(access::is_template_course($nested->id));
        $this->assertFalse(access::is_template_course($other->id));
        $this->assertFalse(access::is_template_course(0));
    }

    /**
     * The block uses its own template course, or the site default, but only from the template category.
     */
    public function test_get_template_course_id(): void {
        global $CFG;
        require_once($CFG->libdir . '/blocklib.php');

        $this->resetAfterTest();
        $generator = $this->getDataGenerator();
        $templates = $generator->create_category();
        $default = $generator->create_course(['category' => $templates->id]);
        $chosen = $generator->create_course(['category' => $templates->id]);
        $private = $generator->create_course();
        set_config('templatecategory', $templates->id, 'block_modlib');
        set_config('defaulttemplate', $default->id, 'block_modlib');

        $block = block_instance('modlib');
        $this->assertEquals($default->id, $block->get_template_course_id());

        $block->config = (object) ['template_course' => $chosen->id];
        $this->assertEquals($chosen->id, $block->get_template_course_id());

        $block->config = (object) ['template_course' => $private->id];
        $this->assertSame(0, $block->get_template_course_id());
    }

    /**
     * Only sections offered by the block can be installed.
     */
    public function test_require_template_section(): void {
        $section = (object) ['course' => '5', 'section' => '1', 'visible' => '1', 'sequence' => '10,11'];
        access::require_template_section($section, 5);

        $refused = [
            'another course' => [$section, 6],
            'no template course' => [$section, 0],
            'general section' => [(object) (['section' => '0'] + (array) $section), 5],
            'hidden section' => [(object) (['visible' => '0'] + (array) $section), 5],
            'empty section' => [(object) (['sequence' => ''] + (array) $section), 5],
        ];
        foreach ($refused as $case => [$record, $courseid]) {
            try {
                access::require_template_section($record, $courseid);
                $this->fail("Expected an exception for: $case");
            } catch (moodle_exception $e) {
                $this->assertSame('invalidtemplate', $e->errorcode, $case);
            }
        }
    }

    /**
     * People need to be able to edit the course and restore into it.
     *
     * @dataProvider require_can_install_provider
     * @param string|null $role The role the user has in the course.
     * @param string|null $prohibited A capability taken away from the role.
     * @param bool $activities Whether they can install activities.
     * @param bool $sections Whether they can install whole sections.
     */
    public function test_require_can_install(?string $role, ?string $prohibited, bool $activities, bool $sections): void {
        global $DB;

        $this->resetAfterTest();
        $course = $this->getDataGenerator()->create_course();
        $context = context_course::instance($course->id);
        $user = $this->getDataGenerator()->create_user();
        if ($role) {
            $this->getDataGenerator()->enrol_user($user->id, $course->id, $role);
        }
        if ($prohibited) {
            $roleid = $DB->get_field('role', 'id', ['shortname' => $role]);
            assign_capability($prohibited, CAP_PROHIBIT, $roleid, $context->id, true);
        }
        $this->setUser($user);

        foreach ([[false, $activities], [true, $sections]] as [$wholesections, $expected]) {
            try {
                access::require_can_install($context, $course->id, $wholesections);
                $allowed = true;
            } catch (required_capability_exception $e) {
                $allowed = false;
            }
            $this->assertSame($expected, $allowed);
        }
    }

    /**
     * Data provider for test_require_can_install.
     *
     * @return array
     */
    public static function require_can_install_provider(): array {
        return [
            'not enrolled' => [null, null, false, false],
            'student' => ['student', null, false, false],
            'non-editing teacher' => ['teacher', null, false, false],
            'editing teacher' => ['editingteacher', null, true, true],
            'cannot restore activities' => ['editingteacher', 'moodle/restore:restoreactivity', false, true],
            'cannot restore sections' => ['editingteacher', 'moodle/restore:restoresection', true, false],
            'cannot manage activities' => ['editingteacher', 'moodle/course:manageactivities', false, true],
            'cannot update the course' => ['editingteacher', 'moodle/course:update', true, false],
        ];
    }

    /**
     * A block can only be used for the courses it is shown in.
     */
    public function test_require_can_install_block_location(): void {
        $this->resetAfterTest();
        $this->setAdminUser();
        $generator = $this->getDataGenerator();
        $course = $generator->create_course();
        $other = $generator->create_course();
        $page = $generator->create_module('page', ['course' => $course->id]);

        access::require_can_install(context_course::instance($course->id), $course->id, true);
        access::require_can_install(\context_module::instance($page->cmid), $course->id, true);
        access::require_can_install(context_coursecat::instance($course->category), $course->id, true);
        access::require_can_install(context_system::instance(), $course->id, true);

        $this->expectException(moodle_exception::class);
        $this->expectExceptionMessage(get_string('invalidtarget', 'block_modlib'));
        access::require_can_install(context_course::instance($other->id), $course->id, true);
    }
}
