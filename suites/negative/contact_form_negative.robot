*** Settings ***
Documentation       Negative: invalid, empty, boundary and unexpected input on the contact form. Nothing is sent
...                 (the form has no endpoint) and no draft is composed, because every case keeps the email invalid.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           negative    readonly    category-negative    feature-contact-form


*** Test Cases ***
DHINEX-NEG-001 Empty form is rejected and focus goes to the email field
    [Documentation]    Empty required field.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Press "Book a working session" with everything empty.
    ...    Expected: "Enter a work email address." is shown and the Work email field has focus.
    [Tags]    DHINEX-NEG-001    F-13    priority-critical
    Open Home Page
    Go To Contact Form
    Submit Contact Form
    Email Error Should Be Shown
    Get Element States    ${FIELD_EMAIL}    *=    focused

DHINEX-NEG-002 Email without an @ sign is rejected
    [Documentation]    Invalid email format.
    ...    Preconditions: None.
    ...    Steps: 1. Type "plainaddress" in Work email. 2. Press the button.
    ...    Expected: The error is shown, no draft, no new request.
    [Tags]    DHINEX-NEG-002    F-13    priority-high
    Open Home Page
    Invalid Email Should Be Rejected    plainaddress

DHINEX-NEG-003 Email without a dot in the domain is rejected
    [Documentation]    Invalid email format.
    ...    Preconditions: None.
    ...    Steps: 1. Type "user@nodot" in Work email. 2. Press the button.
    ...    Expected: The error is shown.
    [Tags]    DHINEX-NEG-003    F-13    priority-high
    Open Home Page
    Invalid Email Should Be Rejected    user@nodot

DHINEX-NEG-004 Email with a space is rejected
    [Documentation]    Invalid email format.
    ...    Preconditions: None.
    ...    Steps: 1. Type "user name@example.invalid". 2. Press the button.
    ...    Expected: The error is shown.
    [Tags]    DHINEX-NEG-004    F-13    priority-medium
    Open Home Page
    Invalid Email Should Be Rejected    user name@example.invalid

DHINEX-NEG-005 Email with two @ signs is rejected
    [Documentation]    Invalid email format.
    ...    Preconditions: None.
    ...    Steps: 1. Type "user@@example.invalid". 2. Press the button.
    ...    Expected: The error is shown.
    [Tags]    DHINEX-NEG-005    F-13    priority-medium
    Open Home Page
    Invalid Email Should Be Rejected    user@@example.invalid

DHINEX-NEG-006 Only spaces in the email field are rejected
    [Documentation]    Whitespace-only value (the form trims it, so it is empty).
    ...    Preconditions: None.
    ...    Steps: 1. Type five spaces in Work email. 2. Press the button.
    ...    Expected: The error is shown.
    [Tags]    DHINEX-NEG-006    F-13    priority-medium
    Open Home Page
    Invalid Email Should Be Rejected    ${SPACE * 5}

DHINEX-NEG-007 The error is announced and the email field is marked invalid
    [Documentation]    Error semantics.
    ...    Preconditions: None.
    ...    Steps: 1. Press the button with an empty email. 2. Read the error and the field.
    ...    Expected: The message has role="alert"; the field has aria-invalid="true" and aria-describedby pointing at the message.
    [Tags]    DHINEX-NEG-007    F-13    priority-high
    Open Home Page
    Go To Contact Form
    Submit Contact Form
    Email Error Should Be Shown
    Get Attribute    ${FIELD_EMAIL}    aria-invalid    ==    true
    ${error_id}=    Get Attribute    ${CONTACT_ALERT}    id
    Get Attribute    ${FIELD_EMAIL}    aria-describedby    ==    ${error_id}

DHINEX-NEG-008 The error disappears when the visitor starts typing
    [Documentation]    Error clears on edit.
    ...    Preconditions: None.
    ...    Steps: 1. Press the button with an empty email. 2. Type one character in Work email.
    ...    Expected: The error message is removed.
    [Tags]    DHINEX-NEG-008    F-13    priority-medium
    Open Home Page
    Go To Contact Form
    Submit Contact Form
    Email Error Should Be Shown
    Type Text    ${FIELD_EMAIL}    a    delay=0 ms
    Wait For Elements State    ${CONTACT_ALERT}    detached

DHINEX-NEG-009 A name alone is not enough
    [Documentation]    Other fields do not replace the email.
    ...    Preconditions: None.
    ...    Steps: 1. Fill only Name. 2. Press the button.
    ...    Expected: The email error is shown.
    [Tags]    DHINEX-NEG-009    F-13    priority-medium
    Open Home Page
    Go To Contact Form
    Fill Text    ${FIELD_NAME}    ${SAFE_TEST_NAME}
    Submit Contact Form
    Email Error Should Be Shown

DHINEX-NEG-010 Typing 150 characters in Name keeps only 100
    [Documentation]    Boundary above the limit.
    ...    Preconditions: None.
    ...    Steps: 1. Type 150 letters into Name, key by key.
    ...    Expected: The field holds exactly 100 characters.
    [Tags]    DHINEX-NEG-010    F-12    priority-medium
    Open Home Page
    Go To Contact Form
    ${text}=    Repeat Text    n    150
    Type Text    ${FIELD_NAME}    ${text}    delay=0 ms
    ${value}=    Get Property    ${FIELD_NAME}    value
    Length Should Be    ${value}    ${NAME_MAX}

DHINEX-NEG-011 Typing 1200 characters in the note keeps only 1000
    [Documentation]    Boundary above the limit.
    ...    Preconditions: None.
    ...    Steps: 1. Type 1200 letters into the note, key by key.
    ...    Expected: The note holds exactly 1000 characters and the counter reads "1000 / 1000".
    [Tags]    DHINEX-NEG-011    F-12    priority-medium
    Open Home Page
    Go To Contact Form
    ${text}=    Repeat Text    z    1200
    Type Text    ${FIELD_NOTE}    ${text}    delay=0 ms
    ${value}=    Get Property    ${FIELD_NOTE}    value
    Length Should Be    ${value}    ${NOTE_MAX}
    Get Text    ${NOTE_COUNTER}    ==    ${NOTE_MAX} / ${NOTE_MAX}

DHINEX-NEG-012 Markup typed into a field stays plain text
    [Documentation]    Unexpected input is not turned into page elements. The text is harmless and is never submitted.
    ...    Preconditions: None.
    ...    Steps: 1. Type "<b>bold</b>" into Name. 2. Look for a <b> element in the form.
    ...    Expected: The field holds the literal text and the form contains no <b> element.
    [Tags]    DHINEX-NEG-012    F-12    priority-medium
    Open Home Page
    Go To Contact Form
    Type Text    ${FIELD_NAME}    <b>bold</b>    delay=0 ms
    Get Property    ${FIELD_NAME}    value    ==    <b>bold</b>
    Get Element Count    ${CONTACT_FORM} >> b    ==    0
