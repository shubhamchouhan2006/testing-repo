*** Settings ***
Documentation       The not-found page (app/not-found.tsx), served for any unknown address.
Resource            ../common.resource


*** Variables ***
${NOT_FOUND_TITLE}      Page not found — DHINEX
${NOT_FOUND_HEADING}    This page drifted out of orbit.
${BACK_HOME_LINK}       css=main a:has-text("Back to home")


*** Keywords ***
Not Found Page Should Be Shown
    ${heading}=    Get Element By Role    heading    level=1    name=${NOT_FOUND_HEADING}    exact=True
    Wait For Elements State    ${heading}    visible
    Get Text    css=main    contains    Page not found
    Wait For Elements State    ${BACK_HOME_LINK}    visible
    Get Attribute    ${BACK_HOME_LINK}    href    ==    /
