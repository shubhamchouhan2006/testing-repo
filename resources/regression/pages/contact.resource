*** Settings ***
Documentation       "Start with a working session" (components/sections/Contact.tsx, contact/ContactForm.tsx).
...
...                 SAFETY: this form has no server endpoint. Its button only checks the work email and, when it looks
...                 valid, composes an email that the visitor sends from their own Gmail, Outlook or mail app.
...                 Tests type into the fields locally and never click the Gmail, Outlook or Email app links.
...                 Tests that make the form compose a draft (valid email) carry the `needs-approval` tag and are
...                 left out of default runs.
Resource            ../common.resource


*** Variables ***
${CONTACT_SECTION}      id=contact
${CONTACT_FORM}         css=form[aria-label="Book a working session"]
${CONTACT_SUBMIT}       css=form[aria-label="Book a working session"] button[type="submit"]
${CONTACT_STATUS}       css=form[aria-label="Book a working session"] [role="status"]
${CONTACT_ALERT}        css=form[aria-label="Book a working session"] [role="alert"]
${FIELD_NAME}           css=form[aria-label="Book a working session"] input[name="name"]
${FIELD_EMAIL}          css=form[aria-label="Book a working session"] input[name="email"]
${FIELD_COMPANY}        css=form[aria-label="Book a working session"] input[name="company"]
${FIELD_NOTE}           css=form[aria-label="Book a working session"] textarea[name="note"]
${FIELD_TOPIC}          css=form[aria-label="Book a working session"] select
${NOTE_COUNTER}         css=form[aria-label="Book a working session"] [id$="-note-count"]


*** Keywords ***
Go To Contact Form
    Scroll To Section    contact
    Wait For Elements State    ${CONTACT_FORM}    visible

Submit Contact Form
    [Documentation]    Presses "Book a working session". With an invalid email nothing is composed or sent.
    Click    ${CONTACT_SUBMIT}

Email Error Should Be Shown
    [Documentation]    The alert under the email field reads "Enter a work email address.".
    Get Text    ${CONTACT_ALERT}    ==    ${EMAIL_ERROR_TEXT}

Count Resource Requests
    [Documentation]    How many resource requests the page has made so far (a form post would add one).
    ${count}=    Evaluate JavaScript    ${None}    () => performance.getEntriesByType('resource').length
    RETURN    ${count}

Topic Option Groups
    [Documentation]    The "Where you are starting" list as [{label, options}] per option group.
    ${groups}=    Evaluate JavaScript    ${FIELD_TOPIC}
    ...    (select) => Array.from(select.querySelectorAll('optgroup')).map((group) => ({ label: group.label, options: Array.from(group.querySelectorAll('option')).map((option) => option.label) }))
    RETURN    ${groups}

Invalid Email Should Be Rejected
    [Documentation]    Types the value into the email field, presses the button and expects the error, with no
    ...    draft and no page change.
    [Arguments]    ${value}
    Go To Contact Form
    Fill Text    ${FIELD_EMAIL}    ${value}
    ${before}=    Count Resource Requests
    Submit Contact Form
    Email Error Should Be Shown
    Get Attribute    ${FIELD_EMAIL}    aria-invalid    ==    true
    Get Text    ${CONTACT_STATUS}    ==    ${FORM_IDLE_STATUS}
    ${after}=    Count Resource Requests
    Should Be Equal As Integers    ${after}    ${before}    A request was made after an invalid submit.
