*** Settings ***
Documentation       Functional: "What we engineer" (services): headings, family tabs, the nine service anchors,
...                 deep links and bundled products.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/footer.resource
Resource            ../../resources/regression/pages/services.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           functional    readonly    category-functional    feature-services


*** Test Cases ***
DHINEX-FUNC-007 Services section has a visible heading
    [Documentation]    Section heading.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Go to the services section.
    ...    Expected: The section's H2 is visible and not empty.
    [Tags]    DHINEX-FUNC-007    F-08    priority-medium
    Open Home Page
    Go To Services Section
    Wait For Elements State    ${SERVICES_HEADING}    visible
    ${text}=    Get Text    ${SERVICES_HEADING}
    Should Not Be Empty    ${text}

DHINEX-FUNC-008 Service tabs offer Overview and the three families
    [Documentation]    Family tabs.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Go to the services section. 2. Read the "Service phases" tabs.
    ...    Expected: Tabs Overview, Build and modernise, Secure and optimise, Review and advise.
    [Tags]    DHINEX-FUNC-008    F-08    priority-high
    Open Home Page
    Go To Services Section
    ${texts}=    Get Visible Texts    ${SERVICE_PHASE_NAV} >> button
    Should Be Equal    ${texts}    ${SERVICE_PHASE_TABS}

DHINEX-FUNC-009 Choosing a family tab marks it current
    [Documentation]    Tab selection.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Go to the services section. 2. Click "Secure and optimise".
    ...    Expected: That tab has aria-current="step".
    [Tags]    DHINEX-FUNC-009    F-08    priority-high
    Open Home Page
    Go To Services Section
    ${tab}=    Service Phase Tab    Secure and optimise
    Click    ${tab}
    Get Attribute    ${tab}    aria-current    ==    step

DHINEX-FUNC-010 All nine service anchors exist
    [Documentation]    Anchors used by menus and footer.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through the page. 3. Read the ids starting "service-".
    ...    Expected: The nine ids service-platform-engineering ... service-architecture-advisory all exist.
    [Tags]    DHINEX-FUNC-010    F-08    priority-high
    Open Home Page
    Wait For Service Anchors
    ${ids}=    Service Anchor Ids Present
    FOR    ${anchor}    IN    @{SERVICE_ANCHORS}
        Should Contain    ${ids}    ${anchor}    Anchor ${anchor} is missing. Found: ${ids}
    END

DHINEX-FUNC-011 Following a service from the menu shows that service
    [Documentation]    Menu deep link shows the matching card.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open "What we engineer". 2. Click "Quality Engineering".
    ...    Expected: The service card named "Quality Engineering" is visible in the window.
    [Tags]    DHINEX-FUNC-011    F-08    priority-high
    Open Home Page
    Choose Nav Menu Item    What we engineer    Quality Engineering
    ${card}=    Get Element By Role    group    name=Quality Engineering    exact=True
    Wait For Elements State    ${card}    visible
    Element Should Be In Viewport    ${card}

DHINEX-FUNC-012 Only Quality Engineering and Cloud FinOps carry a bundled product
    [Documentation]    "With TestForge" and "With CloudLens" hints.
    ...    Preconditions: Desktop viewport.
    ...    Steps: 1. Open the home page. 2. Read the footer's service links that say "With ...".
    ...    Expected: Exactly two services: Quality Engineering (TestForge) and Cloud FinOps (CloudLens).
    [Tags]    DHINEX-FUNC-012    F-08    priority-medium
    Open Home Page
    ${hrefs}=    Evaluate JavaScript    ${FOOTER_NAV} a
    ...    (links) => Array.from(new Set(links.filter((a) => a.getClientRects().length > 0 && a.getAttribute('href').startsWith('/#service-') && a.innerText.includes('With ')).map((a) => a.getAttribute('href')))).sort()
    ...    all_elements=True
    Should Be Equal    ${hrefs}    ${{ ['/#service-cloud-finops', '/#service-quality-engineering'] }}
    Get Text    ${FOOTER_NAV} >> a[href="/#service-quality-engineering"] >> visible=true    contains    TestForge
    Get Text    ${FOOTER_NAV} >> a[href="/#service-cloud-finops"] >> visible=true    contains    CloudLens
