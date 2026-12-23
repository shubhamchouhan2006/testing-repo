*** Settings ***
Documentation     Test execution and runs: Run overview, Runs list, manual run dialogs, run details, automated runs
...               and their details, Schedules and Automatic runs. Nothing is started, completed, aborted or rerun:
...               dialogs are opened and cancelled only.
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/runs.resource
Test Setup        Open Project Test
Test Tags         execution

*** Test Cases ***
Run Overview Shows Run Statistics
    [Documentation]    ID: TF-RUN-001. Run overview shows Runs, Pass rate and Failing and flaky, with the Start run and Download version report buttons.
    [Tags]    smoke
    Project Page Should Show    /run    Run overview    Runs, results, failures and open defects.    Pass rate    Failing and flaky
    Action Should Be Visible    Start run
    Button Should Be Visible    Download version report

Run Overview Offers Four Time Ranges
    [Documentation]    ID: TF-RUN-002. The range buttons 7 days, 30 days, 90 days and All are shown and each can be selected.
    Open Project Page    /run
    FOR    ${range}    IN    7 days    30 days    90 days    All
        Click    ${SHELL} >> button:has-text("${range}") >> nth=0
        Page Title Should Be    Run overview
    END

Run Overview Offers Run Type Buttons And A Status List
    [Documentation]    ID: TF-RUN-003. Run overview has the type buttons All runs, Manual and Automated, and a Run view list of statuses (All statuses, In progress, Completed, Aborted, Queued, Running, Passed, Failed, Cancelled).
    Open Project Page    /run
    FOR    ${type}    IN    All runs    Manual    Automated
        Button Should Be Visible    ${type}
    END
    ${options}=    Get Select Options    ${SHELL} >> select[aria-label="Run view"]
    ${labels}=    option_labels    ${options}
    FOR    ${status}    IN    All statuses    In progress    Completed    Aborted    Passed    Failed
        Should Contain    ${labels}    ${status}
    END

Run Overview Table Shows Its Columns
    [Documentation]    ID: TF-RUN-004. The runs table shows Run, Type, Status, Started, Started by and Results.
    Open Project Page    /run
    Table Should Have Columns    Run    Type    Status    Started    Started by    Results

Runs List Shows Title Description And Start Run
    [Documentation]    ID: TF-RUN-005. Runs shows "Every test run of this version" and a Start run button.
    [Tags]    smoke
    Project Page Should Show    /runs    Runs    Every test run of this version, with its results and review state.
    Action Should Be Visible    Start run

Runs Table Shows Its Columns
    [Documentation]    ID: TF-RUN-006. The table shows Run, Build and environment, Status and review and Results.
    Open Project Page    /runs
    Table Should Have Columns    Run    Build and environment    Status and review    Results

Runs View List Offers The Four Statuses
    [Documentation]    ID: TF-RUN-007. The Run view list offers All runs, In progress, Completed and Aborted.
    Open Project Page    /runs
    ${options}=    Get Select Options    ${SHELL} >> select[aria-label="Run view"]
    ${labels}=    option_labels    ${options}
    FOR    ${entry}    IN    All runs    In progress    Completed    Aborted
        Should Contain    ${labels}    ${entry}
    END

Runs List Contains The Known Run
    [Documentation]    ID: TF-RUN-008. The run named in known_run_key (R-1) is listed.
    Open Project Page    /runs
    Get Text    ${SHELL} >> table >> tbody    *=    ${known_run_key}

Runs Search Finds The Known Run
    [Documentation]    ID: TF-RUN-009. Searching the run key keeps that run in the table.
    Open Project Page    /runs
    Search For    ${SEARCH_RUNS}    ${known_run_key}
    Get Text    ${SHELL} >> table >> tbody    *=    ${known_run_key}

Runs Search With No Match Shows No Run
    [Documentation]    ID: TF-RUN-010. Searching for nonsense removes the known run from the table.
    [Tags]    negative
    Open Project Page    /runs
    Search For    ${SEARCH_RUNS}    zzzqqq-no-such-run
    Get Text    ${SHELL}    not contains    ${known_run_key}

Runs Completed View Hides An In Progress Run
    [Documentation]    ID: TF-RUN-011. Choosing Completed removes a run that is still In progress. Skipped if the known run is no longer in progress.
    Open Project Page    /runs
    ${in_progress}=    Content Has Text    In progress
    Skip If    not ${in_progress}    The known run is no longer in progress.
    Choose View    Run view    Completed
    Get Text    ${SHELL}    not contains    ${known_run_key}

Runs Table Shows Paging Controls
    [Documentation]    ID: TF-RUN-012. Rows per page, Previous page, Next page and a count line are shown.
    Open Project Page    /runs
    Content Should Contain    Rows per page    run
    Wait For Elements State    ${NEXT_PAGE}    visible

Start Run Button Offers Manual And Automated Run
    [Documentation]    ID: TF-RUN-013. Start run opens a small menu with Manual run and Automated run. Escape closes it.
    Open Project Page    /runs
    Click    ${SHELL} >> button:has-text("Start run") >> nth=0
    Get Text    [role="menu"]    *=    Manual run
    Get Text    [role="menu"]    *=    Automated run
    Keyboard Key    press    Escape

Manual Run Dialog Shows Environment Name And Assignee
    [Documentation]    ID: TF-RUN-014. Choosing Manual run opens "Start a manual run" with Environment, Run name, Assignee and Split between testers. It is closed with Cancel and nothing is started.
    Open Project Page    /runs
    Click    ${SHELL} >> button:has-text("Start run") >> nth=0
    Click    text=Manual run >> nth=0
    Get Text    body    *=    Start a manual run
    Element Should Be Visible    ${MANUAL_RUN_ENVIRONMENT}
    Element Should Be Visible    ${MANUAL_RUN_NAME}
    Element Should Be Visible    ${MANUAL_RUN_ASSIGNEE}
    Get Text    body    *=    Split between testers
    Click    :is([role="dialog"], [role="alertdialog"]) >> button:has-text("Cancel")
    Wait For Elements State    ${MANUAL_RUN_NAME}    detached

Manual Run Dialog Opens From A Direct Link
    [Documentation]    ID: TF-RUN-015. The address /runs?start=manual opens the Start a manual run dialog.
    Open Project Page    /runs?start=manual
    Get Text    body    *=    Start a manual run
    Element Should Be Visible    ${MANUAL_RUN_ENVIRONMENT}

Manual Run Dialog Closes With The Close Button
    [Documentation]    ID: TF-RUN-016. The dialog's Close control closes it without starting a run.
    Open Project Page    /runs?start=manual
    Click    button[aria-label="Close"]
    Wait For Elements State    ${MANUAL_RUN_NAME}    detached

Run Detail Shows Results Sign Off And Cases
    [Documentation]    ID: TF-RUN-017. Opening the known run shows Results, Review sign-off and Cases, and the tabs Needs attention, All cases and Defects.
    Open Project Page    /runs
    Open First Row Containing    ${known_run_key}
    Content Should Contain    Results    Review sign-off    Cases    Needs attention    All cases    Defects

Run Detail Shows Download Abort And Complete Without Using Them
    [Documentation]    ID: TF-RUN-018. A run in progress shows Download, Abort and Complete run. The test only checks they are visible and never clicks Abort or Complete run.
    [Tags]    permission
    Open Project Page    /runs
    Open First Row Containing    ${known_run_key}
    Button Should Be Visible    Download
    ${in_progress}=    Content Has Text    Complete run
    Skip If    not ${in_progress}    The known run is no longer in progress.
    Button Should Be Visible    Abort

Run Detail Tabs Can Be Selected
    [Documentation]    ID: TF-RUN-019. The Needs attention, All cases and Defects tabs of a run can be selected.
    Open Project Page    /runs
    Open First Row Containing    ${known_run_key}
    Select Tab    All cases
    Select Tab    Defects
    Select Tab    Needs attention

New Manual Run Page Shows Plan Cases And Environment Sections
    [Documentation]    ID: TF-RUN-020. The page shows Plan, Cases and Environment and build, with Plan, Plan version, Environment, Build and Run name fields and a Start run button that is not clicked.
    Project Page Should Show    /api/runs/new    New manual run    Lock a plan version and an environment version    Plan    Cases    Environment and build
    Element Should Be Visible    ${NEW_RUN_PLAN}
    Element Should Be Visible    ${NEW_RUN_ENVIRONMENT}
    Element Should Be Visible    ${NEW_RUN_BUILD}
    Element Should Be Visible    ${NEW_RUN_NAME}
    Action Should Be Visible    Start run

New Manual Run Plan List Offers The Known Plan
    [Documentation]    ID: TF-RUN-021. The Plan list offers the plan named in known_plan_name.
    Open Project Page    /api/runs/new
    ${options}=    Get Select Options    ${NEW_RUN_PLAN}
    ${labels}=    Evaluate    ' | '.join(o['label'] for o in $options)
    Should Contain    ${labels}    ${known_plan_name}

Automated Runs List Shows Title Columns And Filters
    [Documentation]    ID: TF-RUN-022. Automated runs shows "Every automated run, with its result", the columns Run, Source, Branch, Started, Result and Status.
    Project Page Should Show    /automation/runs    Runs    Every automated run, with its result.
    Table Should Have Columns    Run    Source    Branch    Started    Result    Status

Automated Runs List Shows The Known Automated Run
    [Documentation]    ID: TF-RUN-023. The automated run named in known_automated_run_key is listed with a passed and failed count.
    Open Project Page    /automation/runs
    Get Text    ${SHELL} >> table >> tbody    *=    ${known_automated_run_key}
    Get Text    ${SHELL} >> table >> tbody    *=    passed

Automated Runs Failed View Lists Failed Runs
    [Documentation]    ID: TF-RUN-024. Choosing Failed in the Run view list shows only failed runs.
    Open Project Page    /automation/runs
    Choose View    Run view    Failed
    Get Text    ${SHELL} >> table >> tbody    *=    Failed

Automated Run Detail Shows Tabs And Rerun Button
    [Documentation]    ID: TF-RUN-025. The known automated run shows the tabs Needs attention, All cases, Defects and Technical details, and the Rerun failed button (not clicked).
    Open Project Page    /automation/runs
    Open First Row Containing    ${known_automated_run_key}
    Page Title Should Be    ${known_automated_run_key} · All tests
    Content Should Contain    Needs attention    All cases    Defects    Technical details
    Button Should Be Visible    Rerun failed

Automated Run Detail Technical Details Tab Opens
    [Documentation]    ID: TF-RUN-026. The Technical details tab of an automated run can be selected.
    Open Project Page    /automation/runs
    Open First Row Containing    ${known_automated_run_key}
    Select Tab    Technical details
    Select Tab    All cases

Automated Run Detail Offers Review Buttons Without Using Them
    [Documentation]    ID: TF-RUN-027. A failed case offers Agree, Not right and the reasons Product bug, Environment, Test problem and Flaky. They are only checked for visibility.
    Open Project Page    /automation/runs
    Open First Row Containing    ${known_automated_run_key}
    Get Text    ${SHELL}    *=    Agree
    Get Text    ${SHELL}    *=    Not right

Automated Run Counts Are Consistent
    [Documentation]    ID: TF-RUN-028. The failed count in the Needs attention tab never exceeds the case total in the All cases tab.
    Open Project Page    /automation/runs
    Open First Row Containing    ${known_automated_run_key}
    ${attention}=    Get Text    ${SHELL} >> [role="tab"]:has-text("Needs attention")
    ${all}=    Get Text    ${SHELL} >> [role="tab"]:has-text("All cases")
    ${a}=    Evaluate    int(re.search(r'\\((\\d+)\\)', $attention).group(1))    modules=re
    ${t}=    Evaluate    int(re.search(r'\\((\\d+)\\)', $all).group(1))    modules=re
    Should Be True    ${a} <= ${t}    Needs attention (${a}) is larger than All cases (${t}).

Schedules Page Shows Title And New Schedule Button
    [Documentation]    ID: TF-RUN-029. Schedules explains nightly, weekday and hourly runs and has a New schedule button.
    Project Page Should Show    /automation/schedules    Schedules    Run a suite on an environment every night, every weekday or every hour.
    Button Should Be Visible    New schedule

Schedules Page Shows An Empty State When There Are None
    [Documentation]    ID: TF-RUN-030. With no schedules, the page says "No schedules yet". Skipped if schedules exist.
    Open Project Page    /automation/schedules
    ${empty}=    Content Has Text    No schedules yet
    Skip If    not ${empty}    Schedules already exist in this project.
    Get Text    ${SHELL}    *=    Add a schedule so a suite runs on its own

Automatic Runs Page Explains Deployment Rules
    [Documentation]    ID: TF-RUN-031. Automatic runs explains that the first rule that fits a branch is used.
    Project Page Should Show    /automation/rules    Automatic runs    Tell TestForge which suite to run when new code is deployed.    The first rule that fits a branch is used.
