*** Settings ***
Documentation       The site header: wordmark, desktop menus (components/layout/nav/DesktopNav.tsx), phone menu
...                 (nav/MobileMenu.tsx) and the "Book a working session" button that appears after the opening
...                 screen. Selectors use landmarks and ARIA relationships, not styling classes.
Resource            ../common.resource


*** Variables ***
${HEADER}               css=header
${MAIN_NAV}             css=nav[aria-label="Main"]
${HOME_LINK}            css=header a[aria-label="DHINEX home"]
${LINKEDIN_NAV_LINK}    css=nav[aria-label="Main"] a[aria-label="DHINEX on LinkedIn"]
# Hidden (aria-hidden, tabindex -1, transparent) until the page is scrolled past 60% of a screen.
${HEADER_CTA}           css=header a[href$="#contact"]:has-text("Book")
${MENU_BUTTON}          css=header button[aria-controls="site-menu"]
${MOBILE_MENU}          id=site-menu
${SKIP_LINK}            css=header a[href="#main"]


*** Keywords ***
Nav Menu Button
    [Documentation]    The desktop menu button with this label, e.g. "What we engineer".
    [Arguments]    ${label}
    RETURN    ${MAIN_NAV} >> button:has-text("${label}")

Open Nav Menu
    [Documentation]    Opens a desktop menu by click and returns its panel (found through aria-controls).
    [Arguments]    ${label}
    ${button}=    Nav Menu Button    ${label}
    Click    ${button}
    Get Attribute    ${button}    aria-expanded    ==    true
    ${panel_id}=    Get Attribute    ${button}    aria-controls
    Wait For Elements State    id=${panel_id}    visible
    RETURN    id=${panel_id}

Choose Nav Menu Item
    [Documentation]    Opens a desktop menu and follows one of its links, by visible text.
    [Arguments]    ${menu}    ${item}
    ${panel}=    Open Nav Menu    ${menu}
    Click    ${panel} >> a:has-text("${item}")

Open Mobile Menu
    Click    ${MENU_BUTTON}
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    true
    Wait For Elements State    ${MOBILE_MENU}    visible

Mobile Menu Should Be Closed
    Wait For Elements State    ${MOBILE_MENU}    hidden
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    false

Expand Mobile Menu Section
    [Documentation]    Opens one accordion section of the phone menu and returns its region.
    [Arguments]    ${label}
    ${button}=    Set Variable    ${MOBILE_MENU} >> button:has-text("${label}")
    Click    ${button}
    Get Attribute    ${button}    aria-expanded    ==    true
    ${region_id}=    Get Attribute    ${button}    aria-controls
    Wait For Elements State    id=${region_id}    visible
    RETURN    id=${region_id}

Header Call To Action Should Be Hidden
    [Documentation]    At the top of the page the button is out of the tab order and hidden from assistive technology.
    Get Attribute    ${HEADER_CTA}    aria-hidden    ==    true
    Get Attribute    ${HEADER_CTA}    tabindex    ==    -1

Header Call To Action Should Be Shown
    Wait For Function    () => { const link = document.querySelector('header a[href$="#contact"]'); return !!link && link.getAttribute('aria-hidden') !== 'true' && getComputedStyle(link).opacity === '1'; }
    ...    message=The header call to action never appeared after scrolling past the hero.
