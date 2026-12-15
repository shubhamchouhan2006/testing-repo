*** Settings ***
Documentation       Functional: the delivery model ("Plan to handover"): phases, Previous/Next and situations.
...                 Phase state follows the scroll, so every check polls instead of sleeping.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/deliver.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           functional    readonly    category-functional    feature-delivery


*** Test Cases ***
DHINEX-FUNC-001 Delivery strip shows Plan, Build, Run and Handover
    [Documentation]    Phase buttons are present.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Go to the delivery section.
    ...    Expected: Four phase buttons are visible, starting with Plan, Build, Run and Handover.
    [Tags]    DHINEX-FUNC-001    F-07    priority-high
    Open Home Page
    Go To Delivery Section
    FOR    ${phase}    IN    @{DELIVERY_PHASES}
        Wait For Elements State    ${DELIVERY_NAV} >> button[aria-label^="${phase}"]    visible
    END

DHINEX-FUNC-002 Choosing a phase marks it as the current one
    [Documentation]    Phase buttons work.
    ...    Preconditions: None.
    ...    Steps: 1. Go to the delivery section. 2. Click "Build".
    ...    Expected: The Build button gets aria-current="step".
    [Tags]    DHINEX-FUNC-002    F-07    priority-high
    Open Home Page
    Go To Delivery Section
    Click    ${DELIVERY_NAV} >> button[aria-label^="Build"]
    Current Delivery Phase Should Be    Build

DHINEX-FUNC-003 Next moves from Plan to Build and Previous is off at Plan
    [Documentation]    Next/Previous at the first phase.
    ...    Preconditions: None. Source-derived selectors (Next/Previous phase buttons).
    ...    Steps: 1. Go to the delivery section. 2. Choose Plan. 3. Read Previous. 4. Click Next.
    ...    Expected: Previous is disabled at Plan; after Next, Build is current.
    [Tags]    DHINEX-FUNC-003    F-07    priority-medium    unverified-selector
    Open Home Page
    Go To Delivery Section
    Click    ${DELIVERY_NAV} >> button[aria-label^="Plan"]
    Current Delivery Phase Should Be    Plan
    Get Element States    ${DELIVERY_PREVIOUS}    *=    disabled
    Click    ${DELIVERY_NEXT}
    Current Delivery Phase Should Be    Build

DHINEX-FUNC-004 Previous moves back from Run to Build
    [Documentation]    Previous at a middle phase.
    ...    Preconditions: Source-derived selectors.
    ...    Steps: 1. Go to the delivery section. 2. Choose Run. 3. Click Previous.
    ...    Expected: Build becomes current.
    [Tags]    DHINEX-FUNC-004    F-07    priority-medium    unverified-selector
    Open Home Page
    Go To Delivery Section
    Click    ${DELIVERY_NAV} >> button[aria-label^="Run"]
    Current Delivery Phase Should Be    Run
    Click    ${DELIVERY_PREVIOUS}
    Current Delivery Phase Should Be    Build

DHINEX-FUNC-005 Next is off at Handover
    [Documentation]    Next at the last phase.
    ...    Preconditions: Source-derived selectors.
    ...    Steps: 1. Go to the delivery section. 2. Choose Handover.
    ...    Expected: Handover is current and Next is disabled.
    [Tags]    DHINEX-FUNC-005    F-07    priority-medium    unverified-selector
    Open Home Page
    Go To Delivery Section
    Click    ${DELIVERY_NAV} >> button[aria-label^="Handover"]
    Current Delivery Phase Should Be    Handover
    Get Element States    ${DELIVERY_NEXT}    *=    disabled

DHINEX-FUNC-006 Six situations are offered and choosing one marks it pressed
    [Documentation]    "Start where you are" situation picker (develop build only).
    ...    Preconditions: Build with the situation picker (develop/staging). The live site does not have it yet.
    ...    Steps: 1. Go to the delivery section. 2. Count the situation buttons. 3. Click "Releases keep breaking".
    ...    Expected: Six situations with the documented labels; the clicked one has aria-pressed="true".
    [Tags]    DHINEX-FUNC-006    F-07    priority-medium    develop-only    unverified-selector
    Skip Unless Env    staging    local
    Open Home Page
    Go To Delivery Section
    ${texts}=    Get Visible Texts    ${SITUATION_BUTTONS}
    ${joined}=    Catenate    SEPARATOR=|    @{texts}
    FOR    ${situation}    IN    @{SITUATIONS}
        Should Contain    ${joined}    ${situation}    Situation "${situation}" is missing. Found: ${texts}
    END
    ${button}=    Set Variable    ${SITUATION_BUTTONS} >> text="Releases keep breaking"
    Click    ${button}
    Get Attribute    ${button}    aria-pressed    ==    true
