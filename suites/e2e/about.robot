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

About section is visible after navigation
    [Documentation]    Verifies that the About section becomes visible after selecting Principles.
    [Tags]    TC-0301    about    regression
    Open Home Page
    Choose Nav Menu Item    How we work    Principles
    Url Should Be Section    about
    Get Element States    ${ABOUT_SECTION}    contains    visible
    Element Should Be In Viewport    ${ABOUT_SECTION}

About section contains the company statement
    [Documentation]    Verifies that the expected DHINEX company statement is displayed.
    [Tags]    TC-0302    about    regression
    Open Home Page
    Choose Nav Menu Item    How we work    Principles
    Get Text    ${ABOUT_SECTION}    contains    ${ABOUT_STATEMENT}

Principles list contains exactly three items
    [Documentation]    Verifies that the working principles list contains exactly three entries.
    [Tags]    TC-0303    about    regression
    Open Home Page
    Choose Nav Menu Item    How we work    Principles
    Get Element Count    ${PRINCIPLES_LIST} >> li    ==    3

All working principles contain non-empty content
    [Documentation]    Verifies that none of the working principles contains empty content.
    [Tags]    TC-0304    about    regression
    Open Home Page
    Choose Nav Menu Item    How we work    Principles
    ${items}=    Get Elements    ${PRINCIPLES_LIST} >> li
    Length Should Be    ${items}    3
    FOR    ${item}    IN    @{items}
        ${content}=    Get Text    ${item}
        Should Not Be Empty    ${content}
    END

Working principles appear in the expected order
    [Documentation]    Verifies that the three principles appear in their configured order.
    [Tags]    TC-0305    about    regression
    Open Home Page
    Choose Nav Menu Item    How we work    Principles
    ${items}=    Get Elements    ${PRINCIPLES_LIST} >> li
    Length Should Be    ${items}    3
    FOR    ${item}    ${title}    IN ZIP    ${items}    ${PRINCIPLES}
        Get Text    ${item}    ^=    ${title}
    END

Delivery model is visible after navigation
    [Documentation]    Verifies that navigating to Plan to handover displays the delivery model.
    [Tags]    TC-0306    about    delivery    regression
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("Plan to handover")
    Url Should Be Section    deliver
    Get Element States    ${DELIVERY_PHASES}    contains    visible
    Element Should Be In Viewport    ${DELIVERY_PHASES}

Delivery model contains exactly four phase buttons
    [Documentation]    Verifies that the delivery model contains exactly four phase buttons.
    [Tags]    TC-0307    about    delivery    regression
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("Plan to handover")
    Get Element Count    ${DELIVERY_PHASES} >> button    ==    4

All delivery phase buttons are enabled
    [Documentation]    Verifies that every delivery phase button is enabled for interaction.
    [Tags]    TC-0308    about    delivery    regression
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("Plan to handover")
    ${buttons}=    Get Elements    ${DELIVERY_PHASES} >> button
    Length Should Be    ${buttons}    4
    FOR    ${button}    IN    @{buttons}
        Get Element States    ${button}    contains    enabled
    END

Delivery phases have the expected names
    [Documentation]    Verifies that Plan, Build, Run and Handover are displayed.
    [Tags]    TC-0309    about    delivery    regression
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("Plan to handover")
    FOR    ${phase}    IN    @{DELIVERY_PHASE_NAMES}
        Get Text    ${DELIVERY_PHASES}    contains    ${phase}
    END

User can navigate from delivery model back to About section
    [Documentation]    Verifies navigation between the delivery model and the About section.
    [Tags]    TC-0310    about    delivery    navigation    regression
    Open Home Page
    Click    ${MAIN_NAV} >> a:has-text("Plan to handover")
    Url Should Be Section    deliver
    Element Should Be In Viewport    ${DELIVERY_PHASES}
    Choose Nav Menu Item    How we work    Principles
    Url Should Be Section    about
    Element Should Be In Viewport    ${ABOUT_SECTION}
    Get Text    ${ABOUT_SECTION}    contains    ${ABOUT_STATEMENT}
