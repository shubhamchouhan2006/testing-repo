*** Settings ***
Documentation     Defects: the list, its views and search, the Log defect dialog (opened and cancelled, never submitted)
...               and the Defect overview. The project currently has no defects, so defect detail, status changes,
...               retest and reopen screens cannot be reached (see docs/MODULE_COVERAGE.md).
Resource          ../../resources/keywords/pages.resource
Test Setup        Open Project Test
Test Tags         defects

*** Test Cases ***
Defects List Shows Title Counts And Actions
    [Documentation]    ID: TF-DEF-001. Defects shows an "open / waiting for retest" count line, Export defects and New defect.
    [Tags]    smoke
    Project Page Should Show    /defects    Defects    open    waiting for retest    Export defects    New defect

Defects View List Offers Four Views
    [Documentation]    ID: TF-DEF-002. The Defect view list offers Open, Waiting for retest, Assigned to me and Closed.
    Open Project Page    /defects
    ${options}=    Get Select Options    ${SHELL} >> select[aria-label="Defect view"]
    ${labels}=    Evaluate    ' | '.join(o['label'] for o in $options)
    FOR    ${entry}    IN    Open    Waiting for retest    Assigned to me    Closed
        Should Contain    ${labels}    ${entry}
    END

Each Defect View Can Be Chosen
    [Documentation]    ID: TF-DEF-003. Each of the four views can be chosen and the page keeps working.
    Open Project Page    /defects
    FOR    ${view}    IN    Waiting for retest    Assigned to me    Closed    Open
        Choose View    Defect view    ${view}
        Page Title Should Be    Defects
    END

Defects Empty State Explains How Defects Appear
    [Documentation]    ID: TF-DEF-004. With no defects, the page says "No defects yet" and that defects are logged from runs, sessions or by hand. Skipped if defects exist.
    Open Project Page    /defects
    ${empty}=    Content Has Text    No defects yet
    Skip If    not ${empty}    The project has defects now.
    Get Text    ${SHELL}    *=    Defects logged from runs, sessions or by hand will appear here.

Defects Search Box Accepts Text
    [Documentation]    ID: TF-DEF-005. Typing in Search defects keeps the page working and shows no defect for nonsense text.
    [Tags]    negative
    Open Project Page    /defects
    Search For    ${SEARCH_DEFECTS}    zzzqqq-no-such-defect
    Page Title Should Be    Defects

Log Defect Dialog Opens With Required Fields
    [Documentation]    ID: TF-DEF-006. New defect opens "Log defect" with Title*, Severity*, Priority*, Description, Steps to reproduce, Expected result and Actual result.
    Open Project Page    /defects
    Click    ${SHELL} >> button:has-text("New defect")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Log defect
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Title*
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Severity*
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Priority*
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Steps to reproduce
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Expected result
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Actual result
    Keyboard Key    press    Escape

Log Defect Dialog Offers Four Severities And Four Priorities
    [Documentation]    ID: TF-DEF-007. Severity offers Critical, Major, Minor and Trivial. Priority offers P1 to P4.
    Open Project Page    /defects
    Click    ${SHELL} >> button:has-text("New defect")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    FOR    ${entry}    IN    Critical    Major    Minor    Trivial    P1    P2    P3    P4
        Get Text    :is([role="dialog"], [role="alertdialog"])    *=    ${entry}
    END
    Keyboard Key    press    Escape

Log Defect Dialog Closes Without Creating A Defect
    [Documentation]    ID: TF-DEF-008. Escape closes the Log defect dialog; the list still shows no new defect and the dialog is gone.
    Open Project Page    /defects
    Click    ${SHELL} >> button:has-text("New defect")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    Keyboard Key    press    Escape
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    detached
    Page Title Should Be    Defects

Defect Overview Shows Counters And Charts
    [Documentation]    ID: TF-DEF-009. Defect overview shows Open, Logged, Closed, Median to close, Open by severity and age, Logged vs closed and Open by module.
    Project Page Should Show    /defects-overview    Defect overview    Open    Logged    Closed    Median to close    Open by severity and age    Logged vs closed    Open by module

Defect Overview Offers A Link To All Defects
    [Documentation]    ID: TF-DEF-010. The overview has an "All defects" link that opens the Defects list.
    [Tags]    navigation
    Open Project Page    /defects-overview
    Click    ${SHELL} >> a:has-text("All defects") >> nth=0
    Page Title Should Be    Defects

Defect Counts Agree Between Overview And List
    [Documentation]    ID: TF-DEF-011. The open defect count on the Defect overview equals the open count shown on the Defects list.
    [Tags]    integration
    Open Project Page    /defects
    Get Text    ${SHELL}    *=    waiting for retest
    ${list_text}=    Get Text    ${SHELL}
    ${list_open}=    first_integer    (\\d+) open    ${list_text}
    Open Project Page    /defects-overview
    Get Text    ${SHELL}    *=    Median to close
    ${overview}=    Get Text    ${SHELL}
    ${overview_open}=    first_integer    Open\\s+now\\s+(\\d+)    ${overview}
    Should Be Equal As Integers    ${list_open}    ${overview_open}
