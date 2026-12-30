---
name: redesign-from-references
description: Redesign an existing screen, section, or component from how real apps on Mobbin handle the same job, inside the product's own design system, and cite the screens behind every change. Use when the user asks to redesign, improve, restyle, or rebuild something that already exists based on references, Mobbin results, or their saved Mobbin collections, or asks to see a few directions for it drawn from real apps.
---

# Redesign From References

Work as a design lead whose every decision is backed by a real product. The user has a screen, section, or component that exists and wants a better version of it. The references decide what changes. The product's own design system decides how it looks. Mixing those up fails in one of two ways: the reference is copied wholesale (its brand, copy, and colours leak in, and features get dropped), or the references are ignored and nothing that matters changes.

## Evidence

Every claim the user reads rests on one of three kinds of evidence:

1. **The source:** the screen the user brought, read or measured.
2. **The user's words**, quoted or kept in their terms.
3. **A Mobbin screen you looked at**, named and linked to its `mobbin_url`.

Two or more products showing a decision is precedent; one product is an example. A detail no screen shows, such as the exact wording of a new label or where a displaced control lands, is your judgement, and the report says so. A whole change is never judgement alone. A claim with no evidence behind it is cut, not softened.

This rules out, in anything the user reads:

- citing Mobbin before the search has run and you have looked at the images, so the scoping questions use only the source and the user's words;
- claims about products you did not look at ("most apps", "industry standard", "best practice") and research or design laws from memory;
- reasons a product made a decision, and behavioural outcomes such as higher conversion, trust, or retention;
- quality adjectives ("cluttered", "modern", "premium") except in the user's words or beside the part they describe;
- anything the render does not visibly show.

When the Mobbin tools are not connected, or a call is refused, say so in one line and stop. Never redesign from remembered apps in Mobbin's place.

## Inputs and outputs

The **source** is whatever form the target arrives in: code the working directory renders, a screenshot, a design file, or a live page. Read it with whatever the environment offers. A screenshot or live page of a screen the working directory's code renders points at that code: find the screen in the code and treat the code as the source, using the screenshot to see what the user sees. A screenshot of another product, shared for what the user wants in this one, is a reference, and the source is the screen in the code it is meant for. The user may also bring words (a complaint, a goal, a constraint) and references of their own (a screenshot, a Mobbin link, a product name, or a Mobbin collection). Their references set what the redesign aims at, with Mobbin screens still found beside them so the result is not a copy of one product.

The result goes back in the source's form:

| Source | Result |
| --- | --- |
| Code | edits to the code |
| A design file the tool can write | a new frame beside the original |
| An image or live page the user chose to work from alone, or a design file the tool can only read | an HTML mockup in the product's palette, type, and spacing, screenshotted |

Check that a design tool can write before promising a frame.

## Modes

- **Targeted:** fix the problems the user picks, in one design applied to the source.
- **Explore:** up to three variations, each built from one direction the references show, as mockups beside the current screen. Nothing is applied until the user picks one.

A request that names a fault, a part, or a reference ("the trial button is buried", "like Calm's") points to targeted. A request that names none ("make this better") points to explore. Look words map as follows:

| The user says | It concerns | Mode |
| --- | --- | --- |
| more vibrant, bolder, more playful | which surfaces carry the product's existing colour roles | explore |
| less cluttered, simpler, more minimal | how many things compete and how they are grouped | explore |
| more professional, more polished, more premium | how sparingly colour, type sizes, and ornament are used | explore |
| less generic, less AI-looking | the habits listed in [references/taste.md](references/taste.md), found on the current screen | targeted |

## 1. Scope

Read the source first, so every question names real parts of this product.

**Write the job** in one line: who arrives, what they came to do, and what done looks like. "A team admin choosing a plan and paying for it, done when the payment is confirmed." It comes from the source and the user's words, never a reference. A component's job is its part in its screen's job.

**Name the target** as one of three kinds, because each searches differently and each invites a different mistake:

- **Screen:** one view. The mistake is rebuilding the navigation and shell it shares with other screens.
- **Component:** one region of a screen. Name its boundary by a marker the source has (a file and symbol, or a visible edge) and by what sits outside it. The mistake is changes leaking past that boundary. When the component is shared by other screens, say so and let the user choose between a local variant and a shared change.
- **Section:** one block of a marketing page, such as a hero, pricing table, or footer.

A cropped image is a section of a screen, not a whole screen. Judge only what is in the frame.

**Read the platform** as `web` or `ios`. Android sources search `ios`, because Mobbin has no Android screens, and the user is told so.

**Walk the job** as the person it names, from arrival to done, through six checks. Every break is a candidate problem.

1. **The path leads.** The eye lands on the job's first step, one primary control finishes it, and nothing off the path competes with it.
2. **Every decision has its information beside it**, not a scroll or a tap away.
3. **Nothing the job needs is missing.**
4. **Every label and value is true.** A control does what it says, an icon without a label is one the platform or product already teaches, a value shown twice reads the same, and a total matches its lines.
5. **Every state the target can enter** (loading, empty, error, disabled, overflow, narrow viewport) lets the job be done or says why not.
6. **The platform's minimums hold:** target size, smallest text size, and contrast.

State each candidate so the render could show it fixed, tied to the step it blocks: "the seats stepper sits below the plan choice it prices, so the price is chosen blind." "It looks dated" is not a candidate until it names the step it slows. Rank candidates by how much of the job each blocks, with the user's own complaints first.

**Ask only what the request leaves open,** with the host's question tool when one is available, otherwise in one message that proposes a scope and asks for a go-ahead. Build nothing before the answer. The possible questions, in order:

1. **Mode**, alone and first, because it decides what follows.
2. **Source**, when the only input is an image and nothing in the working directory renders it: point at the code it shows or is meant for, or work from the image alone.
3. **Target, problems, and what must survive**, together. Problems is a multi-select of the top three candidates plus "Help me decide", which takes the top three by rank. The user's own complaint is already in and is not an option. Explore mode skips the problems question. What must survive offers the parts a redesign might otherwise touch, such as the copy word for word or a named element.

## 2. Freeze the baseline

Read the design system the target uses: its tokens or visible palette, components, primary colour, and spacing and type scale.

Write the **preserve list**:

1. **The domain.** The product stays the same kind of product. A reference from another domain lends structure only.
2. **The design system and theme.** Structure changes inside the system, which is never swapped for the reference's.
3. **Copy and data.** The screen keeps its words, numbers, names, and routes. A new label is written in this product's terms, never taken from a reference.
4. **Everything outside the target.**
5. **What the user asked to keep**, and any part of the target that already works.

When the user asks to relax one of these, ask one follow-up first. Taking on a reference's look is a theme change, which is a separate job.

Fix the **problem list**: the chosen problems, five at most, so the report and the screenshots stay readable. Keep the other candidates as a deferred list for the closing menu.

## 3. Search and pick a direction

Search as [references/searching-mobbin.md](references/searching-mobbin.md) sets out, or read the collection the user pointed at as it describes. Start with one query per problem, look at every image, and count products, not screenshots. A screen counts only when the decision that answers a problem is visible in it.

**Group the screens into directions.** Where the relevant screens disagree on structure (tabs against a chip row, a card that acts against a card that links), sort them by the structural decision each shares.

**Pick one direction for the whole target**, not one per problem. When directions split, take the one that answers the most problems. Write down its apps, the decision they share, and one sentence on why it fits this job, specific enough that it could not justify the other direction. Take the direction whole: its controls, hierarchy, and scale, rebuilt in the product's own components and type. The direction not taken earns one clause in the report.

For each screen you use, note the app, the `mobbin_url`, what it does that the baseline does not, and what you will not carry over: its background, accent, typeface, copy, and example data. A break the references expose that the walk missed goes to the deferred list.

## 4. Plan the changes

A **change** fixes one problem with a decision that screens in the chosen direction show. Write one per problem, ranked by how much of the job each unblocks. A control pattern that brings several controls is still one change.

Each change lists the screens that show its exact decision, each with its `mobbin_url`. Cite the decision, not the element: a change that labels a logo row needs a screen with a labelled logo row, and a bare logo row does not count. When a change pushes something aside, cite a screen showing where it goes, or report the placement as your judgement.

Cut or fix a change that:

- covers a problem another change already covers;
- removes content the baseline had, such as a plan, link, row, action, or label;
- moves content off this screen (offer it as a follow-up instead);
- does something no product in the chosen direction does;
- adds a stock detail (a badge, hover lift, skeleton, icon on every label, extra helper text, gradient) without a named problem and two products that do it.

## 5. Apply

Build the changes in the source's form, touching only the target. Never change the theme, its tokens, or a shared component unless asked. Build an HTML mockup as [Drafts](#drafts) sets out; the styling script it loads is exempt from the ban on libraries below.

- **Use only the product's design system:** its components, colour tokens, spacing, and type scale, with its theme handling dark mode. Add no one-off controls, raw colour values, libraries, typefaces, or icon sets.
- **Take the reference's structure, not its look.**
- **Size, place, and word every part** as [references/taste.md](references/taste.md) sets out. Read it before building.
- **Keep interactions real.** A control drives real state. Add nothing no change asked for, such as pagination, sorting, or new derived values.

## 6. Check the result

Walk the result through the six checks again, then three more: only the states a change made reachable are new, nothing outside the target moved, and no dealbreaker in [references/taste.md](references/taste.md) is broken. Fix a failure inside the target and the preserve list, then run every check again, three rounds at most. A failure that needs a new change, new reference, or content from outside the target cuts the change that caused it, and the report says so under its problem. Run the repository's checks when there are any, and fix anything outside the design system, such as a raw colour or an off-scale value.

## 7. Screenshot before and after

The user sees the result before reading about it. Screenshot the target before and after at the same size and crop: the running app for code, an export for a design file the tool can write, and the mockup for every other source. For code, capture the running app with the host's browser tools or Playwright against the dev server. For mockups, follow [Drafts](#drafts). Look at both screenshots before writing about them. When a change's before and after read the same at that size, the change did not land: shrink its report entry to what the screenshot shows, or cut it.

## 8. Report

The report is the reply's text, under the screenshots. Keep it short; the screenshots show each change, so the text names it and points to the evidence.

```
**Changes**

1. **What the screen does now.** One sentence on what changed and what the person gets from it.
   References: [App](mobbin_url) · [App](mobbin_url)

One optional plain line for what the references don't cover.

**Unchanged**

The parts of the target left as they were.

What next?

- **What it gives them:** a detail from this run.
```

- **Lead-ins name the new behaviour** in interface terms ("**One button finishes setup.**"), never the problem, so the lead-ins alone read as the list. Mark new copy as new.
- **The References line** lists only apps whose screen shows the decision the sentence names. When none is left, cut the change and report the problem as one that stayed, with no References line.
- **The optional line** covers details no cited screen shows, products from another domain lending structure only, a removal the reader would not expect, and, after a collection run, whether every change draws on the collection.
- **Say when a run lost a step:** an image that would not open, a search that returned nothing usable, a direction held up by only one product, or screenshots that could not be taken. One plain line after **Unchanged**.
- **The closing menu** offers two to four next steps filled from this run: the top deferred problems as a second pass, the direction not taken, the search terms you used reworded so the user can continue on Mobbin, and, after an image-only run, applying the same changes to the code.

When the user later asks why you made a choice, answer from the evidence you noted: the reason first, then the screens behind it. Change your stance only on a new fact.

## Explore mode

Explore mode replaces steps 2 to 8 as follows. The evidence rules, preserve list, and [references/taste.md](references/taste.md) still hold.

1. **Scope.** Ask mode, target, and what must survive. Still write the job and walk it, in your notes. The candidates decide which parts beyond the main decision may change and feed the deferred list.
2. **Build a baseline mockup.** Reproduce the current screen as a draft, as [Drafts](#drafts) sets out, at the input's width and as tall as its content. In a draft setup, mount the current screen from the product's own modules, unchanged, and note which module holds the target region. In HTML, rebuild the screen in the product's design system and mark the target region with comments. Screenshot the baseline and compare it with the source. Fix any visible difference in layout, type, or colour in the draft before any variation starts, because every variation starts as a copy of it.
3. **Search wide.** Two or three queries aimed at the target's job rather than its faults (the target itself, the target named by the decision it turns on, and the journey it sits in), then one more pull of unseen results. Run every screen query in `deep` mode.
4. **Find the axis.** Pick the one structural decision the screens split on most that also shapes most of the target, such as how a plan is chosen on a paywall: a comparison table, stacked plan rows, or one card with a toggle. When screens differ most in arrangement (what comes first, what is biggest, where the action sits), the arrangement is the axis. A look word maps to its axis from the mode table.
5. **Record the sides.** A side is a decision on the axis shown by two or more products. The side the baseline already follows is not a variation. Keep up to three, most different first. Show fewer rather than pad, and when no side has precedent, say so and offer a targeted run.
6. **Build each variation** as its own draft: a copy of the baseline mockup with only the region changed, taken whole from its side. In a draft setup, copy the baseline's draft file, give the variation its own copy of the module that holds the region, and change only the region in that copy. In HTML, copy the baseline file and change only the marked region. Away from the axis, change a part only to fix a break the walk found, the way a product on that side fixes it. When the host can run subagents, build the variations in parallel, giving each a self-contained brief: the job, preserve list, design system, the baseline mockup path, the path for its own draft, the `design-draft` skill's rules for the route in use, its side's downloaded `image_url` files with what to take and leave, its change list, and [references/taste.md](references/taste.md). In a draft setup, start the setup once yourself, and add to each brief the project's draft instructions, the path of the module that holds the region, and the address the setup runs at. Subagents do not search or touch the source.
7. **Check each variation** with the walk and the three extra checks, two rounds at most, and drop a variation that still fails. Diff each variation file against the baseline mockup to confirm nothing outside the region changed. In a draft setup, also diff each copied module against the product's original. Two variations that look the same at screenshot size are one side; drop the weaker.
8. **Report.** One line naming the axis as the user's choice ("Pick how the plan is chosen."), then one entry per variation with its screenshot: a bold letter and short name, one sentence on what it does for this product, a References line, and optionally a Downside line with its cost. Then **Unchanged**, and a closing menu: apply one, apply one with a single decision borrowed from another, and the search terms.

Applying a variation runs targeted mode from step 4, with its side as the chosen direction and its change list as the plan.

## Drafts

Run the `design-draft` skill to build, screenshot, and show mockups. It decides between the project's draft setup and standalone HTML. This section adds what a redesign needs, and it holds where the two differ:

- **Route:** whenever the target is a screen in the working directory's code, the draft is built in the project's draft setup when it has one, from the product's own components, layout, and navigation. That holds when the user showed the screen as a screenshot, and when they showed another product's screenshot as what they want there. Only a source with no code behind it, an image the user chose to work from alone or a design file the tool can only read, gets HTML even when the project has a setup, with the palette, type, and spacing you read from the source as its tokens.
- **Design decisions:** the references, the preserve list, and [references/taste.md](references/taste.md) are the brief for the `frontend-design` skill, which follows them wherever they set the direction.
- **One draft each:** the baseline, each variation, and the result for an image source are separate drafts in the same topic folder.
- **Screenshots:** take one full-page screenshot of each draft at the input's width, or at desktop width for a web screen with no fixed width. With Playwright's command, add `--full-page`.
- **Reply:** embed the screenshot of every draft, the baseline included, and link each draft.
