*** Settings ***
Documentation       Desktop header navigation: the menus and their panels, the call to action that appears
...                 after the opening screen, and the way back from an unknown address.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/header.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/services.resource
Resource            ../../resources/pages/contact.resource
Resource            ../../resources/pages/not_found.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Main navigation shows the delivery link, the three menus and LinkedIn
    [Documentation]    The desktop header offers Plan to handover, three closed menus and LinkedIn in a new tab.
    [Tags]    TC-0001    nav    smoke    regression
    Open Home Page
    Wait For Elements State    ${MAIN_NAV}    visible
    Wait For Elements State    ${HOME_LINK}    visible
    Get Text    ${MAIN_NAV} >> a:has-text("Plan to handover")    ==    Plan to handover
    FOR    ${menu}    IN    @{TOP_LEVEL_MENUS}
        ${button}=    Nav Menu Button    ${menu}
        Wait For Elements State    ${button}    visible
        Get Attribute    ${button}    aria-expanded    ==    false
    END
    Get Attribute    ${LINKEDIN_NAV_LINK}    href    ==    ${LINKEDIN_URL}
    Get Attribute    ${LINKEDIN_NAV_LINK}    target    ==    _blank
    Get Attribute    ${LINKEDIN_NAV_LINK}    rel    contains    noopener

What we engineer menu lists every service and closes on Escape
    [Documentation]    The services menu opens on click with nine services in three groups; Escape closes it and gives focus back to its button.
    [Tags]    TC-0002    nav    regression
    Open Home Page
    ${panel}=    Open Nav Menu    What we engineer
    FOR    ${family}    IN    @{SERVICE_FAMILIES}
        Get Element Count    ${panel} >> [role="group"]:has-text("${family}")    ==    1
    END
    ${links}=    Get Texts    ${panel} >> a
    Lists Should Be Equal    ${links}    ${SERVICES}
    Keyboard Key    press    Escape
    ${button}=    Nav Menu Button    What we engineer
    Get Attribute    ${button}    aria-expanded    ==    false
    Wait For Elements State    ${panel}    hidden
    Get Element States    ${button}    contains    focused

Header call to action appears once the visitor scrolls past the opening screen
    [Documentation]    "Book a working session" in the header is hidden on the opening screen, appears after scrolling and leads to the contact section.
    [Tags]    TC-0003    nav    regression
    Open Home Page
    Get Attribute    ${HEADER_CTA}    aria-hidden    ==    true
    Scroll By    vertical=1600
    Get Attribute    ${HEADER_CTA}    aria-hidden    ==    ${None}
    Get Style    ${HEADER_CTA}    opacity    ==    1
    Click    ${HEADER_CTA}
    Url Should Be Section    contact
    Element Should Be In Viewport    ${CONTACT_HEADING}

Unknown address shows the not-found page with a way back home
    [Documentation]    A missing page answers HTTP 404 with the site's not-found page, the header, and a link home that works.
    [Tags]    TC-0004    nav    regression
    ${status}=    Open Site Page    /testforge-e2e-missing-page
    Should Be Equal As Integers    ${status}    404
    Get Title    ==    ${NOT_FOUND_TITLE}
    Not Found Page Should Be Shown
    Wait For Elements State    ${MAIN_NAV}    visible
    Click    ${BACK_HOME_LINK}
    Get Url    ==    ${BASE_URL}/
    Hero Headline Should Be Shown
