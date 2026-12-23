*** Settings ***
Documentation     Studio (AI scan to test cases). Studio is shown as a PREVIEW in the application ("Studio isn't connected yet"),
...               so these tests check the planned screens only. Nothing is scanned, generated or pushed.
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/runs.resource
Test Setup        Open Project Test
Test Tags         studio

*** Test Cases ***
Studio Shows The Preview Banner
    [Documentation]    ID: TF-STU-001. Studio states that it is a preview and that nothing is generated, pushed or run.
    [Tags]    smoke
    Project Page Should Show    /studio    Studio    Preview — Studio isn't connected yet.    nothing is generated, pushed or run

Studio Shows Budget And Scan Limits
    [Documentation]    ID: TF-STU-002. Studio shows "AI budget left", the tokens used by the workspace and "Limits for one scan".
    Project Page Should Show    /studio    Studio    AI budget left    tokens used by this workspace    Limits for one scan

Studio Scan Table Shows Its Columns
    [Documentation]    ID: TF-STU-003. The table shows Target, Goal, Status, Pages, Cases accepted, Cost and Started by.
    Open Project Page    /studio
    Table Should Have Columns    Target    Goal    Status    Pages    Cases accepted    Cost    Started by

Studio Offers A New Scan Button
    [Documentation]    ID: TF-STU-004. The New scan button is visible. The test opens the form page in the next test.
    Open Project Page    /studio
    Action Should Be Visible    New scan

New Scan Form Shows Target And Settings Fields
    [Documentation]    ID: TF-STU-005. New scan shows Environment, Start path, Goal, Include, Exclude, Sign-in profile, Max pages and Rules fields.
    Project Page Should Show    /studio/new    New scan    Target    Scan settings    What this scan will not do
    FOR    ${field}    IN    ${SCAN_ENVIRONMENT}    ${SCAN_START_PATH}    ${SCAN_GOAL}    ${SCAN_INCLUDE}
    ...    ${SCAN_EXCLUDE}    ${SCAN_AUTH_PROFILE}    ${SCAN_MAX_PAGES}    ${SCAN_RULES}
        Element Should Be Visible    ${field}
    END

New Scan Form Offers Five Scan Types
    [Documentation]    ID: TF-STU-006. The form offers the types Smoke, Flow, Negative, Validation and Model-proposed.
    Open Project Page    /studio/new
    FOR    ${type}    IN    Smoke    Flow    Negative    Validation    Model-proposed
        Button Should Be Visible    ${type}
    END

New Scan Form Takes Typed Text Without Starting A Scan
    [Documentation]    ID: TF-STU-007. The Goal box accepts text. Start scan is visible but is never clicked.
    Open Project Page    /studio/new
    Fill Text    ${SCAN_GOAL}    Robot practice goal - not started
    Get Property    ${SCAN_GOAL}    value    ==    Robot practice goal - not started
    Action Should Be Visible    Start scan

New Scan Form Lists Environments Of The Project
    [Documentation]    ID: TF-STU-008. The Environment list offers at least one environment.
    Open Project Page    /studio/new
    ${options}=    Get Select Options    ${SCAN_ENVIRONMENT}
    ${labels}=    option_labels    ${options}
    Should Not Be Empty    ${labels}

Preview Scan Page Shows Activity Pages And Cases Tabs
    [Documentation]    ID: TF-STU-009. A sample scan page shows the tabs Activity, Pages and Cases and a Cancel scan button (not clicked).
    Open Project Page    /studio/scans/scan_queued
    Page Title Should Be    Scan of Staging
    Content Should Contain    Activity    Pages    Cases
    Action Should Be Visible    Cancel scan

Preview Scan Tabs Can Be Selected
    [Documentation]    ID: TF-STU-010. The Pages and Cases tabs of a sample scan can be selected.
    Open Project Page    /studio/scans/scan_queued
    Select Tab    Pages
    Select Tab    Cases
    Select Tab    Activity

Scanning State Shows A Scan In Progress
    [Documentation]    ID: TF-STU-011. A sample scan in the scanning state opens with the same Activity, Pages and Cases tabs.
    Open Project Page    /studio/scans/scan_scanning
    Page Title Should Be    Scan of Staging
    Content Should Contain    Activity
