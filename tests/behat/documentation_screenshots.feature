@block @block_modlib @block_modlib_screenshots @mod_subsection @javascript
Feature: Walk through the main uses of the module library
  In order to document how the module library is used
  As a teacher
  I need to build a course from activities, subsections and sections kept in a template course

  # This feature doubles as the source of the screenshots in the documentation. To regenerate them, run it with the
  # BLOCK_MODLIB_SCREENSHOT_DIR environment variable set to the folder the images should be saved in.
  # Without the variable it runs as a normal test and no images are saved.

  Background:
    Given I enable "subsection" "mod" plugin
    And the following "categories" exist:
      | name             | idnumber  |
      | Course templates | TEMPLATES |
      | Health & safety  | SAFETY    |
    And the following "users" exist:
      | username | firstname | lastname | email             |
      | pshah    | Priya     | Shah     | pshah@example.com |
    And the following "courses" exist:
      | fullname                 | shortname | category  | format | numsections | initsections |
      | Standard course template | TEMPLATE  | TEMPLATES | topics | 3           | 1            |
      | Fire Safety Induction    | FSI       | SAFETY    | topics | 2           | 1            |
    # The subsection's own section is numbered after the regular ones.
    And the following "activities" exist:
      | activity   | name                  | course   | section | intro                                           |
      | page       | Welcome to the course | TEMPLATE | 1       | What the course covers and how it is assessed.  |
      | forum      | Ask a question        | TEMPLATE | 1       | Ask your tutor or the rest of the group.        |
      | page       | Unit overview         | TEMPLATE | 2       | What you will learn in this unit.               |
      | subsection | Practical activity    | TEMPLATE | 2       |                                                 |
      | page       | Activity briefing     | TEMPLATE | 4       | What to do, and what you will need.             |
      | assign     | Activity write-up     | TEMPLATE | 4       | Hand in your notes from the activity.           |
      | quiz       | End of course quiz    | TEMPLATE | 3       | Check what you have learnt.                     |
      | feedback   | Course feedback       | TEMPLATE | 3       | Tell us what you thought of the course.         |
    And the following "course enrolments" exist:
      | user  | course | role           |
      | pshah | FSI    | editingteacher |
    And the site is named "Northfield College" for module library screenshots
    And I prepare the browser for module library screenshots

  Scenario: Build a course from the module library
    # Name the sections of both courses.
    Given I log in as "admin"
    And I am on "Standard course template" course homepage with editing mode on
    And I set the field "Edit section name" in the "Section 1" "section" to "Start here"
    And I set the field "Edit section name" in the "Section 2" "section" to "Unit template"
    And I set the field "Edit section name" in the "Section 3" "section" to "Wrapping up"
    And I am on "Fire Safety Induction" course homepage
    And I set the field "Edit section name" in the "Section 1" "section" to "Introduction"
    And I set the field "Edit section name" in the "Section 2" "section" to "Evacuation"

    # The administrator chooses where the templates are kept.
    And I navigate to "Plugins > Blocks > Module Library" in site administration
    And I set the field "Course category for module templates" to "Course templates"
    And I press "Save changes"
    And I set the field "Default Template Course" to "Standard course template"
    And I press "Save changes"
    And I save a module library screenshot "admin-settings" of "#region-main" "css_element"

    # The template course is an ordinary course.
    And I am on "Standard course template" course homepage with editing mode off
    And I save a module library screenshot "template-course" of "#region-main" "css_element"
    And I log out

    # Priya adds the block to her course and chooses the template course.
    When I am on the "Fire Safety Induction" "course" page logged in as "pshah"
    And I turn editing mode on
    And I add the "Module Library" block
    And I configure the "Module Library" block
    And I set the field "Template Course" to "Standard course template"
    And I save a module library screenshot "configure-block" of ".modal-dialog" "css_element"
    And I press "Save changes"
    Then I should see "Welcome to the course" in the ".block_modlib" "css_element"
    And I save a module library screenshot "library" of ".block_modlib" "css_element"

    # Install two activities into a section.
    And I click on "Page: Welcome to the course" "text" in the ".block_modlib" "css_element"
    And I click on "Forum: Ask a question" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I should see "Introduction (Topic 1)" in the ".dropdown-menu.modlib-sections" "css_element"
    And I save a module library screenshot "choose-activities" of ".block_modlib" "css_element"
    And I click on "Introduction (Topic 1)" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    And I should see "Welcome to the course" in the "Introduction" "section"
    And I should see "Ask a question" in the "Introduction" "section"
    And I save a module library screenshot "activities-installed"

    # Install a subsection with everything in it.
    And I click on "Subsection: Practical activity" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I save a module library screenshot "choose-subsection" of ".block_modlib" "css_element"
    And I click on "Evacuation (Topic 2)" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    And I should see "Activity briefing" in the "Practical activity" "activity"
    And I should see "Activity write-up" in the "Practical activity" "activity"
    And I save a module library screenshot "subsection-installed" of "#region-main" "css_element"

    # Install a whole section after the last one.
    And I click on "input.template_section[name='Wrapping up']" "css_element" in the ".block_modlib" "css_element"
    And I press "Select a topic/section AFTER which the selected template(s) will be installed"
    And I should not see "Practical activity (Topic 3)" in the ".dropdown-menu.modlib-sections" "css_element"
    And I save a module library screenshot "choose-section" of ".block_modlib" "css_element"
    And I click on "Evacuation (Topic 2)" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    And I should see "End of course quiz" in the "Wrapping up" "section"
    And I should see "Course feedback" in the "Wrapping up" "section"
    And I save a module library screenshot "section-installed" of "#region-main" "css_element"

    # The block is only there while editing.
    And I turn editing mode off
    And ".block_modlib" "css_element" should not exist
