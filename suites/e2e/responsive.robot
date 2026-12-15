*** Settings ***
Documentation       The site on a phone (Playwright's Pixel 7 profile: 412x839, touch, mobile user agent): the
...                 folded header menu, getting around with it, and layouts that fit narrow screens.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/header.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/services.resource
Resource            ../../resources/pages/contact.resource

Suite Setup         Open Phone Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Variables ***
# width/height pairs: a small phone, the Pixel 7 and a portrait tablet.
@{NARROW_VIEWPORTS}     360x740    412x839    768x1024


*** Test Cases ***
Phone header folds the menus into a menu button that opens and closes
    [Documentation]    On a phone the menus fold into one button; it opens a menu with every top-level item and Escape closes it.
    [Tags]    TC-0021    mobile    smoke    regression
    Open Home Page
    Wait For Elements State    ${MAIN_NAV}    hidden
    Wait For Elements State    ${MENU_BUTTON}    visible
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Open menu
    Mobile Menu Should Be Closed
    Open Mobile Menu
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Close menu
    FOR    ${row}    IN    @{MOBILE_MENU_ROWS}
        Wait For Elements State    ${MOBILE_MENU} >> :is(a, button):has-text("${row}")    visible
    END
    Keyboard Key    press    Escape
    Mobile Menu Should Be Closed

Mobile menu choice closes the menu and lands on that section
    [Documentation]    Tapping "Working session" in the phone menu closes the menu and scrolls to the contact section.
    [Tags]    TC-0022    mobile    regression
    Open Home Page
    Open Mobile Menu
    Click    ${MOBILE_MENU} >> a:has-text("Working session")
    Mobile Menu Should Be Closed
    Url Should Be Section    contact
    Element Should Be In Viewport    ${CONTACT_HEADING}

Choosing a service in the mobile menu shows that service
    [Documentation]    "What we engineer" expands to the nine services; tapping Cloud FinOps lands on the Cloud FinOps service.
    [Tags]    TC-0023    mobile    regression
    Open Home Page
    Open Mobile Menu
    ${region}=    Expand Mobile Menu Section    What we engineer
    ${links}=    Get Texts    ${region} >> a
    Lists Should Be Equal    ${links}    ${SERVICES}
    Click    ${region} >> a:has-text("Cloud FinOps")
    Mobile Menu Should Be Closed
    Url Should Be Section    service-cloud-finops
    Element Should Be In Viewport    ${SERVICES_SECTION} >> text="Cloud FinOps" >> visible=true

Home page fits phone and tablet widths without sideways scrolling
    [Documentation]    At 360, 412 and 768 pixels wide the home page is never wider than the screen.
    [Tags]    TC-0024    mobile    regression
    FOR    ${size}    IN    @{NARROW_VIEWPORTS}
        ${width}    ${height}=    Split String    ${size}    x
        Set Viewport Size    ${width}    ${height}
        Open Home Page
        ${overflow}=    Evaluate JavaScript    ${None}
        ...    () => document.documentElement.scrollWidth - document.documentElement.clientWidth
        Should Be True    ${overflow} <= 0    At ${size} the page is ${overflow}px wider than the screen
    END
