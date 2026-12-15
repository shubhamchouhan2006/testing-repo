*** Settings ***
Documentation       Reads the links and assets of the open page, for the link checks in tests/links.robot.
...                 Every URL is resolved by the browser, so relative links ("/#about", "#contact") are read
...                 exactly as a visitor's click would follow them.
Resource            ../common.resource


*** Keywords ***
In-Page Anchor Targets
    [Documentation]    Every fragment the page links to on itself, with whether an element has that id.
    ${targets}=    Evaluate JavaScript    ${None}
    ...    () => {
    ...    const ids = new Set();
    ...    for (const link of document.querySelectorAll('a[href]')) {
    ...    const url = new URL(link.getAttribute('href'), location.href);
    ...    if (url.origin === location.origin && url.pathname === location.pathname && url.hash.length > 1) ids.add(decodeURIComponent(url.hash.slice(1)));
    ...    }
    ...    return Array.from(ids).sort().map((id) => ({ id, found: document.getElementById(id) !== null }));
    ...    }
    RETURN    ${targets}

Same-Origin Resources
    [Documentation]    Paths on this site that the page links to or loads as images and icons: page links,
    ...    <img> sources, the favicon, the share image (og:image) and the logo in the structured data.
    ...    Absolute URLs on the canonical host are read as paths, so a staging run checks its own files.
    ${paths}=    Evaluate JavaScript    ${None}
    ...    () => {
    ...    const paths = new Set();
    ...    const add = (value) => { if (!value) return; const url = new URL(value, location.href); if (url.origin === location.origin) paths.add(url.pathname + url.search); };
    ...    const asPath = (value) => { const url = new URL(value); return url.pathname + url.search; };
    ...    for (const link of document.querySelectorAll('a[href]')) { const href = link.getAttribute('href'); if (!href.startsWith('#') && !href.startsWith('mailto:')) add(href); }
    ...    for (const image of document.querySelectorAll('img[src]')) add(image.getAttribute('src'));
    ...    for (const icon of document.querySelectorAll('link[rel~="icon"]')) add(icon.getAttribute('href'));
    ...    const share = document.querySelector('meta[property="og:image"]');
    ...    if (share) add(asPath(share.content));
    ...    const data = document.querySelector('script[type="application/ld+json"]');
    ...    if (data) { const logo = JSON.parse(data.textContent).logo; if (logo) add(asPath(logo)); }
    ...    return Array.from(paths).sort();
    ...    }
    RETURN    ${paths}

Outbound Links
    [Documentation]    Links that leave the site: other hosts (with target and rel) and mailto: addresses.
    ${links}=    Evaluate JavaScript    ${None}
    ...    () => {
    ...    const all = Array.from(document.querySelectorAll('a[href]'));
    ...    const external = all.filter((link) => link.protocol.startsWith('http') && link.origin !== location.origin).map((link) => ({ href: link.href, target: link.target, rel: link.rel, text: (link.innerText || link.getAttribute('aria-label') || '').trim() }));
    ...    const mail = all.filter((link) => link.protocol === 'mailto:').map((link) => link.getAttribute('href'));
    ...    return { external, mail };
    ...    }
    RETURN    ${links}

Anchor Targets Should Exist
    [Documentation]    Waits until an element exists for each id, then fails listing any that never appeared.
    [Arguments]    ${ids}
    ${json}=    Evaluate    json.dumps($ids)    modules=json
    Run Keyword And Ignore Error
    ...    Wait For Function    () => ${json}.every((id) => document.getElementById(id) !== null)
    ${missing}=    Evaluate JavaScript    ${None}    (ids) => ids.filter((id) => document.getElementById(id) === null)
    ...    arg=${ids}
    Should Be Empty    ${missing}    Links point at sections that never appeared: ${missing}
