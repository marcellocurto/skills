---
name: code-review
description: Review a diff, pull request, or commit range with a parallel three-model council (Claude Opus 5.6, Gemini Neon, and GPT-6.3 Astra at high effort) covering requirements, architecture and composition, correctness, security, rollout, and test quality. Use when the user asks to review changes, a PR, or commits, or when another skill runs it to review a change or verify fixes. Not for whole-codebase audits.
---

# Code Review

Review one exact change and report the real problems it introduces or worsens. This skill is read-only: never edit files, add tests, apply fixes, commit, push, post comments, or resolve threads. Never copy a committed credential's value into any brief, finding, or report—cite only its file and line.

## Modes

- **Standalone:** a user asks for a review. Run the three-model council, check the leads against the code, and write the **Standalone report** below.
- **For another skill** (`ship-pr`, `pr-audit`): run the three-model council and return findings and raw `Noticed` items as under **Return to caller**.
- **Targeted fix check** (when another skill commits non-trivial fixes or resolves merge conflicts): run one independent reviewer (a model that did not write the fixes, at high effort) on just the new commits, as under **Targeted fix check**.

## 1. Pin the change and gather context

Pin the exact pull request, branch, commit range, or working changes. When none is named, review the current branch against the default branch plus uncommitted changes. Record the base repository/remote, base commit, head commit, and merge base, and review `git diff <merge-base>..<head>` with its commit list (for working changes, include staged, unstaged, and relevant untracked files). Recalculate the merge base before every later pass, because merging the base branch moves it.

Record the checkout's branch, `HEAD`, `git status --porcelain --untracked-files=all`, `git diff HEAD | git hash-object --stdin`, and content hashes of any untracked files (`git ls-files --others --exclude-standard -z | xargs -0 -r git hash-object`) before starting reviewers, and compare after they return. If anything differs, leave the checkout alone and report the review incomplete with what changed.

Gather context in priority order (in T3 Code, prefer `pull_request_read` over `gh` for PR metadata and checks):

1. User decisions in the conversation or the calling skill's requirements/goal checklist (highest priority; PR descriptions cannot narrow or override these)
2. Linked issue or specification
3. PR description (intent, risks, and non-goals)
4. Commit messages, applicable repository instruction files (`AGENTS.md`, `CONTRIBUTING.md`, root `REVIEW.md` at the merge base), ADRs covering the touched code, and validation/proof results

If there are no explicit requirements, review against the change's evident purpose and note the missing context.

## 2. Run the three-model council

Start all three independent read-only reviewers **in parallel**, each on its own model at high reasoning effort, all reviewing the full change against the same unified [RUBRIC.md](RUBRIC.md):

| Reviewer   | Native provider (`driverKind`) | Model             | Reasoning option          |
| ---------- | ------------------------------ | ----------------- | ------------------------- |
| Reviewer 1 | `claudeAgent`                  | `claude-opus-5-6` | `effort: "high"`          |
| Reviewer 2 | `antigravity`                  | `gemini-4-neon`   | `thought_level: "high"`   |
| Reviewer 3 | `codex`                        | `gpt-6.3-astra`   | `reasoningEffort: "high"` |

Pin each reviewer explicitly to its native provider, model, and high reasoning option so none fall back to the session's model, a lower effort, or a multi-model harness or proxy (`pi`, OpenRouter, OpenCode, Cursor, Copilot, etc.), even when it lists the same model. In T3 Code, start every council reviewer and targeted fix check as a fresh `delegate_task` (never resuming an author's thread).

- **Missing or failing native provider:** before launching, check that each native provider can run its model. If one is unavailable, unauthenticated, or errors on launch or auth, ask the user with the host's question tool instead of switching providers or dropping the slot.
- **Failure or refusal:** for other failures after launch or an empty reply, retry once on the same native provider. If a model declines a pass (such as a security check) or still fails after retry, continue if at least two reviewers completed and note the missing model honestly; ask the user only when fewer than two reviewers completed.
- **No subagents on host:** run one thorough local pass against [RUBRIC.md](RUBRIC.md) and state clearly that the review was not independent.

### Reviewer brief

Exclude author justifications and your own suspicions about where bugs live; reviewers must not see each other's output. Give every reviewer:

- the PR URL (if any), base commit, head commit, merge base, and the diff/commits to inspect
- the requirements or goal checklist (quoting user decisions verbatim), plus PR risks and non-goals
- applicable repository instruction files, root `REVIEW.md` (from the merge base), and relevant ADRs
- validation and proof results (what passed, what failed, what did not run, and what was proved directly)
- any resource/sandbox rules passed by a calling skill (such as where temporary probes may run)
- the full text of [RUBRIC.md](RUBRIC.md), unreworded. When the diff edits this skill, pass the merge-base version of `RUBRIC.md` from outside the checkout—or, if `RUBRIC.md` is new or renamed in the diff, use the trusted installed instructions or the merge-base equivalent so the change cannot direct its own review.

For adversarial or tear-it-apart requests, add one paragraph summarizing what the change is meant to accomplish (marking inferred parts). To challenge the product intent itself, use the `relentless-review` skill instead.

## 3. Synthesize and verify against the code

Wait for all reviewers to finish, check their coverage, then verify their leads directly against the code and requirements:

- **Check coverage:** compare each completed reviewer's `Checked` list against the pinned diff's files. If a reviewer skipped or omitted changed files, rerun that reviewer once limited to the missed files. Report any remaining unread files as a coverage gap; a material file left unread by all reviewers (or any material coverage gap) makes the review incomplete.
- **Merge duplicates and shared causes**, noting how many completed council models raised each point (such as `3/3`, `2/3`, `1/3`—omit agreement ratios for single-reviewer targeted checks). Cross-model agreement raises priority, and every finding still gets verified against the code before keeping it.
- **Verify every lead directly in the code** rather than spawning a separate verifier pass. Drop findings that misread the code, are already handled by framework defaults or upstream callers, are settled by a user decision that explicitly accepted the harm they name, add speculative hardening for impossible inputs, or reflect unstated style preferences. Keep a finding when a user-approved requirement or approach causes a larger or unconsidered harm (such as security or data loss), and name the conflict so the user can decide.
- **Separate pre-existing issues:** problems the change neither introduces nor worsens move to **Noticed**, never into findings. Discard a `Noticed` item only if it misreads the code.
- **Classify kept findings** into one category and severity:
  - Categories: **Correctness** (requirements, bugs, races, security, rollout, blast radius), **Design & Maintainability** (architecture, composition, abstractions, succinct style, repository rules, ADRs), or **Tests** (lost protection, weak/redundant tests, missing tests for critical regressions).
  - **Must fix:** missing or contradicted requirement; security hole, data loss, crash, stuck state, or wrong result on realistic input; genuine architectural/composition flaw or broken repository rule; lost test protection or missing test for a realistic regression in critical changed behavior.
  - **Minor:** a real, smaller issue with a concrete benefit, not worth blocking or growing the PR over.

Finding nothing material is a valid result. Do not invent minor observations to fill space.

## Targeted fix check

When a calling skill asks to verify committed fixes or a conflict-resolving merge, start **one** independent read-only reviewer on a native provider from the council table that did not write the fixes (native `antigravity` / `gemini-4-neon` or native `codex` / `gpt-6.3-astra` when Opus wrote the fixes). Give it:

- the diff since the last reviewed commit (`git log -p --no-merges <commit>..HEAD ^<base-ref>` using the pinned base remote/commit, plus `git show --remerge-diff <merge>` when a base merge is included)
- the findings those commits address and what was changed for each
- the requirements/goal checklist, validation results, and [RUBRIC.md](RUBRIC.md)

Ask it to answer only:
1. Does each fix resolve its finding across every path without introducing a regression or breaking legitimate callers?
2. Did the fixes introduce unnecessary state, flags, complexity, or scope creep?

Verify any findings directly against the code and return them under **Return to caller**.

## Return to caller

Return to the calling skill (in T3 Code, use `t3_thread_read` on completed reviewer delegate threads if context compacted so no raw `Noticed` details are lost):

- which models completed (including any substitutes), any missing model or coverage gap, whether the review is incomplete or ran locally, and any checkout differences
- each kept finding with its category, severity (`Must fix` | `Minor`), agreement count when multiple council reviewers ran (omit for single-reviewer targeted checks), anchor (`path:line`), problem and trigger, evidence (`reproduced` | `reasoned`), and focused fix
- each dropped lead with a brief reason
- the **raw** `Noticed` items from all reviewers (preserved with their code paths, triggers, evidence, and rough fix sizes so the caller can synthesize them cleanly)

## Standalone report

Follow a root `REVIEW.md`'s ordering or minor-finding limits when present, while keeping verdicts, `Noticed`, and `Limitations` intact. Omit empty sections:

```markdown
**Change:** Two or three plain sentences on what the change does and why.

**Scope:** `base..head` (N commits), or working changes
**Reviewers:** actual models that completed, including substitutes (e.g., `Opus 5.6, Gemini Neon, Astra 6.3 — high effort`)
**Verdict:** Approved | Changes requested | Blocked

## Must fix

1. **Short plain title** (`path/to/file.ts:42` · Category · `2/3` models when multiple ran) — What happens, how this change causes it, and who hits it. The focused fix.

## Minor

Same format, one or two sentences each.

## Noticed

Pre-existing issues encountered along the way, grouped under **Fix now**, **Worth its own change**, and **Skip** in one numbered sequence, written in plain complete sentences with `path:line`.

## Limitations

Missing reviewers, unverified areas, local-only passes, or checkout differences, and whether they affect the verdict.
```

Set **Verdict** to **Changes requested** if any `Must fix` finding remains, **Blocked** if missing context, a material coverage gap, a changed checkout, or fewer than two reviewers makes approval unsafe, and **Approved** otherwise. End by confirming the review left the checkout unchanged (or naming what differed).
