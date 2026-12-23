*** Settings ***
Documentation     Sign-in, sign-out and access control. Sign-in form tests use a fresh browser context with no session.
Resource          ../../resources/keywords/common.resource
Test Setup        Open Anonymous Page
Test Tags         authentication

*** Test Cases ***
Sign In Page Shows Email Password And Sign In Button
    [Documentation]    ID: TF-AUTH-001. The sign-in page has the email field, the password field and the Sign in button.
    [Tags]    smoke
    Get Title    ==    TestForge
    Element Should Be Visible    ${AUTH_EMAIL}
    Element Should Be Visible    ${AUTH_PASSWORD}
    Get Text    ${AUTH_SUBMIT}    ==    Sign in
    Element Should Be Visible    a[href="/forgot-password"]

Sign In Page Describes The Four Product Paths
    [Documentation]    ID: TF-AUTH-002. The left panel offers Manual, Automated, API and Results and evidence paths.
    Get Text    body    *=    Manual
    Get Text    body    *=    Automated
    Get Text    body    *=    API
    Get Text    body    *=    Results & evidence

Choosing The Automated Path Changes The Explanation
    [Documentation]    ID: TF-AUTH-003. Clicking the Automated path shows the GitHub and Robot explanation.
    Click    button:has-text("Automated")
    Get Text    body    *=    Bring your repository to the run.
    Get Text    body    *=    Connect GitHub, link Robot tests to cases by TC tags

Password Is Hidden Until Show Password Is Clicked
    [Documentation]    ID: TF-AUTH-004. The password field is masked, the eye button reveals it and a second click hides it again.
    Get Attribute    ${AUTH_PASSWORD}    type    ==    password
    Click    ${AUTH_SHOW_PASSWORD}
    Get Attribute    ${AUTH_PASSWORD}    type    ==    text
    Click    ${AUTH_HIDE_PASSWORD}
    Get Attribute    ${AUTH_PASSWORD}    type    ==    password

Empty Form Shows Required Messages For Both Fields
    [Documentation]    ID: TF-AUTH-005. Pressing Sign in with nothing typed shows "Email is required." and "Password is required.".
    [Tags]    negative
    Click    ${AUTH_SUBMIT}
    Get Text    body    *=    Email is required.
    Get Text    body    *=    Password is required.
    Path Should Be    /auth

Missing Password Shows Only The Password Message
    [Documentation]    ID: TF-AUTH-006. With an email typed and no password, only "Password is required." is shown.
    [Tags]    negative
    Fill Text    ${AUTH_EMAIL}    someone@example.com
    Click    ${AUTH_SUBMIT}
    Get Text    body    *=    Password is required.
    Get Text    body    not contains    Email is required.

Missing Email Shows Only The Email Message
    [Documentation]    ID: TF-AUTH-007. With a password typed and no email, only "Email is required." is shown.
    [Tags]    negative
    Fill Text    ${AUTH_PASSWORD}    NotARealPassword1
    Click    ${AUTH_SUBMIT}
    Get Text    body    *=    Email is required.
    Get Text    body    not contains    Password is required.

Unknown Account Is Rejected With A Clear Message
    [Documentation]    ID: TF-AUTH-008. An email that does not exist is refused with "The email or password you entered is incorrect." and the user stays on /auth.
    [Tags]    negative
    Fill Text    ${AUTH_EMAIL}    no.such.user.robot@example.com
    Fill Text    ${AUTH_PASSWORD}    WrongPassword#123
    Click    ${AUTH_SUBMIT}
    Get Text    body    *=    The email or password you entered is incorrect.
    Path Should Be    /auth

Malformed Email Does Not Sign In
    [Documentation]    ID: TF-AUTH-009. A value that is not an email address does not leave the sign-in page.
    [Tags]    negative
    Fill Text    ${AUTH_EMAIL}    not-an-email
    Fill Text    ${AUTH_PASSWORD}    WrongPassword#123
    Click    ${AUTH_SUBMIT}
    Sleep    1s    reason=Give the page time to (wrongly) navigate before checking it did not.
    Path Should Be    /auth

Forgot Password Page Opens From The Sign In Page
    [Documentation]    ID: TF-AUTH-010. The Forgot password link opens "Reset your password" with an email field and a Send code button.
    Click    a[href="/forgot-password"]
    Get Text    body    *=    Reset your password
    Get Text    body    *=    Send code
    Get Text    body    *=    Back to sign in

Back To Sign In Returns To The Sign In Page
    [Documentation]    ID: TF-AUTH-011. The Back to sign in link on the reset page returns to /auth.
    Click    a[href="/forgot-password"]
    Get Text    body    *=    Reset your password
    Click    text=Back to sign in
    Path Should Be    /auth
    Element Should Be Visible    ${AUTH_PASSWORD}

Signed Out User Is Sent From Dashboard To Sign In
    [Documentation]    ID: TF-AUTH-012. Opening /dashboard without a session redirects to /auth.
    [Tags]    permission
    Go To    ${BASE_URL}/dashboard
    Path Should Be    /auth

Signed Out User Is Sent From A Project Page To Sign In With A Return Link
    [Documentation]    ID: TF-AUTH-013. Opening a project page without a session redirects to /auth with a next parameter holding the original page.
    [Tags]    permission
    Skip If    '${PROJECT_PATH}' == ''    Project not found in set-up.
    Go To    ${BASE_URL}${PROJECT_PATH}/cases
    Get Url    *=    /auth?next=
    Get Url    *=    cases

Signed Out User Is Sent From Settings To Sign In
    [Documentation]    ID: TF-AUTH-014. Opening /settings without a session redirects to /auth?next=%2Fsettings.
    [Tags]    permission
    Go To    ${BASE_URL}/settings
    Get Url    $=    /auth?next=%2Fsettings

Valid Sign In Opens The Workspace Overview
    [Documentation]    ID: TF-AUTH-015. The configured account signs in and lands on the workspace Overview, showing the signed-in email in the header.
    [Tags]    smoke
    Sign In With Credentials
    Wait Until Signed In
    Get Url    *=    /overview
    Page Title Should Be    Overview
    Get Text    body    *=    ${testforge_username}

Sign In Returns To The Page That Was Originally Requested
    [Documentation]    ID: TF-AUTH-016. Signing in from /auth?next=%2Fsettings opens the Settings page, not the default page.
    ...    KNOWN APPLICATION DEFECT (confirmed 2026-12-18): the sign-in redirect adds ?next= but ignores it after sign-in and always opens the workspace Overview.
    [Tags]    known-defect
    Go To    ${BASE_URL}/auth?next=%2Fsettings
    Wait For Elements State    ${AUTH_EMAIL}    visible
    Sign In With Credentials
    Wait Until Signed In
    Path Should Be    /settings
    Page Title Should Be    Settings

Signing Out Ends The Session
    [Documentation]    ID: TF-AUTH-017. Sign out from the user menu shows the sign-in page (the address may carry a ?next= return link), and a protected page then redirects to sign-in again.
    ...    OBSERVATION (2026-12-18): signing out here also ended the account's session in a different browser context, so the suite signs in again when that happens (see Open App Path).
    Sign In With Credentials
    Wait Until Signed In
    Click    ${USER_MENU_BUTTON}
    Click    ${SIGN_OUT}
    Get Url    *=    /auth
    Element Should Be Visible    ${AUTH_EMAIL}
    Go To    ${BASE_URL}/settings
    Get Url    *=    /auth
    Element Should Be Visible    ${AUTH_EMAIL}
