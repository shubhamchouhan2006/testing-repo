*** Settings ***
Documentation       Who DHINEX is and how it works: the About section and the delivery model.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/header.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/about.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
About section states who DHINEX is and its three working principles
    [Documentation]    "How we work > Principles" leads to the About section with its statement and three principles.
    [Tags]    TC-0013    about    regression
    Open Home Page
    Choose Nav Menu Item    How we work    Principles
    Url Should Be Section    about
    Element Should Be In Viewport    ${ABOUT_SECTION}
    Get Text    ${ABOUT_SECTION}    contains    ${ABOUT_STATEMENT}
    ${items}=    Get Elements    ${PRINCIPLES_LIST} >> li
    Length Should Be    ${items}    3
    FOR    ${item}    ${title}    IN ZIP    ${items}    ${PRINCIPLES}
        Get Text    ${item}    ^=    ${title}
    END

Plan to handover opens the four-phase delivery model
    [Documentation]    The "Plan to handover" link leads to the delivery model with its Plan, Build, Run and Handover phases.
    [Tags]    TC-0014    about    regression
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("Plan to handover")
    Url Should Be Section    deliver
    Element Should Be In Viewport    ${DELIVERY_PHASES}
    Get Element Count    ${DELIVERY_PHASES} >> button    ==    4
    FOR    ${phase}    IN    @{DELIVERY_PHASE_NAMES}
        Get Text    ${DELIVERY_PHASES}    contains    ${phase}
    END
