---
name: design-critique-loop
description: Improve an existing interface in rounds, each scored by three independent judges who see only screenshots of the current version and a description of its purpose, until every judge reaches a target score, while every round's draft is kept. Use when the user asks for judged or critiqued design iterations, a design council or panel, or several independent agents to score and improve a UI.
---

# Design Critique Loop

You revise the interface; three judges score it. Each judge sees only the current round's screenshots and the purpose description. Only you see every round, so only you decide whether a revision helped.

## Judges

Use Claude Fable 5.2, Claude Opus 5.5, and Claude Sonnet 5.5, each at high effort, unless the user names other judges. In T3 Code, start each with `delegate_task` (`claude-fable-5-2`, `claude-opus-5-5`, `claude-sonnet-5-5`, effort `high`, role `review`). Elsewhere, use the harness's subagent tool with the same models and effort. If a judge's model is unavailable, tell the user and ask how to continue; never substitute one.

Every judge run is a new agent given only [references/judge-brief.md](references/judge-brief.md), word for word, with the purpose and screenshot paths filled in. Never fork your context, continue an earlier judge, or tell a judge the round, earlier scores, or what changed.

## When to stop

The target score is 9 unless the user gives one ("design critique 7" means 7). Stop as soon as every judge scores at or above the target, even after round 0. Otherwise stop after the third revision and deliver the best round.

## Setup

- **Purpose:** write who uses the interface, what they come to do, and any context the screenshots can't show. Leave out known problems and planned changes. Save it as `.tmp/design-critique/<topic>/purpose.md` and send it unchanged every round.
- **Screenshot set:** the viewports, states, and themes that show the interface doing its job. Capture the same set, at the same size and with the same file names, every round.
- **Scope:** revisions change how the interface presents what it already has. Copy, data, features, the design system, and everything outside the target stay as they are unless the user says otherwise.
- **Known defects** the user already named are fixed before round 0.

## Keeping every round

Each round gets `.tmp/design-critique/<topic>/round-<n>/` with `shots/`, `critiques/`, and `notes.md`. Never edit or delete an earlier round.

- **Code in git:** run `bash <skill-dir>/scripts/rounds.sh save <topic> <n>` once round n's edits are done, and `rounds.sh restore <topic> <n>` to go back. The script snapshots the working tree without touching the branch, index, or stash, refuses to overwrite a round or to restore over unsaved work, and keeps `.tmp/design-critique/` out of git.
- **HTML draft:** each round has its own `draft.html`, copied from the round it builds on.
- **Image or read-only design file:** rebuild it as an HTML draft in the product's palette, type, and spacing, and match it to the source before round 0.

## Each round

1. **Capture** the screenshot set into `shots/` and look at each one; a blank or half-loaded capture wastes the round. For an HTML draft:

   ```sh
   ./node_modules/.bin/playwright-core screenshot --full-page --viewport-size=<width>,<height> --wait-for-timeout=1500 "file://$PWD/<draft>.html" <shot>.png
   ```

   Without a local `playwright-core`, use `bunx playwright-core@<lockfile version> screenshot`. For a running app, use the project's browser commands or Playwright against the dev server.

2. **Judge.** Copy the shots into a new `mktemp -d` folder, so no path reveals the round or project, and start the three judges in parallel on those copies. Save each reply to `critiques/<judge>.md`. If a judge fails or gives no score, start one new run; if that fails too, record `no score`.

3. **Compare.** Check each critique against the screenshots and drop problems they don't show or that fall outside scope. Put this round's shots beside the previous round's and judge the change yourself: a problem the last revision targeted that no judge raises is fixed, and a new problem in a changed region was caused by it. Treat a one-point move from one judge as noise. Write **improved**, **mixed**, or **regressed** in `notes.md`, and track the best round.

4. **Stop or revise.** Check the stop rule. Otherwise start from the best round (restore it if the last round regressed, and don't repeat the change that caused it). Fix at most five problems: first those two or more judges raise, then high-severity ones you confirmed, then ones the last revision caused. Keep what judges list under Keep. Note the changes in `notes.md`, make them in the next round, and save it. Use the `frontend-design` skill when available.

Don't wait idle while judges run; check critiques as they arrive.

## Report

Deliver the best round, restoring it if needed, and run the repository's checks for code. Show round 0 and the delivered round side by side, then:

```markdown
## Design critique

Target: 9 · Delivered: round 2

| Judge | Round 0 | Round 1 | Round 2 |
| --- | --- | --- | --- |
| Fable 5.2 | 6/10 | 8/10 | 9/10 |
| Opus 5.5 | 5/10 | 8/10 | 9/10 |
| Sonnet 5.5 | 6/10 | no score | 9/10 |
```

Then one line per revision with its verdict, problems the judges split on that you left alone, deferred suggestions that needed new content or features, and the topic folder path. If the work ends in a pull request, put this section in its description.
