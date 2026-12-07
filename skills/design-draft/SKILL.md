---
name: design-draft
description: Build design drafts as standalone HTML files outside the product's code, screenshot them, and show them in the reply. Use when the user asks for drafts, mockups, or design directions to look at or compare before anything is built into the product.
---

# Design Draft

Drafts let the user see and compare designs before any of them goes into the product. Use the `frontend-design` skill for every design decision in a draft. This skill adds where drafts live, how to screenshot them, and how to show them.

## Scope

Drafts leave the product untouched. Don't change its source, tests, or dependencies until the user picks a draft and asks you to build it.

When the product already has a design system or brand, build the drafts inside it: its tokens, components, and voice are part of the brief. Break from it only when the brief explicitly asks for a new direction; then treat the existing design as context to improve on, not a constraint.

## Build and screenshot

Build each draft as its own HTML file in `.tmp/drafts/<topic>/`. Screenshot every draft with Playwright's built-in command, at desktop size by default:

```sh
./node_modules/.bin/playwright-core screenshot --viewport-size=1440,900 --wait-for-timeout=1500 "file://$PWD/<draft>.html" <draft>-desktop.png
```

Add a mobile screenshot only when the draft is a web page or web app that people will use on a phone:

```sh
./node_modules/.bin/playwright-core screenshot --viewport-size=390,844 --wait-for-timeout=1500 "file://$PWD/<draft>.html" <draft>-mobile.png
```

When the draft has a fixed size of its own, such as a slide, poster, social image, or desktop app window, take a single screenshot with the viewport set to that size instead. Take no other sizes.

If `node_modules/.bin/playwright-core` is missing, run `bunx playwright-core@<version> screenshot` with the version from the lockfile. Don't capture or record animations; the user opens the file to see them.

## Show the drafts

In the reply, give each draft a short description, a link to its HTML file by absolute path, and its screenshots embedded by absolute path. Don't build anything else to present the drafts, such as a gallery, a wrapper page, or a page that switches between them; put the effort into the drafts themselves.
