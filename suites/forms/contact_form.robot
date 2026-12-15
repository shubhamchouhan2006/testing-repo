*** Settings ***
Documentation       Forms: the "Book a working session" contact form. The form has no server endpoint; it only
...                 checks the work email and writes an email draft that the visitor sends from their own mail
...                 app. Tests type locally and never press the Gmail, Outlook or Email app links.
...                 FORM-010 to FORM-012, which make the form compose a local email draft, live in
...                 contact_form_drafts.robot and skip unless the allow_draft_tests setting is true.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           forms    category-forms


*** Test Cases ***
DHINEX-FORM-001 The contact form is reachable and named
    [Documentation]    Form landmark.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Go to the contact section.
    ...    Expected: A form named "Book a working session" is visible and has a "Book a working session" submit button.
    [Tags]    DHINEX-FORM-001    F-12    feature-contact-form    priority-critical    readonly
    Open Home Page
    Go To Contact Form
    Get Text    ${CONTACT_SUBMIT}    contains    Book a working session

DHINEX-FORM-002 The form has the five documented fields
    [Documentation]    Fields and labels.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Find each field by its visible label.
    ...    Expected: Name, Work email, Company, Where you are starting and What's in the way? each exist and are visible.
    [Tags]    DHINEX-FORM-002    F-12    feature-contact-form    priority-high    readonly
    Open Home Page
    Go To Contact Form
    FOR    ${label}    IN    @{FORM_FIELD_LABELS}
        ${field}=    Get Element By    Label    ${label}
        Wait For Elements State    ${field}    visible
    END

DHINEX-FORM-003 Work email is typed as email, marked required and has an example
    [Documentation]    Email field attributes.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Read the Work email field.
    ...    Expected: type=email, aria-required=true, autocomplete=email, placeholder "you@company.com".
    [Tags]    DHINEX-FORM-003    F-12    feature-contact-form    priority-high    readonly
    Open Home Page
    Go To Contact Form
    Get Attribute    ${FIELD_EMAIL}    type    ==    email
    Get Attribute    ${FIELD_EMAIL}    aria-required    ==    true
    Get Attribute    ${FIELD_EMAIL}    autocomplete    ==    email
    Get Attribute    ${FIELD_EMAIL}    placeholder    ==    you@company.com

DHINEX-FORM-004 The starting-point list offers six situations and nine service areas
    [Documentation]    Optional topic list.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Read the option groups of "Where you are starting".
    ...    Expected: Groups "Situations" (6 options) and "Service areas" (9 options), marked Optional, with "Choose one" first.
    [Tags]    DHINEX-FORM-004    F-12    feature-contact-form    priority-medium    readonly
    Open Home Page
    Go To Contact Form
    ${groups}=    Topic Option Groups
    ${labels}=    Evaluate    [g['label'] for g in $groups]
    Should Be Equal    ${labels}    ${TOPIC_OPTION_GROUPS}
    Length Should Be    ${groups}[0][options]    6
    Length Should Be    ${groups}[1][options]    9
    Get Text    ${CONTACT_FORM}    contains    Optional
    Get Selected Options    ${FIELD_TOPIC}    label    ==    Choose one

DHINEX-FORM-005 The note counter starts at 0 and follows typing
    [Documentation]    Character counter.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Read the counter. 3. Type 25 characters in the note.
    ...    Expected: The counter reads "0 / 1000" and then "25 / 1000".
    [Tags]    DHINEX-FORM-005    F-12    feature-contact-form    priority-medium    readonly
    Open Home Page
    Go To Contact Form
    Get Text    ${NOTE_COUNTER}    ==    0 / ${NOTE_MAX}
    ${text}=    Repeat Text    a    25
    Type Text    ${FIELD_NOTE}    ${text}    delay=0 ms
    Get Text    ${NOTE_COUNTER}    ==    25 / ${NOTE_MAX}

DHINEX-FORM-006 Name and Company accept at most 100 characters
    [Documentation]    Field length limits are declared.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Read maxlength of Name and Company.
    ...    Expected: Both are 100.
    [Tags]    DHINEX-FORM-006    F-12    feature-contact-form    priority-medium    readonly
    Open Home Page
    Go To Contact Form
    Get Attribute    ${FIELD_NAME}    maxlength    ==    ${NAME_MAX}
    Get Attribute    ${FIELD_COMPANY}    maxlength    ==    ${NAME_MAX}

DHINEX-FORM-007 The note accepts at most 1000 characters
    [Documentation]    Note length limit is declared.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Read maxlength of the note.
    ...    Expected: 1000.
    [Tags]    DHINEX-FORM-007    F-12    feature-contact-form    priority-medium    readonly
    Open Home Page
    Go To Contact Form
    Get Attribute    ${FIELD_NOTE}    maxlength    ==    ${NOTE_MAX}

DHINEX-FORM-008 Before use the form explains what the button does
    [Documentation]    Idle status text.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Read the status line next to the button.
    ...    Expected: "We write the email for you, addressed to contact@dhinex.io."
    [Tags]    DHINEX-FORM-008    F-12    feature-contact-form    priority-medium    readonly
    Open Home Page
    Go To Contact Form
    Get Text    ${CONTACT_STATUS}    ==    ${FORM_IDLE_STATUS}

DHINEX-FORM-009 The form posts nowhere
    [Documentation]    No server endpoint and no network call on an invalid submit.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Check the form's action/method. 3. Press the button with an empty email.
    ...    Expected: The form has no action or method, the address does not change and no new request is made.
    [Tags]    DHINEX-FORM-009    F-12    feature-contact-form    priority-high    readonly
    Open Home Page
    Go To Contact Form
    Get Attribute    ${CONTACT_FORM}    action    ==    ${None}
    Get Attribute    ${CONTACT_FORM}    method    ==    ${None}
    ${url}=    Get Url
    ${before}=    Count Resource Requests
    Submit Contact Form
    Email Error Should Be Shown
    ${after}=    Count Resource Requests
    Should Be Equal As Integers    ${after}    ${before}
    Get Url    ==    ${url}
