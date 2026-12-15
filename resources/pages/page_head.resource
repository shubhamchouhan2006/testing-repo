*** Settings ***
Documentation       What a page tells search engines and link previews: title, meta tags, canonical URL and
...                 structured data (app/layout.tsx metadata), plus robots.txt and the sitemap.
Resource            ../common.resource


*** Variables ***
${CANONICAL_LINK}       css=link[rel="canonical"]
${STRUCTURED_DATA}      css=script[type="application/ld+json"]


*** Keywords ***
Get Meta Content
    [Documentation]    The content of <meta name=...> or <meta property=...>, e.g. `name  description`.
    [Arguments]    ${attribute}    ${key}
    ${content}=    Get Attribute    css=meta[${attribute}="${key}"]    content
    RETURN    ${content}

Meta Content Should Be
    [Arguments]    ${attribute}    ${key}    ${expected}
    Get Attribute    css=meta[${attribute}="${key}"]    content    ==    ${expected}

Length Should Be Between
    [Arguments]    ${text}    ${minimum}    ${maximum}    ${what}
    ${length}=    Get Length    ${text}
    Should Be True    ${minimum} <= ${length} <= ${maximum}
    ...    ${what} is ${length} characters; expected ${minimum}-${maximum}: "${text}"

Get Organization Data
    [Documentation]    The schema.org Organization JSON-LD in the page head, as a dictionary.
    ${data}=    Evaluate JavaScript    ${STRUCTURED_DATA}    (script) => JSON.parse(script.textContent)
    RETURN    ${data}

Site Path Of
    [Documentation]    The path and query of an absolute URL on the canonical host, to fetch it from the
    ...    deployment under test instead (fetches from the page are same-origin only).
    [Arguments]    ${url}
    ${path}=    Evaluate JavaScript    ${None}    (url) => { const parsed = new URL(url); return parsed.pathname + parsed.search; }
    ...    arg=${url}
    RETURN    ${path}
