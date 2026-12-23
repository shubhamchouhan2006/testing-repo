*** Settings ***
Documentation     Page-level keywords: open a TestForge page and check its title and content, plus shared widgets
...               (command palette, search boxes, tabs and the project sidebar).
Resource          common.resource

*** Keywords ***
Workspace Page Should Show
    [Documentation]    Opens a workspace page and checks its browser title and that every text is visible.
    [Arguments]    ${sub_path}    ${title}    @{texts}
    Open Workspace Page    ${sub_path}
    Page Title Should Be    ${title}
    Content Should Contain    @{texts}

Settings Page Should Show
    [Documentation]    Opens the workspace Settings page (address /settings) and checks the title and texts.
    [Arguments]    ${title}    @{texts}
    Open App Path    /settings
    Page Title Should Be    ${title}
    Content Should Contain    @{texts}

Project Page Should Show
    [Documentation]    Opens a project page and checks its browser title and that every text is visible.
    [Arguments]    ${sub_path}    ${title}    @{texts}
    Open Project Page    ${sub_path}
    Page Title Should Be    ${title}
    Content Should Contain    @{texts}

Sidebar Link Should Open
    [Documentation]    Clicks a sidebar link (found by its address ending) and checks the page title.
    [Arguments]    ${href_ending}    ${title}
    Click    a[href$="${href_ending}"] >> nth=0
    Page Title Should Be    ${title}

Open Command Palette
    Click    ${PALETTE_OPEN}
    Wait For Elements State    ${PALETTE_DIALOG}    visible
    Wait For Elements State    ${PALETTE_INPUT}    visible

Close Command Palette
    Keyboard Key    press    Escape
    Wait For Elements State    ${PALETTE_DIALOG}    hidden

Search For
    [Documentation]    Types into a search box (the search runs as you type) and waits for the table to settle.
    [Arguments]    ${selector}    ${text}
    Fill Text    ${selector}    ${text}
    Sleep    1500ms    reason=The list search is debounced; give it time to refresh.

Clear Search
    [Arguments]    ${selector}
    Fill Text    ${selector}    ${EMPTY}
    Sleep    1500ms    reason=The list search is debounced; give it time to refresh.

Row Count Should Be At Least
    [Arguments]    ${minimum}
    Wait For Elements State    ${SHELL} >> table >> tbody >> tr >> nth=0    visible
    Get Element Count    ${SHELL} >> table >> tbody >> tr    >=    ${minimum}

Rows Should Be Shown
    Row Count Should Be At Least    1

Choose View
    [Documentation]    Picks an entry in a "view" list (for example Iteration view) whose text starts with the given label.
    ...    The list entries can carry counts such as "Draft (0)", so only the start of the text is matched.
    [Arguments]    ${select_label}    ${starts_with}
    ${selector}=    Set Variable    ${SHELL} >> select[aria-label="${select_label}"]
    Wait For Elements State    ${selector}    visible
    ${options}=    Get Select Options    ${selector}
    ${chosen}=    Set Variable    ${NONE}
    FOR    ${option}    IN    @{options}
        IF    $option['label'].startswith($starts_with)
            ${chosen}=    Set Variable    ${option}[value]
            BREAK
        END
    END
    Should Not Be Equal    ${chosen}    ${NONE}    No entry starting with "${starts_with}" in the ${select_label} list.
    Select Options By    ${selector}    value    ${chosen}

Open First Row Containing
    [Documentation]    Clicks the first table row that contains the text (rows are clickable; the code is not a link).
    [Arguments]    ${text}
    Click    ${SHELL} >> table >> tbody >> tr:has-text("${text}") >> nth=0

Set Phone Screen
    Set Viewport Size    390    844

Set Desktop Screen
    Set Viewport Size    1440    900
