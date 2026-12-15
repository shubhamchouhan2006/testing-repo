*** Settings ***
Documentation       Blog: index, category filter, posts, RSS feed, and the "blog is off" state. Which half applies
...                 depends on the deployment: develop/staging builds show the blog (with draft posts), the live site
...                 hides it. Set the blog_visible setting to override the default (off on production, on elsewhere).
...                 SOURCE-DERIVED: written from the develop source; the live site cannot show these pages, so
...                 selectors are unverified until a staging run is approved.
Resource            ../../resources/regression/common.resource
Resource            ../../resources/regression/pages/home.resource
Resource            ../../resources/regression/pages/header.resource
Resource            ../../resources/regression/pages/blog.resource
Suite Setup         Open Suite Browser
Suite Teardown      Close Suite Browser
Test Setup          Open Fresh Page
Test Tags           blog    readonly    category-blog    unverified-selector


*** Test Cases ***
DHINEX-BLOG-001 With the blog off, /blogs shows the not-found page
    [Documentation]    Blog hidden on the live site.
    ...    Preconditions: blog_visible is false (production default).
    ...    Steps: 1. Open /blogs.
    ...    Expected: The not-found page ("This page drifted out of orbit.") is shown. The status is 404 once the host serves it so (a known difference on some hosts: see the docs).
    [Tags]    DHINEX-BLOG-001    F-17    feature-blog-off    priority-high
    Skip If Blog Is Expected
    ${status}=    Open Site Page    /blogs
    Get Text    css=h1    ==    This page drifted out of orbit.
    Should Be True    ${status} in (200, 404)    /blogs answered HTTP ${status}.

DHINEX-BLOG-002 With the blog off, the menu and the sitemap do not mention it
    [Documentation]    No dead entry points.
    ...    Preconditions: blog_visible is false.
    ...    Steps: 1. Open the home page. 2. Open "How we work". 3. Read the sitemap.
    ...    Expected: No "Field notes" link, no #blog section, and no /blogs entry in the sitemap.
    [Tags]    DHINEX-BLOG-002    F-17    feature-blog-off    priority-medium
    Skip If Blog Is Expected
    Open Home Page
    ${panel}=    Open Nav Menu    How we work
    Get Text    ${panel}    not contains    Field notes
    Get Element Count    id=blog    ==    0
    ${response}=    Fetch Path Should Answer    /sitemap.xml
    Should Not Contain    ${response}[body]    /blogs

DHINEX-BLOG-003 With the blog on, /blogs shows the blog heading and the RSS link
    [Documentation]    Blog index content.
    ...    Preconditions: blog_visible is true.
    ...    Steps: 1. Open /blogs.
    ...    Expected: HTTP 200; title "Blog — DHINEX"; H1 "Notes from the field, from platforms we build and run."; an "RSS feed" link to /blogs/rss.xml; a breadcrumb Home > Blog.
    [Tags]    DHINEX-BLOG-003    F-17    feature-blog    priority-high
    Skip If Blog Is Not Expected
    Open Blog Index
    Get Title    ==    ${BLOG_TITLE}
    Get Text    css=main h1    ==    ${BLOG_HEADING}
    Wait For Elements State    ${RSS_LINK}    visible
    Get Text    ${BREADCRUMB}    contains    Home

DHINEX-BLOG-004 The category filter offers All and the categories in use
    [Documentation]    Filter buttons.
    ...    Preconditions: Blog on; posts in at least two categories.
    ...    Steps: 1. Open /blogs. 2. Read the "Filter posts by category" group.
    ...    Expected: The first button is "All" and is pressed; every other button is a documented category.
    [Tags]    DHINEX-BLOG-004    F-17    feature-blog    priority-medium
    Skip If Blog Is Not Expected
    Open Blog Index
    Wait For Elements State    ${CATEGORY_FILTER}    visible
    ${texts}=    Get Visible Texts    ${CATEGORY_FILTER} >> button
    Should Be Equal    ${texts}[0]    All
    Get Attribute    ${CATEGORY_FILTER} >> button >> nth=0    aria-pressed    ==    true
    ${unknown}=    Evaluate    [t for t in $texts[1:] if t not in $BLOG_CATEGORIES]
    Should Be Empty    ${unknown}    Unknown categories: ${unknown}

DHINEX-BLOG-005 Choosing a category narrows the posts and updates the count
    [Documentation]    Filter behaviour.
    ...    Preconditions: Blog on; posts in at least two categories.
    ...    Steps: 1. Open /blogs and note the post count. 2. Click the second category button.
    ...    Expected: That button becomes pressed and the count is lower than or equal to the count for All.
    [Tags]    DHINEX-BLOG-005    F-17    feature-blog    priority-medium
    Skip If Blog Is Not Expected
    Open Blog Index
    ${all}=    Shown Post Count
    ${count}=    Get Element Count    ${CATEGORY_FILTER} >> button
    Skip If    ${count} < 3    Fewer than two categories have posts, so there is nothing to filter.
    Click    ${CATEGORY_FILTER} >> button >> nth=1
    Get Attribute    ${CATEGORY_FILTER} >> button >> nth=1    aria-pressed    ==    true
    ${filtered}=    Shown Post Count
    Should Be True    ${filtered} <= ${all}    Filtered count ${filtered} is above the full count ${all}.

DHINEX-BLOG-006 The first post opens with its heading, facts and breadcrumb
    [Documentation]    Post page content.
    ...    Preconditions: Blog on; at least one post.
    ...    Steps: 1. Open /blogs. 2. Open the first post.
    ...    Expected: HTTP 200; one H1; facts "Published", "Read time", "Author"; breadcrumb Home > Blog > Post; link "All posts" to /blogs.
    [Tags]    DHINEX-BLOG-006    F-18    feature-blog    priority-high
    Skip If Blog Is Not Expected
    ${path}=    Open First Blog Post
    Get Element Count    css=main h1    ==    1
    Get Text    css=main dl    contains    Published
    Get Text    css=main dl    contains    Read time
    Get Text    css=main dl    contains    Author
    Get Text    ${BREADCRUMB}    contains    Blog
    Get Attribute    css=main a:has-text("All posts")    href    ==    /blogs

DHINEX-BLOG-007 A post declares its canonical address and BlogPosting data
    [Documentation]    Post metadata.
    ...    Preconditions: Blog on; at least one post.
    ...    Steps: 1. Open the first post. 2. Read the canonical link and the JSON-LD.
    ...    Expected: Canonical is https://dhinex.io + the post path; JSON-LD @type is BlogPosting with a headline.
    [Tags]    DHINEX-BLOG-007    F-18    feature-blog    priority-medium
    Skip If Blog Is Not Expected
    ${path}=    Open First Blog Post
    Get Attribute    css=link[rel="canonical"]    href    ==    ${CANONICAL_URL}${path}
    ${types}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(document.querySelectorAll('script[type="application/ld+json"]')).map((s) => JSON.parse(s.textContent)).filter((d) => d['@type'] === 'BlogPosting').map((d) => d.headline)
    Should Not Be Empty    ${types}    No BlogPosting JSON-LD found.

DHINEX-BLOG-008 The RSS feed is valid and lists the posts
    [Documentation]    RSS feed.
    ...    Preconditions: Blog on.
    ...    Steps: 1. Request /blogs/rss.xml.
    ...    Expected: HTTP 200 and XML; channel title "DHINEX Blog"; the number of items equals the number of posts on the index.
    [Tags]    DHINEX-BLOG-008    F-19    feature-blog    priority-medium
    Skip If Blog Is Not Expected
    Open Blog Index
    ${paths}=    Blog Post Paths
    ${response}=    Fetch Path Should Answer    ${BLOG_RSS_PATH}
    ${feed}=    Parse Rss Feed    ${response}[body]
    Should Be Equal    ${feed}[title]    DHINEX Blog
    ${items}=    Get Length    ${feed}[items]
    ${posts}=    Get Length    ${paths}
    Should Be Equal As Integers    ${items}    ${posts}    The feed has ${items} items but the index links ${posts} posts.

DHINEX-BLOG-009 With the blog on, the menu offers "Field notes" and the sitemap lists /blogs
    [Documentation]    Entry points.
    ...    Preconditions: Blog on.
    ...    Steps: 1. Open the home page. 2. Open "How we work". 3. Read the sitemap.
    ...    Expected: A "Field notes" link to /blogs exists and the sitemap lists https://dhinex.io/blogs.
    [Tags]    DHINEX-BLOG-009    F-17    feature-blog    priority-medium
    Skip If Blog Is Not Expected
    Open Home Page
    ${panel}=    Open Nav Menu    How we work
    Get Attribute    ${panel} >> a:has-text("Field notes")    href    ==    /blogs
    ${response}=    Fetch Path Should Answer    /sitemap.xml
    ${locations}=    Parse Sitemap Locations    ${response}[body]
    Should Contain    ${locations}    ${CANONICAL_URL}/blogs
