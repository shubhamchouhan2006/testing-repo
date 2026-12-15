*** Settings ***
Documentation       The home page: opening screen (hero, components/sections/Hero.tsx), the analytics consent
...                 banner (components/analytics/Analytics.tsx) and checks that apply to the page as a whole.
Resource            ../common.resource


*** Variables ***
${HERO}                 id=top
${HERO_BOOK_CTA}        css=#top a:has-text("Book a working session")
${HERO_SERVICES_CTA}    css=#top a:has-text("See services")
${CONSENT_BANNER}       css=[role="region"][aria-label="Analytics consent"]
${MAIN}                 css=main#main


*** Keywords ***
Hero Headline Should Be Shown
    ${headline}=    Get Element By Role    heading    level=1    name=${HERO_HEADLINE}    exact=True
    Wait For Elements State    ${headline}    visible

Home Section Ids
    [Documentation]    The ids of the sections inside the home page's <main>, in page order.
    ${ids}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('main section[id]')).map((section) => section.id)
    RETURN    ${ids}

Analytics Should Be Off
    [Documentation]    No Google Analytics code is loaded and none was requested.
    ${state}=    Evaluate JavaScript    ${None}
    ...    () => ({ gtag: typeof window.gtag, requests: performance.getEntriesByType('resource').map((entry) => entry.name).filter((name) => name.includes('googletagmanager') || name.includes('google-analytics')) })
    Should Be Equal    ${state}[gtag]    undefined    Analytics code is loaded on the page.
    Should Be Empty    ${state}[requests]    Analytics requests were made: ${state}[requests]

Heading Levels
    [Documentation]    Heading levels of the visible headings in page order, e.g. [1, 2, 2, 3].
    ${levels}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('h1, h2, h3, h4, h5, h6')).filter((h) => h.getClientRects().length > 0 && !h.closest('[aria-hidden="true"]')).map((h) => Number(h.tagName.slice(1)))
    RETURN    ${levels}
