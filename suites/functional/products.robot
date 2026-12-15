*** Settings ***
Documentation       Functional: "Our platforms" (CloudLens and TestForge): the switcher and each product's story.
...                 Product state follows the scroll; a click jumps the scroll, so every check polls.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/products.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           functional    readonly    category-functional    feature-products


*** Test Cases ***
DHINEX-FUNC-013 Product switcher lists CloudLens and TestForge
    [Documentation]    Switcher content.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Go to the products section.
    ...    Expected: The "Products" switcher has the buttons CloudLens and TestForge.
    [Tags]    DHINEX-FUNC-013    F-09    priority-high
    Open Home Page
    Go To Products Section
    ${texts}=    Get Visible Texts    ${PRODUCT_SWITCH} >> button
    Should Be Equal    ${texts}    ${PRODUCTS}

DHINEX-FUNC-014 Each product offers a "See how it works" control
    [Documentation]    Entry points into the stories.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Go to the products section. 3. Look for the controls named "See how CloudLens works" and "See how TestForge works".
    ...    Expected: Each exists.
    [Tags]    DHINEX-FUNC-014    F-09    priority-medium
    Open Home Page
    Go To Products Section
    FOR    ${product}    IN    @{PRODUCTS}
        Get Element Count    css=[aria-label="See how ${product} works"]    >=    1
    END

DHINEX-FUNC-015 Choosing TestForge makes it the current product
    [Documentation]    Product selection.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Go to the products section. 2. Click "TestForge".
    ...    Expected: The TestForge button has aria-current="true".
    [Tags]    DHINEX-FUNC-015    F-09    priority-high
    Open Home Page
    Go To Products Section
    Select Product    TestForge

DHINEX-FUNC-016 CloudLens story offers an overview and four steps
    [Documentation]    Story track content.
    ...    Preconditions: Source-derived labels ("Step 1: ...").
    ...    Steps: 1. Choose CloudLens. 2. Read its story buttons.
    ...    Expected: "Overview" and the four steps "Step 1: Your bills in one place" to "Step 4: Reports finance can use".
    [Tags]    DHINEX-FUNC-016    F-09    priority-medium    unverified-selector
    Open Home Page
    Go To Products Section
    Select Product    CloudLens
    ${nav}=    Product Story Nav    CloudLens
    Wait For Elements State    ${nav}    visible
    Get Element Count    ${nav} >> button    ==    5
    Get Element Count    ${nav} >> button[aria-label="Overview"]    ==    1
    ${index}=    Set Variable    ${0}
    FOR    ${title}    IN    @{CLOUDLENS_STEP_TITLES}
        ${index}=    Evaluate    $index + 1
        Get Element Count    ${nav} >> button[aria-label="Step ${index}: ${title}"]    ==    1
    END

DHINEX-FUNC-017 Choosing step 2 of the CloudLens story marks it current
    [Documentation]    Step selection.
    ...    Preconditions: Source-derived labels.
    ...    Steps: 1. Choose CloudLens. 2. Click "Step 2: One total, checked nightly".
    ...    Expected: That button has aria-current="step".
    [Tags]    DHINEX-FUNC-017    F-09    priority-medium    unverified-selector
    Open Home Page
    Go To Products Section
    Select Product    CloudLens
    ${button}=    Set Variable    ${PRODUCTS_SECTION} >> button[aria-label="Step 2: One total, checked nightly"]
    Click    ${button}
    Get Attribute    ${button}    aria-current    ==    step
