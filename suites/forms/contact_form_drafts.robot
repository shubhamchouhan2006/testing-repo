*** Settings ***
Documentation       Forms: the three tests that make the contact form compose a local email draft (a valid-looking
...                 email address is typed, so the form writes the draft). Nothing is sent: the form has no server
...                 endpoint, and the Gmail, Outlook and Email app links are only read, never opened.
...
...                 THIS WHOLE FILE IS SKIPPED unless the allow_draft_tests setting is true (default false, also when
...                 the setting is missing). The suite setup below skips it before Require Base Url, New Browser or any
...                 browser process starts, so a run with the setting off opens no browser for these tests at all.
...                 Each test also repeats the check in its own setup (Open Fresh Page For Draft Test).
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser For Draft Tests
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           forms    category-forms


*** Test Cases ***
DHINEX-FORM-010 A valid-looking email builds Gmail, Outlook and Email app links
    [Documentation]    Draft links (nothing is sent; the links are never opened).
    ...    Preconditions: Approval to build a local draft. Uses the reserved address qa.robot@example.invalid.
    ...    Steps: 1. Fill Name, Work email and Company with made-up values. 2. Press the button. 3. Read the links.
    ...    Expected: The status says "Your note is ready."; links to Gmail, Outlook and mailto all address contact@dhinex.io.
    [Tags]    DHINEX-FORM-010    F-14    feature-email-draft    priority-high    needs-approval
    [Setup]    Open Fresh Page For Draft Test
    Open Home Page
    Go To Contact Form
    Fill Text    ${FIELD_NAME}    ${SAFE_TEST_NAME}
    Fill Text    ${FIELD_EMAIL}    ${SAFE_TEST_EMAIL}
    Fill Text    ${FIELD_COMPANY}    ${SAFE_TEST_COMPANY}
    Submit Contact Form
    Get Text    ${CONTACT_STATUS}    contains    Your note is ready
    Get Attribute    ${CONTACT_FORM} >> a:has-text("Gmail")    href    contains    to=contact%40dhinex.io
    Get Attribute    ${CONTACT_FORM} >> a:has-text("Outlook")    href    contains    to=contact%40dhinex.io
    Get Attribute    ${CONTACT_FORM} >> a:has-text("Email app")    href    contains    mailto:contact@dhinex.io

DHINEX-FORM-011 The draft carries what the visitor typed
    [Documentation]    Draft content (the link is read, never opened).
    ...    Preconditions: Approval to build a local draft.
    ...    Steps: 1. Fill the fields with made-up values. 2. Press the button. 3. Read the Email app link.
    ...    Expected: The link's subject starts "Working session" and its body contains the name, company and email.
    [Tags]    DHINEX-FORM-011    F-14    feature-email-draft    priority-medium    needs-approval
    [Setup]    Open Fresh Page For Draft Test
    Open Home Page
    Go To Contact Form
    Fill Text    ${FIELD_NAME}    ${SAFE_TEST_NAME}
    Fill Text    ${FIELD_EMAIL}    ${SAFE_TEST_EMAIL}
    Fill Text    ${FIELD_COMPANY}    ${SAFE_TEST_COMPANY}
    Submit Contact Form
    ${href}=    Get Attribute    ${CONTACT_FORM} >> a:has-text("Email app")    href
    ${decoded}=    Evaluate    __import__('urllib.parse').parse.unquote($href)
    Should Contain    ${decoded}    subject=Working session
    Should Contain    ${decoded}    Name: ${SAFE_TEST_NAME}
    Should Contain    ${decoded}    Company: ${SAFE_TEST_COMPANY}
    Should Contain    ${decoded}    Work email: ${SAFE_TEST_EMAIL}

DHINEX-FORM-012 Breaking the email after a draft withdraws the draft
    [Documentation]    Draft follows edits.
    ...    Preconditions: Approval to build a local draft.
    ...    Steps: 1. Build a draft with a valid-looking email. 2. Change the email to "broken".
    ...    Expected: The links disappear and the status returns to the idle text.
    [Tags]    DHINEX-FORM-012    F-14    feature-email-draft    priority-medium    needs-approval
    [Setup]    Open Fresh Page For Draft Test
    Open Home Page
    Go To Contact Form
    Fill Text    ${FIELD_EMAIL}    ${SAFE_TEST_EMAIL}
    Submit Contact Form
    Wait For Elements State    ${CONTACT_FORM} >> a:has-text("Email app")    visible
    Fill Text    ${FIELD_EMAIL}    broken
    Wait For Elements State    ${CONTACT_FORM} >> a:has-text("Email app")    detached
    Get Text    ${CONTACT_STATUS}    ==    ${FORM_IDLE_STATUS}
