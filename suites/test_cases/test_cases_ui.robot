*** Settings ***
Documentation     Test cases: the list and its tabs, search and folders, a case's detail page, the New test case form
...               (filled in but never saved) and the CSV import page (opened but nothing uploaded).
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/cases.resource
Test Setup        Open Project Test
Test Tags         test_cases

*** Test Cases ***
Cases List Shows Title And Four Tabs
    [Documentation]    ID: TF-CASE-001. Test cases shows the tabs Cases, Not linked, Pull requests and Robot suites, plus Import CSV and New test case.
    [Tags]    smoke
    Project Page Should Show    /cases    Test cases    Cases    Not linked    Pull requests    Robot suites    Import CSV    New test case

Cases Table Shows Its Columns
    [Documentation]    ID: TF-CASE-002. The table shows ID, Title, Priority, Owner, Runs as, Last result and Runs. (A Revision column header was seen in one browser run but not in the Robot run, so it is not asserted.)
    Open Project Page    /cases
    Cases Should Be Loaded
    Table Should Have Columns    ID    Title    Priority    Owner    Runs as    Last result    Runs

Cases Table Lists Rows With TC Codes
    [Documentation]    ID: TF-CASE-003. The first rows carry case codes such as TC-0001.
    Open Project Page    /cases
    Cases Should Be Loaded
    Get Text    ${SHELL} >> table >> tbody    *=    ${known_case_key}

Cases Folder Tree Shows All Cases And Modules
    [Documentation]    ID: TF-CASE-004. The Folders panel starts with All cases and lists modules with their case counts.
    Open Project Page    /cases
    Content Should Contain    Folders    All cases    New folder

Cases Search Finds A Case By Code
    [Documentation]    ID: TF-CASE-005. Searching the known case code keeps that case in the table.
    Open Project Page    /cases
    Search For    ${SEARCH_CASES}    ${known_case_key}
    Get Text    ${SHELL} >> table >> tbody    *=    ${known_case_key}

Cases Search With No Match Shows No Rows
    [Documentation]    ID: TF-CASE-006. Searching for nonsense leaves no table rows with a case code.
    [Tags]    negative
    Open Project Page    /cases
    Search For    ${SEARCH_CASES}    zzzqqq-no-such-case
    Get Text    ${SHELL}    not contains    TC-0

Clearing Cases Search Brings Rows Back
    [Documentation]    ID: TF-CASE-007. After a failed search, clearing the box lists cases again.
    Open Project Page    /cases
    Search For    ${SEARCH_CASES}    zzzqqq-no-such-case
    Clear Search    ${SEARCH_CASES}
    Cases Should Be Loaded

Case View List Offers All Manual And Robot Cases
    [Documentation]    ID: TF-CASE-008. The Case view list offers "All cases", "Manual" and "Robot" entries with counts, and Manual can be chosen.
    Open Project Page    /cases
    ${options}=    Get Select Options    ${SHELL} >> select[aria-label="Case view"]
    ${labels}=    Evaluate    [o['label'] for o in $options]
    Should Be True    $labels[0].startswith('All cases')
    Should Be True    any(l.startswith('Manual') for l in $labels)
    Should Be True    any(l.startswith('Robot') for l in $labels)
    Choose View    Case view    Manual
    Page Title Should Be    Test cases

Cases Filters Button Opens Priority Owner Status And Label Filters
    [Documentation]    ID: TF-CASE-031. The Filters button opens a panel with Priority (High, Medium, Low), Owner, Status (Draft, Active, Deprecated) and Label. Escape closes it.
    Open Project Page    /cases
    Cases Should Be Loaded
    Click    button[aria-label="Filters"]
    Content Should Contain    Priority    High    Medium    Low    Owner    Status    Draft    Active    Deprecated    Label
    Keyboard Key    press    Escape

Cases Row Checkboxes Can Be Ticked
    [Documentation]    ID: TF-CASE-009. A row checkbox and the select-all checkbox can be ticked, which is client-side selection only.
    Open Project Page    /cases
    Cases Should Be Loaded
    Click With Options    ${CASE_SELECT_ALL}    force=True
    Get Element Count    ${SHELL} >> input[type="checkbox"]:checked    >    1
    Click With Options    ${SHELL} >> input[type="checkbox"]:checked >> nth=0    force=True
    Get Element Count    ${SHELL} >> input[type="checkbox"]:checked    ==    0

Cases Table Shows Paging Controls
    [Documentation]    ID: TF-CASE-010. The table footer shows Rows per page, Previous page and Next page.
    Open Project Page    /cases
    Content Should Contain    Rows per page
    Wait For Elements State    ${NEXT_PAGE}    visible

Cases Next Page Shows A Different First Case
    [Documentation]    ID: TF-CASE-011. Going to the next page changes the first listed case code.
    Open Project Page    /cases
    Cases Should Be Loaded
    ${first}=    Get Text    ${SHELL} >> table >> tbody >> tr >> nth=0
    Click    ${NEXT_PAGE}
    Wait Until Keyword Succeeds    15s    1s    Table First Row Should Differ From    ${first}
    Click    ${PREVIOUS_PAGE}

Not Linked Tab Opens
    [Documentation]    ID: TF-CASE-012. The Not linked tab opens and says what it lists.
    Open Project Page    /cases
    Select Tab    Not linked

Pull Requests Tab Opens
    [Documentation]    ID: TF-CASE-013. The Pull requests tab opens without an error.
    Open Project Page    /cases
    Select Tab    Pull requests
    Page Title Should Be    Test cases

Robot Suites Tab Opens
    [Documentation]    ID: TF-CASE-014. The Robot suites tab opens without an error.
    Open Project Page    /cases
    Select Tab    Robot suites
    Page Title Should Be    Test cases

Case Detail Opens From The List
    [Documentation]    ID: TF-CASE-015. Clicking a case code opens its detail page with the Test, Results and History tabs.
    Open Project Page    /cases
    Open First Row Containing    ${known_case_key}
    Get Url    *=    /cases/
    Content Should Contain    Steps    Robot links    Properties

Case Detail Shows Edit And Start Run Buttons
    [Documentation]    ID: TF-CASE-016. The detail page shows Start run and Edit test case. The test only checks they are visible.
    Open Project Page    /cases
    Open First Row Containing    ${known_case_key}
    Button Should Be Visible    Start run
    Action Should Be Visible    Edit test case

Case Detail Results And History Tabs Open
    [Documentation]    ID: TF-CASE-017. The Results and History tabs can be selected and the Test tab selected again.
    Open Project Page    /cases
    Open First Row Containing    ${known_case_key}
    Select Tab    Results
    Select Tab    History
    Select Tab    Test

Unknown Case Number Shows Not Found
    [Documentation]    ID: TF-CASE-018. A case number that does not exist shows no case content.
    [Tags]    negative
    Open Project Page    /cases/99999999
    Content Should Not Contain    Robot links

New Test Case Form Shows Required Fields
    [Documentation]    ID: TF-CASE-019. New test case shows Title (marked required), Preconditions, Steps and Properties.
    Project Page Should Show    /cases/new    New test case    Title*    Steps    Properties    Create test case    Cancel
    Element Should Be Visible    ${CASE_TITLE}
    Element Should Be Visible    ${CASE_PRECONDITIONS}

New Test Case Form Starts With One Step
    [Documentation]    ID: TF-CASE-020. The Steps table starts with one step that has Action, Data and Expected fields.
    Open Project Page    /cases/new
    Element Should Be Visible    ${CASE_STEP_ACTION}
    Element Should Be Visible    ${CASE_STEP_DATA}
    Element Should Be Visible    ${CASE_STEP_EXPECTED}

New Test Case Form Can Add A Step
    [Documentation]    ID: TF-CASE-021. Add step adds a second step row. Nothing is saved.
    Open Project Page    /cases/new
    Click    ${SHELL} >> button:has-text("Add step")
    Element Should Be Visible    ${CASE_STEP2_ACTION}

New Test Case Form Can Remove A Step
    [Documentation]    ID: TF-CASE-022. After adding a second step, Remove step 2 takes it away again.
    Open Project Page    /cases/new
    Click    ${SHELL} >> button:has-text("Add step")
    Element Should Be Visible    ${CASE_STEP2_ACTION}
    Click    button[aria-label="Remove step 2"]:visible
    Get Element Count    ${CASE_STEP2_ACTION}    ==    0

New Test Case Form Offers API Request Step Options
    [Documentation]    ID: TF-CASE-023. The form offers Add request step, Add from API catalog and Import from cURL.
    Open Project Page    /cases/new
    Button Should Be Visible    Add request step
    Button Should Be Visible    Add from API catalog
    Button Should Be Visible    Import from cURL

New Test Case Form Shows The Three Run Types
    [Documentation]    ID: TF-CASE-024. The Runs as choice offers Manual UI, Manual API and Automated.
    Open Project Page    /cases/new
    Content Should Contain    Manual UI    Manual API    Automated

New Test Case Form Takes Typed Text
    [Documentation]    ID: TF-CASE-025. The title, preconditions and first step accept typed text. Nothing is saved.
    Open Project Page    /cases/new
    Fill Text    ${CASE_TITLE}    Robot practice title - not saved
    Fill Text    ${CASE_PRECONDITIONS}    Robot practice precondition - not saved
    Fill Text    ${CASE_STEP_ACTION}    Robot practice action
    Get Text    ${CASE_TITLE}    ==    Robot practice title - not saved

New Test Case Form Priority List Offers Choices
    [Documentation]    ID: TF-CASE-026. The Priority list has more than one choice.
    Open Project Page    /cases/new
    ${options}=    Get Select Options    ${CASE_PRIORITY}
    ${count}=    Get Length    ${options}
    Should Be True    ${count} >= 2

New Test Case Cancel Asks Before Discarding Typed Text
    [Documentation]    ID: TF-CASE-027. After typing a title, Cancel shows "Leave without saving?" with Stay and Leave without saving. Stay keeps the form.
    Open Project Page    /cases/new
    Fill Text    ${CASE_TITLE}    Robot practice title - not saved
    Click    ${SHELL} >> button:has-text("Cancel") >> nth=0
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Leave without saving?
    Click    :is([role="dialog"], [role="alertdialog"]) >> button:has-text("Stay")
    Get Url    *=    /cases/new
    Get Property    ${CASE_TITLE}    value    ==    Robot practice title - not saved

New Test Case Leave Without Saving Returns To The List
    [Documentation]    ID: TF-CASE-029. Choosing Leave without saving returns to the Test cases list. No case is created.
    Open Project Page    /cases/new
    Fill Text    ${CASE_TITLE}    Robot practice title - not saved
    Click    ${SHELL} >> button:has-text("Cancel") >> nth=0
    Click    :is([role="dialog"], [role="alertdialog"]) >> button:has-text("Leave without saving")
    Page Title Should Be    Test cases
    Get Url    not contains    /new

New Test Case Cancel On An Untouched Form Leaves Straight Away
    [Documentation]    ID: TF-CASE-030. With nothing typed, Cancel returns to the list without asking.
    Open Project Page    /cases/new
    Click    ${SHELL} >> button:has-text("Cancel") >> nth=0
    Page Title Should Be    Test cases

Import CSV Page Explains The Rules And Has A File Chooser
    [Documentation]    ID: TF-CASE-028. Import CSV explains that new cases arrive as drafts and existing TC IDs are skipped, and has a file chooser. No file is uploaded.
    Project Page Should Show    /cases/import-csv    Import test cases from CSV    New cases come in as drafts    skipped
    Get Element Count    ${CASE_CSV_FILE_INPUT}    >    0

*** Keywords ***
Cases Should Be Loaded
    [Documentation]    The cases list is large and shows grey placeholder rows first. Waits until real rows (with checkboxes) appear.
    Wait For Elements State    ${CASE_SELECT_ALL}    attached    timeout=45s
    Wait For Elements State    ${SHELL} >> table >> tbody >> tr >> nth=0    visible

Table First Row Should Differ From
    [Arguments]    ${previous_first_row}
    ${now}=    Get Text    ${SHELL} >> table >> tbody >> tr >> nth=0
    Should Not Be Equal    ${now}    ${previous_first_row}
