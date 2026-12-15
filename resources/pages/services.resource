*** Settings ***
Documentation       "What we engineer" (the services stage, components/sections/services/ServicesStageView.tsx)
...                 and "Our platforms" (the products, components/sections/ProductsStory.tsx).
...                 On desktop every service is a card exposed as role=group with aria-roledescription="service";
...                 only the card on show is in the accessibility tree.
Resource            ../common.resource


*** Variables ***
${SERVICES_SECTION}     id=services
${SERVICES_HEADING}     css=#services h2
${SERVICE_CARDS}        css=#services [aria-roledescription="service"]
${PHASE_NAV}            css=nav[aria-label="Service phases"]
${PRODUCTS_SECTION}     id=products
${PRODUCTS_HEADING}     css=#products h2
${PRODUCT_TABS}         css=nav[aria-label="Products"] button
# The services in the order the menu, the stage and the footer list them (content/services.ts).
@{SERVICES}             Platform Engineering    Cloud Modernisation    Data Platforms    Product Engineering
...                     AI Engineering    Security & Compliance    Quality Engineering    Cloud FinOps
...                     Architecture Advisory
@{SERVICE_ANCHORS}      service-platform-engineering    service-cloud-modernisation    service-data-platforms
...                     service-product-engineering    service-ai-engineering    service-security-compliance
...                     service-quality-engineering    service-cloud-finops    service-architecture-advisory
@{SERVICE_FAMILIES}     Build and modernise    Secure and optimise    Review and advise
@{PRODUCTS}             CloudLens    TestForge


*** Keywords ***
Service Card Should Be Shown
    [Documentation]    The card for the given service is the one on show, and it is in view.
    [Arguments]    ${title}
    ${card}=    Get Element By Role    group    name=${title}    exact=True
    Wait For Elements State    ${card}    visible
    Get Text    ${card} >> h3    ==    ${title}
    Element Should Be In Viewport    ${card}

Phase Tab
    [Arguments]    ${label}
    RETURN    ${PHASE_NAV} >> button:has-text("${label}")

Select Service Phase
    [Arguments]    ${label}
    ${tab}=    Phase Tab    ${label}
    Click    ${tab}
    Get Attribute    ${tab}    aria-current    ==    step
