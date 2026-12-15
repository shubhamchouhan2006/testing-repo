*** Settings ***
Documentation       "Who we are" (components/sections/About.tsx) and the delivery model, "Plan to handover"
...                 (components/sections/Deliver.tsx).
Resource            ../common.resource


*** Variables ***
${ABOUT_SECTION}            css=section[aria-label="Who we are"]
${ABOUT_STATEMENT}          DHINEX is an engineering firm
${PRINCIPLES_LIST}          css=section[aria-label="Who we are"] ul[aria-label="How we work"]
@{PRINCIPLES}               Golden paths instead of ticket queues    AI-native delivery    Handover on the plan
${DELIVER_SECTION}          id=deliver
# The section draws its phase strip twice (wide and narrow layouts); only one is shown at a time.
${DELIVERY_PHASES}          css=#deliver nav[aria-label="Delivery phases"] >> visible=true
@{DELIVERY_PHASE_NAMES}     Plan    Build    Run    Handover
