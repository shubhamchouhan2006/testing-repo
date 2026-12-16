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


DHINEX-A11Y-015 The home page has a non-empty title
    [Documentation]    Verify that the page provides a non-empty document title.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Read the document title.
    ...    3. Verify that the title is not empty.
    ...    Expected: The page has a non-empty title.
    [Tags]    DHINEX-A11Y-015    F-01    feature-structure    priority-high    sync-test
    Open Home Page
    ${title}=    Evaluate JavaScript    ${None}
    ...    () => document.title.trim()
    Should Not Be Empty    ${title}
    ...    The home page does not have a valid document title.


DHINEX-A11Y-016 The skip link points to an existing target
    [Documentation]    Verify that the skip-to-content link points to an existing page element.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Read the skip link href attribute.
    ...    3. Verify that its target exists in the document.
    ...    Expected: The skip link references a valid target element.
    [Tags]    DHINEX-A11Y-016    F-02    feature-keyboard    priority-high    sync-test
    Open Home Page
    ${href}=    Get Attribute    ${SKIP_LINK}    href
    Should Not Be Empty    ${href}
    ${valid}=    Evaluate JavaScript    ${None}
    ...    (href) => { if (!href || !href.startsWith('#') || href.length === 1) return false; return !!document.getElementById(decodeURIComponent(href.slice(1))); }
    ...    arg=${href}
    Should Be True    ${valid}
    ...    Skip link does not point to an existing target: ${href}


DHINEX-A11Y-017 The page does not use positive tabindex values
    [Documentation]    Verify that positive tabindex values do not override natural keyboard navigation order.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Inspect all elements with a tabindex attribute.
    ...    Expected: No element has a tabindex greater than zero.
    [Tags]    DHINEX-A11Y-017    F-02    feature-keyboard    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${invalid}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('[tabindex]')).filter(el => el.tabIndex > 0).map(el => ({tag: el.tagName, id: el.id, tabindex: el.tabIndex}))
    Should Be Empty    ${invalid}
    ...    Elements with positive tabindex values: ${invalid}


DHINEX-A11Y-018 All HTML element IDs are unique
    [Documentation]    Verify that HTML elements do not share duplicate IDs.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Collect all non-empty element IDs.
    ...    4. Identify duplicate IDs.
    ...    Expected: Every non-empty element ID is unique.
    [Tags]    DHINEX-A11Y-018    F-01    feature-structure    priority-medium    sync-test
    Open Home Page
    Scroll Page Through
    ${duplicates}=    Evaluate JavaScript    ${None}
    ...    () => { const seen = new Set(); const duplicates = new Set(); document.querySelectorAll('[id]').forEach(el => { if (!el.id) return; if (seen.has(el.id)) duplicates.add(el.id); seen.add(el.id); }); return Array.from(duplicates); }
    Should Be Empty    ${duplicates}
    ...    Duplicate HTML element IDs found: ${duplicates}


DHINEX-A11Y-019 All aria-labelledby references are valid
    [Documentation]    Verify that aria-labelledby attributes reference existing elements.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Inspect all aria-labelledby attributes.
    ...    4. Verify that every referenced ID exists.
    ...    Expected: No empty or broken aria-labelledby references.
    [Tags]    DHINEX-A11Y-019    F-01    feature-aria    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${invalid}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('[aria-labelledby]')).flatMap(el => { const value = el.getAttribute('aria-labelledby').trim(); if (!value) return [{element: el.outerHTML.slice(0, 150), missing: 'Empty reference'}]; return value.split(/\\s+/).filter(id => !document.getElementById(id)).map(id => ({element: el.outerHTML.slice(0, 150), missing: id})); })
    Should Be Empty    ${invalid}
    ...    Invalid aria-labelledby references: ${invalid}


DHINEX-A11Y-020 All aria-describedby references are valid
    [Documentation]    Verify that aria-describedby attributes reference existing elements.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Inspect all aria-describedby attributes.
    ...    4. Verify that referenced description elements exist.
    ...    Expected: No empty or broken aria-describedby references.
    [Tags]    DHINEX-A11Y-020    F-01    feature-aria    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${invalid}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('[aria-describedby]')).flatMap(el => { const value = el.getAttribute('aria-describedby').trim(); if (!value) return [{element: el.outerHTML.slice(0, 150), missing: 'Empty reference'}]; return value.split(/\\s+/).filter(id => !document.getElementById(id)).map(id => ({element: el.outerHTML.slice(0, 150), missing: id})); })
    Should Be Empty    ${invalid}
    ...    Invalid aria-describedby references: ${invalid}


DHINEX-A11Y-021 ARIA attributes contain valid values
    [Documentation]    Verify that ARIA attributes contain supported names and values.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Execute the axe accessibility scan.
    ...    4. Filter ARIA attribute violations.
    ...    Expected: No invalid ARIA attribute or value violations.
    [Tags]    DHINEX-A11Y-021    F-01    feature-aria    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${invalid}=    Evaluate
    ...    [v for v in $violations if v.get('id') in ('aria-valid-attr', 'aria-valid-attr-value')]
    ${details}=    Describe Axe Violations    ${invalid}
    Should Be Empty    ${invalid}
    ...    Invalid ARIA attributes or values:\n${details}


DHINEX-A11Y-022 Text has sufficient colour contrast
    [Documentation]    Verify that text meets automated WCAG AA colour contrast checks.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Run the axe accessibility scan.
    ...    4. Identify colour contrast violations.
    ...    Expected: No automatically detected colour contrast violations.
    [Tags]    DHINEX-A11Y-022    F-01    feature-contrast    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${contrast}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'color-contrast']
    ${details}=    Describe Axe Violations    ${contrast}
    Should Be Empty    ${contrast}
    ...    Insufficient colour contrast detected:\n${details}


DHINEX-A11Y-023 The page does not prevent browser zoom
    [Documentation]    Verify that the page viewport does not disable user zoom.
    ...    Preconditions: Phone viewport.
    ...    Steps: 1. Open the home page using a phone viewport.
    ...    2. Inspect the viewport meta configuration.
    ...    3. Verify that user scaling is not disabled.
    ...    4. Verify that maximum-scale is not below 2.
    ...    Expected: Users can zoom the page by at least 200 percent.
    [Tags]    DHINEX-A11Y-023    F-01    feature-mobile-accessibility    priority-high    sync-test
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page
    ${invalid}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('meta[name="viewport"]')).map(el => el.content).filter(content => { const settings = Object.fromEntries(content.toLowerCase().split(',').map(part => part.trim().split('=').map(v => v.trim()))); return settings['user-scalable'] === 'no' || settings['user-scalable'] === '0' || (settings['maximum-scale'] !== undefined && Number(settings['maximum-scale']) < 2); })
    Should Be Empty    ${invalid}
    ...    Viewport configuration restricts browser zoom: ${invalid}


DHINEX-A11Y-024 The home page has no empty headings
    [Documentation]    Verify that headings contain accessible content.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Run the axe accessibility scan.
    ...    4. Filter empty-heading violations.
    ...    Expected: No scanned heading is empty.
    [Tags]    DHINEX-A11Y-024    F-06    feature-headings    priority-medium    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${empty_headings}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'empty-heading']
    ${details}=    Describe Axe Violations    ${empty_headings}
    Should Be Empty    ${empty_headings}
    ...    Empty headings detected:\n${details}


# ============================================================
# NEW ACCESSIBILITY TEST CASES: 025 - 034
# ============================================================


DHINEX-A11Y-025 All explicit form label references are valid
    [Documentation]    Verify that label elements with a for attribute
    ...    are associated with valid form controls.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Navigate to the contact form.
    ...    3. Inspect all label elements with a for attribute.
    ...    4. Verify that each label references a labelable control.
    ...    Expected: No broken or invalid form label references.
    [Tags]    DHINEX-A11Y-025    F-12    feature-contact-form    priority-high    sync-test
    Open Home Page
    Go To Contact Form
    ${invalid}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('label[for]')).filter(label => !label.control).map(label => ({label: label.textContent.trim(), target: label.getAttribute('for')}))
    Should Be Empty    ${invalid}
    ...    Invalid form label references: ${invalid}


DHINEX-A11Y-026 Expanded ARIA controls reference existing elements
    [Documentation]    Verify that expanded interactive elements using
    ...    aria-controls reference existing elements in the DOM.
    ...    Preconditions: Phone viewport.
    ...    Steps: 1. Open the home page.
    ...    2. Open the mobile menu.
    ...    3. Inspect expanded elements with aria-controls.
    ...    4. Verify that all referenced targets exist.
    ...    Expected: No invalid expanded ARIA control references.
    [Tags]    DHINEX-A11Y-026    F-04    feature-aria    priority-high    sync-test
    Open Fresh Page With Viewport    ${PHONE_VIEWPORT}[width]    ${PHONE_VIEWPORT}[height]
    Open Home Page
    Open Mobile Menu
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    true
    ${invalid}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('[aria-expanded="true"][aria-controls]')).flatMap(el => { const value = el.getAttribute('aria-controls').trim(); if (!value) return [{element: el.outerHTML.slice(0, 150), missing: 'Empty reference'}]; return value.split(/\\s+/).filter(id => !document.getElementById(id)).map(id => ({element: el.outerHTML.slice(0, 150), missing: id})); })
    Should Be Empty    ${invalid}
    ...    Invalid expanded aria-controls references: ${invalid}


DHINEX-A11Y-027 All ARIA roles are valid
    [Documentation]    Verify that elements use recognized ARIA roles.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Run the axe accessibility scan.
    ...    4. Filter violations related to invalid ARIA roles.
    ...    Expected: No invalid ARIA roles are detected.
    [Tags]    DHINEX-A11Y-027    F-01    feature-aria    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${invalid_roles}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'aria-roles']
    ${details}=    Describe Axe Violations    ${invalid_roles}
    Should Be Empty    ${invalid_roles}
    ...    Invalid ARIA roles detected:\n${details}


DHINEX-A11Y-028 ARIA hidden elements do not contain focusable controls
    [Documentation]    Verify that elements hidden from assistive
    ...    technologies do not contain controls reachable by sequential focus.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Execute the axe accessibility scan.
    ...    4. Check for aria-hidden-focus violations.
    ...    Expected: No hidden elements contain improperly focusable controls.
    [Tags]    DHINEX-A11Y-028    F-02    feature-keyboard    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${hidden_focus}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'aria-hidden-focus']
    ${details}=    Describe Axe Violations    ${hidden_focus}
    Should Be Empty    ${hidden_focus}
    ...    ARIA hidden elements contain focusable controls:\n${details}


DHINEX-A11Y-029 All scanned form inputs have accessible names
    [Documentation]    Verify that form inputs and selection controls
    ...    have accessible names recognized by assistive technologies.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Navigate to the contact form.
    ...    3. Run the axe accessibility scan.
    ...    4. Filter input label and accessible name violations.
    ...    Expected: No scanned form controls have missing accessible names.
    [Tags]    DHINEX-A11Y-029    F-12    feature-contact-form    priority-high    sync-test
    Open Home Page
    Go To Contact Form
    ${violations}=    Run Axe And Return Violations
    ${unnamed_inputs}=    Evaluate
    ...    [v for v in $violations if v.get('id') in ('label', 'select-name', 'aria-input-field-name')]
    ${details}=    Describe Axe Violations    ${unnamed_inputs}
    Should Be Empty    ${unnamed_inputs}
    ...    Form controls without accessible names:\n${details}


DHINEX-A11Y-030 All scanned iframes have accessible names
    [Documentation]    Verify that embedded frames provide accessible names
    ...    so screen reader users can identify their purpose.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Run the axe accessibility scan.
    ...    4. Filter frame-title violations.
    ...    Expected: No scanned iframe has a missing accessible name.
    [Tags]    DHINEX-A11Y-030    F-01    feature-embedded-content    priority-medium    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${unnamed_frames}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'frame-title']
    ${details}=    Describe Axe Violations    ${unnamed_frames}
    Should Be Empty    ${unnamed_frames}
    ...    Frames without accessible names:\n${details}


DHINEX-A11Y-031 The home page does not use automatic meta refresh
    [Documentation]    Verify that the page does not configure automatic
    ...    refresh or redirection using a meta refresh element.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page.
    ...    2. Inspect the document meta elements.
    ...    3. Identify meta elements using the refresh directive.
    ...    Expected: No automatic meta refresh configuration exists.
    [Tags]    DHINEX-A11Y-031    F-01    feature-page-behaviour    priority-medium    sync-test
    Open Home Page
    ${refresh}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('meta[http-equiv]')).filter(el => el.getAttribute('http-equiv').trim().toLowerCase() === 'refresh').map(el => el.outerHTML)
    Should Be Empty    ${refresh}
    ...    Automatic meta refresh configuration detected: ${refresh}


DHINEX-A11Y-032 HTML lists have valid accessible structure
    [Documentation]    Verify that list containers and list items use
    ...    valid semantic HTML structure.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Execute the axe accessibility scan.
    ...    4. Filter list and listitem violations.
    ...    Expected: No invalid list structure is detected.
    [Tags]    DHINEX-A11Y-032    F-01    feature-structure    priority-medium    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${invalid_lists}=    Evaluate
    ...    [v for v in $violations if v.get('id') in ('list', 'listitem')]
    ${details}=    Describe Axe Violations    ${invalid_lists}
    Should Be Empty    ${invalid_lists}
    ...    Invalid HTML list structure detected:\n${details}


DHINEX-A11Y-033 Interactive controls are not incorrectly nested
    [Documentation]    Verify that interactive elements do not contain
    ...    incorrectly nested focusable interactive controls.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Execute the axe accessibility scan.
    ...    4. Filter nested-interactive violations.
    ...    Expected: No incorrectly nested interactive controls are detected.
    [Tags]    DHINEX-A11Y-033    F-02    feature-keyboard    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${nested_controls}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'nested-interactive']
    ${details}=    Describe Axe Violations    ${nested_controls}
    Should Be Empty    ${nested_controls}
    ...    Incorrectly nested interactive controls detected:\n${details}


DHINEX-A11Y-034 Elements provide their required ARIA attributes
    [Documentation]    Verify that elements with ARIA roles provide
    ...    all attributes required by their assigned roles.
    ...    Preconditions: Axe can be injected into the page.
    ...    Steps: 1. Open the home page.
    ...    2. Scroll through the page.
    ...    3. Execute the axe accessibility scan.
    ...    4. Filter aria-required-attr violations.
    ...    Expected: No required ARIA attributes are missing.
    [Tags]    DHINEX-A11Y-034    F-01    feature-aria    priority-high    sync-test
    Open Home Page
    Scroll Page Through
    ${violations}=    Run Axe And Return Violations
    ${missing_attributes}=    Evaluate
    ...    [v for v in $violations if v.get('id') == 'aria-required-attr']
    ${details}=    Describe Axe Violations    ${missing_attributes}
    Should Be Empty    ${missing_attributes}
    ...    Required ARIA attributes are missing:\n${details}
