---
name: implement-to-pr
description: Implement and validate a change, then open a ready-for-review pull request or hand the work back for local review. Use when the user asks to implement an issue or agreed change and open a PR, or when another skill runs it. For independent review and CI follow-up, use `ship-pr`.
---

# Implement to PR

By default, build, validate, and publish. When the user or calling skill asks you to **stop before publishing**, don't commit, push, or create or update a PR.

While you work, leave problems outside the scope unfixed. Name a committed credential only by its file and line, never copying its value. When you start helper agents, ask each to also return the real problems it came across outside its task, with the file and line, who runs into each and when, what goes wrong and how badly, the fix with its size, and its evidence, following the same credential rule and without searching for more. Check every problem a helper agent returns against the code before you report it.

## Build

Follow **Choose the target** in the `create-pull-request` skill. Leave unrelated local changes alone. Read the issue and its comments in the issue's repository, or use the work agreed in the conversation. Don't add anything beyond that.

Follow the target project's contribution instructions, including any required changeset. Add or update tests where the change creates or alters behavior that users or callers rely on; subject to the repository's testing rules, a narrow fix or UI polish that is directly proven does not need a new permanent test unless a realistic regression warrants one. When removing behavior, remove its tests rather than asserting its absence. Read the project's ADRs that cover the code you change. If your change makes one false, update it in the same change, using the `domain-modeling` skill when available. Rewrite the ADR to state what the system now does, or delete it and fix the links to it when its decision no longer holds. Never mark it superseded unless the project documents a different way to revise ADRs.

While you build, lint and format only the files you changed, and run only the tests you wrote or that cover the code you changed.

## Validate

Read through the whole diff and run the checks the project prescribes for this change. Unless it specifies a narrower set, run the full formatting, lint, type, test, and build checks. Follow **Verify** in the `create-pull-request` skill for checks that already fail on the base branch or can't run here. Record those exceptions. Fix other failures using narrow checks, then repeat validation.

Check each changed flow end to end, the way the person or program that relies on it would use it. Run the command, call the endpoint, or drive the interface in a browser, starting the app with the project's own commands. Passing tests don't replace this check. Record the scenario, the result you expected, the result you saw, and the command or interaction that showed it, and keep screenshots of interface changes. Compare interface changes with the project's design guidance, such as its design system or style guide. Without one, use the `frontend-design` skill when available, or otherwise compare them with the screens around them. If a flow fails, fix it and repeat validation on the final code. Record a flow that can't run here like an unavailable check. Skip this step only when the change has nothing a person or program can run, such as documentation or agent instructions, and say so.

## Hand off or publish

Proceed only when the agreed work is complete and validation passes apart from the recorded exceptions. Keep the target and head repositories and branches, issue or agreed request, in-scope changes, decisions and rejected alternatives, and validation results, including what didn't run and why.

- **Stop before publishing:** Return that information and the items for the final response to the caller. If working directly for the user, report what's ready on the local branch in place of a PR link. End here.
- **Publish:** Give that information to the `create-pull-request` skill to commit, push, and open or update the PR. If it stops, report why and what's needed. Otherwise use the final response below in place of its report.

Ask when the request is unclear, a failure remains unexplained, or the code contradicts an assumption the issue relies on. Never merge.

## Final response

This message is for the user, who already knows the request. Keep it short and point to the PR instead of repeating its description. Use these parts in this order, and leave out any part with nothing to say:

```markdown
**PR:** the link, and one sentence on what it does.

**Screenshots:** for UI changes, the screenshots you took while checking, embedded as Markdown images with absolute local paths and a caption saying what each shows. They go here instead of in the PR.

**Couldn't verify:** each check or tool that didn't run, what it would have caught, what you did instead, and what to install to run it. For example: "Java 25 isn't installed, so `./gradlew test` didn't run. I covered the parser with unit tests instead. Install Java 25 to run the full suite."

**Judgment calls:** assumptions and decisions the issue or conversation didn't settle, and anywhere the work differs from what was asked.

**Review focus:** the one to three places that need careful reading, and which parts are mechanical.

**Noticed, not done:** real problems outside the scope that you or your helper agents came across, written and grouped as under **Noticed, not done** below.

**I'd fix now**

**1. The consequence in plain words.**

The mechanism. Who runs into it and when, and the evidence.

The fix, its size, and any trade-off. `path/to/file.ts:42`

**Needs its own change or your decision**

**2. The same,** ending with the size of the change or the decision it waits on.

**I'd leave**

**3. The consequence in plain words.** Why it isn't worth doing, in one sentence.
```

Never say all checks pass when some didn't run. Name what passed and what didn't run.

### Noticed, not done

What the user decides about each item is whether to act on it. Write each for a developer who has never opened that part of the codebase, in short paragraphs with no labelled fields:

1. A bold headline stating the consequence in plain words, such as "Customers can be charged twice when a payment retries."
2. The mechanism: what the code does, step by step, that leads there. Explain an internal name the first time it appears.
3. Who runs into it and when, and the evidence: what you reproduced, a real record that shows it, or the code path. When nothing goes wrong today, say which later change the problem makes harder or riskier.
4. The fix you recommend, sized to the problem, with its size and any trade-off, ending with the file and line.

Merge items that share a cause, keeping every location. Sort the items into the three groups by what you recommend, most harmful first within a group. Number them in one sequence across the groups, so the user can answer with the numbers, and leave out an empty group.

- **I'd fix now** holds only items whose fix is a few lines and needs no decision, and that you checked yourself: read the code and confirm what goes wrong, every place it happens, and that the fix is the size you say. Readers act on this group without looking again.
- An item you couldn't check that way goes in the second group and says what remains uncertain.
- An item whose fix is a new test goes under **I'd leave** unless the test would catch a realistic regression in behavior that users or callers rely on. An item whose fix is a shared helper goes there unless the helper would own a rule or concept; one that only builds a value or passes its arguments on doesn't.
