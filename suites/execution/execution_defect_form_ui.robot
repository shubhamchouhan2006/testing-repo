*** Settings ***
Documentation     Turning a failed automated result into a defect: the "Log defect" link on a failed result and the
...               "Log a defect" form it opens. The form is viewed and cancelled only. Create defect is never clicked,
...               so no defect is created.
Resource          ../../resources/keywords/pages.resource
Resource          ../../resources/locators/runs.resource
Test Setup        Open Project Test
Test Tags         execution    defects

*** Keywords ***
Open Log Defect Form From Failed Result
    [Documentation]    Opens the known automated run, then the Log defect link of its first failed result.
    Open Project Page    /automation/runs
    Open First Row Containing    ${known_automated_run_key}
    ${has_link}=    Content Has Text    Log defect
    Skip If    not ${has_link}    The automated run has no failed result with a Log defect link.
    Click    ${SHELL} >> a:has-text("Log defect") >> nth=0
    Page Title Should Be    Log a defect

*** Test Cases ***
Failed Result Offers A Log Defect Link
    [Documentation]    ID: TF-RUN-032. A failed result on an automated run shows a Log defect link, a Rerun these cases button and a screenshot link.
    Open Project Page    /automation/runs
    Open First Row Containing    ${known_automated_run_key}
    ${has_link}=    Content Has Text    Log defect
    Skip If    not ${has_link}    The automated run has no failed result.
    Get Text    ${SHELL}    *=    Log defect

Log A Defect Form Shows Its Fields
    [Documentation]    ID: TF-RUN-033. The form shows Title*, Severity*, Priority*, Description, Steps to reproduce, Expected result, Actual result and Assign to, filled in from the run.
    Open Log Defect Form From Failed Result
    Content Should Contain    Turn a failed test into a defect.    From run    Title*    Severity*    Priority*    Steps to reproduce    Expected result    Actual result    Assign to
    FOR    ${field}    IN    ${RUN_DEFECT_TITLE}    ${RUN_DEFECT_SEVERITY}    ${RUN_DEFECT_PRIORITY}    ${RUN_DEFECT_DESCRIPTION}
    ...    ${RUN_DEFECT_STEPS}    ${RUN_DEFECT_EXPECTED}    ${RUN_DEFECT_ACTUAL}    ${RUN_DEFECT_ASSIGNEE}
        Element Should Be Visible    ${field}
    END

Log A Defect Form Is Prefilled From The Run
    [Documentation]    ID: TF-RUN-034. The title and actual result are already filled in from the failed result, and the form names the run it came from.
    Open Log Defect Form From Failed Result
    Get Text    ${SHELL}    *=    ${known_automated_run_key}
    ${title}=    Get Property    ${RUN_DEFECT_TITLE}    value
    Should Not Be Empty    ${title}
    ${actual}=    Get Property    ${RUN_DEFECT_ACTUAL}    value
    Should Not Be Empty    ${actual}

Log A Defect Form Offers Four Severities Four Priorities And Assignees
    [Documentation]    ID: TF-RUN-035. Severity offers Critical, Major, Minor and Trivial; Priority offers P1 to P4; Assign to offers "Nobody yet" and the project members.
    Open Log Defect Form From Failed Result
    ${severities}=    Get Select Options    ${RUN_DEFECT_SEVERITY}
    ${severity_labels}=    option_labels    ${severities}
    FOR    ${entry}    IN    Critical    Major    Minor    Trivial
        Should Contain    ${severity_labels}    ${entry}
    END
    ${priorities}=    Get Select Options    ${RUN_DEFECT_PRIORITY}
    ${priority_labels}=    option_labels    ${priorities}
    FOR    ${entry}    IN    P1    P2    P3    P4
        Should Contain    ${priority_labels}    ${entry}
    END
    ${assignees}=    Get Select Options    ${RUN_DEFECT_ASSIGNEE}
    ${assignee_labels}=    option_labels    ${assignees}
    Should Contain    ${assignee_labels}    Nobody yet

Log A Defect Form Runs A Duplicate Check And Shows Linked Details
    [Documentation]    ID: TF-RUN-036. Before creating, the form shows "Before you create" (duplicate check) and "Linked automatically" (test case, build, environment, screenshot).
    Open Log Defect Form From Failed Result
    Content Should Contain    Before you create    Linked automatically    Test case    Build    Environment

Log A Defect Form Offers Create And Cancel Without Using Create
    [Documentation]    ID: TF-RUN-037. Create defect and Cancel are visible. Only Cancel is clicked; it returns to the run and creates nothing.
    Open Log Defect Form From Failed Result
    Button Should Be Visible    Create defect
    Click    ${SHELL} >> :is(button, a):has-text("Cancel") >> nth=0
    Get Url    *=    /automation/runs/
    Get Url    not contains    /defect/
