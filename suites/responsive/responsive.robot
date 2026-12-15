*** Settings ***
Documentation       Responsive: the page at eight window sizes (phone, tablet, laptop, desktop). Checks for sideways
...                 scrolling, that the headline shows, that the right navigation is used and that touch targets
...                 and form fields are usable on phones.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Tags           responsive    readonly    category-responsive    feature-layout


*** Keywords ***
Home Should Fit Window At
    [Documentation]    Opens the home page at the size, scrolls through it and checks it is not wider than the window.
    [Arguments]    ${width}    ${height}
    Open Fresh Page With Viewport    ${width}    ${height}
    Open Home Page
    Hero Headline Should Be Shown
    Scroll Page Through
    Page Should Have No Horizontal Scroll


*** Test Cases ***
DHINEX-RESP-001 No sideways scroll at 320 x 568 (small phone)
    [Documentation]    Narrowest supported phone.
    ...    Preconditions: Viewport 320 x 568.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare page width and window width.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-001    F-01    priority-high
    Home Should Fit Window At    320    568

DHINEX-RESP-002 No sideways scroll at 375 x 812 (phone)
    [Documentation]    Common phone.
    ...    Preconditions: Viewport 375 x 812.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-002    F-01    priority-high
    Home Should Fit Window At    375    812

DHINEX-RESP-003 No sideways scroll at 430 x 932 (large phone)
    [Documentation]    Large phone.
    ...    Preconditions: Viewport 430 x 932.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-003    F-01    priority-high
    Home Should Fit Window At    430    932

DHINEX-RESP-004 No sideways scroll at 768 x 1024 (tablet)
    [Documentation]    Tablet portrait.
    ...    Preconditions: Viewport 768 x 1024.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-004    F-01    priority-high
    Home Should Fit Window At    768    1024

DHINEX-RESP-005 No sideways scroll at 1024 x 768 (tablet landscape)
    [Documentation]    Tablet landscape (the desktop menu starts here).
    ...    Preconditions: Viewport 1024 x 768.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-005    F-01    priority-high
    Home Should Fit Window At    1024    768

DHINEX-RESP-006 No sideways scroll at 1366 x 768 (laptop)
    [Documentation]    Laptop.
    ...    Preconditions: Viewport 1366 x 768.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-006    F-01    priority-high
    Home Should Fit Window At    1366    768

DHINEX-RESP-007 No sideways scroll at 1440 x 900 (desktop)
    [Documentation]    Desktop.
    ...    Preconditions: Viewport 1440 x 900.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-007    F-01    priority-high
    Home Should Fit Window At    1440    900

DHINEX-RESP-008 No sideways scroll at 1920 x 1080 (full HD)
    [Documentation]    Large desktop.
    ...    Preconditions: Viewport 1920 x 1080.
    ...    Steps: 1. Open the home page. 2. Scroll through it. 3. Compare widths.
    ...    Expected: The headline shows and the page is not wider than the window.
    [Tags]    DHINEX-RESP-008    F-01    priority-high
    Home Should Fit Window At    1920    1080

DHINEX-RESP-009 A phone shows the menu button and hides the desktop menus
    [Documentation]    Navigation mode on a phone.
    ...    Preconditions: Viewport 375 x 812.
    ...    Steps: 1. Open the home page. 2. Look at the header.
    ...    Expected: The menu button is visible; the "Main" desktop navigation is not.
    [Tags]    DHINEX-RESP-009    F-04    priority-high
    Open Fresh Page With Viewport    375    812
    Open Home Page
    Wait For Elements State    ${MENU_BUTTON}    visible
    Wait For Elements State    ${MAIN_NAV}    hidden

DHINEX-RESP-010 A laptop shows the desktop menus and hides the menu button
    [Documentation]    Navigation mode on a laptop.
    ...    Preconditions: Viewport 1366 x 768.
    ...    Steps: 1. Open the home page. 2. Look at the header.
    ...    Expected: The "Main" navigation is visible; the menu button is not.
    [Tags]    DHINEX-RESP-010    F-02    priority-high
    Open Fresh Page With Viewport    1366    768
    Open Home Page
    Wait For Elements State    ${MAIN_NAV}    visible
    Wait For Elements State    ${MENU_BUTTON}    hidden

DHINEX-RESP-011 The menu button is at least 44 x 44 px on a phone
    [Documentation]    Touch target size.
    ...    Preconditions: Viewport 375 x 812.
    ...    Steps: 1. Open the home page. 2. Measure the menu button.
    ...    Expected: Width and height are 44 px or more.
    [Tags]    DHINEX-RESP-011    F-04    priority-medium
    Open Fresh Page With Viewport    375    812
    Open Home Page
    ${box}=    Get BoundingBox    ${MENU_BUTTON}
    Should Be True    ${box}[width] >= 44 and ${box}[height] >= 44
    ...    The menu button is only ${box}[width] x ${box}[height] px.

DHINEX-RESP-012 Form fields use 16 px text on a phone so iOS does not zoom
    [Documentation]    Phone form usability.
    ...    Preconditions: Viewport 375 x 812.
    ...    Steps: 1. Go to the contact form. 2. Read the font size of the email field.
    ...    Expected: 16 px or larger.
    [Tags]    DHINEX-RESP-012    F-12    priority-medium
    Open Fresh Page With Viewport    375    812
    Open Home Page
    Go To Contact Form
    ${size}=    Get Style    ${FIELD_EMAIL}    font-size
    ${pixels}=    Evaluate    float($size.replace('px', ''))
    Should Be True    ${pixels} >= 16    The email field text is ${size}.

DHINEX-RESP-013 Contact form fields fit inside a 320 px window
    [Documentation]    Narrowest layout of the form.
    ...    Preconditions: Viewport 320 x 568.
    ...    Steps: 1. Go to the contact form. 2. Measure each field.
    ...    Expected: Every field starts at 0 px or more and ends inside the window width.
    [Tags]    DHINEX-RESP-013    F-12    priority-medium
    Open Fresh Page With Viewport    320    568
    Open Home Page
    Go To Contact Form
    FOR    ${field}    IN    ${FIELD_NAME}    ${FIELD_EMAIL}    ${FIELD_COMPANY}    ${FIELD_NOTE}    ${CONTACT_SUBMIT}
        ${box}=    Get BoundingBox    ${field}
        Should Be True    ${box}[x] >= 0 and ${box}[x] + ${box}[width] <= 320
        ...    ${field} sticks out of the window: x=${box}[x], width=${box}[width].
    END
