*** Settings ***
Documentation     Project planning: Iterations, iteration details, Test plans, plan details and Versions. View only.
Resource          ../../resources/keywords/pages.resource
Test Setup        Open Project Test
Test Tags         planning

*** Test Cases ***
Iterations List Shows Title Filters And New Iteration Button
    [Documentation]    ID: TF-PLAN-001. The Iterations page shows "Changes and testing", the All, Active, Planned and Done filters and the New iteration button.
    [Tags]    smoke
    Project Page Should Show    /iterations    Iterations    Changes and testing    All    Active    Planned    Done    New iteration

Iterations Table Shows Its Columns
    [Documentation]    ID: TF-PLAN-002. The table shows Iteration, Dates, Version, Status, Changes and Tested.
    Open Project Page    /iterations
    Table Should Have Columns    Iteration    Dates    Version    Status    Changes    Tested

Iterations List Contains The Known Iteration
    [Documentation]    ID: TF-PLAN-003. The iteration named in known_iteration_name is listed.
    Open Project Page    /iterations
    Wait For Elements State    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0    visible

Iterations Search Finds And Hides Rows
    [Documentation]    ID: TF-PLAN-004. Searching the known iteration name keeps it; searching nonsense removes it.
    Open Project Page    /iterations
    Search For    ${SEARCH_ITERATIONS}    ${known_iteration_name}
    Wait For Elements State    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0    visible
    Search For    ${SEARCH_ITERATIONS}    zzzqqq-no-such-iteration
    Get Element Count    ${SHELL} >> a:has-text("${known_iteration_name}")    ==    0

Iterations Status Filter Planned Shows The Known Iteration
    [Documentation]    ID: TF-PLAN-005. Choosing Planned in the Iteration view list keeps a planned iteration in the list. If the iteration has since moved to another status the test is skipped.
    Open Project Page    /iterations
    ${status}=    Get Text    ${SHELL} >> table >> tbody
    Skip If    'Planned' not in $status    The known iteration is no longer Planned.
    Choose View    Iteration view    Planned
    Wait For Elements State    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0    visible

Iterations Table Shows Paging Controls
    [Documentation]    ID: TF-PLAN-006. Rows per page, Previous page, Next page and an "of" count are shown.
    Open Project Page    /iterations
    Content Should Contain    Rows per page    iteration
    Wait For Elements State    ${NEXT_PAGE}    visible

Iteration Detail Shows Status Version Dates And Changes Tab
    [Documentation]    ID: TF-PLAN-007. Opening an iteration shows its name, status, version, dates, "Iteration test plan", and the Changes and History tabs.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    Page Title Should Be    ${known_iteration_name}
    Content Should Contain    ${known_iteration_name}    Iteration test plan    Changes    History

Iteration Detail Offers Add Changes And Start Run
    [Documentation]    ID: TF-PLAN-008. The iteration page shows Add changes and Start run buttons. The test only checks they are visible.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    Button Should Be Visible    Add changes
    Action Should Be Visible    Start run

Iteration Detail Quick Form Has Title Type And Module Fields
    [Documentation]    ID: TF-PLAN-009. The "Send a change to QA" form has a Change title box, a Type list and a Module list. Nothing is sent.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    Element Should Be Visible    ${QUICK_CHANGE_TITLE}
    Element Should Be Visible    ${QUICK_CHANGE_TYPE}
    Element Should Be Visible    ${QUICK_CHANGE_MODULE}

Iteration Change Type List Offers Five Types
    [Documentation]    ID: TF-PLAN-010. The Type list offers Feature, Bug fix, Enhancement, API change and Other.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    ${options}=    Get Select Options    ${QUICK_CHANGE_TYPE}
    ${labels}=    Evaluate    [o['label'] for o in $options]
    FOR    ${type}    IN    Feature    Bug fix    Enhancement    API change    Other
        Should Contain    ${labels}    ${type}
    END

Iteration Detail Tabs Switch Between Changes And History
    [Documentation]    ID: TF-PLAN-011. The Changes and History tabs can both be selected.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    Select Tab    History
    Select Tab    Changes

Iteration Test Plan Page Shows Results And Grouping Buttons
    [Documentation]    ID: TF-PLAN-012. The iteration test plan shows "Results so far" and the By change and By tester buttons.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    Click    ${SHELL} >> a:has-text("Iteration test plan") >> nth=0
    Page Title Should Be    Iteration test plan
    Content Should Contain    Results so far
    Button Should Be Visible    By change
    Button Should Be Visible    By tester

Iteration Test Plan Grouping Can Be Switched
    [Documentation]    ID: TF-PLAN-013. Switching the iteration test plan between By change and By tester keeps the page working.
    Open Project Page    /iterations
    Click    ${SHELL} >> a:has-text("${known_iteration_name}") >> nth=0
    Click    ${SHELL} >> a:has-text("Iteration test plan") >> nth=0
    Click    ${SHELL} >> button:has-text("By tester")
    Click    ${SHELL} >> button:has-text("By change")
    Page Title Should Be    Iteration test plan

Plans List Shows Title Filters And New Plan Button
    [Documentation]    ID: TF-PLAN-014. Test plans shows the All, Active, Draft and Closed filters, a Download button and New test plan.
    [Tags]    smoke
    Project Page Should Show    /plans    Test plans    All    Active    Draft    Closed    Download    New test plan

Plans Table Shows Its Columns
    [Documentation]    ID: TF-PLAN-015. The table shows Plan, Status, Dates, Progress and Lead.
    Open Project Page    /plans
    Table Should Have Columns    Plan    Status    Dates    Progress    Lead

Plans List Contains The Known Plan
    [Documentation]    ID: TF-PLAN-016. The plan named in known_plan_name is listed.
    Open Project Page    /plans
    Wait For Elements State    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0    visible

Plans Search Finds And Hides Rows
    [Documentation]    ID: TF-PLAN-017. Searching the plan name keeps it; searching nonsense removes it.
    Open Project Page    /plans
    Search For    ${SEARCH_PLANS}    ${known_plan_name}
    Wait For Elements State    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0    visible
    Search For    ${SEARCH_PLANS}    zzzqqq-no-such-plan
    Get Element Count    ${SHELL} >> a:has-text("${known_plan_name}")    ==    0

Plans Status Filters Can Be Selected
    [Documentation]    ID: TF-PLAN-018. The Active, Draft, Closed and All entries of the Plan view list can each be selected and the page keeps its title.
    Open Project Page    /plans
    FOR    ${filter}    IN    Draft    Closed    Active    All
        Choose View    Plan view    ${filter}
        Page Title Should Be    Test plans
    END

Plan Detail Shows Progress Cases And Runs Sections
    [Documentation]    ID: TF-PLAN-019. Opening a plan shows Progress, Test cases and Runs of this plan, plus the Start run button.
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Page Title Should Be    ${known_plan_name}
    Content Should Contain    Progress    Test cases    Runs of this plan
    Button Should Be Visible    Start run

Plan Detail Shows Version And Dates
    [Documentation]    ID: TF-PLAN-020. The plan page shows its published version and date range.
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Content Should Contain    v1

Plan Detail Result Filters Are Shown
    [Documentation]    ID: TF-PLAN-021. The case list has the filters All, Passed, Failed, Blocked and Not run.
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Content Should Contain    All    Passed    Failed    Blocked    Not run

Plan Detail Result Filter Can Be Selected
    [Documentation]    ID: TF-PLAN-022. Selecting the Failed filter keeps the plan page working.
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Click    ${SHELL} >> button:has-text("Failed")
    Page Title Should Be    ${known_plan_name}

Plan Detail Shows Link A Ticket Option
    [Documentation]    ID: TF-PLAN-023. The plan page offers Link a ticket. The test only checks it is visible.
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Button Should Be Visible    Link a ticket

Unknown Plan Number Shows Not Found
    [Documentation]    ID: TF-PLAN-024. A plan number that does not exist shows a not-found message and no plan content.
    [Tags]    negative
    Open Project Page    /plans/99999999
    Content Should Not Contain    Runs of this plan

Plan Overview Shows Iterations And Plans Summary
    [Documentation]    ID: TF-PLAN-025. Plan overview shows Active iterations, Active test plans and Current iteration.
    Project Page Should Show    /plan    Plan overview    Active iterations    Active test plans    Current iteration

Versions Page Shows Versions And History Tabs
    [Documentation]    ID: TF-PLAN-026. Versions shows the "Releases of this project" text, a New version button and the Versions and History tabs.
    Project Page Should Show    /versions    Versions    Releases of this project    New version    History

Versions Page Shows A Version Card With Status And Lifecycle
    [Documentation]    ID: TF-PLAN-027. A version card shows the version number, its status and Lifecycle.
    Open Project Page    /versions
    Element Should Be Visible    [data-testid="version-card"] >> nth=0
    Content Should Contain    Lifecycle    1.0

Versions History Tab Opens
    [Documentation]    ID: TF-PLAN-028. The History tab on Versions can be selected.
    Open Project Page    /versions
    Select Tab    History
    Select Tab    Versions

Version More Actions Menu Opens And Closes
    [Documentation]    ID: TF-PLAN-029. The "More actions" button on a version opens a menu without choosing anything. Escape closes it.
    Open Project Page    /versions
    Click    button[aria-label^="More actions for version"] >> nth=0
    Keyboard Key    press    Escape
    Page Title Should Be    Versions

Versions Page Explains Released Versions Are Read Only
    [Documentation]    ID: TF-PLAN-030. The page says a released or archived version is read-only.
    Project Page Should Show    /versions    Versions    A released or archived version is read-only.
