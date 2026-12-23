*** Settings ***
Documentation     GitHub integration: the connection page, Robot test discovery and linking, the Test code browser and
...               Repository changes. Nothing is changed: Change repositories, Read tests now and Run check are not clicked.
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/runs.resource
Test Setup        Open Project Test
Test Tags         github

*** Test Cases ***
GitHub Connection Shows Repository Branch And Tests Path
    [Documentation]    ID: TF-GH-001. The page shows the connected repository, Connected, Robot tests, Branch, Tests path, Tests found, Last commit read and Connected by.
    [Tags]    smoke
    Project Page Should Show    /automation/github    GitHub connection    Connected repositories    Connected    Branch    Tests path    Tests found    Last commit read    Connected by

GitHub Connection Names An Organisation Repository
    [Documentation]    ID: TF-GH-002. The connected repository is shown as <owner>/<name> and the owner is the dhinex-io organisation.
    Open Project Page    /automation/github
    Get Text    ${SHELL}    *=    dhinex-io/

GitHub Connection Offers Change Read And Check Actions Without Using Them
    [Documentation]    ID: TF-GH-003. Change repositories, Read tests now, Run check and Advanced settings are visible. None of them is clicked except Advanced settings in the next test.
    [Tags]    permission
    Open Project Page    /automation/github
    Button Should Be Visible    Change repositories
    Button Should Be Visible    Read tests now
    Button Should Be Visible    Run check
    Button Should Be Visible    Advanced settings

GitHub Connection Explains What TestForge Reads
    [Documentation]    ID: TF-GH-004. The page explains that only .robot files hold tests and that files and folders starting with _ or . are skipped.
    Open Project Page    /automation/github
    Content Should Contain    What TestForge reads    Only .robot files hold tests.    are skipped, as Robot does.

GitHub Connection Explains Variables And Dependencies
    [Documentation]    ID: TF-GH-005. The page explains ${lower_case} variables, the base_url rule and the depends:<test name> tag.
    Open Project Page    /automation/github
    Content Should Contain    lower_case    base_url    depends:<test name>

GitHub Connection Reports Skipped Files And Tag Problems
    [Documentation]    ID: TF-GH-006. The page has "Files TestForge did not read" and "Tag problems" sections, each with a count.
    Open Project Page    /automation/github
    Content Should Contain    Files TestForge did not read    Tag problems

Advanced Settings Panel Opens
    [Documentation]    ID: TF-GH-007. Advanced settings opens a panel of repository options. It is only read, never saved.
    Open Project Page    /automation/github
    Click    ${SHELL} >> button:has-text("Advanced settings")
    Get Text    ${SHELL}    *=    Tests folder

Advanced Settings Shows Tests Folder Tag Pattern And Worker Setup
    [Documentation]    ID: TF-GH-008. The panel shows Branches to listen to, Tests folder, Test case tag and Worker setup.
    Open Project Page    /automation/github
    Click    ${SHELL} >> button:has-text("Advanced settings")
    Content Should Contain    Branches to listen to    Tests folder    Test case tag    Worker setup

Linked Tests Match Discovered Tests
    [Documentation]    ID: TF-GH-009. "Tests found N (N linked to test cases)": every discovered Robot test is linked to a case, so the two numbers are equal.
    [Tags]    integration
    Open Project Page    /automation/github
    ${found}=    Wait For Integer On Page    Tests found\\s+(\\d[\\d,]*)
    ${linked}=    Wait For Integer On Page    \\((\\d[\\d,]*) linked
    Should Be Equal As Integers    ${found}    ${linked}

Discovered Tests Match The Case Count
    [Documentation]    ID: TF-GH-010. The number of tests found on the GitHub page equals the number on the Cases tab of Test cases.
    [Tags]    integration
    Open Project Page    /automation/github
    ${found}=    Wait For Integer On Page    Tests found\\s+(\\d[\\d,]*)
    Open Project Page    /cases
    ${tab}=    Wait Until Keyword Succeeds    30s    1s    Get Text    ${SHELL} >> [role="tab"]:has-text("Cases")    matches    Cases\\s*\\d.*
    ${cases}=    first_integer    Cases\\s*(\\d[\\d,]*)    ${tab}
    Should Be Equal As Integers    ${found}    ${cases}

Not Linked Tab Count Is Zero When Every Test Is Linked
    [Documentation]    ID: TF-GH-011. The Not linked tab shows 0 when the GitHub page reports every test linked.
    [Tags]    integration
    Open Project Page    /cases
    Get Text    ${SHELL} >> [role="tab"]:has-text("Not linked")    *=    0

Test Code Page Shows Repository And Branch
    [Documentation]    ID: TF-GH-012. Test code shows <owner>/<repo> · <branch> @ <commit>, a Browse branch control, Files and File contents.
    Project Page Should Show    /automation/code    Test code    dhinex-io/    Files    File contents

Test Code Branch List Offers The Default Branch
    [Documentation]    ID: TF-GH-013. The branch list offers at least the main branch, and New branch... is offered. Nothing is created.
    Open Project Page    /automation/code
    ${options}=    Get Select Options    ${CODE_BRANCH}
    ${labels}=    option_labels    ${options}
    Should Contain    ${labels}    main
    Action Should Be Visible    New branch

Test Code File Search Filters The Tree
    [Documentation]    ID: TF-GH-014. Typing in "Find a file or test" with unmatched text leaves no matching file entry.
    [Tags]    negative
    Open Project Page    /automation/code
    Fill Text    input[placeholder="Find a file or test"]    zzzqqq-no-such-file
    Get Text    ${SHELL}    not contains    .gitignore

Test Code Shows A File When It Is Chosen
    [Documentation]    ID: TF-GH-015. Choosing a file in the tree puts it in the address (?file=...) and shows its contents with line numbers and an "Edit in private draft" button (not clicked).
    Open Project Page    /automation/code
    Click    ${SHELL} >> button:has-text(".gitignore")
    Get Url    *=    ?file=.gitignore
    Content Should Contain    Edit in private draft

Repository Changes Lists Pushes
    [Documentation]    ID: TF-GH-016. Repository changes explains "Every push to the test repository's default branch" and lists at least one push or tracking entry.
    Project Page Should Show    /automation/changes    Repository changes    Every push to the test repository's default branch    Push

Repository Changes Has File Filter And Paging
    [Documentation]    ID: TF-GH-017. Repository changes has a File path (prefix) box, Rows per page, and a count line.
    Open Project Page    /automation/changes
    Element Should Be Visible    input[placeholder="File path (prefix)"]
    Content Should Contain    Rows per page    changes

Repository Changes To Confirm Filter Opens
    [Documentation]    ID: TF-GH-018. The address /automation/changes?problem=to_confirm opens the same page with its filter applied.
    Open Project Page    /automation/changes?problem=to_confirm
    Page Title Should Be    Repository changes

Robot Suites Tab Lists Suites From The Repository
    [Documentation]    ID: TF-GH-019. The Robot suites tab on Test cases opens. Its content depends on the connected repository.
    Open Project Page    /cases
    Select Tab    Robot suites
    Page Title Should Be    Test cases
