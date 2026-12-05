---
name: design-critique-loop
description: Improve an existing interface in rounds, where you redesign it as a skilled designer and three reviewers from different providers compare the new version with the best one so far from two screenshots, until every reviewer rates the best version at a target score. Use when the user asks for judged, scored, or critiqued design iterations, a design council or panel, or to keep improving a UI until reviewers rate it 9 or 10 out of 10.
---

# Design Critique Loop

Improve one interface in rounds. Each round you redesign it as a skilled product and graphic designer would, then three reviewers compare the new version with the best one so far from two screenshots. They rate both and say what holds the better one back. You decide what to change next.

## Setup

- **Target:** the part of the interface the user asked to improve, named as narrowly as they named it, such as "the pricing table" and not its page. If you can't tell which part they mean, ask.
- **Goal:** what the user wants from the change, in their own words, in one or two sentences.
- **Branch:** work on a branch, creating one if you start on the default branch. If the working tree holds changes that aren't part of this work, stop and ask the user what to do with them.
- **Notes:** keep each round's screenshots, reviews, and notes in `.tmp/design-critique/<topic>/round-<n>/`, with the starting version as round 0. If git doesn't ignore `.tmp/design-critique/`, add it to the file `git rev-parse --git-path info/exclude` prints.

Change the product's real code and screenshot the running app with realistic data, so every version shows what the app really shows. Work on an HTML mock-up only when the user asks for one or the conversation is already working on one.

Only the target changes. Remove nothing the target shows or offers without asking the user, and check the diff for that yourself each round.

## Screenshot

Each version gets one screenshot: the target filling a desktop viewport at 1440×900, in its usual state, with the same data and scroll position every round. Use another size or state only when the user asks for it.

## Reviewers

Use Claude Opus 5.5, GPT-6.2 Sol, and Grok 4.7, each at high effort, unless the user names others. In T3 Code, start each with `delegate_task` and role `review`; elsewhere, use the harness's subagent tool. If a reviewer's model or provider is unavailable, tell the user and ask how to continue; never substitute one.

Every review is a new agent given only this prompt and the two screenshots. Never tell it the round, earlier scores, the target score, or which version is new.

> You're a sharp product designer. A and B are two versions of {what the screen is and who uses it, in one line}. The user wants: "{the Goal}". Rate each out of 10 for how well it's designed for that job, where 10 is work you'd be proud to ship in a top product. Say which is better, and name the two things that most hold the better one back. Under 150 words.

## Each round

1. **Design.** Look at the best version's screenshot as a skilled designer would, and decide what to change in hierarchy, typography, spacing, alignment, and colour. Weigh the last round's reviews, act on what you agree with, and design the fix yourself. Use the `frontend-design` skill every round.
2. **Capture** the screenshot and look at it. Fix anything broken, then commit the round with a message that names it and the change, such as `Design round 2: quieter option columns`.
3. **Review.** Copy the best version's and the new version's screenshots into a new `mktemp -d` folder as `A.png` and `B.png` in random order, and note which is which. Start the three reviewers in parallel and save their replies in the round folder. If a reviewer fails, start it once more; if that fails too, record `no score`.
4. **Decide.** The new version becomes the best when at least two reviewers prefer it. Otherwise undo its commit with `git revert`, and try a different idea next round.

## When to stop

The target is 9 unless the user names one. Stop when every reviewer rates the best version at or above the target. There is no round limit unless the user sets one; after three rounds in a row without a new best, stop and show the user the best version and what the reviewers still say holds it back.

## Report

Run the repository's checks. Show the starting version and the best version side by side, then:

```markdown
## Design critique

Target: 9 · Starting version: 4, 5, 4

| Round | Change | Opus 5.5 | GPT-6.2 Sol | Grok 4.7 | Result |
| --- | --- | --- | --- | --- | --- |
| 1 | Grouped the options under one heading | 7 | 7 | 6 | Kept |
| 2 | Moved totals into the footer | 6 | 7 | no score | Reverted |
| 3 | Quieter option columns | 9 | 9 | 9 | Kept |
```

Each score is the reviewer's rating of that round's new version. Then list each kept round's commit, and anything outside the target you changed or removed with the user's agreement. If the work ends in a pull request, put this section in its description.
