*** Settings ***
Documentation       The site header: the desktop menus (components/layout/nav/DesktopNav.tsx), the phone menu
...                 (nav/MobileMenu.tsx) and the call to action that appears after the opening screen.
...                 Selectors use the landmarks and ARIA relationships the header exposes (nav labels,
...                 aria-controls, aria-expanded), not its styling classes.
Resource            ../common.resource


*** Variables ***
${MAIN_NAV}             css=nav[aria-label="Main"]
${LINKEDIN_NAV_LINK}    css=nav[aria-label="Main"] a[aria-label="DHINEX on LinkedIn"]
${HOME_LINK}            css=header a[aria-label="DHINEX home"]
# "Book a working session" in the bar ("Book a session" on phones); hidden on the opening screen.
${HEADER_CTA}           css=header a[href$="#contact"]:has-text("Book")
${MENU_BUTTON}          css=header button[aria-controls="site-menu"]
${MOBILE_MENU}          id=site-menu
@{TOP_LEVEL_MENUS}      What we engineer    Our platforms    How we work
@{MOBILE_MENU_ROWS}     What we engineer    Our platforms    Plan to handover    Principles    Working session
...                     LinkedIn


*** Keywords ***
Nav Menu Button
    [Documentation]    The desktop menu button with the given label.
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
    [Documentation]    Opens a desktop menu and follows one of its links.
    [Arguments]    ${menu}    ${item}
    ${panel}=    Open Nav Menu    ${menu}
    Click    ${panel} >> a:has-text("${item}")

Open Mobile Menu
    Click    ${MENU_BUTTON}
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    true
    Wait For Elements State    ${MOBILE_MENU}    visible

Expand Mobile Menu Section
    [Documentation]    Opens one accordion section of the phone menu and returns its region.
    [Arguments]    ${label}
    ${button}=    Set Variable    ${MOBILE_MENU} >> button:has-text("${label}")
    Click    ${button}
    Get Attribute    ${button}    aria-expanded    ==    true
    ${region_id}=    Get Attribute    ${button}    aria-controls
    Wait For Elements State    id=${region_id}    visible
    RETURN    id=${region_id}

Mobile Menu Should Be Closed
    Wait For Elements State    ${MOBILE_MENU}    hidden
    Get Attribute    ${MENU_BUTTON}    aria-expanded    ==    false
