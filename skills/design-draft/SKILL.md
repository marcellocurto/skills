---
name: design-draft
description: Build design drafts in the project's own draft setup, or as standalone HTML files where that doesn't apply, screenshot them, and show them in the reply without changing the product. Use when the user asks for drafts, mockups, or design directions to look at or compare before anything is built into the product, or when another skill runs it.
---

# Design Draft

Drafts let the user see and compare designs before any of them goes into the product. Use the `frontend-design` skill for every design decision in a draft. This skill adds where drafts are built, how to style and screenshot them, and how to show them.

## Scope

Drafts leave the product untouched. Don't change its source, tests, or dependencies until the user picks a draft and asks you to build it. A folder the project sets aside for drafts isn't product source.

When the product already has a design system or brand, build the drafts inside it: its tokens, components, and voice are part of the brief. Break from it only when the brief explicitly asks for a new direction; then treat the existing design as context to improve on, not a constraint.

## Choose where to build

Before building anything, check whether the project's instructions, such as `AGENTS.md` and the documents it points to, describe a draft setup: a place for drafts that can import the product's own code.

- **Draft setup:** build there when the project has one.
- **Standalone HTML:** build HTML files when the project has no draft setup. Also build HTML, even with a setup, when the brief explicitly asks for a look outside the design system, or when the draft isn't a screen of the product, such as a slide, poster, or social image.

On both routes, each draft is one file in the topic's folder, the file you link and screenshot, however many drafts the user asks for. In a draft setup, a draft can also have its own copies of the modules it changes. Don't put several drafts in one file or build a page that switches between them.

### In a draft setup

Follow the project's instructions for where drafts go, how to name them, how to run and screenshot them, and when to delete them. Expect the project's checks, such as linting and type checking, to cover drafts too, and keep them passing.

Import whatever the draft needs that the product already has: components, layouts, styles, icons, copy, domain logic, data, and fixtures. Don't redraw or rewrite any of it.

Never edit a product module for a draft. Copy the module the design changes, and change the copy. Copy an unchanged module only when it imports a changed one, so that it imports the copy. For example, to restyle a button on a page, copy the button and the page, change the button's copy, and point the page's copy at it. If the page gets the button through a toolbar, copy the toolbar too.

A draft's copies belong to that draft alone. Within the project's rules for where drafts go, put them where no other draft writes, such as a folder named after the draft. Drafts built side by side, by you or by parallel agents, then never share or overwrite a copy.

### As standalone HTML

Build each draft as an HTML file in `.tmp/drafts/<topic>/`. Load local images, fonts, and scripts that several drafts share by relative path instead of repeating them in each file. HTML can't import markup, so when several drafts vary one screen, start each as a copy of the same file and change only the part it is about.

## Style with Tailwind

Style drafts with Tailwind utility classes and the project's theme tokens. Write a custom CSS class only for what utilities cannot express, such as a keyframe animation. In a draft setup, the project's own styling rules decide: prefer utilities over hand-written CSS classes wherever the project uses Tailwind, and style the way the project does where it doesn't.

A standalone HTML draft loads Tailwind's browser build with `<script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>` and declares the project's tokens in an `@theme static` block inside a `<style type="text/tailwindcss">` element. Plain `@theme` leaves out tokens that no utility class uses, so a token used only in an SVG attribute, an inline style, or a script would be undefined. The browser build comes from a CDN, so an HTML draft opened without a network connection shows unstyled.

## Screenshot

Screenshot every draft at desktop size, 1440×900, by default. Add a phone screenshot, 390×844, only when the draft is a web page or web app that people will use on a phone. When the draft has a fixed size of its own, such as a slide, poster, social image, or desktop app window, take a single screenshot at that size instead. When a skill that runs this one sets other sizes, use those instead. Take no other sizes.

In a draft setup, use the project's screenshot command. For HTML drafts, or when the project has no such command or it can't capture the size you need, use Playwright's built-in command from the project root:

```sh
./node_modules/.bin/playwright-core screenshot --viewport-size=1440,900 --wait-for-timeout=1500 "<address>" .tmp/drafts/<topic>/<draft>-desktop.png
```

`<address>` is `file://$PWD/.tmp/drafts/<topic>/<draft>.html` for an HTML draft, and the address the draft runs at for one in a draft setup. For the phone size, use `--viewport-size=390,844` and save to `.tmp/drafts/<topic>/<draft>-mobile.png`. If the project's instructions name another place for screenshots, save them there.

If `node_modules/.bin/playwright-core` is missing, run `bunx playwright-core@<version> screenshot` with the version from the lockfile, or the latest version when no lockfile names one. If the command reports that its browser isn't installed, run `bunx playwright-core@<version> install --only-shell chromium` with the same version, then take the screenshot again. Don't capture or record animations; the user opens the draft to see them.

## Show the drafts

In the reply, give each draft a short description and its screenshots embedded by absolute path. Link an HTML draft by the absolute path of its file. For a draft in a draft setup, link its source file by absolute path and give the address it runs at.

Don't build anything else to present the drafts, such as a gallery or a wrapper page; put the effort into the drafts themselves.
