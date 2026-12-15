*** Settings ***
Documentation       "Our platforms", the products story (components/sections/ProductsStory.tsx): CloudLens and
...                 TestForge, a product switcher and a story of an overview plus four steps each. Switchers
...                 change on scroll; a click jumps the scroll, so assertions poll.
Resource            ../common.resource


*** Variables ***
${PRODUCTS_SECTION}     id=products
${PRODUCTS_HEADING}     css=#products h2
${PRODUCT_SWITCH}       css=#products nav[aria-label="Products"]


*** Keywords ***
Go To Products Section
    Scroll To Section    products
    Wait For Elements State    ${PRODUCTS_SECTION}    visible

Product Switch Button
    [Arguments]    ${product}
    RETURN    ${PRODUCT_SWITCH} >> button:has-text("${product}")

Product Story Nav
    [Documentation]    The overview-and-steps track of the open product, e.g. "CloudLens story".
    [Arguments]    ${product}
    RETURN    css=#products nav[aria-label="${product} story"]

Select Product
    [Documentation]    Clicks the product's segment and waits until it is the current one.
    [Arguments]    ${product}
    ${button}=    Product Switch Button    ${product}
    Click    ${button}
    Get Attribute    ${button}    aria-current    ==    true
