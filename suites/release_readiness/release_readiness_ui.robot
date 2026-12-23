*** Settings ***
Documentation     Release readiness: the go / no-go page, blockers, targets, results in scope and the Change targets dialog
...               (opened and cancelled; targets are never saved).
Resource          ../../resources/keywords/pages.resource
Test Setup        Open Project Test
Test Tags         release_readiness

*** Test Cases ***
Readiness Page Shows Title And Question
    [Documentation]    ID: TF-REL-001. The page shows "Release readiness" and the go / no-go explanation.
    [Tags]    smoke
    Project Page Should Show    /readiness    Release readiness    ready to ship?    A go / no-go check of this version against your project's targets.

Readiness Page Shows Release Status
    [Documentation]    ID: TF-REL-002. The page shows "Release 1.0" and one status: Ready, At risk or Not ready.
    Open Project Page    /readiness
    Get Text    ${SHELL}    *=    Checked
    ${text}=    Get Text    ${SHELL}
    ${status}=    release_status    ${text}
    Should Not Be Empty    ${status}    No release status (Ready, At risk or Not ready) was shown next to Release.

Readiness Page Offers Refresh Copy And Download
    [Documentation]    ID: TF-REL-003. Refresh, Copy summary and Download version report are shown. The test never clicks them.
    Open Project Page    /readiness
    Button Should Be Visible    Refresh
    Button Should Be Visible    Copy summary
    Button Should Be Visible    Download version report

Readiness Page Shows When It Was Checked
    [Documentation]    ID: TF-REL-004. The page states when readiness was last checked (for example "Checked just now").
    Open Project Page    /readiness
    Get Text    ${SHELL}    *=    Checked

Readiness Page Lists What To Fix
    [Documentation]    ID: TF-REL-005. The "What to fix" section explains why the version is blocked or at risk.
    Open Project Page    /readiness
    ${has_fixes}=    Content Has Text    What to fix
    Skip If    not ${has_fixes}    The version has nothing to fix.
    Get Text    ${SHELL}    *=    Why this version is blocked or at risk, now

Each Blocker Says It Blocks The Release
    [Documentation]    ID: TF-REL-006. Every blocking item carries the words "BLOCKS THE RELEASE". Skipped when the version is not blocked.
    Open Project Page    /readiness
    ${blocked}=    Content Has Text    blocking
    Skip If    not ${blocked}    No blockers are shown.
    Get Text    ${SHELL}    *=    BLOCKS THE RELEASE

Readiness Targets Section Lists Five Measures
    [Documentation]    ID: TF-REL-007. Targets lists Executed, Passing, Open critical defects, Open major defects and Automated suites.
    Open Project Page    /readiness
    Content Should Contain    Targets    Executed    Passing    Open critical defects    Open major defects    Automated suites

Change Targets Dialog Shows The Editable Targets
    [Documentation]    ID: TF-REL-008. Change targets opens "Readiness targets" with Executed at least, Passing at least, Open critical at most and Open major at most. Cancel closes it.
    Open Project Page    /readiness
    Click    ${SHELL} >> button:has-text("Change targets")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Readiness targets
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Executed at least
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Passing at least
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Open critical at most
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Open major at most
    Click    :is([role="dialog"], [role="alertdialog"]) >> button:has-text("Cancel")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    detached

Change Targets Dialog Explains Automated Suite Rule
    [Documentation]    ID: TF-REL-009. The dialog has a "When an automated suite fails" setting with Not ready or At risk choices.
    Open Project Page    /readiness
    Click    ${SHELL} >> button:has-text("Change targets")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    When an automated suite fails
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Not ready
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    At risk
    Keyboard Key    press    Escape

Results In Scope Shows Four Result Counts
    [Documentation]    ID: TF-REL-010. Results in scope shows Passed, Failed, Blocked and Not run counts.
    Open Project Page    /readiness
    Content Should Contain    Results in scope    Passed    Failed    Blocked    Not run

Readiness Results Search And View Controls Exist
    [Documentation]    ID: TF-REL-011. The results area has a Search ID or title box and a Result view list.
    Open Project Page    /readiness
    Element Should Be Visible    ${SEARCH_CASES}
    Element Should Be Visible    ${SHELL} >> select[aria-label="Result view"]

Automated Suites Measure Matches The Latest Automated Run
    [Documentation]    ID: TF-REL-012. When the latest automated run failed, readiness lists "LATEST AUTOMATED RUN FAILED". Skipped if the latest automated run did not fail.
    [Tags]    integration
    Open Project Page    /automation/runs
    ${runs}=    Get Text    ${SHELL} >> table >> tbody >> tr >> nth=0
    Skip If    'Failed' not in $runs    The latest automated run did not fail.
    Open Project Page    /readiness
    Get Text    ${SHELL}    *=    LATEST AUTOMATED RUN FAILED

Not Ready Status Matches The Overview Status
    [Documentation]    ID: TF-REL-013. The release status on Release readiness is the same status the project Overview shows.
    [Tags]    integration
    Open Project Page    /readiness
    Get Text    ${SHELL}    *=    Targets
    ${readiness}=    Get Text    ${SHELL}
    ${status}=    release_status    ${readiness}
    Should Not Be Empty    ${status}    The readiness page showed no release status.
    Open Project Page
    Get Text    ${SHELL}    *=    ${status}

Version Report Download Link Is Offered On Three Pages
    [Documentation]    ID: TF-REL-014. Download version report is offered on the project Overview, Run overview and Release readiness. It is never clicked.
    [Tags]    navigation
    FOR    ${path}    IN    ${EMPTY}    /run    /readiness
        Open Project Page    ${path}
        Button Should Be Visible    Download version report
    END
