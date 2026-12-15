*** Settings ***
Documentation       Regression: the critical visitor journeys, end to end, plus guards that change in one place did
...                 not break an unrelated one. Read-only: nothing is sent and no draft is composed.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/footer.resource
Resource            ../../resources/regression/pages/services.resource
Resource            ../../resources/regression/pages/products.resource
Resource            ../../resources/regression/pages/deliver.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           regression    readonly    category-regression


*** Test Cases ***
DHINEX-REG-001 Journey: from the hero to the services
    [Documentation]    A visitor reads the hero and moves on to the services.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Click "See services". 3. Look at the family tabs.
    ...    Expected: The address ends in #services and the four service tabs are visible.
    [Tags]    DHINEX-REG-001    F-06    F-08    feature-journey    priority-critical
    Open Home Page
    Click    ${HERO_SERVICES_CTA}
    Url Should Be Section    services
    Wait For Elements State    ${SERVICE_PHASE_NAV}    visible

DHINEX-REG-002 Journey: from the menu to the TestForge product
    [Documentation]    A visitor picks a platform from the header.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open "Our platforms". 2. Click "TestForge". 3. Select TestForge in the switcher.
    ...    Expected: The products section is shown and TestForge is the current product.
    [Tags]    DHINEX-REG-002    F-02    F-09    feature-journey    priority-high
    Open Home Page
    Choose Nav Menu Item    Our platforms    TestForge
    Url Should Be Section    products
    Select Product    TestForge

DHINEX-REG-003 Journey: from the header to the delivery model and its next phase
    [Documentation]    A visitor follows "Plan to handover" and steps forward.
    ...    Preconditions: Desktop viewport. Next-phase button is source-derived.
    ...    Steps: 1. Click "Plan to handover". 2. Choose Plan. 3. Click Next.
    ...    Expected: The delivery section is in view and Build becomes the current phase.
    [Tags]    DHINEX-REG-003    F-02    F-07    feature-journey    priority-high    unverified-selector
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("${DELIVER_NAV_LABEL}")
    Element Should Be In Viewport    id=deliver
    Click    ${DELIVERY_NAV} >> button[aria-label^="Plan"]
    Click    ${DELIVERY_NEXT}
    Current Delivery Phase Should Be    Build

DHINEX-REG-004 Journey: from the hero to the contact form
    [Documentation]    The main call to action.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Click "Book a working session" in the hero.
    ...    Expected: The address ends in #contact and the form is visible.
    [Tags]    DHINEX-REG-004    F-06    F-12    feature-journey    priority-critical
    Open Home Page
    Click    ${HERO_BOOK_CTA}
    Url Should Be Section    contact
    Wait For Elements State    ${CONTACT_FORM}    visible

DHINEX-REG-005 Journey: from the footer to a service and back to the top
    [Documentation]    Footer navigation round trip.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Click "AI Engineering" in the footer. 2. Scroll down. 3. Click "Back to top".
    ...    Expected: First #service-ai-engineering, then back at the top (scroll under 50 px).
    [Tags]    DHINEX-REG-005    F-15    feature-journey    priority-medium
    Open Home Page
    Click    ${FOOTER_NAV} >> a:has-text("AI Engineering") >> visible=true
    Url Should Be Section    service-ai-engineering
    Evaluate JavaScript    ${None}    () => window.scrollTo({ top: document.documentElement.scrollHeight, behavior: 'instant' })
    Click    ${BACK_TO_TOP}
    Wait For Function    () => window.scrollY < 50    timeout=10s

DHINEX-REG-006 Journey on a phone: menu, Working session, closed menu
    [Documentation]    The phone path to the form.
    ...    Preconditions: Phone viewport.
    ...    Steps: 1. Open the menu. 2. Open "How we work". 3. Tap "Working session".
    ...    Expected: The form is visible and the menu is closed.
    [Tags]    DHINEX-REG-006    F-04    F-12    feature-journey    priority-high
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page
    Open Mobile Menu
    ${region}=    Expand Mobile Menu Section    How we work
    Click    ${region} >> a:has-text("Working session")
    Mobile Menu Should Be Closed
    Wait For Elements State    ${CONTACT_FORM}    visible

DHINEX-REG-007 Journey: the header button appears after the hero and leads to the form
    [Documentation]    The sticky call to action.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Scroll past the hero. 2. Click "Book a working session" in the header.
    ...    Expected: The button becomes available and the address ends in #contact.
    [Tags]    DHINEX-REG-007    F-03    feature-journey    priority-high
    Open Home Page
    Header Call To Action Should Be Hidden
    Scroll Past Hero
    Header Call To Action Should Be Shown
    Click    ${HEADER_CTA}
    Url Should Be Section    contact

DHINEX-REG-008 The not-found page still has the header and footer
    [Documentation]    Unrelated page keeps the shared layout.
    ...    Preconditions: None.
    ...    Steps: 1. Open an unknown address.
    ...    Expected: HTTP 404; header, "Back to home" link (to "/") and footer are present.
    [Tags]    DHINEX-REG-008    F-20    feature-404    priority-medium
    ${status}=    Open Site Page    /qa-regression-missing-page
    Should Be Equal As Integers    ${status}    404
    Wait For Elements State    ${HEADER}    visible
    Get Attribute    css=main a:has-text("Back to home")    href    ==    /
    Footer Should Be Shown

DHINEX-REG-009 Every in-page link points at a section that exists
    [Documentation]    No dead anchors.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Collect every #fragment link to the page itself. 4. Check an element has each id.
    ...    Expected: No link points at a missing id.
    [Tags]    DHINEX-REG-009    F-01    feature-links    priority-high
    Open Home Page
    Wait For Service Anchors
    ${missing}=    Evaluate JavaScript    ${None}
    ...    () => { const ids = new Set(); for (const link of document.querySelectorAll('a[href]')) { const url = new URL(link.getAttribute('href'), location.href); if (url.origin === location.origin && url.pathname === location.pathname && url.hash.length > 1) ids.add(decodeURIComponent(url.hash.slice(1))); } return Array.from(ids).filter((id) => document.getElementById(id) === null); }
    Should Be Empty    ${missing}    Links point at sections that do not exist: ${missing}

DHINEX-REG-010 Reloading the page empties the form
    [Documentation]    No data is kept between visits.
    ...    Preconditions: None.
    ...    Steps: 1. Type a name in the form. 2. Reload.
    ...    Expected: The Name field is empty afterwards.
    [Tags]    DHINEX-REG-010    F-12    feature-contact-form    priority-medium
    Open Home Page
    Go To Contact Form
    Fill Text    ${FIELD_NAME}    ${SAFE_TEST_NAME}
    Reload
    Wait Until Page Is Interactive
    Go To Contact Form
    Get Property    ${FIELD_NAME}    value    ==    ${EMPTY}
