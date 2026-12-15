*** Settings ***
Documentation       "Start with a working session" (components/sections/Contact.tsx and contact/ContactForm.tsx).
...
...                 SAFETY: the suite never sends this form. The form has no server endpoint: its button only
...                 checks the work email and, when it looks valid, composes an email for the visitor to send
...                 from their own mail app. The tests only use an invalid address, so not even a draft is made.
Resource            ../common.resource


*** Variables ***
${CONTACT_SECTION}      id=contact
${CONTACT_HEADING}      css=#contact h2
${CONTACT_FORM}         css=form[aria-label="Book a working session"]
${CONTACT_SUBMIT}       ${CONTACT_FORM} >> button[type="submit"]
${CONTACT_STATUS}       ${CONTACT_FORM} >> [role="status"]
${CONTACT_ALERT}        ${CONTACT_FORM} >> [role="alert"]
${EMAIL_ERROR}          Enter a work email address.
@{CONTACT_FIELDS}       Name    Work email    Company    Where you are starting    What's in the way?
@{TOPIC_GROUPS}         Situations    Service areas


*** Keywords ***
Contact Field
    [Documentation]    A form field found by its visible label, as a visitor finds it.
    [Arguments]    ${label}
    ${field}=    Get Element By    Label    ${label}
    RETURN    ${field}

Go To Contact Form
    Scroll To Element    ${CONTACT_FORM}
    Wait For Elements State    ${CONTACT_FORM}    visible

Topic Groups
    [Documentation]    The "Where you are starting" list as [{label, options}] per option group.
    [Arguments]    ${select}
    ${groups}=    Evaluate JavaScript    ${select}
    ...    (select) => Array.from(select.querySelectorAll('optgroup')).map((group) => ({ label: group.label, options: Array.from(group.querySelectorAll('option')).map((option) => option.label) }))
    RETURN    ${groups}
