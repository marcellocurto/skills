---
name: design-critique-loop
description: Improve an existing interface in reviewed rounds, where you change it and three reviewers from different providers score it out of 10 against the user's request and the starting version, with other products' screens as the standard for craft, until every reviewer reaches a target score. Use when the user asks for judged, scored, or critiqued design iterations, a design council or panel, or to keep improving a UI until reviewers rate it 9 or 10 out of 10.
---

# Design Critique Loop

Improve one interface in rounds. Each round, three reviewers read the user's request, compare the interface before and now, measure its craft against reference screens, score it out of 10, and list what holds it back. You fix what you agree with and request a new review, until every reviewer reaches the target.

The loop improves a design whose direction is settled. If the user wants to choose between directions first, show them and start the loop on the one they pick.

## Scope

Before changing anything, write `.tmp/design-critique/<topic>/request.md`:

- **Request:** everything the user wrote about this interface in the conversation, word for word and in order, including feedback on earlier attempts.
- **Target:** the part the user asked to improve, named as narrowly as they named it: "the pricing table", not its page. If you can't tell which part they mean, ask.
- **Purpose:** who uses the target and what for, the domain terms a screenshot doesn't explain, and for each list or set of categories it shows, how many items real use can bring, taken from the code and data model, not the sample on screen.
- **Starting commit:** the commit the work starts from. Before shows this code, and every review reads the change from it.

Only the target changes. Everything else on the screen looks and works the same in every round, and everything the target showed or offered stays reachable inside it. Ask the user before removing anything, moving it out of the target, or changing anything outside it, even when every reviewer asks for it.

## Real code

Change the product's code and screenshot the running app. Asking for this loop is asking for the change to be built, so don't fall back to a mock-up because the design is still being worked out: a mock-up leaves out details the app has, can show data the app never produces, and can drop content without anything breaking. Use the fullest data the project has, such as fixtures and seeds, and add more only the way the app receives data, so every record obeys its rules.

Commit every round, so each can be read and undone on its own:

- Work on a branch, creating one if you start on the default branch. If the working tree holds changes that aren't part of this work, stop and ask the user what to do with them before the first commit.
- Commit each round once its edits and screenshots are done. The commit holds only that round's changes to the product, and its message names the round and the change, such as `Design round 2: pin the position column`.
- Keep `.tmp/design-critique/` out of commits. If git doesn't ignore it, add it to the file `git rev-parse --git-path info/exclude` prints.
- Undo a round with `git revert`, so the history keeps every round.
- Push only when the user asked for a pull request.

Work on an HTML mock-up only when the user asks for one or the conversation is already working on one. Keep one `draft.html` per round folder, the first built from a saved copy of the rendered page so it starts with everything the page has.

## Screenshots

Capture the same set every round, at the same sizes and file names:

- the target at each screen size the product is used on, scrolled or cropped so it fills the image;
- each state the request is about;
- the target holding the most data real use brings, as stated under Purpose;
- every menu, panel, and disclosure of the target, open;
- the whole page once, so a change outside the target shows.

The set captured before any change goes into `round-0/shots/`. It is **Before**, and reviewers see it every round. Later sets go into `round-<n>/shots/`. Look at every image: a blank, half-loaded, or clipped capture wastes the round.

**References** are screenshots of two or three screens from other products that show the craft to reach: those the user pointed to, or those the design was drawn from. Save them in `references/`. They rarely do the target's job, so reviewers don't score them. A reviewer names where the design's craft falls short of one, as a finding. Without any, reviewers have no outside standard for craft, so say so in the report.

## Reviewers

Use Claude Opus 5.5, GPT-6.2 Sol, and Grok 4.7, one per provider and each at high effort, unless the user names others. In T3 Code, start each with `delegate_task` and role `review`; elsewhere, use the harness's subagent tool. If a reviewer's model or provider is unavailable, tell the user and ask how to continue; never substitute one.

Every review is a new agent given [references/reviewer-brief.md](references/reviewer-brief.md) word for word, with its fields filled in. Reviewers edit nothing. Never tell a reviewer the target score or an earlier score: a reviewer who knows the number grades toward it.

## Each round

1. **Change.** In round 1, make the improvement the user asked for, using the `frontend-design` skill when available, and fix the defects they already named. In later rounds, fix the findings you accepted.
2. **Capture** the set, fix what you can see is wrong in it, and commit the round.
3. **Review.** Start the three reviewers together and save each reply to `round-<n>/reviews/<reviewer>.md`. Restart a reviewer once if it fails or gives no score; if that fails too, record `no score`. Read reviews as they arrive, but don't edit files while a reviewer is still reading the checkout.
4. **Decide.** Check each finding against the screenshots and the code. Accept those you agree with, must-fix findings first, then those in the lowest-scoring category. Decline those you disagree with or whose fix would break the scope rules, and write each reason in `round-<n>/notes.md`. The next round's reviewers get the accepted and declined findings with the reasons, so they check the fixes and contest a reason instead of repeating the finding. If a round scored lower than the one before, revert its commit and try a different change.

Before never changes, so neither should its score. When a reviewer scores it more than a point away from the previous round, shift that reviewer's score for the current version by the same amount before comparing rounds.

## When to stop

The target is 9 unless the user names one. Stop when every reviewer scores the current version at or above the target, and none lists a must-fix finding. Don't keep changing the design for a higher score.

Rounds have no limit unless the user sets one. Stop and ask the user when three rounds in a row fail to raise the lowest score, or the remaining findings can only be fixed outside the scope rules. Say what the reviewers still object to and what you would try next: at that point the design needs the user's taste.

## Report

Deliver the best-scoring round, reverting later ones if needed, and run the repository's checks. Show Before and the delivered target side by side, then:

```markdown
## Design critique

Rounds: 3 · Target: 9

| Reviewer | Before | Round 1 | Round 2 | Round 3 |
| --- | --- | --- | --- | --- |
| Opus 5.5 | 4 | 7 | 8.5 | 9 |
| GPT-6.2 Sol | 5 | 7.5 | 9 | 9.5 |
| Grok 4.7 | 4 | no score | 8 | 9 |
```

Before shows the last round's score. Then list:

- the references the reviewers used, or that there were none;
- each round's commit with the one thing it changed;
- every visible change to the target and where it is, and anything now behind a control;
- the findings you declined and why;
- what the reviewers still object to, if the target wasn't reached;
- suggestions that needed new content, new features, or a change outside the target;
- the topic folder path.

If the work ends in a pull request, put this section in its description.
