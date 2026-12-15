*** Settings ***
Documentation       Smoke: the eight checks that say the site is up and basically right. Fast and read-only.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/footer.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           smoke    readonly    category-smoke


*** Test Cases ***
DHINEX-SMOKE-001 Home page answers HTTP 200
    [Documentation]    The deployment is reachable and serves the home page.
    ...    Preconditions: BASE_URL points at a reachable deployment.
    ...    Steps: 1. Open "/". 2. Read the HTTP status.
    ...    Expected: The status is 200.
    [Tags]    DHINEX-SMOKE-001    F-01    feature-home    priority-critical
    Open Home Page

DHINEX-SMOKE-002 Home shows the main headline
    [Documentation]    The hero's H1 is visible.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Find the level-1 heading.
    ...    Expected: A visible H1 reads "Where complexity meets clarity.".
    [Tags]    DHINEX-SMOKE-002    F-06    feature-hero    priority-critical
    Open Home Page
    Hero Headline Should Be Shown

DHINEX-SMOKE-003 Home renders all six main sections
    [Documentation]    The page has its six sections, in order.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through the page. 3. Read the section ids inside main.
    ...    Expected: The ids top, deliver, services, products, about, contact appear in that order (blog may sit before contact).
    [Tags]    DHINEX-SMOKE-003    F-01    feature-home    priority-critical
    Open Home Page
    Scroll Page Through
    ${ids}=    Home Section Ids
    ${expected}=    Evaluate    [i for i in $ids if i in $SECTION_IDS]
    Should Be Equal    ${expected}    ${SECTION_IDS}    Sections found: ${ids}

DHINEX-SMOKE-004 Main navigation offers the three menus and Plan to handover
    [Documentation]    The desktop header navigation is present.
    ...    Preconditions: Desktop viewport (1280 px).
    ...    Steps: 1. Open the home page. 2. Read the main navigation.
    ...    Expected: Buttons "What we engineer", "Our platforms", "How we work" and the link "Plan to handover" are visible.
    [Tags]    DHINEX-SMOKE-004    F-02    feature-header    priority-critical
    Open Home Page
    FOR    ${menu}    IN    @{TOP_LEVEL_MENUS}
        ${button}=    Nav Menu Button    ${menu}
        Wait For Elements State    ${button}    visible
    END
    Wait For Elements State    ${MAIN_NAV} >> a:has-text("${DELIVER_NAV_LABEL}")    visible

DHINEX-SMOKE-005 Footer is present with its link columns and contact email
    [Documentation]    The footer renders.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the footer.
    ...    Expected: The footer, its "Footer" navigation and a mailto link to contact@dhinex.io exist.
    [Tags]    DHINEX-SMOKE-005    F-15    feature-footer    priority-high
    Open Home Page
    Footer Should Be Shown
    Get Element Count    ${FOOTER} a[href="mailto:${CONTACT_EMAIL}"]    >=    1

DHINEX-SMOKE-006 Unknown address answers 404 with the not-found page
    [Documentation]    Fallback state works.
    ...    Preconditions: None.
    ...    Steps: 1. Open "/this-page-does-not-exist-qa". 2. Read status and heading.
    ...    Expected: HTTP 404 and a visible H1 "This page drifted out of orbit.".
    [Tags]    DHINEX-SMOKE-006    F-20    feature-404    priority-high
    ${status}=    Open Site Page    /this-page-does-not-exist-qa
    Should Be Equal As Integers    ${status}    404
    Get Text    css=h1    ==    This page drifted out of orbit.

DHINEX-SMOKE-007 robots.txt and sitemap.xml are available
    [Documentation]    Crawler files are served.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Request /robots.txt and /sitemap.xml.
    ...    Expected: Both answer HTTP 200.
    [Tags]    DHINEX-SMOKE-007    F-22    feature-seo    priority-high
    Open Home Page
    Fetch Path Should Answer    /robots.txt
    Fetch Path Should Answer    /sitemap.xml

DHINEX-SMOKE-008 Home loads without script errors
    [Documentation]    No uncaught exception and no console error on first load.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read page errors and console messages.
    ...    Expected: Both lists are empty.
    [Tags]    DHINEX-SMOKE-008    F-01    feature-home    priority-critical
    Open Home Page
    Page Should Have No Script Errors
