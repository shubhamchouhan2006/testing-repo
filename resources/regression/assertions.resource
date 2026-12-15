*** Settings ***
Documentation       Reusable checks with failure messages that say what was expected and what was found.
...                 Imported through common.resource.


*** Keywords ***
Element Should Be In Viewport
    [Documentation]    Waits until the element is laid out and at least partly inside the visible window.
    [Arguments]    ${selector}
    Wait For Function
    ...    (element) => { const box = element.getBoundingClientRect(); return box.height > 0 && box.top < window.innerHeight && box.bottom > 0; }
    ...    selector=${selector}
    ...    message=${selector} did not scroll into view.

Page Should Have No Horizontal Scroll
    [Documentation]    The page is not wider than the window (a 1 px rounding allowance).
    ${overflow}=    Evaluate JavaScript    ${None}
    ...    () => document.documentElement.scrollWidth - document.documentElement.clientWidth
    Should Be True    ${overflow} <= 1
    ...    The page scrolls sideways: it is ${overflow}px wider than the window.

Page Should Have No Script Errors
    [Documentation]    No uncaught exception and no console error since the page opened.
    ${errors}=    Get Page Errors    full=True
    Should Be Empty    ${errors}    Uncaught script errors: ${errors}
    ${log}=    Get Console Log    full=True
    ${console_errors}=    Evaluate    [entry for entry in $log if entry.get('type') == 'error']
    Should Be Empty    ${console_errors}    Console errors: ${console_errors}

Length Should Be Between
    [Arguments]    ${text}    ${minimum}    ${maximum}    ${what}
    ${length}=    Get Length    ${text}
    Should Be True    ${minimum} <= ${length} <= ${maximum}
    ...    ${what} is ${length} characters; expected ${minimum} to ${maximum}: "${text}"

Fetch Path Should Answer
    [Documentation]    GETs a path of the deployment under test (from inside the page, same origin) and checks the status.
    [Arguments]    ${path}    ${expected}=200
    ${response}=    Http    ${path}
    Should Be Equal As Integers    ${response}[status]    ${expected}
    ...    ${path} answered HTTP ${response}[status], expected ${expected}.
    RETURN    ${response}

Get Visible Texts
    [Documentation]    Visible text of every element the selector matches, trimmed, in page order. Hidden elements
    ...    (display:none, visibility:hidden, zero size) are left out.
    [Arguments]    ${selector}
    ${texts}=    Evaluate JavaScript    ${selector}
    ...    (elements) => elements.filter((el) => el.getClientRects().length > 0 && getComputedStyle(el).visibility !== 'hidden').map((el) => (el.innerText || '').trim())
    ...    all_elements=True
    RETURN    ${texts}

Skip Unless Env
    [Documentation]    Skips the test unless ENV_RESOLVED (env_name, or derived from BASE_URL) is one of the listed environments.
    [Arguments]    @{allowed}
    ${ok}=    Evaluate    $ENV_RESOLVED in $allowed
    Skip If    not ${ok}    Applies to ${allowed} only; this run targets '${ENV_RESOLVED}'.

Skip If Blog Is Not Expected
    Skip If    not ${BLOG_EXPECTED}    The blog is switched off on this deployment (blog_visible is false, or the deployment is production).

Skip If Blog Is Expected
    Skip If    ${BLOG_EXPECTED}    The blog is switched on on this deployment (blog_visible is true, or the deployment is not production).
