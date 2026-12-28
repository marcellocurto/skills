---
name: ship-pr
description: Implement a GitHub issue or the work agreed in the conversation as a pull request, then review it with independent agents, settle every review comment, and check each round of fixes before it is pushed. Use when the user asks to ship an issue or change end to end, or to build it and then babysit the PR. To only open the PR, use `implement-to-pr`.
---

# Ship PR

Take a request to a settled PR. An implementation agent builds the change with the `implement-to-pr` skill and makes every later fix; you run the `babysit-pr` skill to review the PR and settle its feedback. Never force-push or merge.

You keep the requirements and make every decision, and the agent writes the code. That keeps your context on the request, and you judge each finding as someone who didn't write the code.

## 1. Build and open the PR

Start the implementation agent on Claude Opus 5.6 at high effort. When the session runs on another provider, start it through the host's cross-provider delegation; when the host can't run Opus 5.6, ask the user which model to use instead. Give it:

- the linked issue or the full agreed request, with every user-approved requirement, decision, and exception, quoting user decisions verbatim
- the instruction to follow `implement-to-pr` through opening the PR, to return its final response, and to return any question it needs answered instead of guessing

Answer its questions from the conversation. When the conversation doesn't settle one, ask the user with the host's question tool, wait for the answer, and continue the agent. A question never ends the work. When it returns, confirm the PR exists and that its validation covers the request. Keep the final response for the report.

## 2. Babysit

Run `babysit-pr` on the new PR yourself. Supply the linked issue or full agreed request, all subsequent user-approved requirements, decisions, and exceptions (quoting user decisions verbatim), and the validation results. It runs the reviews and settles agent and human feedback.

Have the implementation agent make each batch of fixes. Send it the findings and comments you decided to fix, the fix you want for each, and the checks to rerun. It fixes, validates, checks each changed flow end to end, and commits without pushing. It returns what changed for each finding, the validation results, and the problems it came across outside the fixes. Continue the same agent so it keeps its context; when the host can't, start a new one on the same model with step 1's brief and the PR. Never let it run while a review runs, because reviewers read the same checkout. You push, post, reply, and resolve.

## Report

Write the report for someone who wants to understand how their codebase changed, not what the agents did. The review history stays on GitHub. Use plain words, explain an internal name the first time it appears, and leave out empty parts:

```markdown
## [#123](PR URL): the outcome in plain words

Ready to merge, or what the user chose to leave open. What passed and what didn't run.

**Before you merge:** deploy prerequisites, and what the user chose to leave open, such as unpushed commits or an unresolved defect, with their answer quoted.

### How it works now

What happened before and what happens now, in simple words. Then **For example,** one concrete case from the project's own domain, walked through before and after, such as "A delivery that fails at 10:00 used to be dropped. Now it's retried at 10:01, 10:05, and 10:30, then marked failed." For UI changes, the checked screenshots of the head version, as Markdown images with absolute local paths and captions.

### What to know

**The point in a few words.** One short paragraph for each kind of fact listed below that applies, most consequential first.

**Read closely:** the one to three places in the diff that need care, and which parts are mechanical.

**Review:** one line with the head commit, the passes run, how many findings were fixed, rejected, or left as follow-ups, and a link to the PR's reviews.

### Noticed, not done
```

**What to know** holds only facts that change how the user would use, deploy, extend, or trust the change. Write one paragraph per kind, and nothing else:

- **Costs and limits:** what the change costs in money, time, or load, and the cases its approach doesn't handle.
- **Differences from the request:** where the work differs from what was asked, and each assumption the request didn't settle.
- **Not verified:** each check that didn't run and each part of the diff a review lens didn't cover, with what it would have caught and what was done instead.
- **Judgment calls:** each finding rejected or accepted as a limit on judgment rather than proof that it's wrong, with the reason and any user decision it relied on, quoted, so the user can overturn it.
- **What review changed:** each fix that changed behavior the user would see, or that showed a limit of the approach.

Under **Noticed, not done**, list the problems from the implementation agent's final response and fix reports, and `babysit-pr`'s follow-ups and noticed problems, as one list, written, grouped, and numbered the way the `code-review` skill writes Noticed items. These often lead to the most useful next changes, so keep every one that holds up.

Never say all checks pass when some didn't run. Name what passed and what didn't run.
