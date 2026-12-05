---
name: design-critique-loop
description: Improve an existing interface in judged rounds, three by default, where you design each round's drafts and three judges compare them with the best version so far from screenshots, while every round's drafts are kept. Use when the user asks for judged or critiqued design iterations, a design council or panel, or several independent agents to score and improve a UI.
---

# Design Critique Loop

You are the designer. Each round you decide what to change and build new drafts; three judges then compare those drafts with the best version so far. Judges are reliable at saying which of two versions serves the goal better and unreliable at saying how to fix a design, so their scores and preferences decide which draft wins, and your own judgment decides what to build next.

## Judges

Use Claude Opus 5.5, Claude Sonnet 5.5, and GPT-6.2 Sol, each at high effort, unless the user names other judges. In T3 Code, start each judge with `delegate_task` (`claude-opus-5-5` and `claude-sonnet-5-5` with effort `high`, `gpt-6.2-sol` with reasoning effort `high`, role `review`). Elsewhere, use the harness's subagent tool. If a judge's model or provider is unavailable, tell the user and ask how to continue; never substitute one.

Every judge run is a new agent given only [references/judge-brief.md](references/judge-brief.md), word for word, with its fields filled in. Never fork your context, continue an earlier judge, or tell a judge the round, earlier scores, which candidate is new, or what changed.

## Rounds

Run three judged rounds unless the user names another number. Stop earlier as soon as every judge scores the best draft 10/10.

## Setup

- **Brief:** write `.tmp/design-critique/<topic>/brief.md` with these four `##` sections, and send it unchanged every round:
  - **Purpose:** who uses the interface, what they come to do, and context the screenshots can't show.
  - **Goal:** what the user wants improved, in their words, including any complaint about the current design.
  - **Fixed:** what drafts may not change, such as copy, data, features, the design system, and everything outside the target, unless the user said otherwise.
  - **Judged region:** the part of the screenshots being judged.
- **Screenshot set:** the viewports, states, and themes that show the interface doing its job. Capture the same set, at the same size and with the same file names, for every draft.
- **Draft data:** fill drafts with realistic, complete data. A truncated list or placeholder text reads to judges as a defect and takes over their critique.
- **Known defects** the user already named are fixed before round 0.

## Keeping every draft

Round 0 is the starting version, kept in `.tmp/design-critique/<topic>/round-0/` with its `shots/` and saved as draft `0`. Each later round gets `.tmp/design-critique/<topic>/round-<n>/` with `notes.md`, `critiques/`, and one folder per new draft named by round and letter (`1a`, `1b`), each holding `shots/`. Never edit or delete an earlier round.

- **Code in git:** once a draft's edits are done, run `bash <skill-dir>/scripts/rounds.sh save <topic> <draft>` (for example `1a`), and `rounds.sh restore <topic> <draft>` to go back to it. The script snapshots the working tree without touching the branch, index, or stash, refuses to overwrite a snapshot or to restore over unsaved work, and keeps `.tmp/design-critique/` out of git.
- **HTML draft:** each draft folder has its own `draft.html`, copied from the draft it builds on.
- **Image or read-only design file:** rebuild it as an HTML draft in the product's palette, type, and spacing, and match it to the source as round 0.

## Each round

1. **Plan.** Write in `notes.md`, before building:
   - your own diagnosis of what most holds the best draft back against the Goal, from its screenshots;
   - each judge observation from the last round, marked acted on or set aside, with one line of reasoning;
   - the idea each new draft tests.

   Act on an observation only when you can see the problem in the screenshots, it matters for the Goal, and you agree with it. Design the response yourself; never apply a judge's wording as the fix. An observation one judge raised about something that didn't change since the panel before is usually noise. Never undo an earlier change only because a judge asked; undo it when it lost a comparison or you can see that it hurt.

   Round 1 explores: build two or three drafts that differ in structure, not detail. If the user already chose a direction, vary within it. Later rounds refine the best draft with one or two drafts. If the last round's draft lost, start again from the best draft and test a different idea, not another version of the one that lost. Use the `frontend-design` skill when available.

2. **Build** each draft from the best draft and save it.

3. **Capture** each draft's screenshot set into its `shots/` and look at every image; a blank, half-loaded, or clipped capture wastes the round. For an HTML draft:

   ```sh
   ./node_modules/.bin/playwright-core screenshot --full-page --viewport-size=<width>,<height> --wait-for-timeout=1500 "file://$PWD/<draft>.html" <shot>.png
   ```

   Without a local `playwright-core`, use `bunx playwright-core@<lockfile version> screenshot`. For a running app, use the project's browser commands or Playwright against the dev server.

4. **Judge.** The candidates are the best draft so far (round 0 in round 1) and this round's new drafts. Shuffle them, label them A, B, C in that order, and record the mapping in `notes.md`. Copy each candidate's shots into a new `mktemp -d` folder as `<label>-<shot>.png`, so no path reveals the round, the project, or which candidate is new. Start the three judges in parallel on those copies and save each reply to `critiques/<judge>.md`. If a judge fails or gives no score, start one new run; if that fails too, record `no score`.

5. **Decide.** A new draft becomes the best when at least two judges score it above the current best. Among several new drafts that qualify, pick the one with the highest total score. Ties keep the current best. Record each candidate's scores, the winner, and the new best draft in `notes.md`, then check the stop rule.

Don't wait idle while judges run; read critiques as they arrive and start planning the next round.

## Report

Deliver the best draft, restoring it if needed, and run the repository's checks for code. Show round 0 and the delivered draft side by side, then:

```markdown
## Design critique

Rounds: 3 · Delivered: 2a

| Round | Compared | Opus 5.5 | Sonnet 5.5 | GPT-6.2 Sol | Best after |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 · 1a · 1b | 6 · 8 · 7 | 6 · 8 · 8 | 5 · 7 · 7 | 1a |
| 2 | 1a · 2a | 8 · 9 | 7 · 9 | 7 · 8 | 2a |
| 3 | 2a · 3a | 9 · 8 | 9 · 9 | 8 · 8 | 2a |
```

Write each judge's scores in the order of the Compared column, and `no score` where a judge gave none. Then add one line per round on the idea it tested and whether it won, the judge observations you set aside and why, suggestions that needed new content or features, and the topic folder path. If the work ends in a pull request, put this section in its description.
