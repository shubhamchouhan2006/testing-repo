*** Settings ***
Documentation       Browser and console checks: script errors, failed requests, broken images, third-party calls
...                 and security headers. Request status comes from the browser's own resource timing
...                 (responseStatus), which Chromium reports; Firefox and WebKit report it as 0 or not at all, so the
...                 status-based checks are meaningful on Chromium only.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           browser    readonly    category-console


*** Test Cases ***
DHINEX-CONS-001 The home page logs no console errors
    [Documentation]    Console is clean after load and a scroll through the page.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Read page errors and console messages.
    ...    Expected: No uncaught error and no console message of type "error".
    [Tags]    DHINEX-CONS-001    F-01    feature-console    priority-high
    Open Home Page
    Scroll Page Through
    Page Should Have No Script Errors

DHINEX-CONS-002 No request on the home page fails with an error status
    [Documentation]    Failed resource requests.
    ...    Preconditions: Chromium (resource status is reported there).
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Read the status of every resource the page loaded.
    ...    Expected: None has status 400 or above.
    [Tags]    DHINEX-CONS-002    F-01    feature-requests    priority-high
    Skip If    '${browser}' != 'chromium'    Resource status is reported by Chromium only.
    Open Home Page
    Scroll Page Through
    ${failed}=    Evaluate JavaScript    ${None}
    ...    () => performance.getEntriesByType('resource').filter((r) => r.responseStatus >= 400).map((r) => r.responseStatus + ' ' + r.name)
    Should Be Empty    ${failed}    Failed requests: ${failed}

DHINEX-CONS-003 No image is broken on the home page or the not-found page
    [Documentation]    Broken images on two page types.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page and the not-found page. 2. Scroll through each. 3. Check every image.
    ...    Expected: Every non-SVG image has loaded.
    [Tags]    DHINEX-CONS-003    F-23    feature-images    priority-medium
    FOR    ${path}    IN    /    /qa-console-missing-page
        Open Site Page    ${path}
        Scroll Page Through
        ${broken}=    Evaluate JavaScript    ${None}
        ...    () => Array.from(document.images).filter((img) => !img.currentSrc || (img.complete && img.naturalWidth === 0 && !img.currentSrc.endsWith('.svg'))).map((img) => img.currentSrc)
        Should Be Empty    ${broken}    Broken images on ${path}: ${broken}
    END

DHINEX-CONS-004 Only the site's own host (and the staging gate's hosts) are contacted
    [Documentation]    No unexpected third-party calls, and no analytics before consent.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page as a first-time visitor (nothing accepted). 2. Scroll through. 3. List the hosts of all requests.
    ...    Expected: Only the site's own host. On staging the IP screen may also call api64.ipify.org and firestore.googleapis.com.
    [Tags]    DHINEX-CONS-004    F-16    feature-requests    priority-high
    Open First Visit Page
    Open Home Page
    Scroll Page Through
    ${hosts}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(new Set(performance.getEntriesByType('resource').map((r) => new URL(r.name).host).filter((h) => h !== location.host)))
    ${allowed}=    Evaluate    $STAGING_GATE_HOSTS if $ENV_RESOLVED == 'staging' else []
    ${unexpected}=    Evaluate    [h for h in $hosts if h not in $allowed]
    Should Be Empty    ${unexpected}    Unexpected third-party hosts: ${unexpected}

DHINEX-CONS-005 The blog index and the not-found page log no console errors
    [Documentation]    Console on other page types.
    ...    Preconditions: None.
    ...    Steps: 1. Open an unknown address. 2. When the blog is on, also open /blogs. 3. Read the console.
    ...    Expected: No uncaught error and no console error. (A 404 response itself is not a console error in the page.)
    [Tags]    DHINEX-CONS-005    F-20    feature-console    priority-medium
    Open Site Page    /qa-console-missing-page
    Page Should Have No Script Errors
    IF    ${BLOG_EXPECTED}
        Open Site Page    /blogs
        Page Should Have No Script Errors
    END

DHINEX-CONS-006 Every request uses HTTPS when the site is served over HTTPS
    [Documentation]    No mixed content.
    ...    Preconditions: The deployment under test is served over https.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. List the request addresses.
    ...    Expected: None starts with http://.
    [Tags]    DHINEX-CONS-006    F-24    feature-requests    priority-medium
    Skip If    not '${BASE_URL}'.startswith('https://')    This deployment is not served over https.
    Open Home Page
    Scroll Page Through
    ${insecure}=    Evaluate JavaScript    ${None}
    ...    () => performance.getEntriesByType('resource').map((r) => r.name).filter((name) => name.startsWith('http://'))
    Should Be Empty    ${insecure}    Insecure requests: ${insecure}

DHINEX-CONS-007 Security headers are sent with the home page
    [Documentation]    Response headers set in firebase.json.
    ...    Preconditions: Headers are applied by the hosting layer (Firebase); a plain local file server does not send them.
    ...    Steps: 1. Request "/". 2. Read the response headers.
    ...    Expected: X-Frame-Options DENY; X-Content-Type-Options nosniff; Strict-Transport-Security with max-age; Referrer-Policy strict-origin-when-cross-origin; a Content-Security-Policy containing frame-ancestors 'none' and object-src 'none'.
    [Tags]    DHINEX-CONS-007    F-24    feature-headers    priority-high
    Skip If    '${ENV_RESOLVED}' == 'local'    A local server does not apply the hosting headers.
    Open Home Page
    ${response}=    Http    /
    ${headers}=    Lowercase Keys    ${response}[headers]
    Should Be Equal    ${headers}[x-frame-options]    DENY
    Should Be Equal    ${headers}[x-content-type-options]    nosniff
    Should Contain    ${headers}[strict-transport-security]    max-age=
    Should Be Equal    ${headers}[referrer-policy]    strict-origin-when-cross-origin
    Should Contain    ${headers}[content-security-policy]    frame-ancestors 'none'
    Should Contain    ${headers}[content-security-policy]    object-src 'none'
