*** Settings ***
Documentation       "Plan to handover", the delivery model (components/sections/Deliver.tsx and
...                 deliver/SituationLifecycle.tsx): the situations, and the Plan, Build, Run and Handover phases.
...                 The section draws its phase strip twice (stage and phone carousel); only one is visible.
...                 Phase state follows the scroll: assertions poll (Browser's retrying getters) instead of waiting
...                 a fixed time.
...                 SOURCE-DERIVED: the situation buttons (aria-pressed) and the Previous/Next phase buttons are read
...                 from the develop source; the live site (main) does not have the situation buttons yet.
Resource            ../common.resource


*** Variables ***
${DELIVER_SECTION}      id=deliver
${DELIVERY_NAV}         css=#deliver nav[aria-label="Delivery phases"] >> visible=true
${DELIVERY_NEXT}        css=#deliver button[aria-label="Next phase"] >> visible=true
${DELIVERY_PREVIOUS}    css=#deliver button[aria-label="Previous phase"] >> visible=true
${SITUATION_BUTTONS}    css=#deliver [role="group"] button[aria-pressed] >> visible=true


*** Keywords ***
Delivery Phase Button
    [Documentation]    The phase button whose label starts with this phase name ("Plan: Assessment" for "Plan").
    [Arguments]    ${phase}
    RETURN    ${DELIVERY_NAV} >> button[aria-label^="${phase}"]

Current Delivery Phase Should Be
    [Documentation]    The phase marked aria-current="step" is the one named (waits for the scroll to settle).
    [Arguments]    ${phase}
    Get Attribute    ${DELIVERY_NAV} >> button[aria-label^="${phase}"]    aria-current    ==    step

Go To Delivery Section
    Scroll To Section    deliver
    Wait For Elements State    ${DELIVERY_NAV}    visible
