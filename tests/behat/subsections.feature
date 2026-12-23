@block @block_modlib @mod_subsection @javascript
Feature: Installing templates that use subsections from the module library
  In order to reuse structured content
  As a teacher
  I need the module library block to install subsections and their content correctly

  Background:
    Given I enable "subsection" "mod" plugin
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
    And the following "categories" exist:
      | name      | idnumber  |
      | Templates | templates |
    # Only the template course has named sections, so "Section X" is always a template section.
    And the following "courses" exist:
      | fullname          | category  | shortname | format | coursedisplay | numsections | initsections |
      | Course 1          |           | C1        | topics | 0             | 5           | 0            |
      | Short course      |           | C2        | topics | 0             | 1           | 0            |
      | Template Course 1 | templates | TC1       | topics | 0             | 3           | 1            |
    # The subsections' own sections are numbered after the regular ones, in order of creation.
    And the following "activities" exist:
      | activity   | name              | course | idnumber  | section |
      | subsection | Unit A            | TC1    | unita     | 1       |
      | subsection | Unit B            | TC1    | unitb     | 3       |
      | page       | Page in unit A    | TC1    | pagea     | 4       |
      | page       | Page in unit B    | TC1    | pageb     | 5       |
      | page       | Page in section 1 | TC1    | page1     | 1       |
      | subsection | Existing unit     | C1     | existing  | 2       |
      | page       | Existing page     | C1     | existingp | 6       |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | teacher1 | C2     | editingteacher |
    And I log in as "admin"
    And I navigate to "Plugins > Blocks > Module Library" in site administration
    And I set the field "Course category for module templates" to "Templates"
    And I press "Save changes"
    And I log out
    And I log in as "teacher1"
    And I am on "Course 1" course homepage with editing mode on
    And I add the "Module Library" block
    And I configure the "Module Library" block
    And I set the field "Template Course" to "Template Course 1"
    And I press "Save changes"

  Scenario: Install a subsection together with its content
    When I click on "Subsection: Unit A" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I click on "Topic 1" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    Then I should see "Unit A" in the "#section-1" "css_element"
    And I should see "Page in unit A" in the "Unit A" "activity"
    And I should see "Existing page" in the "Existing unit" "activity"

  Scenario: Install an activity from a template subsection into a regular section
    When I click on "Page: Page in unit A" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I click on "Topic 1" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    Then I should see "Page in unit A" in the "#section-1" "css_element"
    And I should not see "Unit A" in the "#section-1" "css_element"

  Scenario: Install an activity into an existing subsection
    When I click on "Page: Page in section 1" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I click on "Existing unit" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    Then I should see "Page in section 1" in the "Existing unit" "activity"
    And I should see "Existing page" in the "Existing unit" "activity"

  # Moodle does not support nesting subsections.
  Scenario: A subsection is not offered as the target for another subsection
    When I click on "Page: Page in section 1" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    Then I should see "Existing unit" in the ".dropdown-menu.modlib-sections" "css_element"
    And I press the escape key
    And I click on "Subsection: Unit A" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I should see "Topic 1" in the ".dropdown-menu.modlib-sections" "css_element"
    And I should not see "Existing unit" in the ".dropdown-menu.modlib-sections" "css_element"

  Scenario: Install a whole section containing a subsection
    When I click on "input.template_section[name='Section 1']" "css_element" in the ".block_modlib" "css_element"
    And I press "Select a topic/section AFTER which the selected template(s) will be installed"
    And I click on "Topic 1" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    Then I should see "Section 1" in the "#section-2" "css_element"
    And I should see "Page in section 1" in the "#section-2" "css_element"
    And I should see "Page in unit A" in the "Unit A" "activity"
    And "Unit A" "activity" should exist in the "#section-2" "css_element"
    And I should see "Existing page" in the "Existing unit" "activity"
    And "Existing unit" "activity" should exist in the "#section-3" "css_element"

  Scenario: Install a whole section containing a subsection into a course with fewer sections than the template
    Given I am on "Short course" course homepage
    And I add the "Module Library" block
    And I configure the "Module Library" block
    And I set the field "Template Course" to "Template Course 1"
    And I press "Save changes"
    When I click on "input.template_section[name='Section 3']" "css_element" in the ".block_modlib" "css_element"
    And I press "Select a topic/section AFTER which the selected template(s) will be installed"
    And I click on "Topic 1" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    Then I should see "Section 3" in the "#section-2" "css_element"
    And "Unit B" "activity" should exist in the "#section-2" "css_element"
    And I should see "Page in unit B" in the "Unit B" "activity"
    And "#section-4" "css_element" should not exist

  Scenario: Template subsections are not offered as whole sections
    Then "input.template_section[name='Section 1']" "css_element" should exist in the ".block_modlib" "css_element"
    And "input.template_section[name='Unit A']" "css_element" should not exist in the ".block_modlib" "css_element"
    And I should see "Page: Page in unit A" in the ".block_modlib" "css_element"
    And I click on "input.template_section[name='Section 1']" "css_element" in the ".block_modlib" "css_element"
    And I press "Select a topic/section AFTER which the selected template(s) will be installed"
    And I should see "Topic 1" in the ".dropdown-menu.modlib-sections" "css_element"
    And I should not see "Existing unit" in the ".dropdown-menu.modlib-sections" "css_element"
