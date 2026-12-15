*** Settings ***
Documentation       Opening pages and moving around them. The site is static HTML that React hydrates, so every
...                 open waits for hydration before a test acts, and for the staging IP screen when it is on.
...                 Imported through common.resource.


*** Keywords ***
Open Site Page
    [Documentation]    Opens a path on the deployment under test, waits until the page is interactive and
    ...    returns the HTTP status. If the staging IP screen blocks this machine the test is SKIPPED with a
    ...    message starting "BLOCKED", never passed and never failed.
    [Arguments]    ${path}=/
    ${status}=    Go To    ${SITE_URL}${path}
    Wait For Staging Gate
    Wait Until Page Is Interactive
    RETURN    ${status}

Open Home Page
    [Documentation]    Opens the home page and checks it answered HTTP 200.
    ${status}=    Open Site Page    /
    Should Be Equal As Integers    ${status}    200    The home page answered HTTP ${status}, expected 200.

Wait For Staging Gate
    [Documentation]    Staging builds hide the page until an IP check (lib/ip-gate.ts) finishes. Waits for the
    ...    verdict. A blocked verdict means this machine is not on the allowlist: the test is skipped as BLOCKED.
    ...    This suite never tries to get around the screen or change the allowlist.
    ${gated}=    Evaluate JavaScript    ${None}    () => document.documentElement.hasAttribute('data-ip-gate')
    IF    ${gated}
        Wait For Function
        ...    () => document.documentElement.classList.contains('ip-gate-ok') || document.documentElement.classList.contains('ip-gate-blocked')
        ...    timeout=15s
        ...    message=The staging IP screen never gave a verdict.
        ${blocked}=    Evaluate JavaScript    ${None}    () => document.documentElement.classList.contains('ip-gate-blocked')
        IF    ${blocked}
            Skip    BLOCKED: the staging IP screen is not letting this machine in. Ask for the machine's public IP to be allowlisted by someone with staging access; the suite does not bypass it.
        END
    END

Wait Until Page Is Interactive
    [Documentation]    React must have attached itself to the header (every page has one) before a click does
    ...    anything.
    Wait For Function
    ...    () => { const header = document.querySelector('header'); return !!header && Object.keys(header).some((key) => key.startsWith('__reactProps')); }
    ...    message=The page never became interactive (React did not hydrate the header).

Scroll Page Through
    [Documentation]    Scrolls down the whole page in steps and back to the top. Sections such as the services
    ...    stage mount their content only when they come near, so tests that need every element call this first.
    Evaluate JavaScript    ${None}
    ...    async () => { const step = Math.max(300, Math.floor(window.innerHeight * 0.8)); for (let y = 0; y < document.documentElement.scrollHeight; y += step) { window.scrollTo({ top: y, behavior: 'instant' }); await new Promise((resolve) => setTimeout(resolve, 150)); } window.scrollTo({ top: 0, behavior: 'instant' }); await new Promise((resolve) => setTimeout(resolve, 300)); }

Scroll To Section
    [Documentation]    Jumps (no animation) to the section with this id.
    [Arguments]    ${id}
    Evaluate JavaScript    ${None}
    ...    (id) => document.getElementById(id).scrollIntoView({ behavior: 'instant', block: 'start' })
    ...    arg=${id}

Scroll Past Hero
    [Documentation]    Scrolls far enough that the header's "Book a working session" button appears (60% of a screen).
    Evaluate JavaScript    ${None}
    ...    () => window.scrollTo({ top: Math.ceil(window.innerHeight * 0.9), behavior: 'instant' })

Url Should Be Section
    [Documentation]    The address bar shows the home page with this fragment.
    [Arguments]    ${fragment}
    Get Url    ==    ${SITE_URL}/#${fragment}

Current Scroll Position
    ${y}=    Evaluate JavaScript    ${None}    () => Math.round(window.scrollY)
    RETURN    ${y}
