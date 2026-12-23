@block @block_modlib @javascript
Feature: Using the template course of the module library
  In order to build courses from approved templates
  As a teacher
  I need the module library block to offer the right templates and show them safely

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
    And the following "categories" exist:
      | name      | idnumber  |
      | Templates | templates |
      | Archive   | archive   |
    And the following "courses" exist:
      | fullname          | category  | shortname | format | numsections | initsections |
      | Course 1          |           | C1        | topics | 2           | 0            |
      | Template Course 1 | templates | TC1       | topics | 2           | 1            |
    And the following "activities" exist:
      | activity | name                    | course | section |
      | page     | Welcome page            | TC1    | 1       |
      | page     | Quote" data-injected="1 | TC1    | 1       |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
    And I log in as "admin"
    And I navigate to "Plugins > Blocks > Module Library" in site administration
    And I set the field "Course category for module templates" to "Templates"
    And I press "Save changes"
    And I set the field "Default Template Course" to "Template Course 1"
    And I press "Save changes"

  Scenario: Install from the default template course without configuring the block
    Given I am on the "Course 1" "course" page logged in as "teacher1"
    And I turn editing mode on
    And I add the "Module Library" block
    When I click on "Page: Welcome page" "text" in the ".block_modlib" "css_element"
    And I press "Select a topic/section where selected template(s) will be installed"
    And I click on "Topic 1" "text" in the ".dropdown-menu.modlib-sections" "css_element"
    Then I should see "Welcome page" in the "#section-1" "css_element"

  Scenario: Names in the template course cannot add HTML to the block
    Given I am on "Template Course 1" course homepage with editing mode on
    And I set the field "Edit section name" in the "Section 1" "section" to "Section\" data-injected=\"1"
    When I am on the "Course 1" "course" page logged in as "teacher1"
    And I turn editing mode on
    And I add the "Module Library" block
    Then I should see "Section\" data-injected=\"1" in the ".block_modlib" "css_element"
    And I should see "Quote\" data-injected=\"1" in the ".block_modlib" "css_element"
    And ".block_modlib [data-injected]" "css_element" should not exist

  Scenario: A course moved out of the template category is no longer offered
    Given I am on the "Course 1" "course" page logged in as "teacher1"
    And I turn editing mode on
    And I add the "Module Library" block
    And I should see "Welcome page" in the ".block_modlib" "css_element"
    And I am on the "Template Course 1" "course editing" page logged in as "admin"
    And I set the field "Course category" to "Archive"
    And I press "Save and display"
    When I am on the "Course 1" "course" page logged in as "teacher1"
    And I turn editing mode on
    Then I should not see "Welcome page"
    And I should see "No Template selected!" in the ".block_modlib" "css_element"
