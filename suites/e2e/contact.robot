*** Settings ***
Documentation       The working-session form. These tests never send it: they check what it shows and its
...                 in-browser check of the work email, using an invalid address so nothing is composed.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/services.resource
Resource            ../../resources/pages/contact.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Contact form shows its fields and where the note goes
    [Documentation]    The contact section shows a heading, five labelled fields, the button and the address the note goes to.
    [Tags]    TC-0018    contact    smoke    regression
    Open Home Page
    Go To Contact Form
    Get Text    ${CONTACT_HEADING}    contains    working session
    FOR    ${label}    IN    @{CONTACT_FIELDS}
        ${field}=    Contact Field    ${label}
        Wait For Elements State    ${field}    visible
        Wait For Elements State    ${field}    editable
    END
    ${email}=    Contact Field    Work email
    Get Attribute    ${email}    aria-required    ==    true
    Get Attribute    ${email}    type    ==    email
    Get Text    ${CONTACT_SUBMIT}    ==    Book a working session
    Get Text    ${CONTACT_STATUS}    contains    ${CONTACT_EMAIL}

Contact form rejects an invalid work email in the browser
    [Documentation]    An address without a domain is refused on the page with an alert, and the alert clears once the address is corrected.
    [Tags]    TC-0019    contact    regression
    Open Home Page
    Go To Contact Form
    ${email}=    Contact Field    Work email
    Fill Text    ${email}    not-an-email
    Click    ${CONTACT_SUBMIT}
    Get Text    ${CONTACT_ALERT}    ==    ${EMAIL_ERROR}
    Get Attribute    ${email}    aria-invalid    ==    true
    Get Element States    ${email}    contains    focused
    Get Url    ==    ${BASE_URL}/
    Get Element Count    ${CONTACT_FORM} >> a    ==    0
    Fill Text    ${email}    name@example.com
    Get Element Count    ${CONTACT_ALERT}    ==    0
    Get Attribute    ${email}    aria-invalid    ==    ${None}

Starting point list offers the situations and every service area
    [Documentation]    "Where you are starting" is optional, groups situations and the nine service areas, and keeps a choice.
    [Tags]    TC-0020    contact    regression
    Open Home Page
    Go To Contact Form
    ${select}=    Contact Field    Where you are starting
    Get Selected Options    ${select}    label    ==    Choose one
    ${groups}=    Topic Groups    ${select}
    ${labels}=    Evaluate    [group['label'] for group in $groups]
    Lists Should Be Equal    ${labels}    ${TOPIC_GROUPS}
    Should Not Be Empty    ${groups}[0][options]
    Lists Should Be Equal    ${groups}[1][options]    ${SERVICES}    ignore_order=True
    Select Options By    ${select}    label    Cloud FinOps
    Get Selected Options    ${select}    label    ==    Cloud FinOps
