*** Settings ***
Documentation       The blog. It is switched off on the public site until posts are published
...                 (app/blogs/page.tsx, lib/blog.ts), so these tests check that it stays out of sight.
...                 When the blog launches, replace them with tests for the post list and a post.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/not_found.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Blog stays unlisted while no post is published
    [Documentation]    With no published post, the home page has no link to /blogs and the sitemap does not list it.
    [Tags]    TC-0015    blog    regression
    Open Home Page
    Get Element Count    css=a[href^="/blogs"], a[href*="//dhinex.io/blogs"]    ==    0
    ${sitemap}=    Response Status Should Be    /sitemap.xml
    Should Not Contain    ${sitemap.body}    /blogs

Blog address shows the not-found page while the blog is off
    [Documentation]    A visitor who types /blogs sees the not-found page with a way home, and search engines are told not to index it.
    [Tags]    TC-0016    blog    regression
    Open Site Page    /blogs
    Not Found Page Should Be Shown
    Get Attribute    css=meta[name="robots"]    content    ==    noindex

Blog address answers HTTP 404 while the blog is off
    [Documentation]    /blogs shows the not-found page, so it must answer 404 like every other unknown address, not 200.
    [Tags]    TC-0017    blog    regression    known-issue
    ${status}=    Open Site Page    /blogs
    Should Be Equal As Integers    ${status}    404
    ...    /blogs answered HTTP ${status} while showing "Page not found" (a soft 404)
