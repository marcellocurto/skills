---
name: create-pull-request
description: Open a ready-for-review GitHub pull request for completed local changes, including any needed commit and push. Use when the user asks to open, create, or publish a PR for work that is already done, or when another skill runs it to publish its work.
---

# Create Pull Request

Publish the completed change as one accurate GitHub pull request that is ready for review.

A request to open the PR authorizes creating a branch when needed, committing the in-scope changes, pushing without force, and creating the PR or updating a matching open one. Do these without pausing to confirm them. The request does not authorize merging, auto-merge, force-pushing, history rewrites, labels, reviewers, assignees, issue edits, or touching unrelated changes.

Stop and report when:

- the change is empty, incomplete, or mixed with changes whose ownership is unclear
- a required check fails or can't run, except in the two cases under **Verify**
- publishing fails

## Choose the target

- Identify the repository receiving the PR and the repository you'll push to. Use the user's target, the linked issue, repository instructions, and remotes to resolve them. Ask if the destination is still ambiguous. For a contribution from a fork, the PR targets upstream and the push goes to the fork.
- Use the base branch the user or project specifies, otherwise the target repository's default branch. Use the current branch for the head unless the user names one. If on the base branch, the fork's default branch, or a detached HEAD, create a branch named for the change.

## Establish the change

- Read the target project's contribution instructions and applicable PR template, the source issue if there is one, and a few recent commits to learn the project's conventions.
- Review the full diff from the merge base with the base branch, plus staged, unstaged, and untracked changes. Never stash, reset, clean, amend, or rebase to make publishing work.
- If an open PR matches both repositories and branches, update it instead of creating another.

## Verify

Run the checks the repository requires. If it names none, run the smallest checks that exercise the changed behavior, plus `git diff --check`. Reuse earlier results, including those another skill hands over, when the code they tested has not changed since. Never weaken tests or bypass failing paths to get a check to pass, and never report a check as run or passing when it did not run.

Two cases don't stop publishing. Report both to the user and describe them where the project asks for verification:

- a check that fails the same way on the base branch, which you confirmed by running it in a separate worktree of the base branch (`git worktree add`), never by checking the base out over your changes, or from the base branch's latest result for it
- a check that can't run here, such as one that needs a tool, runtime, service, or credential this machine doesn't have. Don't install system-level software to run it without asking. Verify the change another way where you can, and say what you did instead.

## Commit and push

Stage and commit only the outstanding changes in scope, in one commit with a message in the repository's style. Leave unrelated staged changes intact.

If a calling skill reviewed the change locally, compare the committed diff with what it reviewed before pushing. If they differ, for example because a commit hook rewrote a file, return to the caller for validation and review of the new diff.

Push the head branch to the chosen head repository without force.

## Write the title and body

Follow the target project's title and body instructions and fill in its applicable PR template. Keep its structure, including required checkboxes, and mark only what you verified. Use the defaults below only for what the project leaves open. When the project specifies the body, don't append default sections.

Write from the committed diff, the source issue, and the check results. Draw on the conversation only for decisions and alternatives that explain the final diff. Keep private review findings, draft replies, and the history of fixes out of the PR. Use everyday words, put the most important point first, and use backticks for code identifiers. Keep the body proportional to the change.

Use `Closes #N` when the PR fully resolves that issue in the target repository and targets its default branch. Otherwise reference the issue without closing it. Follow the project's placement and wording.

Leave out file-by-file change lists, restatements of the diff, secrets, absolute local paths, and raw command output. Write the body to a temporary file outside the repository and pass it with `--body-file`.

### Default format

Title: the outcome in simple words that a reviewer understands without opening the PR, such as "Retry failed webhook deliveries with backoff" rather than "Update webhook logic".

Body, in this order:

```markdown
## Summary

Explain what problem this solves, why it matters, and how behavior changes in two to four sentences. End with the issue reference when there is one.

## Changes

The changes grouped by concern, each with the behavior before and after. Explain decisions a reviewer might question and the alternatives you rejected.

## How to review

Where to start, which parts need careful reading, and which are mechanical, such as renames, moved code, or generated files. Name any specific question you want the reviewer's judgment on.

## Verification

The commands run and their results, and manual checks with what they showed, such as how a UI change looks at each width checked. Say what was not tested and why, including the two cases under **Verify**.

## Risks and non-goals

What could break, such as compatibility, migrations, performance, or security; the known limits of a deliberately simple approach, such as "scans the HTML with patterns rather than parsing it, so logos inside nested `<template>` elements are missed"; and what this PR deliberately does not do. Reviewers and `babysit-pr` judge comments against this section, so name each limit and non-goal plainly.
```

In this format, include Summary and Verification. Include the other sections only when they have real content. A one-file fix usually needs only those two. Omit empty sections and unticked checkboxes.

## Publish and report

For a matching open PR, update it with `gh pr edit` if needed, and run `gh pr ready` if it is a draft. Otherwise run `gh pr create` with explicit `--repo`, `--base`, `--head` (`OWNER:BRANCH` for forks), `--title`, and `--body-file`. Never pass `--draft`. If creation fails or its output is unclear, check whether the PR exists before retrying.

Report the PR URL, the checks run with their results, and any CI checks still pending. For UI changes, show the screenshots you took while checking as Markdown images with absolute local paths; they go in this report instead of in the PR. Leave the PR open. Merge only if the user asks after receiving the URL.
