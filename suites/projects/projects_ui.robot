*** Settings ***
Documentation     Projects: the workspace Projects list, a project's Overview and sidebar, Not found handling,
...               and Settings > General, Members and Roles (viewed only; nothing is saved).
Resource          ../../resources/keywords/pages.resource
Test Setup        Open Project Test
Test Tags         projects

*** Test Cases ***
Projects List Shows Title Filters And Counts
    [Documentation]    ID: TF-PRJ-001. The Projects page shows the Active, Closed and Mine filters and a count line such as "1 active".
    [Tags]    smoke
    Workspace Page Should Show    /projects    Projects    Active    Closed    Mine    active

Projects List Shows All Twelve Columns
    [Documentation]    ID: TF-PRJ-002. The table shows Project name, Project description, Client name, Team members, Project start date, Project end date, Existing version, Release version, Lead, Pass rate, Open defects and Updated.
    Open Workspace Page    /projects
    Table Should Have Columns    Project name    Project description    Client name    Team members
    ...    Project start date    Project end date    Existing version    Release version    Lead    Pass rate    Open defects    Updated

Projects List Contains The Test Project
    [Documentation]    ID: TF-PRJ-003. The project named in testforge_project_name is listed with a link to its page.
    Open Workspace Page    /projects
    Wait For Elements State    ${SHELL} >> a[href^="/p/"]:has-text("${testforge_project_name}")    visible

Projects Search Finds A Project By Name
    [Documentation]    ID: TF-PRJ-004. Typing the project name in Search projects keeps that project in the list.
    Open Workspace Page    /projects
    Search For    ${SEARCH_PROJECTS}    ${testforge_project_name}
    Wait For Elements State    ${SHELL} >> a[href^="/p/"]:has-text("${testforge_project_name}")    visible

Projects Search With No Match Shows No Rows
    [Documentation]    ID: TF-PRJ-005. Searching for text that matches nothing removes every project row.
    [Tags]    negative
    Open Workspace Page    /projects
    Search For    ${SEARCH_PROJECTS}    zzzqqq-no-such-project
    Get Element Count    ${SHELL} >> a[href^="/p/"]    ==    0

Clearing Projects Search Brings The Project Back
    [Documentation]    ID: TF-PRJ-006. After a failed search, clearing the box shows the project again.
    Open Workspace Page    /projects
    Search For    ${SEARCH_PROJECTS}    zzzqqq-no-such-project
    Clear Search    ${SEARCH_PROJECTS}
    Wait For Elements State    ${SHELL} >> a[href^="/p/"]:has-text("${testforge_project_name}")    visible

Projects Closed Filter Can Be Opened
    [Documentation]    ID: TF-PRJ-007. Choosing Closed in the Project view list works without an error and the page keeps its title.
    Open Workspace Page    /projects
    Select Options By    ${SHELL} >> select[aria-label="Project view"]    text    Closed
    Page Title Should Be    Projects
    Get Text    ${SHELL}    *=    closed

Projects Table Shows Paging Controls
    [Documentation]    ID: TF-PRJ-008. The footer shows Rows per page (25, 50, 100), Previous page and Next page, and a "1-1 of 1 project" style count.
    Open Workspace Page    /projects
    Content Should Contain    Rows per page    25    50    100
    Wait For Elements State    ${PREVIOUS_PAGE}    visible
    Wait For Elements State    ${NEXT_PAGE}    visible

Projects Column Header Sort Keeps The List
    [Documentation]    ID: TF-PRJ-009. Clicking the Project name header sorts the list and the project is still shown.
    Open Workspace Page    /projects
    Click    ${SHELL} >> button:has-text("Project name")
    Wait For Elements State    ${SHELL} >> a[href^="/p/"]:has-text("${testforge_project_name}")    visible

Project Overview Shows Name Version Lead And Readiness
    [Documentation]    ID: TF-PRJ-010. A project's Overview shows its name, its version, the Lead, a release status and the Download version report button.
    [Tags]    smoke
    Project Page Should Show    ${EMPTY}    ${testforge_project_name}    ${testforge_project_name}    Lead    Download version report

Project Overview Has Five Section Tabs
    [Documentation]    ID: TF-PRJ-011. The project dashboard shows the tabs Overview, Plan, Tests, Runs and Defects.
    Open Project Page
    Content Should Contain    Overview    Plan    Tests    Runs    Defects

Project Overview Shows The Needs Attention And Pass Rate Cards
    [Documentation]    ID: TF-PRJ-012. The Overview shows Needs attention, Defects and Pass rate.
    Open Project Page
    Content Should Contain    Needs attention    Defects    Pass rate

Project Header Shows The Breadcrumb And Version Chip
    [Documentation]    ID: TF-PRJ-013. The header shows workspace, project and the current version with its status.
    Open Project Page
    Get Text    body    *=    ${testforge_project_name}
    Get Text    body    *=    Active

Project Plan Tab Opens Plan Overview
    [Documentation]    ID: TF-PRJ-014. The Plan page shows Plan overview, Current iteration and Iterations by status.
    [Tags]    navigation
    Project Page Should Show    /plan    Plan overview    Plan overview    Current iteration    Iterations by status

Project Tests Tab Opens Tests Overview
    [Documentation]    ID: TF-PRJ-015. The Tests page shows Tests overview, Cases by status, Cases by priority and Automation share.
    [Tags]    navigation
    Project Page Should Show    /tests    Tests overview    Tests overview    Cases by status    Cases by priority    Automation share

Project Runs Tab Opens Run Overview
    [Documentation]    ID: TF-PRJ-016. The Run overview page shows Runs, Pass rate and Failing and flaky.
    [Tags]    navigation
    Project Page Should Show    /run    Run overview    Run overview    Pass rate    Failing and flaky

Project Defects Tab Opens Defect Overview
    [Documentation]    ID: TF-PRJ-017. The Defect overview page shows Open by severity and age, Logged vs closed and Open by module.
    [Tags]    navigation
    Project Page Should Show    /defects-overview    Defect overview    Open by severity and age    Logged vs closed    Open by module

Project Sidebar Opens Needs Me
    [Documentation]    ID: TF-PRJ-018. The Needs me link opens the Needs me page.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /needs-me    Needs me

Project Sidebar Opens Iterations
    [Documentation]    ID: TF-PRJ-019. The Iterations link opens the Iterations list.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /iterations    Iterations

Project Sidebar Opens Test Plans
    [Documentation]    ID: TF-PRJ-020. The Test plans link opens the Test plans list.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /plans    Test plans

Project Sidebar Opens Test Cases
    [Documentation]    ID: TF-PRJ-021. The Test cases link opens the Test cases list.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /cases    Test cases

Project Sidebar Opens API Testing
    [Documentation]    ID: TF-PRJ-022. The API testing link opens the API testing catalog.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /api/catalog    API testing

Project Sidebar Opens Studio
    [Documentation]    ID: TF-PRJ-023. The Studio link opens Studio.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /studio    Studio

Project Sidebar Opens Readiness
    [Documentation]    ID: TF-PRJ-024. The Readiness link opens Release readiness.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /readiness    Release readiness

Project Sidebar Opens Defects
    [Documentation]    ID: TF-PRJ-025. The Defects link opens the Defects list.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /defects    Defects

Project Sidebar Opens Settings
    [Documentation]    ID: TF-PRJ-026. The Settings link opens Settings > General.
    [Tags]    navigation
    Open Project Page
    Sidebar Link Should Open    /settings    General

Needs Me Page Shows An Empty State
    [Documentation]    ID: TF-PRJ-027. For an account with no waiting items, Needs me says "Nothing waiting for you" and links to the Run dashboard.
    Project Page Should Show    /needs-me    Needs me    Needs me    waiting    Open the Run dashboard

Unknown Project Shows Project Not Found
    [Documentation]    ID: TF-PRJ-028. A project address that does not exist shows "Project not found" with an explanation and a Go to Projects button.
    [Tags]    negative    permission
    Open App Path    /p/prj_doesnotexist
    Get Text    ${SHELL}    *=    Project not found
    Get Text    ${SHELL}    *=    This project doesn't exist, or you are not a member of it.
    Get Text    ${SHELL}    *=    Go to Projects

Project Not Found Page Leads Back To The Projects List
    [Documentation]    ID: TF-PRJ-029. Go to Projects on the Project not found page opens the Projects list.
    [Tags]    negative    navigation
    Open App Path    /p/prj_doesnotexist
    Click    ${SHELL} >> text=Go to Projects
    Page Title Should Be    Projects

Unknown Page Inside A Project Shows Page Not Found
    [Documentation]    ID: TF-PRJ-030. A page that does not exist inside a real project shows "Page not found" while the project sidebar stays.
    [Tags]    negative
    Open App Path    ${PROJECT_PATH}/does-not-exist
    Get Text    ${SHELL}    *=    Page not found

Project Settings General Shows Every Field
    [Documentation]    ID: TF-PRJ-031. Settings > General has Project name, Description, Status, Lead, Client name, Reason, Start date, End date and Base URL fields.
    Open Project Page    /settings
    Page Title Should Be    General
    FOR    ${field}    IN    ${SETTINGS_NAME}    ${SETTINGS_DESCRIPTION}    ${SETTINGS_STATUS}    ${SETTINGS_LEAD}
    ...    ${SETTINGS_CLIENT}    ${SETTINGS_REASON}    ${SETTINGS_START}    ${SETTINGS_END}    ${SETTINGS_BASE_URL}
        Element Should Be Visible    ${field}
    END

Project Settings General Loads The Saved Project Name
    [Documentation]    ID: TF-PRJ-032. The Project name field already contains the project's real name. Nothing is saved.
    Open Project Page    /settings
    Get Property    ${SETTINGS_NAME}    value    ==    ${testforge_project_name}

Project Settings General Offers Save And Discard Buttons
    [Documentation]    ID: TF-PRJ-033. The Save changes and Discard changes buttons are shown. The test never clicks them.
    Open Project Page    /settings
    Button Should Be Visible    Save changes
    Button Should Be Visible    Discard changes

Project Settings Menu Lists All Settings Pages
    [Documentation]    ID: TF-PRJ-034. The Settings sub-menu lists General, Members, Versions, Testing, Environments, GitHub, Automatic runs, Schedules, Notifications and Alerts.
    Open Project Page    /settings
    Content Should Contain    General    Members    Versions    Testing    Environments    GitHub    Automatic runs    Schedules    Notifications    Alerts

Project Members Page Lists People And Add People
    [Documentation]    ID: TF-PRJ-035. Members shows "Project members", Your access, Ownership history and the Add people button.
    Project Page Should Show    /members    Members    Project members    Your access    Ownership history    Add people

Project Members Search Finds The Signed In User
    [Documentation]    ID: TF-PRJ-036. Searching members by the signed-in email keeps that member visible.
    Open Project Page    /members
    Search For    ${SEARCH_MEMBERS}    ${testforge_username}
    Get Text    ${SHELL}    *=    ${testforge_username}

Project Members Search With No Match Hides Everyone
    [Documentation]    ID: TF-PRJ-037. Searching for an unknown name hides the signed-in user's row.
    [Tags]    negative
    Open Project Page    /members
    Search For    ${SEARCH_MEMBERS}    zzzqqq-nobody
    Get Text    ${SHELL}    not contains    ${testforge_username}

Project Members Role Filter Lists All Roles And Roles In Use
    [Documentation]    ID: TF-PRJ-038. The Filter by role list offers "All roles" plus the roles that members actually hold (QA Lead for this project).
    Open Project Page    /members
    ${options}=    Get Select Options    ${FILTER_MEMBER_ROLE}
    ${labels}=    Evaluate    [o['label'] for o in $options]
    Should Contain    ${labels}    All roles
    Should Contain    ${labels}    QA Lead

Project Roles And Permissions Compares The Five Built In Roles
    [Documentation]    ID: TF-PRJ-039. Roles and permissions shows a Permission column and one column for each built-in role.
    Open Project Page    /members/roles
    Page Title Should Be    Roles and permissions
    Table Should Have Columns    Permission    QA Lead    Tester    Developer    Stakeholder    Viewer

Project Roles Are Locked Built In Roles
    [Documentation]    ID: TF-PRJ-040. Each built-in role is marked "Locked built-in role" so it cannot be edited here.
    [Tags]    permission
    Open Project Page    /members/roles
    Get Text    ${SHELL}    *=    Locked built-in role
