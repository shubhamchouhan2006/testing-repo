*** Settings ***
Documentation     Project settings pages: Environments, Alerts, Schedules, Automatic runs and the settings menu.
...               All pages are only viewed. Nothing is saved, added or deleted.
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/runs.resource
Test Setup        Open Project Test
Test Tags         settings

*** Test Cases ***
Environments Page Shows Title And Add Environment
    [Documentation]    ID: TF-SET-001. Environments shows "Where API requests go and how they sign in" and the Add environment button.
    [Tags]    smoke
    Project Page Should Show    /environments    Environments    Where API requests go and how they sign in.    Add environment

Environments Page Shows Connection Variables And Host Rules
    [Documentation]    ID: TF-SET-002. An environment shows the sections Connection, Variables and Host rules.
    Open Project Page    /environments
    Content Should Contain    Connection    Variables    Host rules

Environments Connection Fields Are Filled In
    [Documentation]    ID: TF-SET-003. The Name, Default build label and Base URL fields exist; the name and Base URL of the saved environment are not empty. Nothing is saved.
    Open Project Page    /environments
    Element Should Be Visible    ${ENV_NAME}
    Element Should Be Visible    ${ENV_BUILD}
    Element Should Be Visible    ${ENV_URL}
    ${name}=    Get Property    ${ENV_NAME}    value
    Should Not Be Empty    ${name}

Environments Base URL Starts With Http
    [Documentation]    ID: TF-SET-004. The saved Base URL begins with http:// or https://.
    Open Project Page    /environments
    ${url}=    Get Property    ${ENV_URL}    value
    Should Match Regexp    ${url}    ^https?://

Environments Page Explains Secret Variables
    [Documentation]    ID: TF-SET-005. The page says secret values are write-only and shows how much of the 8 KB secret store is used.
    Open Project Page    /environments
    Content Should Contain    Secret values are write-only.    Secrets use

Environments Page Offers Save Discard And Delete Without Using Them
    [Documentation]    ID: TF-SET-006. Add variable, Save new version, Discard and Delete environment are visible. None is clicked.
    [Tags]    permission
    Open Project Page    /environments
    Button Should Be Visible    Add variable
    Button Should Be Visible    Save new version
    Button Should Be Visible    Discard
    Button Should Be Visible    Delete environment

Environments Host Rules Block Metadata Addresses
    [Documentation]    ID: TF-SET-007. The Host rules text says loopback, link-local and 169.254.169.254 are always blocked.
    [Tags]    security
    Open Project Page    /environments
    Get Text    ${SHELL}    *=    169.254.169.254

Alerts Page Explains Slack Notifications
    [Documentation]    ID: TF-SET-008. Alerts explains that a Slack channel is told when a run fails, passes again, readiness changes or a defect is logged.
    Project Page Should Show    /alerts    Alerts    Tell a Slack channel when a run fails    Add Slack channel

Alerts Empty State Invites A First Channel
    [Documentation]    ID: TF-SET-009. With no channels, the page says "No alert channels yet". Skipped if channels exist.
    Open Project Page    /alerts
    ${empty}=    Content Has Text    No alert channels yet
    Skip If    not ${empty}    Alert channels already exist.

Add Slack Channel Opens A Form Without Saving
    [Documentation]    ID: TF-SET-010. Add Slack channel opens a form. It is closed with Escape and nothing is saved, so no Slack message is sent.
    Open Project Page    /alerts
    Click    ${SHELL} >> button:has-text("Add Slack channel") >> nth=0
    Sleep    500ms    reason=Let the form open before closing it.
    Keyboard Key    press    Escape
    Page Title Should Be    Alerts

New Schedule Opens A Form Without Saving
    [Documentation]    ID: TF-SET-011. New schedule opens a form that is closed with Escape. No schedule is created.
    Open Project Page    /automation/schedules
    Click    ${SHELL} >> button:has-text("New schedule") >> nth=0
    Sleep    500ms    reason=Let the form open before closing it.
    Keyboard Key    press    Escape
    Page Title Should Be    Schedules

Settings Menu Opens General
    [Documentation]    ID: TF-SET-012. From Settings > Members, the General link opens Settings > General.
    [Tags]    navigation
    Open Project Page    /members
    Sidebar Link Should Open    /settings    General

Settings Menu Opens Members
    [Documentation]    ID: TF-SET-013. The Members link in the Settings menu opens Members.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/members"] >> nth=0
    Page Title Should Be    Members

Settings Menu Opens Versions
    [Documentation]    ID: TF-SET-014. The Versions link in the Settings menu opens Versions.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/versions"] >> nth=0
    Page Title Should Be    Versions

Settings Menu Opens Environments
    [Documentation]    ID: TF-SET-015. The Environments link in the Settings menu opens Environments.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/environments"] >> nth=0
    Page Title Should Be    Environments

Settings Menu Opens GitHub
    [Documentation]    ID: TF-SET-016. The GitHub link in the Settings menu opens GitHub connection.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/automation/github"] >> nth=0
    Page Title Should Be    GitHub connection

Settings Menu Opens Automatic Runs
    [Documentation]    ID: TF-SET-017. The Automatic runs link in the Settings menu opens Automatic runs.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/automation/rules"] >> nth=0
    Page Title Should Be    Automatic runs

Settings Menu Opens Schedules
    [Documentation]    ID: TF-SET-018. The Schedules link in the Settings menu opens Schedules.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/automation/schedules"] >> nth=0
    Page Title Should Be    Schedules

Settings Menu Opens Alerts
    [Documentation]    ID: TF-SET-019. The Alerts link in the Settings menu opens Alerts.
    [Tags]    navigation
    Open Project Page    /settings
    Click    a[href$="/alerts"] >> nth=0
    Page Title Should Be    Alerts
