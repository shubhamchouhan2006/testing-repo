*** Settings ***
Documentation       Functional: the About section, outbound links (LinkedIn, email) and the analytics consent banner.
...                 The consent tests only ever press "Decline". They never press "Accept", so no analytics data is sent.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/about.resource
Resource            ../../resources/regression/pages/footer.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           functional    readonly    category-functional


*** Test Cases ***
DHINEX-FUNC-018 About section is labelled "Who we are" and states what DHINEX is
    [Documentation]    About statement.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Go to the About section.
    ...    Expected: The section named "Who we are" contains "DHINEX is an engineering firm".
    [Tags]    DHINEX-FUNC-018    F-10    feature-about    priority-medium
    Open Home Page
    Go To About Section
    Get Text    ${ABOUT_SECTION}    contains    ${ABOUT_STATEMENT}

DHINEX-FUNC-019 About lists the three working principles
    [Documentation]    Principles.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the About section. 2. Read the principle titles.
    ...    Expected: Exactly "Golden paths instead of ticket queues", "AI-native delivery", "Handover on the plan".
    [Tags]    DHINEX-FUNC-019    F-10    feature-about    priority-medium
    Open Home Page
    Go To About Section
    ${texts}=    Get Visible Texts    ${PRINCIPLE_TITLES}
    Should Be Equal    ${texts}    ${PRINCIPLES}

DHINEX-FUNC-020 LinkedIn links open in a new tab safely
    [Documentation]    Outbound link safety.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read every LinkedIn link.
    ...    Expected: Each points to https://www.linkedin.com/company/dhinex with target="_blank" and rel containing noopener and noreferrer.
    [Tags]    DHINEX-FUNC-020    F-02    feature-links    priority-medium
    Open Home Page
    ${links}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('a[href*="linkedin.com"]')).map((a) => ({ href: a.href, target: a.target, rel: a.rel }))
    Should Not Be Empty    ${links}    No LinkedIn link was found.
    FOR    ${link}    IN    @{links}
        Should Be Equal    ${link}[href]    ${LINKEDIN_URL}
        Should Be Equal    ${link}[target]    _blank
        Should Contain    ${link}[rel]    noopener
        Should Contain    ${link}[rel]    noreferrer
    END

DHINEX-FUNC-021 Every email link goes to contact@dhinex.io
    [Documentation]    mailto links.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read every mailto: link.
    ...    Expected: At least one exists and each addresses contact@dhinex.io.
    [Tags]    DHINEX-FUNC-021    F-15    feature-links    priority-medium
    Open Home Page
    ${mail}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('a[href^="mailto:"]')).map((a) => a.getAttribute('href'))
    Should Not Be Empty    ${mail}
    FOR    ${href}    IN    @{mail}
        Should Start With    ${href}    mailto:${CONTACT_EMAIL}
    END

DHINEX-FUNC-022 First visit on the live site asks about analytics and Decline stores "denied"
    [Documentation]    Consent banner (live hosts only). Only Decline is pressed.
    ...    Preconditions: Production run (env_name=production, or a BASE_URL on dhinex.io); a context with nothing stored.
    ...    Steps: 1. Open the home page as a first-time visitor. 2. Read the banner. 3. Press Decline.
    ...    Expected: A region "Analytics consent" with Decline and Accept appears; after Decline the banner is gone, localStorage "dhinex-analytics-consent" is "denied" and no analytics code runs.
    [Tags]    DHINEX-FUNC-022    F-16    feature-consent    priority-high    env-live-only
    Skip Unless Env    production
    Open First Visit Page
    Open Home Page
    Wait For Elements State    ${CONSENT_BANNER}    visible    timeout=10s
    Get Element Count    ${CONSENT_BANNER} >> button    ==    2
    Click    ${CONSENT_BANNER} >> button:has-text("Decline")
    Wait For Elements State    ${CONSENT_BANNER}    detached
    LocalStorage Get Item    ${CONSENT_KEY}    ==    denied
    Analytics Should Be Off

DHINEX-FUNC-023 Off the live site there is no consent banner and no analytics
    [Documentation]    Analytics is live-host only (content/site.ts ANALYTICS_HOSTS).
    ...    Preconditions: Staging or local run.
    ...    Steps: 1. Open the home page as a first-time visitor. 2. Look for the banner and the footer's "Cookie settings".
    ...    Expected: Neither exists and no analytics code or request is present.
    [Tags]    DHINEX-FUNC-023    F-16    feature-consent    priority-medium    env-nonlive-only
    Skip Unless Env    staging    local
    Open First Visit Page
    Open Home Page
    Get Element Count    ${CONSENT_BANNER}    ==    0
    Get Element Count    ${COOKIE_SETTINGS}    ==    0
    Analytics Should Be Off
