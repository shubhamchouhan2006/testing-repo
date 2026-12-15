*** Settings ***
Documentation       The home page: the opening screen (hero), the analytics consent banner and the site footer.
...                 The home page is one long page; the other areas (services, about, contact) have their own
...                 page objects.
Resource            ../common.resource


*** Variables ***
${HERO}                 id=top
${HERO_HEADLINE}        Where complexity meets clarity.
${HERO_BOOK_CTA}        css=#top a:has-text("Book a working session")
${HERO_SERVICES_CTA}    css=#top a:has-text("See services")
${CONSENT_BANNER}       css=[role="region"][aria-label="Analytics consent"]
${SITE_FOOTER}          css=footer:has(nav[aria-label="Footer"])
${FOOTER_NAV}           css=nav[aria-label="Footer"]


*** Keywords ***
Open Home Page
    ${status}=    Open Site Page    /
    Should Be Equal As Integers    ${status}    200    The home page answered HTTP ${status}

Hero Headline Should Be Shown
    ${headline}=    Get Element By Role    heading    level=1    name=${HERO_HEADLINE}    exact=True
    Wait For Elements State    ${headline}    visible

Analytics Should Be Off
    [Documentation]    No Google Analytics code is loaded or requested by the page.
    ${state}=    Evaluate JavaScript    ${None}
    ...    () => ({
    ...    gtag: typeof window.gtag,
    ...    requests: performance.getEntriesByType('resource').map((entry) => entry.name).filter((name) => name.includes('googletagmanager') || name.includes('google-analytics'))
    ...    })
    Should Be Equal    ${state}[gtag]    undefined    Analytics code is loaded on the page
    Should Be Empty    ${state}[requests]    Analytics requests were made: ${state}[requests]

Open First Visit Page
    [Documentation]    A context with no stored answers, as a first-time visitor sees the site.
    New Context    viewport=${DESKTOP_VIEWPORT}
    New Page

Close First Visit Page
    Close Context    CURRENT
    Switch Context    ${SITE_CONTEXT}
