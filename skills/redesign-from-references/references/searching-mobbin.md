# Searching Mobbin

The Mobbin tools' own descriptions cover the basics: one screen, flow, or section per query, the kind of app in the query, no style words, no platform in the query, and an app name filtering to that app. This file adds what they leave out.

## Choosing the tool

| Target | Tool |
| --- | --- |
| A screen, or a component (search the screen it lives on) | `search_screens` with `platform` |
| A section of a marketing site | `search_sections`, which takes no `platform` |
| A journey, or one screen whose place in a journey matters | `search_flows` with `platform`, then pick the screen from the flow |

Keep references to one kind of target. A section reference says nothing reliable about a component, and a whole-screen reference pulls a component redesign out into the shell around it.

## Writing the query

- **Three constraints at most.** A state, step, visible part, or visual trait counts as one ("paywall with plan cards and a free trial button" has two). The type, the domain, and an app name don't count. When the request has more, keep the three that matter most and check the results for the rest by eye. Don't split the rest into a second query about the same target, because each query would find screens with only some of the parts.
- **Every constraint comes from the request or a problem.** Never add parts you expect the target to have, such as plan cards on a paywall.
- **Search at the target's level.** A screen target searches the whole screen, never one card of it.
- **When the task is choosing between options, name the part, not one option.** Search "paywall with plan cards and a free trial button", not "paywall with a yearly toggle". Don't join options with "or", and don't put the problem or a fix in the query.
- **Say each thing once.** "Empty state", "no transactions yet", and "before any are added" are one state. Keep the shortest.
- **Leave out the user's copy, data, and brand.**
- **Use the domain's noun when results stray** ("meditation app paywall"). A product cited from another domain is there for its structure only, and the report says so.

## Mode

`mode` exists on `search_screens` only. Use `standard` for a query with no constraints and `deep` for one with one to three. `deep` drops weak matches, so a short result means few close matches, not that Mobbin has none.

## Getting more results

Changing the query or raising `limit` returns mostly the same matches. To get new results for a query that works, send it again unchanged:

- `search_screens`: the same query and `mode`, with every screen ID already seen in `exclude_screen_ids`.
- `search_sections` and `search_flows`: the next `page`. When `has_next_page` is false, change the query instead.

## Reading results

- **Look at every image.** Judge a screen by what it shows, not its title or metadata.
- **Count products, not screenshots.** Twenty screenshots of one app are one example, cited by the screenshot that shows the decision best.
- **Check `app_name` or `site_name` before citing.** A query naming an app can still return other apps.
- **Prefer a matching job over a matching look.**
- **Keep each cited screen's `mobbin_url`** for the report, and download its `image_url` when a later step needs the full image, since those URLs expire.

## When a search falls short

- **A named product doesn't come up.** Search again with the product's own spelling. On sections, page forward while `has_next_page` is true. On screens and flows, try the other platform when the task isn't tied to one, and cite the result as that platform. If it is still missing, carry on with the category search and describe nothing about the product from memory.
- **Images don't open.** Call again with `image_format` set to `jpg`. A screen you couldn't see is not a reference.
- **The tool refuses the call**, for example over plan limits or sign-in. Stop searching and tell the user the tool's reason, since every retry will be refused. An input error is different: fix the input and call again.

## Collections

When the user points at their saved screens ("my checkout collection", "the screens I saved from Duolingo"), those are the evidence they chose. Read them with `list_collections` and `get_collection_contents` in place of a search. Saves described by app or pattern come from the all-saved list, filtered by `app_name`, `screen_patterns`, `ui_elements`, or flow `actions`. Name the collection back to the user in their words.

- **Search only when allowed.** "Use my checkout collection" means collection only. "Use my collection and anything else you need" allows a search for what it lacks.
- **Check whether it is enough.** Targeted mode needs every chosen problem covered by at least one collection screen and the chosen direction shown by two or more products. Explore mode needs at least two sides, each shown by two or more products, apart from the side the baseline already follows.
- **When it falls short and no search was allowed,** ask one short question before planning: what the collection has, counted by product, what it lacks, and whether to search Mobbin for the gaps (recommended), stay within the collection and treat single products as examples, or wait while the user saves more.
- **When a search joins,** aim it at the gaps only. Collection screens anchor a change wherever they show the decision, and the report names the changes that also draw on screens from outside the collection.
- **Notes on saved items** count like a reference the user brought. A note decides which part of its screen a change takes and breaks ties between directions. It never decides the problems or brings in the reference's look, and the report names a note that wasn't followed and why.
