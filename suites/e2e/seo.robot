*** Settings ***
Documentation       What search engines and link previews read: title, description, canonical URL, structured
...                 data, share cards, robots.txt and the sitemap.
Resource            ../../resources/common.resource
Resource            ../../resources/pages/home.resource
Resource            ../../resources/pages/page_head.resource

Suite Setup         Open Site Browser
Suite Teardown      Close Site Browser
Test Setup          Open Fresh Page


*** Test Cases ***
Home page title, description, canonical URL and company data are set for search
    [Documentation]    The home page has a branded title under 60 characters, a 50-160 character description, its canonical URL, a language and Organization data.
    [Tags]    TC-0025    seo    smoke    regression
    Open Home Page
    ${title}=    Get Title    ^=    DHINEX
    Length Should Be Between    ${title}    10    60    The page title
    ${description}=    Get Meta Content    name    description
    Length Should Be Between    ${description}    50    160    The meta description
    Get Attribute    ${CANONICAL_LINK}    href    ==    ${CANONICAL_URL}
    Get Attribute    css=html    lang    ==    en
    ${organization}=    Get Organization Data
    Dictionary Should Contain Item    ${organization}    @type    Organization
    Dictionary Should Contain Item    ${organization}    name    DHINEX
    Dictionary Should Contain Item    ${organization}    url    ${CANONICAL_URL}
    Dictionary Should Contain Item    ${organization}    email    ${CONTACT_EMAIL}

Share cards carry the title, the description and a 1200x630 image
    [Documentation]    Open Graph and Twitter tags describe the page, and the share image they point to exists as a PNG.
    [Tags]    TC-0026    seo    regression
    Open Home Page
    ${title}=    Get Title
    Meta Content Should Be    property    og:title    ${title}
    Meta Content Should Be    property    og:type    website
    Meta Content Should Be    property    og:site_name    DHINEX
    Meta Content Should Be    property    og:url    ${CANONICAL_URL}
    ${description}=    Get Meta Content    property    og:description
    Length Should Be Between    ${description}    50    200    The share description
    Meta Content Should Be    property    og:image:width    1200
    Meta Content Should Be    property    og:image:height    630
    Meta Content Should Be    name    twitter:card    summary_large_image
    ${image}=    Get Meta Content    property    og:image
    Should Start With    ${image}    ${CANONICAL_URL}/
    ${path}=    Site Path Of    ${image}
    ${response}=    Response Status Should Be    ${path}
    Should Be Equal    ${response.headers}[content-type]    image/png

Robots file and sitemap let search engines find the home page
    [Documentation]    robots.txt allows crawling and names the sitemap, and the sitemap lists the home page.
    [Tags]    TC-0027    seo    regression
    Open Home Page
    ${robots}=    Response Status Should Be    /robots.txt
    Should Contain    ${robots.body}    Allow: /
    Should Contain    ${robots.body}    Sitemap: ${CANONICAL_URL}/sitemap.xml
    ${sitemap}=    Response Status Should Be    /sitemap.xml
    Should Contain    ${sitemap.body}    <loc>${CANONICAL_URL}</loc>
