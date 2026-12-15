*** Settings ***
Documentation       UI: the page's layout, headings, images and assets, plus the reduced-motion state.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           ui    readonly    category-ui


*** Test Cases ***
DHINEX-UI-008 Hero shows the headline and the supporting statement
    [Documentation]    Opening screen content.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the hero.
    ...    Expected: The H1 and an H2 statement are visible, plus the buttons "Book a working session" and "See services".
    [Tags]    DHINEX-UI-008    F-06    feature-hero    priority-high
    Open Home Page
    Hero Headline Should Be Shown
    Wait For Elements State    css=#top h2    visible
    Wait For Elements State    ${HERO_BOOK_CTA}    visible
    Wait For Elements State    ${HERO_SERVICES_CTA}    visible

DHINEX-UI-009 Sections appear in the intended order
    [Documentation]    Section order.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Read section positions.
    ...    Expected: Their top edges increase in the order top, deliver, services, products, about, contact.
    [Tags]    DHINEX-UI-009    F-01    feature-home    priority-medium
    Open Home Page
    Scroll Page Through
    ${tops}=    Evaluate JavaScript    ${None}
    ...    () => ['top', 'deliver', 'services', 'products', 'about', 'contact'].map((id) => Math.round(document.getElementById(id).getBoundingClientRect().top + window.scrollY))
    ${sorted}=    Evaluate    sorted($tops)
    Should Be Equal    ${tops}    ${sorted}    Section tops are out of order: ${tops}

DHINEX-UI-010 No image on the home page is broken
    [Documentation]    Images load.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Check every <img>.
    ...    Expected: Every non-SVG image has finished loading with a width above 0; every image has an address.
    [Tags]    DHINEX-UI-010    F-23    feature-assets    priority-high
    Open Home Page
    Scroll Page Through
    ${broken}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.images).filter((img) => !img.currentSrc || (img.complete && img.naturalWidth === 0 && !img.currentSrc.endsWith('.svg'))).map((img) => img.currentSrc || img.outerHTML.slice(0, 80))
    Should Be Empty    ${broken}    Broken images: ${broken}

DHINEX-UI-011 Brand wordmark files are served
    [Documentation]    Logo assets answer.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Request the image addresses used by the header and the footer.
    ...    Expected: Each answers HTTP 200.
    [Tags]    DHINEX-UI-011    F-23    feature-assets    priority-medium
    Open Home Page
    ${srcs}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(new Set(Array.from(document.querySelectorAll('header img, footer img')).map((img) => new URL(img.getAttribute('src'), location.href).pathname)))
    Should Not Be Empty    ${srcs}
    FOR    ${src}    IN    @{srcs}
        Fetch Path Should Answer    ${src}
    END

DHINEX-UI-012 The page declares an icon and the icon file is served
    [Documentation]    Favicon.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read <link rel="icon">. 3. Request each icon address.
    ...    Expected: At least one icon is declared and every declared icon answers HTTP 200.
    [Tags]    DHINEX-UI-012    F-23    feature-assets    priority-low
    Open Home Page
    ${icons}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('link[rel~="icon"]')).map((l) => new URL(l.getAttribute('href'), location.href).pathname + new URL(l.getAttribute('href'), location.href).search)
    Should Not Be Empty    ${icons}    No <link rel="icon"> is declared.
    FOR    ${icon}    IN    @{icons}
        Fetch Path Should Answer    ${icon}
    END

DHINEX-UI-013 Every section heading is visible and not empty
    [Documentation]    Section headings render.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Read the H2 headings.
    ...    Expected: At least five visible H2 headings, none empty.
    [Tags]    DHINEX-UI-013    F-01    feature-home    priority-medium
    Open Home Page
    Scroll Page Through
    ${texts}=    Get Visible Texts    css=main h2
    ${count}=    Get Length    ${texts}
    Should Be True    ${count} >= 5    Only ${count} visible H2 headings: ${texts}
    FOR    ${text}    IN    @{texts}
        Should Not Be Empty    ${text}
    END

DHINEX-UI-014 Contact section shows its heading, the steps and the form
    [Documentation]    Contact block content.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Go to the contact section.
    ...    Expected: An H2 mentioning "working session", the text "What happens next" and the form are visible.
    [Tags]    DHINEX-UI-014    F-11    feature-contact    priority-medium
    Open Home Page
    Go To Contact Form
    Get Text    css=#contact h2    contains    working session
    Get Text    ${CONTACT_SECTION}    contains    What happens next
    Wait For Elements State    ${CONTACT_FORM}    visible

DHINEX-UI-015 Reduced motion: hero content is visible without animation
    [Documentation]    A visitor who asked for reduced motion still sees the content.
    ...    Preconditions: Browser context with prefers-reduced-motion: reduce.
    ...    Steps: 1. Open the home page in that context. 2. Read the hero and the contact section.
    ...    Expected: The H1 is visible; the contact form can be reached and is visible.
    [Tags]    DHINEX-UI-015    F-26    feature-motion    priority-low
    Open Fresh Page With Reduced Motion
    Open Home Page
    Hero Headline Should Be Shown
    Go To Contact Form
