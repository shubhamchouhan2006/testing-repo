*** Settings ***
Documentation       Shared setup for the dhinex.io end-to-end suite.
...
...                 Every suite file opens one headless Chromium with its own context (desktop or phone), and every
...                 test gets a fresh page in that context, so tests never share a scroll position, an open menu or a
...                 half-filled form. Browser's default `run_on_failure` takes a screenshot when a keyword fails.
...
...                 Point the suite at another deployment with `--variable BASE_URL:https://staging.example`
...                 (no trailing slash).
Library             Browser    timeout=${BROWSER_TIMEOUT}    retry_assertions_for=${ASSERTION_RETRY}
Library             Collections
Library             String


*** Variables ***
# The deployment under test. Override from the command line or in TestForge; no trailing slash.
${BASE_URL}             https://dhinex.io
# The address the site declares as canonical. It stays https://dhinex.io on every deployment.
${CANONICAL_URL}        https://dhinex.io
${HEADLESS}             True
# How long a keyword waits for an element, a navigation or a page load.
${BROWSER_TIMEOUT}      20s
# How long a getter with an assertion (Get Text ==, Get Url ==, ...) keeps retrying before it fails.
${ASSERTION_RETRY}      5s
&{DESKTOP_VIEWPORT}     width=1280    height=800
# A Playwright device descriptor (viewport, touch, mobile user agent) for the phone suite.
${PHONE_DEVICE}         Pixel 7
# Where the site keeps a visitor's answer to its analytics question (components/analytics/Analytics.tsx).
${CONSENT_KEY}          dhinex-analytics-consent
${CONTACT_EMAIL}        contact@dhinex.io
${LINKEDIN_URL}         https://www.linkedin.com/company/dhinex
# Hosts where the site counts visits and asks for consent (content/site.ts ANALYTICS_HOSTS).
@{ANALYTICS_HOSTS}      https://dhinex.io    https://www.dhinex.io


*** Keywords ***
Open Site Browser
    [Documentation]    Suite setup for desktop suites: headless Chromium, a 1280x800 context, analytics declined.
    New Browser    chromium    headless=${HEADLESS}
    ${context}=    New Context    viewport=${DESKTOP_VIEWPORT}
    Set Suite Variable    ${SITE_CONTEXT}    ${context}
    Decline Analytics For This Context

Open Phone Browser
    [Documentation]    Suite setup for phone suites: headless Chromium emulating ${PHONE_DEVICE}, analytics declined.
    New Browser    chromium    headless=${HEADLESS}
    ${device}=    Get Device    ${PHONE_DEVICE}
    ${context}=    New Context    &{device}
    Set Suite Variable    ${SITE_CONTEXT}    ${context}
    Decline Analytics For This Context

Decline Analytics For This Context
    [Documentation]    Answers the site's analytics question with "Decline", as a visitor who prefers not to be
    ...    counted would. Test traffic then never reaches the site's analytics, and the consent banner never
    ...    covers the page. robots.txt is used because it is the cheapest page on the origin.
    New Page    ${BASE_URL}/robots.txt
    LocalStorage Set Item    ${CONSENT_KEY}    denied
    Close Page

Close Site Browser
    Close Browser    ALL

Open Fresh Page
    [Documentation]    Test setup: a new, empty page in the suite's context. Browser closes it when the test ends.
    Switch Context    ${SITE_CONTEXT}
    New Page

Open Site Page
    [Documentation]    Opens a path on the site under test, waits until it is interactive and returns the HTTP status.
    [Arguments]    ${path}
    ${status}=    Go To    ${BASE_URL}${path}
    Wait Until Page Is Interactive
    Wait Until Page Is Settled
    RETURN    ${status}

Wait Until Page Is Interactive
    [Documentation]    The site is static HTML that React hydrates. Clicks that land before hydration do nothing, so
    ...    wait until React has attached itself to the header (it does so on every page) before interacting.
    Wait For Function
    ...    () => { const header = document.querySelector('header'); return !!header && Object.keys(header).some((key) => key.startsWith('__reactProps')); }
    ...    message=The page never became interactive (React did not hydrate the header)

Wait Until Page Is Settled
    [Documentation]    Waits for the browser's first idle moment after hydration, the pause a visitor takes before
    ...    acting. A jump into the services section within the same moments can leave its stage blank
    ...    (a known, intermittent site defect; see README "Known issues"), so tests act at a visitor's pace.
    Evaluate JavaScript    ${None}
    ...    () => new Promise((resolve) => window.requestIdleCallback(() => resolve(true), { timeout: 5000 }))

Element Should Be In Viewport
    [Documentation]    Waits until the element is laid out and at least partly inside the visible window, which
    ...    is what a visitor sees after a link scrolls the page.
    [Arguments]    ${selector}
    Wait For Function
    ...    (element) => { const box = element.getBoundingClientRect(); return box.height > 0 && box.top < window.innerHeight && box.bottom > 0; }
    ...    selector=${selector}
    ...    message=${selector} did not scroll into view

Url Should Be Section
    [Documentation]    The address bar shows the home page with the given section fragment.
    [Arguments]    ${fragment}
    Get Url    ==    ${BASE_URL}/#${fragment}

Get Texts
    [Documentation]    Visible text of every element the selector matches, in page order.
    [Arguments]    ${selector}
    ${elements}=    Get Elements    ${selector}
    ${texts}=    Create List
    FOR    ${element}    IN    @{elements}
        ${text}=    Get Text    ${element}
        ${text}=    Strip String    ${text}
        Append To List    ${texts}    ${text}
    END
    RETURN    ${texts}

Get Attribute Of All
    [Documentation]    The given attribute of every element the selector matches, in page order.
    [Arguments]    ${selector}    ${attribute}
    ${values}=    Evaluate JavaScript    ${selector}
    ...    (elements, name) => elements.map((element) => element.getAttribute(name))
    ...    all_elements=True
    ...    arg=${attribute}
    RETURN    ${values}

Page Should Have No Script Errors
    [Documentation]    No uncaught exception and no console error since the page opened.
    ${errors}=    Get Page Errors    full=True
    Should Be Empty    ${errors}    Uncaught script errors: ${errors}
    ${log}=    Get Console Log    full=True
    ${console_errors}=    Evaluate    [entry for entry in $log if entry.get('type') == 'error']
    Should Be Empty    ${console_errors}    Console errors: ${console_errors}

Fetch From Site
    [Documentation]    GET a path on the site under test from inside the page (same origin) and return the response.
    [Arguments]    ${path}
    ${response}=    Http    ${path}
    RETURN    ${response}

Response Status Should Be
    [Arguments]    ${path}    ${expected}=200
    ${response}=    Fetch From Site    ${path}
    Should Be Equal As Integers    ${response.status}    ${expected}    ${path} answered HTTP ${response.status}
    RETURN    ${response}

Skip Unless Live Site
    [Documentation]    Some behaviour only exists on the live host (analytics). Skip it elsewhere.
    [Arguments]    ${reason}
    ${live}=    Evaluate    $BASE_URL in $ANALYTICS_HOSTS
    Skip If    not ${live}    ${reason}
