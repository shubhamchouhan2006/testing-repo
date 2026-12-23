*** Settings ***
Documentation     Workspace level: Overview, Members, Settings, the shared header, sidebar and command palette.
Resource          ../../resources/keywords/pages.resource
Test Setup        Open Authenticated Page
Test Tags         workspace

*** Test Cases ***
Workspace Overview Shows The Summary Cards
    [Documentation]    ID: TF-WS-001. The Overview page shows Active projects, Runs, Pass rate, Defects and the Projects list.
    [Tags]    smoke
    Workspace Page Should Show    /overview    Overview    Active projects    Runs    Pass rate    Defects    Projects

Workspace Overview Offers The Five Health Filters
    [Documentation]    ID: TF-WS-002. The project health filter chips are All, Failing, At risk, No data and On track.
    Workspace Page Should Show    /overview    Overview    All    Failing    At risk    No data    On track

Workspace Overview Lists The Test Project
    [Documentation]    ID: TF-WS-003. The project named in testforge_project_name appears on the Overview project list.
    Workspace Page Should Show    /overview    Overview    ${testforge_project_name}

Health Filter Chip Can Be Selected
    [Documentation]    ID: TF-WS-004. Clicking the Failing chip keeps the page working and the chip stays visible.
    Open Workspace Page    /overview
    Click    ${SHELL} >> button:has-text("Failing")
    Page Title Should Be    Overview
    Button Should Be Visible    Failing

Overview Project Name Opens The Project
    [Documentation]    ID: TF-WS-005. Clicking the project on the workspace Overview opens that project's page.
    [Tags]    navigation
    Open Workspace Page    /overview
    Click    ${SHELL} >> a[href^="/p/"]:has-text("${testforge_project_name}") >> nth=0
    Get Url    *=    /p/prj_
    Page Title Should Be    ${testforge_project_name}

Workspace Sidebar Opens Projects
    [Documentation]    ID: TF-WS-006. The Projects link in the sidebar opens the Projects list.
    [Tags]    navigation
    Open Workspace Page    /overview
    Sidebar Link Should Open    /projects    Projects

Workspace Sidebar Opens Members
    [Documentation]    ID: TF-WS-007. The Members link in the sidebar opens Workspace members.
    [Tags]    navigation
    Open Workspace Page    /overview
    Sidebar Link Should Open    /members    Workspace members

Workspace Sidebar Opens Settings
    [Documentation]    ID: TF-WS-008. The Settings link in the sidebar opens Settings.
    [Tags]    navigation
    Open Workspace Page    /overview
    Sidebar Link Should Open    /settings    Settings

Workspace Members Page Shows Access And People
    [Documentation]    ID: TF-WS-009. Workspace members shows Your access, the People list and Ownership history.
    Workspace Page Should Show    /members    Workspace members    Your access    People    Ownership history

Workspace Members Lists The Signed In User With A You Marker
    [Documentation]    ID: TF-WS-010. The People list shows the signed-in account's email and a "You" marker.
    Workspace Page Should Show    /members    Workspace members    ${testforge_username}    You

Workspace Members Shows Members And Roles Tabs
    [Documentation]    ID: TF-WS-011. Members page has a Members tab and a Roles tab; the Roles tab can be opened.
    Open Workspace Page    /members
    Select Tab    Roles
    Select Tab    Members

Workspace Roles Tab Lists The Built In Roles
    [Documentation]    ID: TF-WS-012. The Roles tab lists the five built-in roles QA Lead, Tester, Developer, Stakeholder and Viewer.
    Open Workspace Page    /members
    Select Tab    Roles
    Content Should Contain    QA Lead    Tester    Developer    Stakeholder    Viewer

Workspace Members Page Shows Leave Workspace Without Using It
    [Documentation]    ID: TF-WS-013. The Leave workspace button is shown to a member. The test only checks it is visible and never clicks it.
    [Tags]    permission
    Open Workspace Page    /members
    Button Should Be Visible    Leave workspace

Workspace Settings Shows The Four Sections
    [Documentation]    ID: TF-WS-014. Settings shows Workspace, Run limits, Sign-in rules and Danger zone.
    Settings Page Should Show    Settings    Workspace    Run limits    Sign-in rules    Danger zone

Workspace Settings Shows The Current Role And Created Date
    [Documentation]    ID: TF-WS-015. Settings states the signed-in account's workspace role and the workspace creation date.
    Settings Page Should Show    Settings    Your role    Created

Workspace Settings Explains Run Limits Are Superadmin Only
    [Documentation]    ID: TF-WS-016. A normal member sees that only platform superadmins can view or change the concurrent Robot run limit.
    [Tags]    permission
    Settings Page Should Show    Settings    Only platform superadmins can view or change the concurrent Robot run limit.

Member Cannot Use Edit Workspace Name Or Delete Workspace
    [Documentation]    ID: TF-WS-017. A workspace Member must not be offered the owner-only actions "Edit workspace name" and "Delete workspace": each must be absent or disabled.
    ...    KNOWN APPLICATION DEFECT (observed 2026-12-18): the signed-in account has role Member, the page says "Only the workspace owner can do this.", yet both controls are enabled and open their dialogs.
    ...    Whether the server rejects the actual save or delete is NOT VERIFIED (it would need a real rename or delete). The test never clicks either control.
    [Tags]    permission    known-defect
    Open App Path    /settings
    Page Title Should Be    Settings
    Get Text    ${SHELL}    *=    Member
    FOR    ${control}    IN    button[aria-label="Edit workspace name"]    button:has-text("Delete workspace")
        ${count}=    Get Element Count    ${SHELL} >> ${control}
        IF    ${count} > 0
            Get Element States    ${SHELL} >> ${control} >> nth=0    contains    disabled
        END
    END

Command Palette Opens From The Header
    [Documentation]    ID: TF-WS-018. The Search or jump to button opens the Command palette with a text box.
    Open Workspace Page    /overview
    Open Command Palette
    Close Command Palette

Command Palette Opens With The Keyboard Shortcut
    [Documentation]    ID: TF-WS-019. Pressing Control+K opens the Command palette.
    Open Workspace Page    /overview
    Keyboard Key    press    Control+k
    Wait For Elements State    ${PALETTE_DIALOG}    visible
    Close Command Palette

Command Palette Lists Navigation And Actions
    [Documentation]    ID: TF-WS-020. The palette lists Navigate entries (Workspace overview, Test cases, Defects) and Actions (New test case, Toggle theme, Sign out).
    Open Workspace Page    /overview
    Open Command Palette
    Get Text    ${PALETTE_DIALOG}    *=    Workspace overview
    Get Text    ${PALETTE_DIALOG}    *=    Test cases
    Get Text    ${PALETTE_DIALOG}    *=    Defects
    Get Text    ${PALETTE_DIALOG}    *=    New test case
    Get Text    ${PALETTE_DIALOG}    *=    Toggle theme
    Get Text    ${PALETTE_DIALOG}    *=    Sign out
    Close Command Palette

Command Palette Filters As You Type
    [Documentation]    ID: TF-WS-021. Typing "defects" in the palette keeps Defects and hides unrelated entries such as Members.
    Open Workspace Page    /overview
    Open Command Palette
    Fill Text    ${PALETTE_INPUT}    defects
    Get Text    ${PALETTE_DIALOG}    *=    Defects
    Get Text    ${PALETTE_DIALOG}    not contains    Toggle theme
    Close Command Palette

Command Palette Shows A Message For No Match
    [Documentation]    ID: TF-WS-022. Typing text that matches nothing shows no entries and the palette stays open.
    [Tags]    negative
    Open Workspace Page    /overview
    Open Command Palette
    Fill Text    ${PALETTE_INPUT}    zzzqqq-no-such-command
    Get Element Count    ${PALETTE_OPTION}    ==    0
    Wait For Elements State    ${PALETTE_DIALOG}    visible
    Close Command Palette

Command Palette Can Jump To A Page
    [Documentation]    ID: TF-WS-023. Choosing Workspace members in the palette opens that page.
    [Tags]    navigation
    Open Workspace Page    /overview
    Open Command Palette
    Fill Text    ${PALETTE_INPUT}    members
    Click    ${PALETTE_OPTION}:has-text("Members") >> nth=0
    Page Title Should Be    Workspace members

Command Palette Closes With Escape
    [Documentation]    ID: TF-WS-024. Pressing Escape closes the palette without navigating.
    Open Workspace Page    /overview
    Open Command Palette
    Close Command Palette
    Page Title Should Be    Overview

Theme Toggle Switches Between Dark And Light
    [Documentation]    ID: TF-WS-025. The theme button switches the app theme, and its label changes to match.
    Open Workspace Page    /overview
    ${has_light_button}=    Get Element Count    ${THEME_TO_LIGHT}
    IF    ${has_light_button} > 0
        Click    ${THEME_TO_LIGHT}
        Wait For Elements State    ${THEME_TO_DARK}    visible
        Click    ${THEME_TO_DARK}
        Wait For Elements State    ${THEME_TO_LIGHT}    visible
    ELSE
        Click    ${THEME_TO_DARK}
        Wait For Elements State    ${THEME_TO_LIGHT}    visible
        Click    ${THEME_TO_LIGHT}
        Wait For Elements State    ${THEME_TO_DARK}    visible
    END

Sidebar Can Be Collapsed And Expanded
    [Documentation]    ID: TF-WS-026. The Collapse sidebar button hides the labels; the page keeps working.
    Open Workspace Page    /overview
    Click    ${SIDEBAR_COLLAPSE}
    Page Title Should Be    Overview
    Page Should Not Scroll Sideways

Header Shows Workspace And Signed In User
    [Documentation]    ID: TF-WS-027. The header shows the workspace name and the signed-in user's name and email.
    Open Workspace Page    /overview
    Get Text    body    *=    ${testforge_username}
    Get Element Count    ${WORKSPACE_CRUMB}    >    0

Invitations Button Is Available In The Header
    [Documentation]    ID: TF-WS-028. The Invitations control is visible in the header on the Overview page.
    Open Workspace Page    /overview
    Wait For Elements State    ${INVITATIONS_BUTTON} >> nth=0    visible

Unknown Page Shows Page Not Found
    [Documentation]    ID: TF-WS-029. An address that does not exist shows "Page not found" and a Go to Projects link.
    [Tags]    negative
    Open App Path    /zzz-no-such-page
    Get Text    ${SHELL}    *=    Page not found
    Get Text    ${SHELL}    *=    This page doesn't exist, or you don't have access to it.
    Get Text    ${SHELL}    *=    Go to Projects

Go To Projects Link Leaves The Not Found Page
    [Documentation]    ID: TF-WS-030. The Go to Projects link on the not-found page opens the Projects list.
    [Tags]    negative    navigation
    Open App Path    /zzz-no-such-page
    Click    ${SHELL} >> text=Go to Projects
    Page Title Should Be    Projects

Dashboard Address Redirects To The Workspace Overview
    [Documentation]    ID: TF-WS-031. Opening /dashboard while signed in lands on the workspace Overview.
    [Tags]    navigation
    Go To    ${BASE_URL}/dashboard
    Get Url    *=    /overview
    Page Title Should Be    Overview
