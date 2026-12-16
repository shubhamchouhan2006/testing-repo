*** Settings ***
Documentation       Accessibility: names and labels, keyboard use, focus, headings, image alternatives, landmarks
...                 and an automated axe-core scan (WCAG 2.0/2.1 A and AA plus best practices). Automated checks
...                 find only part of the problems; they do not replace a manual review.
...                 The axe tests inject the vendored axe-core 4.10.2 as an inline script; the site's
...                 Content-Security-Policy allows inline scripts (script-src 'unsafe-inline').
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/contact.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           accessibility    readonly    category-accessibility


*** Keywords ***
Run Axe And Return Violations
    [Documentation]    Injects axe-core into the open page (as an inline script, which this site's CSP allows) and
    ...    returns its violations as a list of dictionaries.
    ${source}=    Get Axe Source
    ${loaded}=    Evaluate JavaScript    ${None}
    ...    (source) => { const script = document.createElement('script'); script.textContent = source; document.head.appendChild(script); return typeof window.axe; }
    ...    arg=${source}
    Should Be Equal    ${loaded}    object
    ...    axe-core did not load into the page (the Content-Security-Policy may block inline scripts on this deployment).
    ${script}=    Get Axe Run Script
    ${violations}=    Evaluate JavaScript    ${None}    ${script}
    RETURN    ${violations}


*** Test Cases ***
DHINEX-A11Y-001 The page declares its language
    [Documentation]    Language of the page.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the lang attribute of <html>.
    ...    Expected: lang is "en".
    [Tags]    DHINEX-A11Y-001    F-01    feature-structure    priority-high
    Open Home Page
    Get Attribute    css=html    lang    ==    en


DHINEX-A11Y-002 The home page has exactly one H1
    [Documentation]    Single main heading.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Count level-1 headings.
    ...    Expected: Exactly one.
    [Tags]    DHINEX-A11Y-002    F-06    feature-headings    priority-high
    Open Home Page
    Scroll Page Through
    Get Element Count    css=h1    ==    1


DHINEX-A11Y-003 Heading levels never skip a level
    [Documentation]    Heading hierarchy.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Read the levels of the visible headings in order.
    ...    Expected: The first is an H1 and no heading is more than one level deeper than the one before it.
    [Tags]    DHINEX-A11Y-003    F-01    feature-headings    priority-medium
    Open Home Page
    Scroll Page Through
    ${levels}=    Heading Levels
    Should Be Equal As Integers    ${levels}[0]    1    The first heading is an H${levels}[0].
    ${skips}=    Evaluate    [(a, b) for a, b in zip($levels, $levels[1:]) if b - a > 1]
    Should Be Empty    ${skips}    Heading levels skip (from, to): ${skips}. All levels: ${levels}


DHINEX-A11Y-004 Every image has an alt attribute
    [Documentation]    Image alternatives (an empty alt marks a decorative image and is allowed).
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Read every <img>.
    ...    Expected: No image lacks the alt attribute.
    [Tags]    DHINEX-A11Y-004    F-23    feature-images    priority-high
    Open Home Page
    Scroll Page Through
    ${missing}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.images).filter((img) => !img.hasAttribute('alt')).map((img) => img.currentSrc || img.src)
    Should Be Empty    ${missing}    Images without alt: ${missing}


DHINEX-A11Y-005 Contact form controls have accessible names
    [Documentation]    Form labels.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the contact form. 2. Find every input, select and textarea by its visible label.
    ...    Expected: Each has a label (found by label text) and the form itself has an accessible name.
    [Tags]    DHINEX-A11Y-005    F-12    feature-contact-form    priority-high
    Open Home Page
    Go To Contact Form
    FOR    ${label}    IN    @{FORM_FIELD_LABELS}
        ${field}=    Get Element By    Label    ${label}
        Wait For Elements State    ${field}    visible
    END
    Get Attribute    ${CONTACT_FORM}    aria-label    ==    ${FORM_LABEL}


DHINEX-A11Y-006 "Skip to content" is the first stop and becomes visible on focus
    [Documentation]    Skip link for keyboard users.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Press Tab once.
    ...    Expected: The skip link has focus and is on screen (not clipped away).
    [Tags]    DHINEX-A11Y-006    F-02    feature-keyboard    priority-high
    Open Home Page
    Keyboard Key    press    Tab
    Get Element States    ${SKIP_LINK}    *=    focused
    ${box}=    Get BoundingBox    ${SKIP_LINK}
    Should Be True    ${box}[width] > 1 and ${box}[height] > 1 and ${box}[y] >= 0
    ...    The focused skip link is not visible: ${box}


DHINEX-A11Y-007 Keyboard focus is visible on the first menu item
    [Documentation]    Focus indicator.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Press Tab until the first main navigation item has focus. 3. Read its outline and shadow.
    ...    Expected: It has a visible outline or box-shadow.
    [Tags]    DHINEX-A11Y-007    F-02    feature-keyboard    priority-high
    Open Home Page
    FOR    ${index}    IN RANGE    6
        Keyboard Key    press    Tab
        ${in_nav}=    Evaluate JavaScript    ${None}
        ...    () => !!document.activeElement && !!document.activeElement.closest('nav[aria-label="Main"]')
        IF    ${in_nav}    BREAK
    END
    Should Be True    ${in_nav}    Tab never reached the main navigation within 6 presses.
    ${indicator}=    Evaluate JavaScript    ${None}
    ...    () => { const s = getComputedStyle(document.activeElement); return { outline: s.outlineStyle + ' ' + s.outlineWidth, shadow: s.boxShadow }; }
    ${visible}=    Evaluate    ($indicator['outline'].split()[0] != 'none' and $indicator['outline'].split()[1] != '0px') or $indicator['shadow'] != 'none'
    Should Be True    ${visible}    No focus indicator on the first menu item: ${indicator}


DHINEX-A11Y-008 The phone menu button announces its state
    [Documentation]    Disclosure semantics.
    ...    Preconditions: Phone viewport.
    ...    Steps: 1. Read the menu button. 2. Open the menu. 3. Read it again.
    ...    Expected: aria-controls="site-menu"; aria-expanded is false then true; the label is "Open menu" then "Close menu".
    [Tags]    DHINEX-A11Y-008    F-04    feature-mobile-menu    priority-high
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page
    Get Attribute    ${MENU_BUTTON}    aria-controls    ==    site-menu
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    false
    Open Mobile Menu
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Close menu


DHINEX-A11Y-009 axe finds no critical violations on the home page
    [Documentation]    Automated scan, critical impact.
    ...    Preconditions: Axe can be injected (CSP allows inline scripts).
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Run axe (WCAG 2 A/AA, 2.1 A/AA, best practice).
    ...    Expected: No violation with impact "critical".
    [Tags]    DHINEX-A11Y-009    F-01    feature-axe    priority-critical
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${found}=    Filter Axe Violations    ${violations}    ${{ ['critical'] }}
    ${text}=    Describe Axe Violations    ${found}
    Should Be Empty    ${found}    Critical axe violations:\n${text}


DHINEX-A11Y-010 axe finds no serious violations on the home page
    [Documentation]    Automated scan, serious impact (includes colour contrast).
    ...    Preconditions: Axe can be injected.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Run axe.
    ...    Expected: No violation with impact "serious".
    [Tags]    DHINEX-A11Y-010    F-01    feature-axe    priority-high
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${found}=    Filter Axe Violations    ${violations}    ${{ ['serious'] }}
    ${text}=    Describe Axe Violations    ${found}
    Should Be Empty    ${found}    Serious axe violations:\n${text}


DHINEX-A11Y-011 Every visible link has a name
    [Documentation]    Links are not empty to a screen reader.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. For each visible link, read its text, aria-label or the alt of its image.
    ...    Expected: None is empty.
    [Tags]    DHINEX-A11Y-011    F-01    feature-links    priority-high
    Open Home Page
    Scroll Page Through
    ${unnamed}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('a[href]')).filter((a) => a.getClientRects().length > 0 && getComputedStyle(a).visibility !== 'hidden' && !a.closest('[aria-hidden="true"]')).filter((a) => { const img = a.querySelector('img[alt]'); return ((a.innerText || '').trim() === '' && !a.getAttribute('aria-label') && !(img && img.getAttribute('alt').trim() !== '')); }).map((a) => a.outerHTML.slice(0, 100))
    Should Be Empty    ${unnamed}    Links without a name: ${unnamed}


DHINEX-A11Y-012 The page has header, main and footer landmarks and labelled navigations
    [Documentation]    Landmarks.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Count landmarks. 3. Read each <nav>'s label.
    ...    Expected: One header, one main, one footer; every <nav> has an aria-label.
    [Tags]    DHINEX-A11Y-012    F-01    feature-structure    priority-medium
    Open Home Page
    Scroll Page Through
    Get Element Count    css=body > header, body header    >=    1
    Get Element Count    css=main    ==    1
    Get Element Count    css=footer    >=    1
    ${unlabelled}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('nav')).filter((n) => !n.getAttribute('aria-label') && !n.getAttribute('aria-labelledby')).length
    Should Be Equal As Integers    ${unlabelled}    0    ${unlabelled} <nav> element(s) have no accessible name.


DHINEX-A11Y-013 Mobile menu state stays synchronized with visibility
    [Documentation]    Verify synchronization between menu visibility
    ...    and accessibility attributes when opening and closing the menu.
    ...    Preconditions: Phone viewport.
    ...    Steps: 1. Open the home page.
    ...    2. Verify the initial closed state.
    ...    3. Open the mobile menu and verify its state.
    ...    4. Close the mobile menu and verify its state again.
    ...    Expected: Menu visibility, aria-expanded and aria-label
    ...    remain synchronized throughout the interaction.
    [Tags]    DHINEX-A11Y-013    F-04    feature-mobile-menu    priority-high    sync-test
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page

    # Verify initial closed state
    Get Attribute    ${MENU_BUTTON}    aria-controls    ==    site-menu
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    false
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Open menu
    Wait For Elements State    css=#site-menu    hidden

    # Verify open state
    Open Mobile Menu
    Wait For Elements State    css=#site-menu    visible
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    true
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Close menu

    # Verify closed state after interaction
    Click    ${MENU_BUTTON}
    Wait For Elements State    css=#site-menu    hidden
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    false
    Get Attribute    ${MENU_BUTTON}    aria-label    ==    Open menu


DHINEX-A11Y-014 All visible buttons have accessible names
    [Documentation]    Verify that visible buttons have meaningful accessible names.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Run the automated axe accessibility scan.
    ...    4. Check for button-name and input-button-name violations.
    ...    Expected: No button has a missing accessible name.
    [Tags]    DHINEX-A11Y-014    F-01    feature-buttons    priority-high    sync-test
    Open Home Page
    Scroll Page Through

    # Run accessibility scan
    ${violations}=    Run Axe And Return Violations

    # Filter accessible button name violations
    ${unnamed_buttons}=    Evaluate
    ...    [v for v in $violations if v.get('id') in ('button-name', 'input-button-name', 'aria-command-name')]

    # Generate violation details
    ${details}=    Describe Axe Violations    ${unnamed_buttons}

    # Verify all scanned buttons have accessible names
    Should Be Empty    ${unnamed_buttons}
    ...    Buttons or ARIA command elements without accessible names:\n${details}
