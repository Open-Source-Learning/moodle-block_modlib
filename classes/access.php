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

use context;
use context_course;
use moodle_exception;
use stdClass;

/**
 * Decides which templates may be installed, where, and by whom.
 *
 * Templates are backed up on behalf of the site administrator, so that teachers need no access to the template course.
 * Everything sent by the browser therefore has to be checked here first.
 *
 * @package    block_modlib
 * @copyright  2026 onwards Andrew Hancox
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
class access {
    /**
     * Whether a course can be used as a template course, i.e. is in the template category.
     *
     * @param int $courseid
     * @return bool
     */
    public static function is_template_course(int $courseid): bool {
        global $DB;

        $categoryid = (int) get_config('block_modlib', 'templatecategory');
        return $courseid > 0 && $categoryid > 0 &&
            $DB->record_exists('course', ['id' => $courseid, 'category' => $categoryid]);
    }

    /**
     * Whether a section of a template course is offered to teachers.
     *
     * @param stdClass $section The course_sections record.
     * @return bool
     */
    public static function is_offered_section(stdClass $section): bool {
        return $section->section > 0 && $section->visible && $section->sequence != '';
    }

    /**
     * Check that a section can be installed from, using the given template course.
     *
     * @param stdClass $section The course_sections record.
     * @param int $templatecourseid The template course of the block, or 0 if it has none.
     * @throws moodle_exception
     */
    public static function require_template_section(stdClass $section, int $templatecourseid): void {
        if (!$templatecourseid || (int) $section->course !== $templatecourseid || !self::is_offered_section($section)) {
            throw new moodle_exception('invalidtemplate', 'block_modlib');
        }
    }

    /**
     * Check that the current user can use a block to install templates into a course.
     *
     * @param context $blockparent The context the block was added to.
     * @param int $courseid The course to install into.
     * @param bool $wholesections Whether whole sections are installed, rather than activities.
     * @throws moodle_exception
     */
    public static function require_can_install(context $blockparent, int $courseid, bool $wholesections): void {
        $coursecontext = context_course::instance($courseid);

        // The block has to be in the course, or shown there because it was added to a category or the whole site.
        $blockparent = $blockparent->get_course_context(false) ?: $blockparent;
        if (!in_array($blockparent->id, $coursecontext->get_parent_context_ids(true))) {
            throw new moodle_exception('invalidtarget', 'block_modlib');
        }

        if ($wholesections) {
            require_capability('moodle/course:update', $coursecontext);
            require_capability('moodle/restore:restoresection', $coursecontext);
        } else {
            require_capability('moodle/course:manageactivities', $coursecontext);
            require_capability('moodle/restore:restoreactivity', $coursecontext);
        }
    }
}
