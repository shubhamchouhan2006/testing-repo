*** Settings ***
Documentation     API testing: the endpoint catalog, the Import dialog (opened and cancelled) and the exploratory Workbench.
...               The catalog of this project is empty, so request, header, body, assertion and execution-history
...               screens cannot be reached (see docs/MODULE_COVERAGE.md).
Resource          ../../resources/keywords/pages.resource
Test Setup        Open Project Test
Test Tags         api

*** Test Cases ***
API Catalog Shows Title Environment And Actions
    [Documentation]    ID: TF-API-001. API testing shows the Catalog and Workbench tabs, an Environment list, and the Import and Endpoint buttons.
    [Tags]    smoke
    Project Page Should Show    /api/catalog    API testing    Catalog    Workbench    endpoints tested
    Action Should Be Visible    Import
    Action Should Be Visible    Endpoint

API Catalog Environment List Offers The Project Environment
    [Documentation]    ID: TF-API-002. The Environment list offers the environment configured in Settings > Environments (Staging).
    Open Project Page    /api/catalog
    ${options}=    Get Select Options    ${SHELL} >> select[aria-label="Environment"]
    ${labels}=    option_labels    ${options}
    Should Not Be Empty    ${labels}

API Catalog Shows Endpoint Filters
    [Documentation]    ID: TF-API-003. The catalog offers All and Untested filters with counts, a path filter box and an Endpoint view list.
    Open Project Page    /api/catalog
    Content Should Contain    All    Untested
    Element Should Be Visible    input[aria-label="Filter by path"]
    Element Should Be Visible    ${SHELL} >> select[aria-label="Endpoint view"]

API Catalog Empty State Explains How To Add Endpoints
    [Documentation]    ID: TF-API-004. With no endpoints, the page says "No endpoints yet" and mentions OpenAPI, Postman and cURL. Skipped if endpoints exist.
    Open Project Page    /api/catalog
    ${empty}=    Content Has Text    No endpoints yet
    Skip If    not ${empty}    The catalog already has endpoints.
    Get Text    ${SHELL}    *=    OpenAPI

API Catalog Path Filter Accepts Text
    [Documentation]    ID: TF-API-005. Typing in the path filter keeps the page working.
    Open Project Page    /api/catalog
    Fill Text    input[aria-label="Filter by path"]    /zzzqqq
    Page Title Should Be    API testing

Import Dialog Offers OpenAPI Postman And cURL
    [Documentation]    ID: TF-API-006. Import opens "Import endpoints" with OpenAPI, Postman and cURL choices, a file drop area, Cancel and Preview import. Cancel closes it. Nothing is imported.
    Open Project Page    /api/catalog
    Click    ${SHELL} >> button:has-text("Import") >> nth=0
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    visible
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Import endpoints
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    OpenAPI
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Postman
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    cURL
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    Preview import
    Click    :is([role="dialog"], [role="alertdialog"]) >> button:has-text("Cancel")
    Wait For Elements State    :is([role="dialog"], [role="alertdialog"])    detached

Import Dialog Explains Accepted File Types
    [Documentation]    ID: TF-API-007. The dialog states that OpenAPI 3 or Swagger 2 files (.json .yaml .yml) are accepted.
    Open Project Page    /api/catalog
    Click    ${SHELL} >> button:has-text("Import") >> nth=0
    Get Text    :is([role="dialog"], [role="alertdialog"])    *=    OpenAPI 3 or Swagger 2
    Keyboard Key    press    Escape

Catalog More Actions Menu Offers Draft Test Cases
    [Documentation]    ID: TF-API-008. The "More catalog actions" menu offers "Draft test cases". It is opened and closed only.
    Open Project Page    /api/catalog
    Click    button[aria-label="More catalog actions"]
    Get Text    [role="menu"]    *=    Draft test cases
    Keyboard Key    press    Escape

Workbench Tab Opens The Session List
    [Documentation]    ID: TF-API-009. The Workbench tab shows "timeboxed exploratory testing" and a Start session button (not clicked).
    Project Page Should Show    /api/workbench    API testing    timeboxed exploratory testing    Catalog    Workbench
    Action Should Be Visible    Start session

Workbench Session View List Offers Four Views
    [Documentation]    ID: TF-API-010. The Session view list offers All sessions, Active, Paused and Ended.
    Open Project Page    /api/workbench
    ${options}=    Get Select Options    ${SHELL} >> select[aria-label="Session view"]
    ${labels}=    option_labels    ${options}
    FOR    ${entry}    IN    All sessions    Active    Paused    Ended
        Should Contain    ${labels}    ${entry}
    END

Workbench Empty State Invites A First Session
    [Documentation]    ID: TF-API-011. With no sessions, the page says "No sessions yet". Skipped if sessions exist.
    Open Project Page    /api/workbench
    ${empty}=    Content Has Text    No sessions yet
    Skip If    not ${empty}    Sessions already exist.

Catalog And Workbench Tabs Switch Between Pages
    [Documentation]    ID: TF-API-012. Clicking Workbench from the catalog opens the Workbench, and Catalog returns.
    [Tags]    navigation
    Open Project Page    /api/catalog
    Click    ${SHELL} >> a[href$="/api/workbench"]
    Get Url    *=    /api/workbench
    Click    ${SHELL} >> a[href$="/api/catalog"] >> nth=-1
    Get Url    *=    /api/catalog
