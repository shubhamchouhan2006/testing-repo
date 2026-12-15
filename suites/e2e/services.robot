*** Settings ***
Documentation       What DHINEX sells: the nine services on the services stage and the two platforms.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/header.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/services.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Services section presents all nine services in three families
    [Documentation]    The services section has a heading, one card per service in menu order and a tab per family.
    [Tags]    TC-0009    services    regression
    Open Home Page
    Scroll To Element    ${SERVICES_SECTION}
    Wait For Elements State    ${SERVICES_HEADING}    visible
    Get Text    ${SERVICES_HEADING}    !=    ${EMPTY}
    # The stage draws its cards as it comes into view.
    Get Element Count    ${SERVICE_CARDS}    ==    9
    ${cards}=    Get Attribute Of All    ${SERVICE_CARDS}    aria-label
    Lists Should Be Equal    ${cards}    ${SERVICES}
    ${tabs}=    Get Texts    ${PHASE_NAV} >> button
    ${families}=    Create List    Overview    @{SERVICE_FAMILIES}
    Lists Should Be Equal    ${tabs}    ${families}

Choosing a service from the menu shows that service
    [Documentation]    Picking Cloud FinOps under "What we engineer" scrolls to the services and puts the Cloud FinOps card on show.
    [Tags]    TC-0010    services    smoke    regression
    Open Home Page
    Choose Nav Menu Item    What we engineer    Cloud FinOps
    Url Should Be Section    service-cloud-finops
    Service Card Should Be Shown    Cloud FinOps

Service family tabs switch the services on show
    [Documentation]    The family tabs above the stage move it to that family and show its first service.
    [Tags]    TC-0011    services    regression
    Open Site Page    /#services
    ${overview}=    Phase Tab    Overview
    Get Attribute    ${overview}    aria-current    ==    step
    Select Service Phase    Secure and optimise
    Service Card Should Be Shown    Security & Compliance
    Select Service Phase    Review and advise
    Service Card Should Be Shown    Architecture Advisory

Our platforms menu leads to CloudLens and TestForge
    [Documentation]    "Our platforms" lists CloudLens and TestForge and leads to the products section with a tab for each.
    [Tags]    TC-0012    services    regression
    Open Home Page
    ${panel}=    Open Nav Menu    Our platforms
    ${names}=    Get Texts    ${panel} >> a
    Lists Should Be Equal    ${names}    ${PRODUCTS}
    Click    ${panel} >> a:has-text("TestForge")
    Url Should Be Section    products
    Element Should Be In Viewport    ${PRODUCTS_HEADING}
    ${tabs}=    Get Texts    ${PRODUCT_TABS}
    Lists Should Be Equal    ${tabs}    ${PRODUCTS}
