*** Settings ***
Documentation       Navigation: header menus, the phone menu, hero buttons, footer links, skip link and back to top.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/footer.resource
Resource            ../../resources/regression/pages/services.resource
Resource            ../../resources/regression/pages/products.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           navigation    readonly    category-navigation


*** Test Cases ***
DHINEX-NAV-001 "Plan to handover" scrolls to the delivery section
    [Documentation]    Plain header link.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Click "Plan to handover".
    ...    Expected: The address ends in #deliver and the delivery section is in view.
    [Tags]    DHINEX-NAV-001    F-02    feature-header    priority-high
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("${DELIVER_NAV_LABEL}")
    Url Should Be Section    deliver
    Element Should Be In Viewport    id=deliver

DHINEX-NAV-002 "What we engineer" menu shows the nine services in three groups
    [Documentation]    Services menu content.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Open "What we engineer". 3. Read the panel.
    ...    Expected: The panel lists all nine services and the group names "Build and modernise", "Secure and optimise", "Review and advise".
    [Tags]    DHINEX-NAV-002    F-02    feature-header    priority-high
    Open Home Page
    ${panel}=    Open Nav Menu    What we engineer
    FOR    ${name}    IN    @{SERVICES}    @{SERVICE_GROUPS}
        Get Text    ${panel}    contains    ${name}
    END

DHINEX-NAV-003 Choosing a service in the menu goes to that service
    [Documentation]    Menu deep link.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Open "What we engineer". 3. Click "Cloud FinOps".
    ...    Expected: The address ends in #service-cloud-finops.
    [Tags]    DHINEX-NAV-003    F-02    feature-header    priority-high
    Open Home Page
    Choose Nav Menu Item    What we engineer    Cloud FinOps
    Url Should Be Section    service-cloud-finops

DHINEX-NAV-004 "Our platforms" menu lists CloudLens and TestForge
    [Documentation]    Products menu content and target.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Open "Our platforms". 3. Click "TestForge".
    ...    Expected: The panel lists both products; the address ends in #products.
    [Tags]    DHINEX-NAV-004    F-02    feature-header    priority-high
    Open Home Page
    ${panel}=    Open Nav Menu    Our platforms
    FOR    ${name}    IN    @{PRODUCTS}
        Get Text    ${panel}    contains    ${name}
    END
    Click    ${panel} >> a:has-text("TestForge")
    Url Should Be Section    products

DHINEX-NAV-005 "How we work" menu lists Principles and Working session
    [Documentation]    Company menu content.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Open "How we work".
    ...    Expected: The panel offers "Principles" (/#about) and "Working session" (/#contact); "Field notes" (/blogs) appears only when the blog is on.
    [Tags]    DHINEX-NAV-005    F-02    feature-header    priority-high
    Open Home Page
    ${panel}=    Open Nav Menu    How we work
    Get Text    ${panel}    contains    Principles
    Get Text    ${panel}    contains    Working session
    IF    ${BLOG_EXPECTED}
        Get Text    ${panel}    contains    Field notes
    ELSE
        Get Text    ${panel}    not contains    Field notes
    END

DHINEX-NAV-006 Escape closes an open menu and keeps focus on its button
    [Documentation]    Keyboard exit from a desktop menu.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open "What we engineer". 2. Press Escape.
    ...    Expected: The menu closes (aria-expanded false) and focus is on the menu button.
    [Tags]    DHINEX-NAV-006    F-02    feature-header    priority-medium
    Open Home Page
    ${button}=    Nav Menu Button    What we engineer
    Open Nav Menu    What we engineer
    Keyboard Key    press    Escape
    Get Attribute    ${button}    aria-expanded    ==    false
    Get Element States    ${button}    *=    focused

DHINEX-NAV-007 The wordmark returns to the top of the page
    [Documentation]    Logo link from a scrolled position.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll to the contact section. 3. Click the wordmark.
    ...    Expected: Within a few seconds the page is back at the top (scroll position under 50 px).
    [Tags]    DHINEX-NAV-007    F-02    feature-header    priority-medium
    Open Home Page
    Scroll To Section    contact
    Click    ${HOME_LINK}
    Wait For Function    () => window.scrollY < 50    timeout=10s
    ...    message=The wordmark link did not bring the page back to the top.

DHINEX-NAV-008 Phone menu button opens and closes the menu
    [Documentation]    Phone menu toggle.
    ...    Preconditions: Phone viewport (390 x 844).
    ...    Steps: 1. Open the home page. 2. Tap the menu button. 3. Tap it again.
    ...    Expected: The menu opens (aria-expanded true) then closes (false); the label changes between "Open menu" and "Close menu".
    [Tags]    DHINEX-NAV-008    F-04    feature-mobile-menu    priority-high
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Open menu
    Open Mobile Menu
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Close menu
    Click    ${MENU_BUTTON}
    Mobile Menu Should Be Closed

DHINEX-NAV-009 Choosing "Working session" in the phone menu goes to the form and closes the menu
    [Documentation]    Phone menu navigation.
    ...    Preconditions: Phone viewport.
    ...    Steps: 1. Open the home page. 2. Open the menu. 3. Open "How we work". 4. Tap "Working session".
    ...    Expected: The address ends in #contact and the menu is closed.
    [Tags]    DHINEX-NAV-009    F-04    feature-mobile-menu    priority-high
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page
    Open Mobile Menu
    ${region}=    Expand Mobile Menu Section    How we work
    Click    ${region} >> a:has-text("Working session")
    Url Should Be Section    contact
    Mobile Menu Should Be Closed

DHINEX-NAV-010 Hero buttons go to the contact form and to the services
    [Documentation]    Hero calls to action.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Click "See services". 2. Go back to the top. 3. Click "Book a working session".
    ...    Expected: First #services, then #contact.
    [Tags]    DHINEX-NAV-010    F-06    feature-hero    priority-high
    Open Home Page
    Click    ${HERO_SERVICES_CTA}
    Url Should Be Section    services
    Evaluate JavaScript    ${None}    () => window.scrollTo({ top: 0, behavior: 'instant' })
    Click    ${HERO_BOOK_CTA}
    Url Should Be Section    contact

DHINEX-NAV-011 A footer service link goes to the matching service anchor
    [Documentation]    Footer deep link.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Click "Data Platforms" in the footer.
    ...    Expected: The address ends in #service-data-platforms.
    [Tags]    DHINEX-NAV-011    F-15    feature-footer    priority-medium
    Open Home Page
    Click    ${FOOTER_NAV} >> a:has-text("Data Platforms") >> visible=true
    Url Should Be Section    service-data-platforms

DHINEX-NAV-012 "Back to top" returns to the top
    [Documentation]    Footer back-to-top link.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll to the bottom. 3. Click "Back to top".
    ...    Expected: The address ends in #top and the page scrolls to the top.
    [Tags]    DHINEX-NAV-012    F-15    feature-footer    priority-medium
    Open Home Page
    Evaluate JavaScript    ${None}    () => window.scrollTo({ top: document.documentElement.scrollHeight, behavior: 'instant' })
    Click    ${BACK_TO_TOP}
    Url Should Be Section    top
    Wait For Function    () => window.scrollY < 50    timeout=10s    message="Back to top" did not reach the top.

DHINEX-NAV-013 "Skip to content" moves focus to the main content
    [Documentation]    Skip link works for keyboard users.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Press Tab once. 3. Press Enter.
    ...    Expected: The skip link is the first focused item; after Enter the address ends in #main.
    [Tags]    DHINEX-NAV-013    F-02    feature-header    priority-medium
    Open Home Page
    Keyboard Key    press    Tab
    Get Element States    ${SKIP_LINK}    *=    focused
    Keyboard Key    press    Enter
    Get Url    *=    \#main
