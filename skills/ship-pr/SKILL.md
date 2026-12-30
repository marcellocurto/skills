---
name: ship-pr
description: Implement a GitHub issue or the work agreed in the conversation as a pull request, or take over an open one, then review it with independent agents in a fixed number of passes, fix what qualifies, resolve conflicts with its base branch, and keep a record of the run that another session can pick up. Use when the user asks to ship an issue or change end to end, or to review an open PR and fix what the review finds. To only open the PR, use `implement-to-pr`.
---

# Ship PR

Take a request to a reviewed PR that merges into its base branch without conflicts. An implementation agent builds the change with the `implement-to-pr` skill and makes every fix. You run each review with the `code-review` skill, decide every finding, push, and keep the run's record. Never force-push or merge.

You keep the requirements and make every decision, and the agent writes the code. That keeps your context on the request, and you judge each finding as someone who didn't write the code.

**The requirements** are the linked issue or the full agreed request, with every user-approved requirement, decision, and exception since, quoting user decisions verbatim. Give them to every agent you start. Name a credential committed to the code only by its file and line, never copying its value into a brief, the record, or the report.

Nobody else reviews or comments on the PR, so the run waits only for the PR's checks, in step 7. Read [RECORD.md](RECORD.md) before step 1: you update the record as each step finishes, and another session continues from it. Read [FINDINGS.md](FINDINGS.md) before you decide the first finding.

## Review budget

Agents review the PR in these passes and no others:

| Pass         | Reads                                                            | Runs                                         |
| ------------ | ---------------------------------------------------------------- | -------------------------------------------- |
| First review | the whole PR                                                     | once, in step 2                              |
| Final review | the whole PR, then how the first review's findings were settled | once, in step 4, even when nothing was fixed |
| Fix check    | commits no pass has read                                         | in step 5, and in the cases below            |

A fix check is added only for a merge that resolves conflicts after the push, a round of fixes for failing checks, and an answer from the user that asks for one. A typical PR gets three passes. Rerunning a reviewer that failed is not a new pass.

## 1. Build or take over the PR

**New work:** start the implementation agent on Claude Opus 5.6 at high effort. When the session runs on another provider, start it through the host's cross-provider delegation; when the host can't run Opus 5.6, ask the user which model to use instead. Give it the requirements and the instruction to follow `implement-to-pr` through opening the PR, to return its final response, and to return any question it needs answered instead of guessing.

Answer its questions from the conversation. When the conversation doesn't settle one, ask the user with the host's question tool, wait for the answer, and continue the agent. A question never ends the work. When it returns, confirm the PR exists and that its validation covers the request. Write the requirements and its final response to the record.

**An open PR the user names:** check it out with `gh pr checkout`; pushes for a PR from a fork go to the fork's branch. Take the requirements from the user's instructions, the linked issue, the PR description, and its commits, in that order, and the validation results from what the description records. When the record already has a folder for the PR, continue from it, as under **Picking up a PR** in RECORD.md; otherwise write the requirements to the record. Start the implementation agent when the first batch of fixes needs it, as above, but with the PR and the instruction to make only the fixes you send instead of building.

## 2. First review

Run `code-review` as a review for another skill on the PR's head. Give it the PR URL, the requirements, and the latest validation results, and tell it that this conversation builds and fixes the PR through an agent, so its reviewers must be independent agents. Give every later pass the same, as they stand when that pass starts.

Decide each finding as FINDINGS.md describes, and record the decisions before any fix starts.

## 3. Fix

Test-merge the base branch first, without touching the checkout. For a PR from a fork, use the base repository's remote in place of `origin`:

```
git fetch origin <base>
git merge-tree --write-tree --name-only --no-messages origin/<base> HEAD
```

It exits with 1 and lists the conflicting files when the merge would conflict.

Send the implementation agent the findings you decided to fix, the fix you want for each, and the checks to rerun. When the test merge conflicts, also tell it to merge the base branch in and resolve the conflicts, and to return a question when a resolution means choosing between what the base branch now does and what the PR does. It fixes, validates, checks each changed flow end to end, and commits without pushing. It returns what changed for each finding, the validation results, and the problems it came across outside the fixes. Continue the same agent so it keeps its context; when the host can't, start a new one on the same model with step 1's brief and the PR. Never let it run while a review runs, because reviewers read the same checkout.

Skip the batch when nothing needs fixing and the test merge has no conflicts.

## 4. Final review

Run `code-review` as a final review on the head the fixes produced, even when step 3 changed nothing, with the inputs its **Final review** section lists, taken from the record. Decide its findings, and send the ones to fix to the implementation agent as in step 3.

## 5. Fix check

When step 4 led to commits, run `code-review` as a fix check on them, with the inputs its **Fix check** section lists. Decide its findings under **Fix-check findings** in FINDINGS.md. Their fixes go out in the same push, and no pass checks them.

## 6. Push

Before pushing, run `gh pr checks <number>`. It reports the checks on the PR's current head, which has been on GitHub since before the first review, so when it reports none, the PR has no checks to wait for. Push once, if there is anything to push.

## 7. Close

After every push, including the ones this step makes, and once after step 6 when it pushed nothing:

1. **Update the PR description:** with `gh pr edit`, add each accepted limit, trust assumption, and policy answer from the record that the description's risks and non-goals don't list yet, adding that section when the description has none. They wait until now so that the final review reads the PR without knowing how earlier findings were settled.
2. **Test-merge** as in step 3. When the base branch has moved and now conflicts, have the implementation agent merge it in and resolve the conflicts, run a fix check on the merge, and push.
3. **Wait for checks** only when the PR has them. Use the host's pull-request watch when it has one, such as `watch_pull_request` in T3 Code, and end your turn until it wakes you; otherwise run `gh pr checks <number> --watch`. Decide each failing check under **Failing checks** in FINDINGS.md. For each one the PR caused, have the implementation agent fix it, run a fix check on the fix, and push. Once every check on the head has finished, stop the host's watch, with `unwatch_pull_request` in T3 Code.
4. **Report** when the head has no conflicts with its base branch, every check on it has finished with each failure decided, and no question is open. Report at once when the PR is closed or merged.

## Ask the user

Needing the user pauses the run and never ends it. Ask with the host's question tool, which T3 Code shows as a question in the thread, and keep your turn open until the user answers. Then act on the answer and continue from the step that paused, with the results of every review that has already returned. Only when the host has no question tool, ask in one message and continue when the user replies. Write each question to the record before you ask it, and the answer once it comes. When the user tells you to leave the rest open, report.

The user may see nothing but the question, so make it stand alone: what happened in plain words, the evidence the case names, the options with what each leads to, and the one you recommend first. Ask about everything that is open in one go. Where a case says to hold, push nothing until the answer.

- **Decision needed:** a finding depends on a product, design, or policy decision you can't make, as under **Policy questions** in FINDINGS.md.
- **Architectural problem:** fixing a finding would change the PR's approach or scope. Name the root cause, the findings that point to it, and the change you recommend, and ask whether to make that change in this PR, accept the limit, or leave it for a separate change.
- **Fixes don't converge:** a fix-check finding needs new logic to fix a security hole, data loss, a crash, a stuck job, or a wrong result on realistic input. Hold. Name the problem, its cause, and the unpushed commits, and ask whether to fix it and run one more fix check, or to revert the fix it sits in and leave the finding open.
- **Review failed or incomplete:** `code-review` reports either, and says why: reviewers that returned nothing, a coverage gap, a finding no verifier answered, or a checkout that differs after its agents ran. Hold. Name the reviewers that failed, each gap with its lens and files, each unanswered finding, what differs in the checkout, and any unpushed commits. Ask whether to run the review again or accept the gaps, how to decide each unanswered finding, and what to keep of a checkout that differs. With accepted gaps, continue with the review's results and note the gaps with the pass in the record; the acceptance covers the same lens and files in later passes.
- **Reviewers disagree:** a final-review or fix-check finding comes back disputed after one exchange of counterevidence. Hold. Give the finding and each side's evidence.
- **Conflict needs a choice:** the implementation agent reports that resolving a conflict means choosing between what the base branch now does and what the PR does. Hold. Describe both behaviors.
- **Checks fail outside the PR:** a required check fails for a cause the PR did not introduce, after one rerun or because it fails the same way on the base branch. Give the check, the lines of its log that show the cause, and why the PR did not cause it. Ask whether to wait until it is fixed on the base branch, fix it in this PR, or finish with the check failing.
- **Checks don't converge:** two rounds of fixes still leave a check the PR caused failing. Say what still fails and what each round changed, and ask whether to keep going.

## Report

Write the report for someone who wants to understand how their codebase changed, not what the agents did. The review history stays in the record, and the report goes there too, as `report.md`. Use plain words, explain an internal name the first time it appears, and leave out empty parts:

```markdown
## [#123](PR URL): the change in plain words

Ready to merge, or what the user chose to leave open. What passed and what didn't run.

**Before you merge:** deploy prerequisites, a required check failing outside the PR, and what the user chose to leave open, such as unpushed commits or an unresolved defect, with their answer quoted.

### How it works now

What happened before and what happens now, in simple words. Then **For example,** one concrete case from the project's own domain, walked through before and after, such as "A delivery that fails at 10:00 used to be dropped. Now it's retried at 10:01, 10:05, and 10:30, then marked failed." For UI changes, the checked screenshots of the head version, as Markdown images with absolute local paths and captions.

### What to know

**The point in a few words.** One short paragraph for each kind of fact listed below that applies, most consequential first.

**Read closely:** the one to three places in the diff that need care, and which parts are mechanical.

**Review:** one line with the head commit, the passes run, how many findings were fixed, rejected, or left as follow-ups, and the path to the record.

### Noticed, not done
```

**What to know** holds only facts that change how the user would use, deploy, extend, or trust the change. Write one paragraph per kind, and nothing else:

- **Costs and limits:** what the change costs in money, time, or load, and the cases its approach doesn't handle.
- **Differences from the request:** where the work differs from what was asked, and each assumption the request didn't settle.
- **Not verified:** each check that didn't run, each part of the diff a review lens didn't cover, each finding no verifier answered, and each review that ran as local passes instead of independent agents, with what it would have caught and what was done instead.
- **Judgment calls:** each finding rejected or accepted as a limit on judgment rather than proof that it's wrong, with the reason and any user decision it relied on, quoted, so the user can overturn it.
- **What review changed:** each fix that changed behavior the user would see, or that showed a limit of the approach.

Under **Noticed, not done**, list the problems from the implementation agent's final response and fix reports, and the follow-ups and Noticed items from every pass, as one list, written, grouped, and numbered the way the `code-review` skill writes Noticed items. For a follow-up, say why it stays out of this PR. These often lead to the most useful next changes, so keep every one that holds up.

Never say all checks pass when some didn't run. Name what passed and what didn't run.
