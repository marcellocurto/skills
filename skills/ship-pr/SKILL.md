---
name: ship-pr
description: Implement a change, review it independently before opening a pull request, and follow CI through completion. Optionally publish reviews and settle feedback on the PR. Use when the user asks to ship an issue or change end to end, to review and fix it before opening a PR, or to build it and then babysit the PR. For implementation and publication alone, use `implement-to-pr`.
---

# Ship PR

Default to **Local review** in both public and private repositories. Use **Published reviews** only when the user or the project's existing agent instructions explicitly ask to babysit the PR or to publish reviews and settle feedback. The user's choice takes precedence. Keep that choice when following up on CI or feedback unless the user changes it. Never force-push or merge.

For either workflow, give the reviewing skill the issue or full agreed request, all subsequent user-approved requirements, decisions, and exceptions (quoting user decisions verbatim), and the latest validation results. Tell it you built the change. Keep the skills' reports for one combined response.

## Local review

Keep the review in this conversation. Don't run the `babysit-pr` skill, post reviews, comments or replies, or resolve threads, even when CI fails or a maintainer comments.

1. Run the `implement-to-pr` skill with **stop before publishing**.
2. Once it returns validated local changes, follow **Review before each push** below.
3. Give the `create-pull-request` skill the details from `implement-to-pr`, the latest validation results, and the reviewed diff. Let it commit, push, and open or update one ready-for-review PR.
4. Follow CI on that PR.

### Review before each push

Run the `code-review` skill as a **review for another skill**. Give it the entire proposed change against the target repository's base branch, including existing branch commits and in-scope staged, unstaged, and untracked files. Keep the exact diff, including new file contents, for comparison before the push.

- If the review fails, is incomplete, lacks independent reviewers, or leaves disputed or unverified findings, stop and report what's unresolved. Leave the work local.
- Fix confirmed findings together, keeping the fixes uncommitted. Leave unrelated **Noticed** items for the report. Stop if the fixes make no progress or need a change of scope or a user decision.
- After any change, including one made by a commit hook, repeat **Validate** from `implement-to-pr` and independently review the entire diff again. Proceed only when a complete independent pass returns no kept findings on the exact diff to be pushed.

### Follow CI

Read the PR state, checks on the current head, and feedback after publication, after each push, and whenever the watch wakes you. Stop if the PR closes, conflicts, or the head changes unexpectedly.

- **Feedback.** Check review threads, review bodies, and conversation comments against the code. Draft replies for the user and leave the threads as they are. Apply feedback only when the user asks.
- **Failing checks.** Read the logs and compare with the target branch. Fix failures the change caused in one batch. Report unrelated failures. Stop if the cause is unclear, fixes make no progress, or CI needs maintainer intervention.
- **Fixes.** Validate the batch and follow **Review before each push**. Use only **Commit and push** from `create-pull-request` for the reviewed batch, then check the new head.
- **Pending checks.** Include expected checks that haven't appeared yet. Use the host's PR watch when available and end the turn while waiting. Otherwise wait with `gh pr checks <url> --watch`. Resume here when checks finish or the host wakes you.

When checks finish, read feedback once more and report. Don't wait for a human review unless the user asks. Stop any active watch before handing back.

## Published reviews

Run the `implement-to-pr` skill through publication. Once it returns a PR, run the `babysit-pr` skill on it for the first independent review, fixes, CI, and replies. Skip the local review workflow.

## Report

When the chosen workflow finishes or stops, report in this order, omitting empty parts:

```markdown
**PR:** the link, and one sentence on what it does.

**Status:** which workflow ran, the head commit, the number of review rounds, what passed, and anything that failed or stopped publication. Identify any changes still local.

**Screenshots:** for UI changes, embed checked screenshots as Markdown images with absolute local paths and captions. Show the head version after UI fixes.

**Couldn't verify:** each check or tool that didn't run, what it would have caught, what you did instead, and what to install to run it; each review lens that didn't cover part of the diff, with the files; and each finding no verifier answered.

**Judgment calls:** assumptions and decisions the issue or conversation didn't settle, and anywhere the work differs from what was asked.

**Review focus:** the one to three places in the final diff that need careful reading, and which parts are mechanical.

**Feedback:** each review finding with its lens, each fix-check finding, and each human comment, with its outcome. Name fixes and their commits when published, reasons for rejecting or dropping findings, accepted limits and where they're recorded, and open decisions. For local review, link each maintainer comment and include the proposed reply here. Quote any user decision used as counterevidence. For an architectural problem, name the root cause and the change you recommend.

**Noticed, not done:** combine all skills' noticed problems and follow-ups, grouped and numbered the way the `code-review` skill writes Noticed items.
```

Never say all checks pass when some didn't run. Name what passed and what didn't run.
