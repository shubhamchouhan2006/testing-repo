*** Settings ***
Documentation       SEO and metadata: title, description, canonical address, link-preview tags, structured data,
...                 robots.txt, sitemap.xml, the 404 page and the same-site links. The canonical address always
...                 stays https://dhinex.io, whichever deployment is tested.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           seo    readonly    category-seo


*** Keywords ***
Meta Content Should Be
    [Arguments]    ${attribute}    ${key}    ${expected}
    Get Attribute    css=meta[${attribute}="${key}"]    content    ==    ${expected}

Get Meta Content
    [Arguments]    ${attribute}    ${key}
    ${content}=    Get Attribute    css=meta[${attribute}="${key}"]    content
    RETURN    ${content}


*** Test Cases ***
DHINEX-SEO-001 The home page title is the approved one
    [Documentation]    Page title.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the title.
    ...    Expected: "DHINEX — Platform and AI engineering, cloud to on-prem".
    [Tags]    DHINEX-SEO-001    F-21    feature-metadata    priority-high
    Open Home Page
    Get Title    ==    ${EXPECTED_TITLE}

DHINEX-SEO-002 The title is short enough for search results
    [Documentation]    Title length.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Count the title's characters.
    ...    Expected: 60 characters or fewer.
    [Tags]    DHINEX-SEO-002    F-21    feature-metadata    priority-medium
    Open Home Page
    ${title}=    Get Title
    Length Should Be Between    ${title}    10    60    The title

DHINEX-SEO-003 The meta description has the right length and wording
    [Documentation]    Search snippet.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the description.
    ...    Expected: 120 to 160 characters and starts "Most estates grow faster than anyone can explain them."
    [Tags]    DHINEX-SEO-003    F-21    feature-metadata    priority-high
    Open Home Page
    ${description}=    Get Meta Content    name    description
    Length Should Be Between    ${description}    120    160    The description
    Should Start With    ${description}    ${EXPECTED_DESCRIPTION_START}

DHINEX-SEO-004 The canonical address is https://dhinex.io/
    [Documentation]    Canonical URL.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read <link rel="canonical">.
    ...    Expected: "https://dhinex.io/" on every deployment.
    [Tags]    DHINEX-SEO-004    F-21    feature-metadata    priority-high
    Open Home Page
    Get Attribute    css=link[rel="canonical"]    href    ==    ${CANONICAL_URL}/

DHINEX-SEO-005 Open Graph tags describe the site
    [Documentation]    Link previews.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the og: tags.
    ...    Expected: og:title equals the page title; og:type is website; og:site_name is DHINEX; og:url is https://dhinex.io; og:description is not empty.
    [Tags]    DHINEX-SEO-005    F-21    feature-metadata    priority-medium
    Open Home Page
    Meta Content Should Be    property    og:title    ${EXPECTED_TITLE}
    Meta Content Should Be    property    og:type    website
    Meta Content Should Be    property    og:site_name    DHINEX
    ${url}=    Get Meta Content    property    og:url
    Should Be Equal    ${url.rstrip('/')}    ${CANONICAL_URL}
    ${description}=    Get Meta Content    property    og:description
    Should Not Be Empty    ${description}

DHINEX-SEO-006 The share image is 1200 x 630 and is served
    [Documentation]    Open Graph image.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read og:image and its size tags. 3. Request the image from the tested deployment.
    ...    Expected: Width 1200, height 630, content type image/png, HTTP 200.
    [Tags]    DHINEX-SEO-006    F-23    feature-metadata    priority-medium
    Open Home Page
    Meta Content Should Be    property    og:image:width    1200
    Meta Content Should Be    property    og:image:height    630
    ${image}=    Get Meta Content    property    og:image
    ${path}=    Evaluate    __import__('urllib.parse').parse.urlparse($image).path
    ${response}=    Fetch Path Should Answer    ${path}
    ${type}=    Evaluate    {k.lower(): v for k, v in $response['headers'].items()}.get('content-type', '')
    Should Contain    ${type}    image/png

DHINEX-SEO-007 The Twitter card is a large summary
    [Documentation]    Twitter/X preview.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the twitter:card tag.
    ...    Expected: "summary_large_image".
    [Tags]    DHINEX-SEO-007    F-21    feature-metadata    priority-low
    Open Home Page
    Meta Content Should Be    name    twitter:card    summary_large_image

DHINEX-SEO-008 Structured data describes DHINEX as an organization
    [Documentation]    JSON-LD.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the application/ld+json script.
    ...    Expected: @type Organization; name DHINEX; url https://dhinex.io; email contact@dhinex.io; sameAs includes the LinkedIn page; logo is on https://dhinex.io.
    [Tags]    DHINEX-SEO-008    F-21    feature-metadata    priority-high
    Open Home Page
    ${data}=    Evaluate JavaScript    css=script[type="application/ld+json"] >> nth=0
    ...    (script) => JSON.parse(script.textContent)
    Should Be Equal    ${data}[@type]    Organization
    Should Be Equal    ${data}[name]    DHINEX
    Should Be Equal    ${data}[url]    ${CANONICAL_URL}
    Should Be Equal    ${data}[email]    ${CONTACT_EMAIL}
    Should Contain    ${data}[sameAs]    ${LINKEDIN_URL}
    Should Start With    ${data}[logo]    ${CANONICAL_URL}/

DHINEX-SEO-009 robots.txt allows crawling and names the sitemap
    [Documentation]    Robots directives.
    ...    Preconditions: None.
    ...    Steps: 1. Request /robots.txt.
    ...    Expected: User-Agent "*", "Allow: /", no Disallow lines, and the sitemap https://dhinex.io/sitemap.xml.
    [Tags]    DHINEX-SEO-009    F-22    feature-robots    priority-high
    Open Home Page
    ${response}=    Fetch Path Should Answer    /robots.txt
    ${robots}=    Parse Robots Txt    ${response}[body]
    Should Contain    ${robots}[user_agents]    *
    Should Contain    ${robots}[allow]    /
    Should Be Empty    ${robots}[disallow]
    Should Contain    ${robots}[sitemaps]    ${CANONICAL_URL}/sitemap.xml

DHINEX-SEO-010 The sitemap lists the home page and, when the blog is on, the blog
    [Documentation]    Sitemap content.
    ...    Preconditions: None.
    ...    Steps: 1. Request /sitemap.xml. 2. Read the <loc> addresses.
    ...    Expected: https://dhinex.io is listed. https://dhinex.io/blogs is listed only when the blog is on.
    [Tags]    DHINEX-SEO-010    F-22    feature-sitemap    priority-high
    Open Home Page
    ${response}=    Fetch Path Should Answer    /sitemap.xml
    ${locations}=    Parse Sitemap Locations    ${response}[body]
    ${stripped}=    Evaluate    [loc.rstrip('/') for loc in $locations]
    Should Contain    ${stripped}    ${CANONICAL_URL}
    IF    ${BLOG_EXPECTED}
        Should Contain    ${stripped}    ${CANONICAL_URL}/blogs
    ELSE
        Should Not Contain    ${stripped}    ${CANONICAL_URL}/blogs
    END

DHINEX-SEO-011 The H1 matches the hero headline
    [Documentation]    Main heading text.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read the H1.
    ...    Expected: "Where complexity meets clarity."
    [Tags]    DHINEX-SEO-011    F-06    feature-headings    priority-medium
    Open Home Page
    Get Text    css=h1    ==    ${HERO_HEADLINE}

DHINEX-SEO-012 The not-found page has its own title
    [Documentation]    404 metadata.
    ...    Preconditions: None.
    ...    Steps: 1. Open an unknown address. 2. Read the title.
    ...    Expected: HTTP 404 and the title "Page not found — DHINEX".
    [Tags]    DHINEX-SEO-012    F-20    feature-metadata    priority-medium
    ${status}=    Open Site Page    /qa-seo-missing-page
    Should Be Equal As Integers    ${status}    404
    Get Title    ==    ${NOT_FOUND_TITLE}

DHINEX-SEO-013 The page is set up for mobile screens
    [Documentation]    Viewport meta tag.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Read <meta name="viewport">.
    ...    Expected: It contains width=device-width and initial-scale=1.
    [Tags]    DHINEX-SEO-013    F-21    feature-metadata    priority-medium
    Open Home Page
    ${content}=    Get Meta Content    name    viewport
    Should Contain    ${content}    width=device-width
    Should Contain    ${content}    initial-scale=1

DHINEX-SEO-014 Every same-site link and asset on the home page answers 200
    [Documentation]    No broken internal links.
    ...    Preconditions: None.
    ...    Steps: 1. Open the home page. 2. Scroll through. 3. Collect the same-site page links, images and icons. 4. Request each.
    ...    Expected: Every request answers HTTP 200 (a link to a page that the build leaves out, such as /blogs with the blog off, is reported).
    [Tags]    DHINEX-SEO-014    F-01    feature-links    priority-high
    Open Home Page
    Scroll Page Through
    ${paths}=    Evaluate JavaScript    ${None}
    ...    () => { const out = new Set(); for (const a of document.querySelectorAll('a[href]')) { const href = a.getAttribute('href'); if (href.startsWith('#') || href.startsWith('mailto:')) continue; const u = new URL(href, location.href); if (u.origin === location.origin) out.add(u.pathname + u.search); } for (const i of document.querySelectorAll('img[src]')) { const u = new URL(i.getAttribute('src'), location.href); if (u.origin === location.origin) out.add(u.pathname + u.search); } return Array.from(out).sort(); }
    ${bad}=    Create List
    FOR    ${path}    IN    @{paths}
        ${response}=    Http    ${path}
        IF    ${response}[status] != 200
            Append To List    ${bad}    ${path} -> ${response}[status]
        END
    END
    Should Be Empty    ${bad}    Same-site links that do not answer 200: ${bad}

DHINEX-SEO-015 The live site does not ask search engines to stay away
    [Documentation]    No noindex on production.
    ...    Preconditions: Production run.
    ...    Steps: 1. Open the home page. 2. Look for a robots meta tag or an X-Robots-Tag header with noindex.
    ...    Expected: Neither exists.
    [Tags]    DHINEX-SEO-015    F-22    feature-robots    priority-high    env-live-only
    Skip Unless Env    production
    Open Home Page
    Get Element Count    css=meta[name="robots"][content*="noindex"]    ==    0
    ${response}=    Http    /
    ${headers}=    Lowercase Keys    ${response}[headers]
    ${robots_header}=    Evaluate    $headers.get('x-robots-tag', '')
    Should Not Contain    ${robots_header}    noindex
