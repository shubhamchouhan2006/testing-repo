*** Settings ***
Documentation       Browser and context life cycle. One browser per suite file, one fresh context (and page) per
...                 test, so tests never share a scroll position, an open menu, a half-filled form or stored answers.
...                 Imported through common.resource.


*** Keywords ***
Require Base Url
    [Documentation]    Stops the run with a clear message, before any browser is started, when ${BASE_URL} is empty,
    ...    missing or not an http(s) address. There is deliberately no default, so a run can never fall back to
    ...    production. TestForge sets BASE_URL from the environment's base URL.
    Should Not Be Empty    ${SITE_URL}
    ...    BASE_URL is not set. TestForge sets it from the environment's base URL; for a local run pass it, e.g. robot --variable BASE_URL:https://staging.example suites. It is never defaulted.
    Should Match Regexp    ${SITE_URL}    ^https?://[^/ ]+
    ...    BASE_URL must start with http:// or https:// (got '${BASE_URL}').
    ${known}=    Evaluate    $ENV_RESOLVED in ('staging', 'local', 'production')
    Should Be True    ${known}    env_name must be staging, local or production (got '${ENV_RESOLVED}').

Open Suite Browser
    [Documentation]    Suite setup: validates the configuration and starts the browser named by the browser setting.
    Require Base Url
    New Browser    ${browser}    headless=${headless}

Open Suite Browser For Draft Tests
    [Documentation]    Suite setup of the draft-building tests' own file (contact_form_drafts.robot). Skips the whole
    ...    suite, before Require Base Url, New Browser or any browser process starts, unless the allow_draft_tests
    ...    setting is true. The setting defaults to false, also when it is missing.
    Skip If    not ${DRAFT_TESTS_ENABLED}    Draft-building tests: set allow_draft_tests=true to enable this file. These tests compose a local email draft; nothing is sent.
    Open Suite Browser

Close Suite Browser
    [Documentation]    Suite teardown.
    Close Browser    ALL

Open Fresh Page
    [Documentation]    Test setup: a new desktop context and an empty page. On production the analytics question is
    ...    answered "denied" first (see Decline Analytics If Live), so no banner covers the page.
    New Context    viewport=${DESKTOP_VIEWPORT}
    Decline Analytics If Live
    New Page

Open Fresh Page For Draft Test
    [Documentation]    Test setup for the tests that make the contact form compose an email draft. They skip
    ...    themselves, before any browser context or page is opened, unless the allow_draft_tests setting is true.
    Skip If    not ${DRAFT_TESTS_ENABLED}    Draft-building test: set allow_draft_tests=true to enable it. It composes a local email draft; nothing is sent.
    Open Fresh Page

Open Fresh Page With Viewport
    [Documentation]    A new context at an exact size, e.g. the phone or tablet sizes.
    [Arguments]    ${width}    ${height}
    ${viewport}=    Evaluate    {'width': int($width), 'height': int($height)}
    New Context    viewport=${viewport}
    Decline Analytics If Live
    New Page

Open First Visit Page
    [Documentation]    A context with nothing stored, as a first-time visitor has it. Used only by the consent tests.
    New Context    viewport=${DESKTOP_VIEWPORT}
    New Page

Open Fresh Page With Reduced Motion
    [Documentation]    A context whose visitor asked their system for reduced motion (prefers-reduced-motion).
    New Context    viewport=${DESKTOP_VIEWPORT}    reducedMotion=reduce
    Decline Analytics If Live
    New Page

Decline Analytics If Live
    [Documentation]    The consent banner exists on the live hosts only. There the context stores the answer
    ...    "denied" (browser-local, nothing is sent anywhere), loading robots.txt because it is the cheapest page.
    ...    Off the live host this keyword does nothing.
    IF    '${ENV_RESOLVED}' != 'production'    RETURN
    New Page    ${SITE_URL}/robots.txt
    LocalStorage Set Item    ${CONSENT_KEY}    denied
    Close Page
