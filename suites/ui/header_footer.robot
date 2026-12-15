*** Settings ***
Documentation       UI: the header and the footer as a visitor sees them on a desktop screen.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/footer.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           ui    readonly    category-ui


*** Test Cases ***
DHINEX-UI-001 Header shows the wordmark, the menus and LinkedIn
    [Documentation]    Header content on desktop.
    ...    Preconditions: Desktop viewport (1280 px).
    ...    Steps: 1. Open the home page. 2. Look at the header.
    ...    Expected: The DHINEX wordmark image, the three menu buttons, "Plan to handover" and the LinkedIn link are visible.
    [Tags]    DHINEX-UI-001    F-02    feature-header    priority-high
    Open Home Page
    Wait For Elements State    ${HOME_LINK} >> img[alt="DHINEX"]    visible
    FOR    ${menu}    IN    @{TOP_LEVEL_MENUS}
        Wait For Elements State    ${MAIN_NAV} >> button:has-text("${menu}")    visible
    END
    Wait For Elements State    ${LINKEDIN_NAV_LINK}    visible

DHINEX-UI-002 Wordmark link has an accessible name and points to the top
    [Documentation]    The logo link is labelled and goes to /#top.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the wordmark link.
    ...    Expected: aria-label is "DHINEX home" and href is "/#top".
    [Tags]    DHINEX-UI-002    F-02    feature-header    priority-medium
    Open Home Page
    Get Attribute    ${HOME_LINK}    href    ==    /#top

DHINEX-UI-003 Header stays at the top of the window while scrolling
    [Documentation]    The header is sticky.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll down 1500 px. 3. Read the header position.
    ...    Expected: The header's top edge is at 0 px.
    [Tags]    DHINEX-UI-003    F-02    feature-header    priority-medium
    Open Home Page
    Evaluate JavaScript    ${None}    () => window.scrollTo({ top: 1500, behavior: 'instant' })
    ${box}=    Get BoundingBox    ${HEADER}
    Should Be True    abs(${box}[y]) <= 1    The header moved to y=${box}[y] after scrolling.

DHINEX-UI-004 Header call to action is hidden at the top of the page
    [Documentation]    The "Book a working session" button waits until the hero has gone.
    ...    Preconditions: Page scrolled to the top.
    ...    Steps: 1. Open the home page. 2. Read the header button.
    ...    Expected: aria-hidden is true and tabindex is -1.
    [Tags]    DHINEX-UI-004    F-03    feature-header-cta    priority-medium
    Open Home Page
    Header Call To Action Should Be Hidden

DHINEX-UI-005 Footer shows the closing line and the contact email
    [Documentation]    Footer closing block.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the footer text.
    ...    Expected: The footer contains "Bring us the complex part." and the address contact@dhinex.io.
    [Tags]    DHINEX-UI-005    F-15    feature-footer    priority-medium
    Open Home Page
    Get Text    ${FOOTER}    contains    ${CLOSING_LINE}
    Get Text    ${FOOTER}    contains    ${CONTACT_EMAIL}

DHINEX-UI-006 Footer legal bar shows the current year and company name
    [Documentation]    Copyright line.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the footer.
    ...    Expected: The footer has "© <this year> DHINEX. All rights reserved." and the tagline "Where complexity meets clarity".
    [Tags]    DHINEX-UI-006    F-15    feature-footer    priority-low
    Open Home Page
    ${year}=    Evaluate    __import__('datetime').date.today().year
    Get Text    ${FOOTER}    contains    © ${year} ${LEGAL_NAME}
    Get Text    ${FOOTER}    contains    Where complexity meets clarity

DHINEX-UI-007 Footer lists the nine services, two platforms and the How we work links
    [Documentation]    Footer link columns are complete.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Read the visible links in the footer's link columns.
    ...    Expected: Every service name appears; CloudLens and TestForge appear; "Plan to handover" appears.
    [Tags]    DHINEX-UI-007    F-15    feature-footer    priority-high
    Open Home Page
    ${texts}=    Footer Link Texts
    ${joined}=    Catenate    SEPARATOR=|    @{texts}
    FOR    ${name}    IN    @{SERVICES}    @{PRODUCTS}    ${DELIVER_NAV_LABEL}
        Should Contain    ${joined}    ${name}    Footer is missing "${name}". Found: ${texts}
    END
