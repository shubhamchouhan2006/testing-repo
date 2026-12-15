*** Settings ***
Documentation       Broken-link checks for the home page: every in-page anchor has a target, every page and
...                 asset it links to on this site answers HTTP 200, and links that leave the site are safe.
...                 Requests are made from the page itself (Browser's `Http`), once per unique path.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/services.resource
Resource            ../../resources/pages/page_links.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Every in-page link on the home page leads to an existing section
    [Documentation]    Each "#section" link in the header, page and footer points at a section on the page, and each "#service-..." link at its service card.
    [Tags]    TC-0028    links    smoke    regression
    Open Home Page
    ${targets}=    In-Page Anchor Targets
    Should Not Be Empty    ${targets}
    Log    Anchors on the page: ${targets}
    ${pending}=    Evaluate    [target['id'] for target in $targets if not target['found']]
    ${unknown}=    Evaluate    [anchor for anchor in $pending if anchor not in $SERVICE_ANCHORS]
    Should Be Empty    ${unknown}    Links point at sections that do not exist: ${unknown}
    # The services stage draws its cards (the "#service-..." targets) as it comes into view, so bring it into view.
    Scroll To Element    ${SERVICES_SECTION}
    Anchor Targets Should Exist    ${pending}

Pages and assets linked from the home page answer HTTP 200
    [Documentation]    Every same-site link, image, favicon, share image and logo referenced by the home page answers 200.
    [Tags]    TC-0029    links    regression
    Open Home Page
    ${paths}=    Same-Origin Resources
    Should Not Be Empty    ${paths}
    ${broken}=    Create List
    FOR    ${path}    IN    @{paths}
        ${response}=    Fetch From Site    ${path}
        Log    ${path} -> HTTP ${response.status}
        IF    ${response.status} != 200
            Append To List    ${broken}    ${path} (HTTP ${response.status})
        END
    END
    Should Be Empty    ${broken}    Broken links or assets: ${broken}

Links that leave the site open safely and email links reach the right inbox
    [Documentation]    External links open in a new tab with rel=noopener; every mailto link addresses contact@dhinex.io.
    [Tags]    TC-0030    links    regression
    Open Home Page
    ${links}=    Outbound Links
    Should Not Be Empty    ${links}[external]
    FOR    ${link}    IN    @{links}[external]
        Should Be Equal    ${link}[target]    _blank    ${link}[href] ("${link}[text]") does not open in a new tab
        Should Contain    ${link}[rel]    noopener    ${link}[href] ("${link}[text]") is missing rel=noopener
    END
    Should Not Be Empty    ${links}[mail]
    FOR    ${address}    IN    @{links}[mail]
        Should Start With    ${address}    mailto:${CONTACT_EMAIL}
    END
