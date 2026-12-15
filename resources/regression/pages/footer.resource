*** Settings ***
Documentation       The site footer (components/layout/Footer.tsx): closing line, email and LinkedIn, the link
...                 columns, the legal bar and "Back to top". The footer draws its service links twice (a wide
...                 layout and a phone disclosure); keywords here read only what is visible.
Resource            ../common.resource


*** Variables ***
${FOOTER}               css=footer
${FOOTER_NAV}           css=nav[aria-label="Footer"]
${BACK_TO_TOP}          css=footer a[href="#top"]
${COOKIE_SETTINGS}      css=footer button:has-text("Cookie settings")


*** Keywords ***
Footer Link Texts
    [Documentation]    Visible text of every link in the footer's link columns, in order.
    ${texts}=    Get Visible Texts    ${FOOTER_NAV} a
    RETURN    ${texts}

Footer Link Hrefs
    [Documentation]    The href of every visible link in the footer's link columns, in order.
    ${hrefs}=    Evaluate JavaScript    ${FOOTER_NAV} a
    ...    (links) => links.filter((a) => a.getClientRects().length > 0).map((a) => a.getAttribute('href'))
    ...    all_elements=True
    RETURN    ${hrefs}

Footer Should Be Shown
    Wait For Elements State    ${FOOTER}    attached
    Get Element Count    ${FOOTER_NAV}    >=    1
