*** Settings ***
Documentation       The blog: index /blogs, posts /blogs/<slug> and the RSS feed (app/blogs/*, components/blog/*).
...                 Behaviour depends on the build: develop and staging builds include the draft posts and show the
...                 blog; the live site hides it and answers /blogs with the not-found page. Tests choose their
...                 expectation from blog_visible (default: off on production, on elsewhere).
...                 SOURCE-DERIVED: written from the develop source; the live site cannot show these pages yet.
Resource            ../common.resource


*** Variables ***
${BLOG_HEADING}         Notes from the field, from platforms we build and run.
${CATEGORY_FILTER}      css=[role="group"][aria-label="Filter posts by category"]
${POST_COUNT}           css=main section[aria-labelledby="all-posts"] p[aria-live="polite"]
${POST_CARD_LINKS}      css=main section[aria-labelledby="all-posts"] a[href^="/blogs/"]
${RSS_LINK}             css=main a[href="/blogs/rss.xml"]
${BREADCRUMB}           css=main nav[aria-label="Breadcrumb"]


*** Keywords ***
Open Blog Index
    ${status}=    Open Site Page    /blogs
    Should Be Equal As Integers    ${status}    200    /blogs answered HTTP ${status}, expected 200.

Blog Post Paths
    [Documentation]    The /blogs/<slug> paths linked from the blog index, without duplicates, in page order.
    ${paths}=    Evaluate JavaScript    ${None}
    ...    () => Array.from(new Set(Array.from(document.querySelectorAll('main a[href^="/blogs/"]')).map((a) => a.getAttribute('href')).filter((href) => href !== '/blogs/rss.xml' && href.split('/').length === 3)))
    RETURN    ${paths}

Open First Blog Post
    [Documentation]    Opens the first post linked from the index and returns its path.
    Open Blog Index
    ${paths}=    Blog Post Paths
    Should Not Be Empty    ${paths}    The blog index links to no posts.
    ${status}=    Open Site Page    ${paths}[0]
    Should Be Equal As Integers    ${status}    200    ${paths}[0] answered HTTP ${status}, expected 200.
    RETURN    ${paths}[0]

Shown Post Count
    [Documentation]    The number in "N posts" on the index.
    ${text}=    Get Text    ${POST_COUNT}
    ${count}=    Evaluate    int($text.split()[0])
    RETURN    ${count}
