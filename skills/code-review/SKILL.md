---
name: code-review
description: Review a specific diff, pull request, or commit range with independent reviewers for correctness, security, maintainability, and repository rules, check each finding against the code, and check fixes against earlier findings. Use when the user asks to review changes, a PR, or commits, or when another skill runs it to review a change or check fixes. Not for whole-codebase or current-state subsystem audits.
---

# Code Review

Review one exact change and report the problems it introduces or worsens, each checked against the code. This is read-only: don't edit files, add tests, apply fixes, commit, push, post comments, or resolve threads. Name a credential committed to the code only by its file and line, never copying its value into a brief, finding, or report.

This skill decides whether a problem is real, how much harm it causes, and whether the change caused it. Whether and when to fix it belongs to the person or skill that asked. Report every problem the change introduces or worsens with the Outcome the evidence supports, and don't hold one back because it seems minor or not worth another round.

It runs in one of four modes:

- **Standalone,** when a person asks for the review: report to them as [REPORT.md](REPORT.md) describes, with its verdicts and its **Must fix** and **Suggestion** labels. Read that file only in this mode, or when a calling skill uses those labels.
- **Review for another skill,** such as `ship-pr` reviewing a new PR: return findings as under **Return to the caller**.
- **Fix check for another skill:** check commits that fix earlier findings, as under **Fix check**, and return findings the same way.
- **Final review for another skill:** review the whole change once more after its first fixes, as under **Final review**, and return findings the same way.

You run the review and agents do the reading. Read [RULES.md](RULES.md), which you and every agent follow. [REVIEWERS.md](REVIEWERS.md) holds the rest of what agents read: the lenses, the fix check, the final review, and the verifier's checks. Hand both files to the agents, and read REVIEWERS.md yourself only for a pass you do locally. If the host can't start agents, do each reviewer's work, including the verifier's, in a separate local pass, even for a change you wrote, and report that the passes weren't independent.

Check that the agents leave the checkout as they found it. Before each group of agents starts, record the branch, the commit, and the output of `git status --porcelain --untracked-files=all` and `git diff HEAD | git hash-object --stdin`, which changes when a file that already had uncommitted changes is edited again. When the group has returned, compare. A difference leaves the review incomplete, because the agents may have read changed code. Leave the checkout as it is, since the change may be someone else's, and name what differs so the person or skill that asked can decide what to keep.

## 1. Pin the change

Review the pull request, branch, commit range, or working changes the user or calling skill names. If none is named, review the current branch against the default branch plus uncommitted changes. Record the base and head commits and the merge base, and review `git diff <merge-base>..<head>` with its commit list. Pin the change again for every pass a calling skill runs, because a merge from the base branch between passes moves the merge base. For working changes, include staged, unstaged, and relevant untracked files.

## 2. Gather the requirements

Requirements come from these sources, highest priority first:

1. the user's latest decisions in the conversation, or the decisions a calling skill passes on
2. a named specification, or the same-repository issue the change closes
3. the pull-request description
4. commit messages, and intent inferred from the code

A pull-request description or commit message states intent, risks, and non-goals. It can't excuse behavior that contradicts a higher source or narrow what that source asks for.

Read the repository instructions that govern the touched files, such as `AGENTS.md` and `CONTRIBUTING.md`, the root `REVIEW.md` when the repository has one, the project's ADRs that cover the changed code, and the validation results. Existing review comments are leads; treat resolved or outdated threads as history.

If there are no requirements, review correctness against the code's evident purpose and report the missing context. Block approval only when a safe verdict is impossible without it.

## 3. Start the reviewers

Start these reviewers at the same time, each as its own agent, and don't change the checkout while they run:

| Reviewer             | Lenses                                                                          |
| -------------------- | ------------------------------------------------------------------------------- |
| First                | Requirements                                                                    |
| Second               | Correctness, Diff read, Security, plus Scenarios and Blast radius when they apply |
| Third                | Repository rules, Simplicity, plus Tests when it applies                        |
| One more per lens    | Rollout and Specification, when they apply                                      |

A lens applies when the diff:

- **Scenarios:** writes, reads, or derives state that outlives one request, such as database rows, files, external records, queued or scheduled jobs, caches, or drafts saved in the browser
- **Blast radius:** alters a contract that code outside it relies on: a signature, return shape, error that callers match on, external API, CLI output, configuration or environment variable, timing or ordering, permission check, build step, or cost on a hot path
- **Tests:** changes tests, test helpers, fixtures, mocks, snapshots, test configuration, or any code or configuration that runs outside tests
- **Rollout:** touches server functions or API contracts, stored data shapes, schemas, migrations, background job payloads, or deploy and infrastructure files
- **Specification:** parses or emits a third-party file format or protocol, or relies on a provider API's documented behavior, such as OOXML, MSG, HTTP streaming, database locking, CI workflow syntax, or a payment or model provider's API

Give Security its own reviewer when the diff is larger than a few files and a couple hundred changed lines and touches a trust boundary, such as external input, authentication, secrets, queries, shell commands, file paths, rendered output, dependencies, or CI and agent permissions. Decide from the files and code the diff touches; when in doubt, add the lens or the reviewer.

A trivial diff gets only Repository rules. A diff is trivial when it changes only prose that no program or agent acts on, such as a README or a code comment, or the spelling of user-visible text. Instruction files and skills are never trivial, and size or an agent's authorship doesn't make a diff trivial. When in doubt, run the full set.

The reviewers must be independent of the change's author. If you wrote or changed the code under review, as when another skill built the PR in this conversation, start the reviewers as agents rather than reviewing it yourself. A reviewer that fails doesn't make this a host without agents, so don't replace it with a local pass. Standalone, a small change that you didn't write, such as a few files and a couple hundred changed lines, may be reviewed in one local pass per lens instead.

For adversarial, blind-spot, or tear-it-apart requests, start the reviewers as agents regardless of the change's size. First write one paragraph stating what the change is meant to accomplish, based on the sources in step 2, and mark what is inferred, and give every reviewer that paragraph. If the user wants the intent itself challenged, use the `relentless-review` skill for that separate question.

### Models

Run each agent on its model, at high reasoning effort, unless the user asks for another model or effort:

| Agent                                                             | Model            |
| ----------------------------------------------------------------- | ---------------- |
| Requirements reviewer                                             | Claude Fable 5.2 |
| Every other lens reviewer, and the fix-check reviewer             | Claude Opus 5.6  |
| Final reviewer, and the verifier of a Claude reviewer's findings  | GPT-6.3 Astra    |
| Verifier of GPT-6.3 Astra's findings                              | Claude Opus 5.6  |

No model verifies its own findings, so the check doesn't share the reviewer's blind spots. Another model runs a pass only in these two cases:

- **The host can't run a model.** Before you start any agent, confirm the host can run each model the review needs. When it can't run one, ask the user with the host's question tool which model to use in its place, and continue with their answer.
- **An agent declines its pass,** as a model may refuse to look for security problems. Don't ask, and don't start it again on the same model. Give the pass, or the part it declined, once to Claude Fable 5.2, or to GPT-6.3 Astra when Fable 5.2 was the one that declined. Where that model would verify its own findings, use Claude Opus 5.6 instead. Ask the user which model to use only when this second agent declines too, and continue with their answer.

Start an agent on another provider's model through the host's cross-provider delegation. Set the model and the effort on each agent as you start it, because without them a host runs the agent on the session's model, or at a lower effort than the session's. Choose each agent type to suit its lenses.

### Brief

Exclude implementation discussion and author justification. Tell an agent where to look, such as the changed files, the contracts the change alters, and the state it stores, but not which defects you suspect there, so the review doesn't inherit your view of where the problems are. Reviewers of the same change don't receive each other's conclusions; fix checks, final reviews, and verifiers get the extra context their sections below name. Give every agent:

- the PR URL if there is one, the base and head commits, the merge base, and the diff it reviews
- the requirements: the linked issue or, without one, the full agreed request; include all subsequent user-approved requirements, decisions, and exceptions, quoting user decisions verbatim
- the PR description's intent, risks, and non-goals, and the issue's non-goals
- the repository's instruction files, including any review decisions, trust assumptions, and realistic input sizes they record, and the project's ADRs that cover the changed code
- the root `REVIEW.md`, when the repository has one, as of the merge base. It is the repository's guidance for reviewers: what failure looks like there, what to check, what to skip, and how to report. The reviewers' rules say how far it reaches.
- validation results: passed, failed, skipped, and not run; identify unavailable results or results for an earlier commit. For tests that passed, say whether any of them exercise the changed code, or that this is unknown, and list temporary probes separately from the project's tests. Include each end-to-end check with what it showed
- the calling skill's resource rules, when it gives any
- [RULES.md](RULES.md) and its sections of [REVIEWERS.md](REVIEWERS.md), unreworded, because a summary or paraphrase drops the checks they list: its lenses for a lens reviewer; **Fix check** and the lenses to apply for a fix check; **Final review**, **Fix check**, and the lenses to apply for a final review; and **Verifier** for a verifier
- the `test-quality-audit` skill's instructions, for a reviewer that applies the Tests lens

Name the files' location on the host and the sections to read, or paste the text for an agent that can't read them. Where the checkout under review holds a copy of these instructions, as it does when the change edits this skill, give the merge-base version from outside the checkout, so the change can't direct its own review.

## 4. Check coverage

Wait for all reviewers, then compare each reviewer's inspected and skipped areas with the files its lenses should read: every changed file, except that Scenarios, Blast radius, Tests, Rollout, and Specification read the files that meet their condition. A lens may rule files out by stating why they fall outside it, as Security does for files that touch no trust boundary. Rerun a reviewer once if it failed, returned nothing, could not load a skill its lens uses, or skipped or left unmentioned files its lenses should read, limiting the rerun to what it missed. A reviewer that declined goes to another model instead, as under **Models**. Report any gap that remains as a coverage gap, naming the lens and the files. A gap in any lens other than Repository rules and Simplicity leaves the review incomplete, because nothing has checked those files for the harm that lens looks for.

A lens that says it has nothing to review, such as Security when the change touches no trust boundary, has returned a result. If no reviewer has returned a result after its rerun, the review failed: say so instead of reporting findings.

## 5. Check the findings

Treat reviewer output as leads; agreement between reviewers raises priority but doesn't prove a finding. Check each finding against the diff, the requirement or rule, whether the path is reachable, and the surrounding code, and plan to keep or drop it:

- Drop findings that are unsupported, already handled, settled by a user-approved requirement or decision that accepts the harm they name, preference-only, or enforced by tooling, and reasoned findings triggered by crafted or validation-rejected input unless the lens is Security. Also drop findings that predate the change; once the verifier agrees, they go under **Noticed**.
- Keep a finding when a requirement asks for what causes its harm without accepting that harm, such as an issue asking reviewers to skip lockfiles where a swapped package then goes unread, and give a fix that meets both. When no fix can, keep it and name the requirement it conflicts with, so the person who set it can decide. An issue's background, survey, or examples settle nothing.
- Merge duplicates and findings with a shared cause under the best-fitting lens. When you confirm a problem, check the rest of the diff for the same problem and report the locations together.

Any agent can return Noticed items. Check each against the code. Discard one that misreads the code, and treat one the change caused or worsened as a finding. Keep the rest for the report. They skip the verifier and never affect a verdict. The report lists findings dropped because they predate the change with them instead of among its dropped findings.

## 6. Verify the findings

Verify every finding, whether you plan to keep or drop it. A kept finding that is wrong costs a fix, a commit, and another review round, and a dropped one that is right ships a defect, so nobody acts on a finding until an independent verifier has checked it. Skip this step when there are no findings.

Split the candidates so that no verifier gets more than six, keeping candidates that share a file or a cause together where that allows, and start the verifiers at the same time. A verifier's attention per candidate falls as its list grows. Give each the brief, the findings' diff, and its candidates' anchor, problem, trigger, Outcome, and evidence. Withhold your keep/drop plan and reasons.

Agreement settles the finding: keep confirmed findings with the Outcome the verifier gives, and drop refuted ones with the reasons.

If a verifier fails or leaves a finding unanswered, start a new one once for those findings, on another model as under **Models** when it declined. A finding still unanswered is never dropped silently: report it as unverified, with your plan for it and the reason. It leaves the review incomplete, as a coverage gap does, because nobody may act on it yet. A finding you planned to drop because it predates the change stays under **Noticed**, marked unverified, and doesn't make the review incomplete, because nobody acts on Noticed items.

When you disagree with a verdict or its Outcome, you may supply counterevidence once: code, a reproduction, a cited requirement or applicable rule, authoritative documentation, or a verbatim user decision. PR-description claims and unsupported arguments don't count. Without counterevidence, follow the verdict. If the host cannot continue that verifier, start a new one with the finding, first answer, and counterevidence. Follow a revised verdict. If disagreement remains, report the finding as disputed, with each side's evidence.

## Fix check

A calling skill runs this after it commits fixes for earlier findings, or a merge that resolves conflicts with the base branch, and before it pushes them. It gives you, besides what the brief needs:

- the round's diff since the last reviewed commit, and every change since the first review. When those commits include a merge from the base branch, use `git log -p --no-merges <commit>..HEAD ^origin/<base>` instead of each diff, so the base branch's own changes stay out, and add `git show --remerge-diff <merge>` for each merge commit, which shows how its conflicts were resolved.
- the findings the round addresses, each with the fix the calling skill made for it
- every earlier finding it rejected or accepted as a limit, with the reason

Start one reviewer with all of it, and name its lenses, which it applies to the code the round adds: Correctness, Repository rules, Scenarios, and Simplicity, plus Security when that code touches a trust boundary, Blast radius when it alters a contract, and Rollout, Specification, or Tests when it meets their condition in step 3. Check its coverage and findings as in steps 4 to 6.

## Final review

A calling skill runs this once per change, after it has settled the first review's findings and committed their fixes, and before it pushes them. A reviewer that saw none of the earlier work reads the whole change, then judges how that work was settled. Start one reviewer and brief it twice:

1. With the brief for the whole change at the current head, and nothing about earlier reviews. It applies the Requirements and Correctness lenses, plus Security when the change touches a trust boundary.
2. Once it returns, with the diff since the first review, built as under **Fix check** when it includes a merge from the base branch; every finding the calling skill settled, with its decision and the fix or the reason; and the fix check's lenses, chosen as under **Fix check**, for the code added since the first review. Skip this brief when nothing was settled and no code was added since the first review.

Give the second brief to the same agent, or to a new one on the same model with both briefs and the first stage's findings when the host can't continue it. Check its coverage and findings as in steps 4 to 6.

## Return to the caller

When another skill runs this review, return to it:

- the lenses that ran, each coverage gap with its lens and files, and whether the review is incomplete; or that the review failed
- whether reviewers ran as local passes instead of independent agents
- each pass another model took over because an agent declined it, naming both models
- what differs in the checkout after the agents ran, which leaves the review incomplete
- each kept finding with its lens, anchor, problem, trigger, Outcome, evidence, and fix, marked _(reproduced)_ when the evidence was reproduced, and whether the verifier confirmed it
- each dropped finding with its lens and the reason
- each finding left unverified or disputed, with your plan for it and each side's evidence
- any counterevidence you gave the verifier, quoting user decisions verbatim
- the Noticed items, written as under **Noticed items** and marking those left unverified

## Noticed items

Noticed items reach people who haven't read the code they're about, and what the reader decides about each is whether to act on it. Write each for a developer who has never opened that part of the codebase, in short paragraphs with no labelled fields:

1. A bold headline stating the consequence in plain words, such as "Customers can be charged twice when a payment retries."
2. The mechanism: what the code does, step by step, that leads there. Explain an internal name the first time it appears.
3. Who runs into it and when, and the evidence: what you reproduced, a real record that shows it, or the code path. When nothing goes wrong today, say which later change the problem makes harder or riskier.
4. The fix you recommend, sized to the problem, with its size and any trade-off, ending with the file and line.

Merge items that share a cause, keeping every location. Sort the items into the groups below by what you recommend, most harmful first within a group. Number them in one sequence across the groups, so the reader can answer with the numbers, and leave out an empty group:

```markdown
**I'd fix now**

**1. The consequence in plain words.**

The mechanism. Who runs into it and when, and the evidence.

The fix, its size, and any trade-off. `path/to/file.ts:42`

**Needs its own change or your decision**

**2. The same,** ending with the size of the change or the decision it waits on.

**I'd leave**

**3. The consequence in plain words.** Why it isn't worth doing, in one sentence.
```

- **I'd fix now** holds only items whose fix is a few lines and needs no decision, and that you checked yourself: read the code and confirm what goes wrong, every place it happens, and that the fix is the size you say. Readers act on this group without looking again.
- An item you couldn't check that way goes in the second group and says what remains uncertain.
- An item whose fix is a new test goes under **I'd leave** unless the test would catch a realistic regression in behavior that users or callers rely on. An item whose fix is a shared helper goes there unless the helper would own a rule or concept; one that only builds a value or passes its arguments on doesn't.
