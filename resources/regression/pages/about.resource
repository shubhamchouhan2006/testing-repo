*** Settings ***
Documentation       "Who we are" (components/sections/About.tsx): the statement and the three working principles.
Resource            ../common.resource


*** Variables ***
${ABOUT_SECTION}        css=section[aria-label="Who we are"]
${PRINCIPLES_LIST}      css=section[aria-label="Who we are"] ul[aria-label="How we work"]
${PRINCIPLE_TITLES}     css=section[aria-label="Who we are"] .about-station-title


*** Keywords ***
Go To About Section
    Scroll To Section    about
    Wait For Elements State    ${ABOUT_SECTION}    visible
