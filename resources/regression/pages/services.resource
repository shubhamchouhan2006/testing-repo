*** Settings ***
Documentation       "What we engineer", the services stage (components/sections/services/ServicesStage.tsx and
...                 ServicesStageView.tsx): an overview, three families and nine services. Service elements
...                 (#service-* anchors, cards) mount only when the section is near, so keywords scroll first.
Resource            ../common.resource


*** Variables ***
${SERVICES_SECTION}         id=services
${SERVICES_HEADING}         css=#services h2
${SERVICE_PHASE_NAV}        css=#services nav[aria-label="Service phases"] >> visible=true
${SERVICE_NEXT}             css=#services button[aria-label="Next phase"] >> visible=true
${SERVICE_PREVIOUS}         css=#services button[aria-label="Previous phase"] >> visible=true
${SERVICE_CARDS}            css=#services [aria-roledescription="service"]


*** Keywords ***
Go To Services Section
    Scroll To Section    services
    Wait For Elements State    ${SERVICES_SECTION}    visible

Service Phase Tab
    [Arguments]    ${label}
    RETURN    ${SERVICE_PHASE_NAV} >> button:has-text("${label}")

Service Anchor Ids Present
    [Documentation]    The ids on the page that start with "service-".
    ${ids}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('[id^="service-"]')).map((el) => el.id)
    RETURN    ${ids}

Wait For Service Anchors
    [Documentation]    Scrolls through the page and waits until all nine service anchors exist.
    Scroll Page Through
    Wait For Function    () => document.querySelectorAll('[id^="service-"]').length >= 9
    ...    timeout=15s
    ...    message=The nine #service-* anchors never all mounted after scrolling the page.
