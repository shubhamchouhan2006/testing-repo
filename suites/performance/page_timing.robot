*** Settings ***
Documentation       Basic performance, measured inside the browser only: server response time, first and largest
...                 paint, layout shift, load time and page weight for one cold load of the home page.
...                 This is NOT load or stress testing. Limits are the web.dev "good" thresholds (config.py) and
...                 can be loosened with the perf_factor setting. A single run depends on the machine and network, so a
...                 failure is a reason to look, not a verdict.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           performance    readonly    category-performance    feature-timing


*** Keywords ***
Measure Home Page Load
    [Documentation]    Opens the home page cold and returns the vitals dictionary.
    Open Home Page
    ${script}=    Get Vitals Script
    ${vitals}=    Evaluate JavaScript    ${None}    ${script}
    Log    Vitals: ${vitals}
    RETURN    ${vitals}


*** Test Cases ***
DHINEX-PERF-001 The server answers quickly (time to first byte)
    [Documentation]    TTFB.
    ...    Preconditions: Cold context, no cache.
    ...    Steps: 1. Open the home page. 2. Read responseStart.
    ...    Expected: At most 800 ms (times perf_factor).
    [Tags]    DHINEX-PERF-001    F-01    priority-medium
    ${vitals}=    Measure Home Page Load
    Should Be True    ${vitals}[ttfb] <= ${PERF_TTFB_MS}    TTFB was ${vitals}[ttfb] ms; limit ${PERF_TTFB_MS} ms.

DHINEX-PERF-002 First contentful paint is quick
    [Documentation]    FCP.
    ...    Preconditions: Cold context.
    ...    Steps: 1. Open the home page. 2. Read the first-contentful-paint entry.
    ...    Expected: At most 1800 ms (times perf_factor).
    [Tags]    DHINEX-PERF-002    F-01    priority-medium
    ${vitals}=    Measure Home Page Load
    Should Not Be Equal    ${vitals}[fcp]    ${None}    The browser reported no first-contentful-paint.
    Should Be True    ${vitals}[fcp] <= ${PERF_FCP_MS}    FCP was ${vitals}[fcp] ms; limit ${PERF_FCP_MS} ms.

DHINEX-PERF-003 Largest contentful paint is quick
    [Documentation]    LCP (Chromium reports it).
    ...    Preconditions: Cold context; Chromium.
    ...    Steps: 1. Open the home page. 2. Read the largest-contentful-paint entry.
    ...    Expected: At most 2500 ms (times perf_factor).
    [Tags]    DHINEX-PERF-003    F-01    priority-medium
    Skip If    '${browser}' != 'chromium'    LCP is measured on Chromium only.
    ${vitals}=    Measure Home Page Load
    Should Not Be Equal    ${vitals}[lcp]    ${None}    The browser reported no largest-contentful-paint.
    Should Be True    ${vitals}[lcp] <= ${PERF_LCP_MS}    LCP was ${vitals}[lcp] ms; limit ${PERF_LCP_MS} ms.

DHINEX-PERF-004 The layout does not jump while loading (cumulative layout shift)
    [Documentation]    CLS.
    ...    Preconditions: Cold context; Chromium.
    ...    Steps: 1. Open the home page. 2. Sum the layout shifts.
    ...    Expected: At most 0.1.
    [Tags]    DHINEX-PERF-004    F-01    priority-medium
    Skip If    '${browser}' != 'chromium'    CLS is measured on Chromium only.
    ${vitals}=    Measure Home Page Load
    Should Be True    ${vitals}[cls] <= ${PERF_CLS}    CLS was ${vitals}[cls]; limit ${PERF_CLS}.

DHINEX-PERF-005 The page finishes loading in a reasonable time
    [Documentation]    Load event.
    ...    Preconditions: Cold context.
    ...    Steps: 1. Open the home page. 2. Read loadEventEnd.
    ...    Expected: At most 5000 ms (times perf_factor).
    [Tags]    DHINEX-PERF-005    F-01    priority-low
    ${vitals}=    Measure Home Page Load
    Should Be True    ${vitals}[load] <= ${PERF_LOAD_MS}    Load took ${vitals}[load] ms; limit ${PERF_LOAD_MS} ms.

DHINEX-PERF-006 The home page stays light (request count and transfer size)
    [Documentation]    Page weight.
    ...    Preconditions: Cold context.
    ...    Steps: 1. Open the home page. 2. Count resources and transferred kilobytes.
    ...    Expected: At most 80 resources and 1500 KB transferred.
    [Tags]    DHINEX-PERF-006    F-01    priority-low
    ${vitals}=    Measure Home Page Load
    Should Be True    ${vitals}[resources] <= ${PERF_MAX_RESOURCES}    ${vitals}[resources] resources; limit ${PERF_MAX_RESOURCES}.
    Should Be True    ${vitals}[transferKb] <= ${PERF_MAX_TRANSFER_KB}    ${vitals}[transferKb] KB transferred; limit ${PERF_MAX_TRANSFER_KB} KB.
