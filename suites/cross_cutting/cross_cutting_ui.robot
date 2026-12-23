*** Settings ***
Documentation     Checks that cut across modules: reliability (reload, back button, cleared session), phone-sized layout,
...               and data that must agree between two pages.
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/cases.resource
Test Setup        Open Project Test
Test Tags         cross_cutting

*** Test Cases ***
Reloading A List Page Keeps The Page
    [Documentation]    ID: TF-X-001. Reloading Test plans keeps the same address and title, and the plan list returns.
    [Tags]    reliability
    Open Project Page    /plans
    Reload
    Page Title Should Be    Test plans
    Get Url    $=    /plans
    Wait For Elements State    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0    visible

Reloading A Detail Page Keeps The Detail
    [Documentation]    ID: TF-X-002. Reloading a plan's detail page keeps the same plan open.
    [Tags]    reliability
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Page Title Should Be    ${known_plan_name}
    Reload
    Page Title Should Be    ${known_plan_name}
    Content Should Contain    Progress

Back Button Returns From A Detail Page To The List
    [Documentation]    ID: TF-X-003. After opening a plan, the browser Back button returns to Test plans.
    [Tags]    reliability    navigation
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Page Title Should Be    ${known_plan_name}
    Go Back
    Page Title Should Be    Test plans

Forward Button Returns To The Detail Page
    [Documentation]    ID: TF-X-004. After going Back, the Forward button opens the plan again.
    [Tags]    reliability    navigation
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Page Title Should Be    ${known_plan_name}
    Go Back
    Go Forward
    Page Title Should Be    ${known_plan_name}

Deep Link To A Project Page Opens Directly
    [Documentation]    ID: TF-X-005. Typing a project page address straight into a new tab opens that page for a signed-in user.
    [Tags]    reliability
    Open Project Page    /readiness
    Page Title Should Be    Release readiness

Clearing Session Cookies Sends The User Back To Sign In
    [Documentation]    ID: TF-X-006. In a separate browser context, after signing in and clearing all cookies, opening a protected page redirects to /auth.
    [Tags]    reliability    permission
    New Context    viewport={'width': 1440, 'height': 900}
    New Page    ${BASE_URL}/auth
    Sign In With Credentials
    Wait Until Signed In
    Delete All Cookies
    Go To    ${BASE_URL}${PROJECT_PATH}/cases
    Get Url    *=    /auth

Phone Overview Has A Navigation Button
    [Documentation]    ID: TF-X-007. On a phone-sized screen the sidebar is replaced by an Open navigation button.
    [Tags]    responsive
    Set Phone Screen
    Open Workspace Page    /overview
    Wait For Elements State    ${SIDEBAR_OPEN}    visible

Phone Navigation Button Opens The Menu
    [Documentation]    ID: TF-X-008. On a phone-sized screen, Open navigation shows the workspace links.
    [Tags]    responsive
    Set Phone Screen
    Open Workspace Page    /overview
    Click    ${SIDEBAR_OPEN}
    Wait For Elements State    nav[aria-label="Destinations"] >> a[href$="/projects"]    visible

Phone Layout Has No Sideways Scroll On Workspace Overview
    [Documentation]    ID: TF-X-009. At 390 pixels wide the workspace Overview does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Workspace Page    /overview
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Projects List
    [Documentation]    ID: TF-X-010. At 390 pixels wide the Projects list does not scroll the whole page sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Workspace Page    /projects
    Content Should Contain    Projects
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Project Overview
    [Documentation]    ID: TF-X-011. At 390 pixels wide the project Overview does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page
    Content Should Contain    Pass rate
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Test Cases
    [Documentation]    ID: TF-X-012. At 390 pixels wide the Test cases list does not scroll the whole page sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /cases
    Wait For Elements State    ${CASE_SELECT_ALL}    attached    timeout=45s
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Test Plans
    [Documentation]    ID: TF-X-013. At 390 pixels wide the Test plans list does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /plans
    Content Should Contain    Test plans
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Runs
    [Documentation]    ID: TF-X-014. At 390 pixels wide the Runs list does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /runs
    Content Should Contain    Runs
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Defects
    [Documentation]    ID: TF-X-015. At 390 pixels wide the Defects list does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /defects
    Content Should Contain    Defects
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Release Readiness
    [Documentation]    ID: TF-X-016. At 390 pixels wide Release readiness does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /readiness
    Content Should Contain    Targets
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On New Test Case
    [Documentation]    ID: TF-X-017. At 390 pixels wide the New test case form does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /cases/new
    Content Should Contain    Steps
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On Environments
    [Documentation]    ID: TF-X-018. At 390 pixels wide Environments does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /environments
    Content Should Contain    Connection
    Page Should Not Scroll Sideways

Phone Layout Has No Sideways Scroll On GitHub Connection
    [Documentation]    ID: TF-X-019. At 390 pixels wide GitHub connection does not scroll sideways.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /automation/github
    Content Should Contain    Connected repositories
    Page Should Not Scroll Sideways

Phone Cases List Offers A Filters Button
    [Documentation]    ID: TF-X-020. At 390 pixels wide the Test cases list offers a Filters button.
    [Tags]    responsive
    Set Phone Screen
    Open Project Page    /cases
    Wait For Elements State    ${CASE_SELECT_ALL}    attached    timeout=45s
    Wait For Elements State    button[aria-label="Filters"]    visible

Pass Rate Agrees Between Workspace Overview And Projects List
    [Documentation]    ID: TF-X-021. The 4-week pass rate on the workspace Overview equals the one for the same project on the Projects list.
    [Tags]    integration
    Open Workspace Page    /overview
    ${overview_rate}=    Wait For Integer On Page    Pass rate\\s+4 weeks\\s+(\\d+)%
    Open Workspace Page    /projects
    ${list_rate}=    Wait For Integer On Page    (\\d+)%
    Should Be Equal As Integers    ${overview_rate}    ${list_rate}

Project Count Agrees Between Workspace Overview And Projects List
    [Documentation]    ID: TF-X-022. The number of projects on the workspace Overview equals the count on the Projects list.
    [Tags]    integration
    Open Workspace Page    /overview
    ${overview_count}=    Wait For Integer On Page    (\\d+) project
    Open Workspace Page    /projects
    ${list_count}=    Wait For Integer On Page    of (\\d+) project
    Should Be Equal As Integers    ${overview_count}    ${list_count}

Case Total Agrees Between Tests Overview And Cases List
    [Documentation]    ID: TF-X-023. The case total on Tests overview equals the count on the Cases tab of Test cases.
    [Tags]    integration
    Open Project Page    /tests
    ${overview_total}=    Wait For Integer On Page    Test cases\\s+(\\d[\\d,]*)
    Open Project Page    /cases
    ${tab}=    Wait Until Keyword Succeeds    30s    1s    Get Text    ${SHELL} >> [role="tab"]:has-text("Cases")    matches    Cases\\s*\\d.*
    ${list_total}=    first_integer    Cases\\s*(\\d[\\d,]*)    ${tab}
    Should Be Equal As Integers    ${overview_total}    ${list_total}

Plan Run Link Agrees Between Plan Detail And Runs List
    [Documentation]    ID: TF-X-024. A run listed under "Runs of this plan" also appears in the project Runs list.
    [Tags]    integration
    Open Project Page    /plans
    Click    ${SHELL} >> a:has-text("${known_plan_name}") >> nth=0
    Get Text    ${SHELL}    *=    Runs of this plan
    ${has_run}=    Content Has Text    ${known_run_key}
    Skip If    not ${has_run}    The plan page lists no run.
    Open Project Page    /runs
    Get Text    ${SHELL} >> table >> tbody    *=    ${known_run_key}

Failed Automated Run Appears On Workspace Failing Filter
    [Documentation]    ID: TF-X-025. When the latest automated run failed, the workspace Overview counts the project under Failing. Skipped if the latest automated run did not fail.
    [Tags]    integration
    Open Project Page    /automation/runs
    ${row}=    Get Text    ${SHELL} >> table >> tbody >> tr >> nth=0
    Skip If    'Failed' not in $row    The latest automated run did not fail.
    Open Workspace Page    /overview
    Get Text    ${SHELL} >> button:has-text("Failing")    matches    Failing\\s*[1-9]\\d*
