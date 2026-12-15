*** Settings ***
Documentation       The home page: the opening screen and its calls to action, the analytics consent question
...                 and the footer.
Library             DateTime
Resource            ../../resources/common.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/services.resource
Resource            ../../resources/pages/contact.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Home page loads with the brand headline and no script errors
    [Documentation]    The home page answers HTTP 200, shows the DHINEX headline and raises no script or console errors.
    [Tags]    TC-0005    home    smoke    regression
    ${status}=    Open Site Page    /
    Should Be Equal As Integers    ${status}    200
    Get Title    ^=    DHINEX
    Hero Headline Should Be Shown
    Wait For Elements State    ${HERO_BOOK_CTA}    visible
    Page Should Have No Script Errors

Hero calls to action lead to the contact section and to the services
    [Documentation]    "Book a working session" scrolls to the contact section and "See services" to the services section.
    [Tags]    TC-0006    home    smoke    regression
    Open Home Page
    Click    ${HERO_BOOK_CTA}
    Url Should Be Section    contact
    Element Should Be In Viewport    ${CONTACT_HEADING}
    Open Home Page
    Click    ${HERO_SERVICES_CTA}
    Url Should Be Section    services
    Element Should Be In Viewport    ${SERVICES_SECTION}

Analytics waits for consent and Decline keeps tracking off
    [Documentation]    A first-time visitor is asked before any analytics loads; after Decline nothing loads and the question is not asked again.
    [Tags]    TC-0007    home    regression
    [Setup]    Open First Visit Page
    Skip Unless Live Site    The site asks for analytics consent on its live host only.
    Open Home Page
    Wait For Elements State    ${CONSENT_BANNER}    visible
    Wait For Elements State    ${CONSENT_BANNER} >> button:has-text("Accept")    visible
    Analytics Should Be Off
    Click    ${CONSENT_BANNER} >> button:has-text("Decline")
    Wait For Elements State    ${CONSENT_BANNER}    detached
    LocalStorage Get Item    ${CONSENT_KEY}    ==    denied
    Reload
    Wait Until Page Is Interactive
    Hero Headline Should Be Shown
    Get Element Count    ${CONSENT_BANNER}    ==    0
    Analytics Should Be Off
    [Teardown]    Close First Visit Page

Footer carries the contact email, LinkedIn, every service and the current year
    [Documentation]    The footer gives the contact address, LinkedIn in a new tab, a link to each service and an up-to-date copyright line.
    [Tags]    TC-0008    home    regression
    Open Home Page
    Scroll To Element    ${SITE_FOOTER}
    Wait For Elements State    ${SITE_FOOTER} >> a[href="mailto:${CONTACT_EMAIL}"] >> nth=0    visible
    Get Attribute    ${SITE_FOOTER} >> a[href="${LINKEDIN_URL}"]    target    ==    _blank
    ${hrefs}=    Get Attribute Of All    ${FOOTER_NAV} >> a    href
    FOR    ${anchor}    IN    @{SERVICE_ANCHORS}
        List Should Contain Value    ${hrefs}    /#${anchor}    The footer has no link to ${anchor}
    END
    ${year}=    Get Current Date    result_format=%Y
    Get Text    ${SITE_FOOTER}    contains    © ${year} DHINEX. All rights reserved.
