*** Settings ***
Documentation     Shared keywords for every TestForge UI test: browser start-up, login, navigation and page assertions.
Resource          ../../variables/config.robot
Resource          ../locators/common.resource
Resource          ../locators/project.resource
Library           Browser    timeout=${ui_timeout}    retry_assertions_for=${ui_timeout}    run_on_failure=Take Screenshot    auto_closing_level=TEST
Library           String
Library           Collections
Library           ../libraries/TestForgeHelpers.py

*** Keywords ***
# ---------------------------------------------------------------- browser and login
Start Browser And Sign In
    [Documentation]    Suite set-up. Starts one headless Chromium, signs in once, and discovers the workspace and project paths.
    Skip If    '${testforge_username}' == '' or '${testforge_password}' == ''
    ...    TestForge credentials are not set. Set testforge_username and testforge_password (see README).
    ${headless_flag}=    Convert To Boolean    ${headless}
    New Browser    chromium    headless=${headless_flag}
    ${context}=    New Context    viewport={'width': 1440, 'height': 900}    ignoreHTTPSErrors=${False}
    Set Suite Variable    ${AUTH_CONTEXT}    ${context}    children=${True}
    New Page    ${BASE_URL}/auth
    Sign In With Credentials
    Wait Until Signed In
    Discover Workspace And Project

Sign In With Credentials
    [Documentation]    Fills the sign-in form with the configured account. The password is passed as a secret and is never logged.
    [Arguments]    ${username}=${testforge_username}
    Fill Text    ${AUTH_EMAIL}    ${username}
    Fill Secret    ${AUTH_PASSWORD}    $testforge_password
    Click    ${AUTH_SUBMIT}

Wait Until Signed In
    Wait For Elements State    ${SHELL}    visible    timeout=30s
    Get Url    not contains    /auth

Discover Workspace And Project
    [Documentation]    Reads the workspace id from the URL after sign-in and finds the project link by name.
    ${url}=    Get Url
    ${workspace_id}=    Get Regexp Matches    ${url}    /w/(ws_[A-Za-z0-9]+)    1
    ${workspace_path}=    Set Variable    ${EMPTY}
    IF    ${workspace_id}
        ${workspace_path}=    Set Variable    /w/${workspace_id}[0]
    END
    Set Suite Variable    ${WORKSPACE_PATH}    ${workspace_path}    children=${True}
    Go To    ${BASE_URL}${WORKSPACE_PATH}/projects
    Wait For Elements State    ${SHELL}    visible
    ${links}=    Get Elements    ${SHELL} >> a[href^="/p/"]:has-text("${testforge_project_name}")
    ${project_path}=    Set Variable    ${EMPTY}
    IF    ${links}
        ${href}=    Get Attribute    ${links}[0]    href
        ${project_id}=    Get Regexp Matches    ${href}    (/p/prj_[A-Za-z0-9]+)    1
        ${project_path}=    Set Variable    ${project_id}[0]
    END
    Set Suite Variable    ${PROJECT_PATH}    ${project_path}    children=${True}

Close Browser Session
    Close Browser    ALL

Open Authenticated Page
    [Documentation]    Test set-up. Opens a blank tab in the signed-in browser context.
    Skip If    '${WORKSPACE_PATH}' == ''    No signed-in workspace was found in suite set-up.
    Switch Context    ${AUTH_CONTEXT}
    New Page    about:blank

Open Project Test
    [Documentation]    Test set-up for every test that needs the project.
    Open Authenticated Page
    Skip If    '${PROJECT_PATH}' == ''    Project "${testforge_project_name}" was not found for this account.

Open Anonymous Page
    [Documentation]    Test set-up for sign-in tests. Uses a brand new browser context that has no session.
    New Context    viewport={'width': 1440, 'height': 900}
    New Page    ${BASE_URL}/auth
    Wait For Elements State    ${AUTH_EMAIL}    visible

# ---------------------------------------------------------------- navigation
Open App Path
    [Documentation]    Opens a page of the signed-in app. If the shared session has ended, the app shows the sign-in page
    ...    instead. That happens because signing out in ANY browser ends every session of the account, and the sign-out
    ...    test does exactly that. The suite then signs in again once (with a warning in the log) and carries on.
    [Arguments]    ${path}
    Go To    ${BASE_URL}${path}
    Wait For Elements State    ${SHELL}, ${AUTH_EMAIL}    visible
    ${url}=    Get Url
    IF    '/auth' in $url
        Log    The shared session had ended. Signing in again.    level=WARN
        Sign In With Credentials
        Wait Until Signed In
        Go To    ${BASE_URL}${path}
        Wait For Elements State    ${SHELL}    visible
    END

Open Workspace Page
    [Arguments]    ${sub_path}=
    Open App Path    ${WORKSPACE_PATH}${sub_path}

Open Project Page
    [Arguments]    ${sub_path}=
    Open App Path    ${PROJECT_PATH}${sub_path}

Path Should Be
    [Documentation]    Checks the URL path (and query) ends with the expected text. Retries until the SPA finishes any redirect.
    [Arguments]    ${expected}
    Get Url    $=    ${expected}

# ---------------------------------------------------------------- assertions
Page Title Should Be
    [Documentation]    Every TestForge page title has the form "<Page> · TestForge".
    [Arguments]    ${page_name}
    Get Title    ==    ${page_name} · TestForge

Content Should Contain
    [Documentation]    Checks that the main content area shows every given text (retries until it appears).
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Get Text    ${SHELL}    *=    ${text}
    END

Content Has Text
    [Documentation]    Returns True when the main content shows the text. Waits up to the assertion time for it to appear.
    [Arguments]    ${text}
    ${found}=    Run Keyword And Return Status    Get Text    ${SHELL}    *=    ${text}
    RETURN    ${found}

Get Integer From Page
    [Documentation]    Reads the main content and returns the first number captured by the regular expression.
    [Arguments]    ${pattern}
    ${text}=    Get Text    ${SHELL}
    ${value}=    first_integer    ${pattern}    ${text}
    RETURN    ${value}

Wait For Integer On Page
    [Documentation]    Like Get Integer From Page but keeps trying while the data is still loading (up to 30 seconds).
    [Arguments]    ${pattern}
    ${value}=    Wait Until Keyword Succeeds    30s    1s    Get Integer From Page    ${pattern}
    RETURN    ${value}

Content Should Not Contain
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Get Text    ${SHELL}    not contains    ${text}
    END

Element Should Be Visible
    [Arguments]    ${selector}
    Wait For Elements State    ${selector}    visible

Element Should Not Exist
    [Arguments]    ${selector}
    Get Element Count    ${selector}    ==    0

Table Should Have Columns
    [Documentation]    Checks the table header row shows every given column title (retries while the table loads).
    [Arguments]    @{columns}
    Wait For Elements State    ${SHELL} >> table >> th >> nth=0    visible
    FOR    ${column}    IN    @{columns}
        Get Text    ${SHELL} >> table >> thead    *=    ${column}
    END

Select Tab
    [Arguments]    ${name}
    Click    ${SHELL} >> [role="tab"]:has-text("${name}")
    Get Attribute    ${SHELL} >> [role="tab"]:has-text("${name}")    aria-selected    ==    true

Button Should Be Visible
    [Arguments]    ${name}
    Wait For Elements State    ${SHELL} >> button:has-text("${name}")    visible

Action Should Be Visible
    [Documentation]    Passes when a button OR a link with the given text is visible in the main content.
    [Arguments]    ${name}
    Wait For Elements State    ${SHELL} >> :is(button, a):has-text("${name}") >> nth=0    visible

Link Should Be Visible
    [Arguments]    ${name}
    Wait For Elements State    ${SHELL} >> a:has-text("${name}")    visible

Page Should Not Scroll Sideways
    [Documentation]    Passes when the page is no wider than the viewport (no horizontal scrollbar).
    ${overflow}=    Evaluate JavaScript    ${None}
    ...    () => document.documentElement.scrollWidth - document.documentElement.clientWidth
    Should Be True    ${overflow} <= 1    The page is ${overflow}px wider than the screen.
