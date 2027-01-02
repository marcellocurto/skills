---
name: ship-pr
description: Implement a GitHub issue or agreed request as a pull request, ship existing local branch work, or take over an open PR, verify it against an explicit goal checklist, review it with a parallel three-model council, fix what meets a high bar, confirm CI and merge readiness, and return a clear report written by Gemini Neon. Use when the user asks to ship an issue, agreed change, or existing local work end to end, or to review and finish an open PR. To only build and open a PR without independent review, use `implement-to-pr`.
---

# Ship PR

Take a request or an open pull request to a reviewed, conflict-free PR ready for the user to merge.

**Roles:**
- **You (orchestrator):** own the user's goal from start to finish. Lock the acceptance checklist, verify the implementation against every item before and after review, run the `code-review` skill, enforce the fix bar and scope-creep guard, and confirm live GitHub readiness.
- **Implementation agent (`Claude Opus 5.6` on native `claudeAgent`, high effort):** builds the change using the `implement-to-pr` skill and makes every code fix. Keeping authorship separate keeps your context on the user's goal and lets you judge findings without defending the code.
- **Review (`code-review` skill):** reviews the pinned change independently for another skill and runs targeted fix checks when needed.
- **Final writer (`Gemini Neon` on native `antigravity`, high effort):** writes the final handback report and **Noticed, not done** list from the raw inputs.

## Permissions and guardrails

- **Allowed:** create a branch, commit, push without force, merge the base branch to resolve conflicts, open/edit the PR, and run direct proof checks (running the app, browser checks, temporary repro scripts) without asking first.
- **Never merge,** enable auto-merge, enter a merge queue, push to the default branch, force-push, or delegate merging. When taking over an open PR, disable existing auto-merge and remove it from any merge queue before starting.
- **Native providers only:** run every delegated model on its native provider/driver—never through a multi-model harness or proxy (`pi`, OpenRouter, OpenCode, Cursor, Copilot, etc.), even if it lists the same model. If a required native provider is unavailable, unauthenticated, or errors, stop and ask the user instead of switching providers. Resume only verified native threads; otherwise start a fresh native task.
- **Credentials:** cite a committed credential only by its file and line; never copy its value into any brief, PR description, or report.

## 1. Lock the Goal Checklist

Before building or reviewing, distill the linked issue, the full agreed request, and every user decision, constraint, and non-goal from the conversation into a crisp, numbered **Goal Checklist** of concrete user-visible or caller-visible outcomes (quoting user decisions verbatim). Whenever the user answers a question or adjusts requirements later in the run, update the Goal Checklist verbatim and pass the updated version to every subsequent agent. In T3 Code, if context compacts mid-run, use `t3_thread_read` on this thread (and completed delegate threads) before the Goal Audit, review, or final report to recover the verbatim Goal Checklist, user decisions, and raw `Noticed` notes rather than relying on a compacted summary.

For an open PR the user names: check it out with `gh pr checkout` (record the base repository's remote—pushes for a fork PR go to the fork's branch), read its state with `pull_request_read` in T3 Code (or `gh pr view`), confirm auto-merge is off, and build the Goal Checklist from the user's instructions, the linked issue, the PR description, and its commits, in that priority order.

## 2. Build and prove (Opus 5.6, high effort)

**New work:** start the implementation agent on `Claude Opus 5.6` via native `claudeAgent` (`claude-opus-5-6`, `effort: "high"`; stop and ask the user if native `claudeAgent` is unavailable or errors—never fall back to another provider). Give it the Goal Checklist and instruct it to:

1. Follow the `implement-to-pr` skill through opening a ready-for-review PR (never a draft).
2. For larger or multi-subsystem tasks (roughly more than five checklist items or spanning multiple layers), map its plan against the Goal Checklist before editing so nothing is dropped.
3. Prove every checklist item directly (before/after repro, repo checks, running the app/browser with screenshots for UI changes) and delete temporary repro scripts unless they clear the repo's permanent testing bar.
4. Return an **item-by-item checklist status with proof**, plus **raw, uncompressed** out-of-scope **Noticed** notes it encountered (skip polishing them into a final report; Gemini Neon writes the final list).
5. Return any ambiguous product, design, or policy question instead of guessing. Answer from the conversation or ask the user with the host's question tool, update the Goal Checklist with any requirement decision, and continue the same Opus agent (in T3 Code, use `t3_thread_send` on its `childThreadId`).

**Existing local work, no PR yet:** still delegate to `Claude Opus 5.6` via native `claudeAgent` at high effort—never skip the implementer. Explicitly name which existing local commits and uncommitted changes are **in scope** (so the `implement-to-pr` and `create-pull-request` skills own and commit them instead of stopping on unclear ownership). Instruct Opus to inspect the current diff against the Goal Checklist first (skipping upfront planning for parts already built), finish or tighten anything missing or rough, directly prove every checklist item, and open the ready-for-review PR.

**Orchestrator Goal Audit (mandatory before review, for new work, existing local work, and open PRs):** inspect the diff, validation output (or recorded PR verification for an open PR), and screenshots against **every item** on the Goal Checklist yourself. Do not rubber-stamp an open PR. Distinguish missing or half-done implementation from checks that cannot run in this environment: send Opus to finish missing work or runnable proof before starting review (committing and validating its changes on the branch before Step 3 pins the head), and record genuinely unavailable checks for the final report instead of looping on them.

**Open PR takeover:** start the Opus 5.6 implementation agent when the Goal Audit finds missing work or Step 4 needs fixes, instructing it to make only the changes you send.

## 3. Independent review

Run the `code-review` skill as a review for another skill on the pinned, validated local `HEAD` (after any Goal Audit additions are committed). Pass the PR URL, base remote/commit and local head commit, the Goal Checklist, the PR description's risks and non-goals, and the latest validation/proof results.

## 4. Decide, fix, and re-verify

Check the council's findings against the code and Goal Checklist yourself. Cross-model agreement (`2/3` or `3/3`) raises priority; verify single-model findings directly in the code before acting.

**Fix in this PR only when the PR introduced or worsened the problem and it is:**
- a missing, partial, or contradicted item on the Goal Checklist
- a real bug, security hole, data loss, crash, stuck state, or broken UX on realistic inputs (crafted inputs count for security)
- a genuine architectural, composition, or abstraction flaw (wrong module ownership, duplicated rule, brittle state, poor functional structure) or a broken repository rule
- lost test protection or a missing test for a realistic regression in critical changed behavior (do not add permanent tests for narrow fixes or UI polish that are already directly proven)

**Do not fix in this PR:**
- pre-existing issues or useful follow-up cleanups -> keep the raw details for **Noticed, not done**
- speculative hardening for impossible inputs, unstated style preferences, or low-value test/comment churn -> drop

Before starting fixes, check for conflicts with the base branch without touching the checkout (using `<base-remote>` for the base repository, which is `origin` unless the PR is from a fork):

```bash
git fetch <base-remote> <base>
git merge-tree --write-tree --name-only --no-messages <base-remote>/<base> HEAD
```

Send one focused batch to the same Opus 5.6 agent (in T3 Code, resume its `childThreadId` with `t3_thread_send` to keep its context; keep reviews and targeted fix checks as fresh `delegate_task` runs): the updated Goal Checklist, the findings to fix, any base-branch merge to resolve conflicts, and the checks to rerun. Never run it while reviewers are reading the checkout. Opus fixes, proves each fix, validates, commits locally without pushing, and returns what changed plus any raw out-of-scope **Noticed** notes encountered during fixing.

**Scope-creep circuit breaker:** if fixes start growing the PR meaningfully, adding new state/flags to chase narrow edge cases, or altering the agreed approach, stop and ask the user before adding more complexity.

**Re-check the Goal Checklist and run a targeted fix check (budget: at most one targeted fix check for Step 4, and at most one more in Step 5 for a late non-trivial CI fix or conflict merge—ask the user before running any further check):**
- Confirm every item on the Goal Checklist still holds after the fixes—a review fix must never quietly undo an agreed requirement.
- If this step added non-trivial code changes or resolved a merge conflict, run `code-review`'s **Targeted fix check** (one independent non-Opus reviewer at high effort, passing the pinned base remote/commit) on just the fix commits, collecting any raw **Noticed** items it returns. Skip it when nothing was fixed or fixes were trivial.
- If the targeted fix check reports a serious defect: when it prescribes an exact minimal replacement or revert without new logic, have Opus apply it, re-validate, commit locally, and re-check affected Goal Checklist items before pushing; otherwise stop and ask the user instead of starting another review loop. Non-serious findings go into **Noticed, not done**.

## 5. Push, CI, and live gate check

Repeat this cycle after every push (including CI fixes and late base-branch updates). Stop and report immediately if the PR is closed or merged.

1. **Push** once if there are local commits (in T3 Code, ensure the PR is linked via `pull_request_create` or `link_pull_request`).
2. **Update the PR description** (`gh pr edit`) if any accepted limits, trust assumptions, or user decisions should be added under Risks and non-goals—staying within the target repository's PR template (as in the `create-pull-request` skill) and keeping internal review details off GitHub.
3. **Wait for CI** only when the PR has checks (use T3 Code's `pull_request_read` / `watch_pull_request` / `ci_logs` / `ci_rerun` when available, falling back to `gh` for unsupported actions or non-T3 hosts). In T3 Code, call `watch_pull_request` and end your turn until woken (or `gh pr checks <number> --watch` elsewhere). Before classifying any failed check, read its failed logs (`ci_logs`, or `gh run view <run-id> --log-failed`) and compare with the same check on `<base>`'s latest commit (`gh run list --branch <base> --workflow <workflow>`):
   - **PR caused it:** have Opus fix it, validate, re-check affected Goal Checklist items, run the single Step 5 targeted fix check only if the fix is non-trivial and the budget allows, and push. Cap PR-caused CI fixes at **two rounds total across all failing checks** (even if fixing one exposes another), then stop and ask the user.
   - **Flaky or infrastructure:** rerun once (`ci_rerun`, or `gh run rerun <run-id> --failed`). If it fails again outside the PR, or if it belongs to an external CI provider that cannot be rerun this way, treat it as failing outside the PR.
   - **Failing outside the PR** (already failing the same way on `<base>` or external infra): leave it out of this PR; ask the user if it is a required check blocking merge, otherwise disclose it in the report.
   - Stop watching (`unwatch_pull_request` in T3 Code) before handing back or asking a question.
4. **Live GitHub gate check:** confirm via `pull_request_read` (or `gh pr view`) that the PR is open, mergeable, not draft or `WIP:`, auto-merge is off, required checks are green, and the remote head SHA matches the reviewed and validated commit. Check whether the base branch moved:
   - If it now conflicts, run `git fetch <base-remote> <base>`, have Opus merge `<base-remote>/<base>` in, validate, re-check affected Goal Checklist items, run the Step 5 targeted fix check if the budget allows (else ask the user), and push.
   - If it is `BEHIND` without conflicts and branch protection requires an up-to-date branch, run `git fetch <base-remote> <base>`, merge `<base-remote>/<base>` in, validate, re-check affected Goal Checklist items, and push (no targeted fix check needed for a conflict-free merge).

## Asking the user and WIP on pushback

**Ask the user** with the host's question tool (keeping the run paused, never ending it) whenever a finding requires a product/design/rollout decision, fixing a cause would change the PR's scope or approach, fixes trigger the scope-creep circuit breaker or fail to converge (including two unsuccessful CI fix rounds), fewer than two reviewers completed, a material coverage gap remains, the checkout changed unexpectedly during review, a conflict requires choosing between base and PR behavior, or a required check fails outside the PR. Make each question stand alone: plain summary, evidence, concrete options, and your recommendation first. Hold any push until answered.

**WIP on pushback:** if the PR is already open and the user pushes back, disagrees, or asks for changes, mark it WIP before editing: convert to draft (`gh pr ready --undo`), prefix the title with `WIP:`, and confirm auto-merge is off. Once resolved and re-verified, remove `WIP:` and run `gh pr ready`.

## 6. Final report and Noticed, not done (Gemini Neon, high effort)

If this session is already running on **Gemini Neon at high effort** (native `antigravity`), write the final report directly. Otherwise, delegate one read-only final-report task to native `antigravity` (`gemini-4-neon`, `thought_level: "high"`) and return its output to the user **verbatim** without re-summarizing or rewriting it. If native `antigravity` is unavailable or errors, ask the user which substitute to use (or write the report directly if they prefer)—never route through a proxy.

Before handing notes to Gemini Neon, verify against the code that any item marked as a **Fix now** candidate is genuinely a few-line fix needing no decision; anything unverified or larger belongs in **Worth its own change**. In T3 Code, pull exact raw outputs from completed Opus and reviewer delegate threads with `t3_thread_read` (or pass their `childThreadId`s directly) so Gemini Neon reads uncompressed notes without lossy paraphrasing.

Pass the Gemini Neon writer:
- PR link, head SHA, readiness state (confirming open, unmerged, conflict-free, CI status, not draft/WIP), and the final Goal Checklist
- what changed, concrete domain example, validation results (what passed and what did not run), and checked UI screenshots (absolute local paths with captions)
- what review caught and changed, any accepted limits or judgment calls, and 1–3 places in the diff to read closely
- the **raw, uncompressed** `Noticed` and deferred items from Opus (build and fix rounds), the three council reviewers, and any targeted fix check

Write the report for someone who wants to understand how their codebase changed, in plain complete sentences with no internal process jargon, omitting empty sections:

```markdown
## [#123](PR URL): the change in plain words

Ready to merge (open, unmerged, conflict-free), or what stays open. What passed and what didn't run.

**Before you merge:** deploy prerequisites, failing checks outside the PR, or anything left open.

### How it works now

Plain before-and-after explanation. **For example,** one concrete case from the project's domain walked through before and after. For UI changes, embed the checked screenshots as Markdown images with absolute local paths and captions.

### What to know

Short paragraphs only for facts that affect how the user deploys, uses, extends, or trusts the change: costs/limits, differences from the request, anything unverified, judgment calls, notable bugs review caught, and **Read closely:** the 1–3 places in the diff that need care.

### Noticed, not done

Deduplicate across Opus and all three reviewers, merge shared causes, and write each item in plain complete sentences for a developer who hasn't opened that code. Number all items in one sequence across these groups (omitting empty groups) so the user can reply with numbers:

**Fix now** *(only few-line fixes that need no decision and were verified in the code)*

**1. Plain-language consequence.**

What the code does, who hits it and when, and the evidence. Recommended fix, size, and any trade-off. `path/to/file.ts:42`

**Worth its own change** *(larger follow-ups, unverified leads, or items needing a decision)*

**2. Plain-language consequence.**

Same structure, stating what remains uncertain or what decision it waits on. `path/to/file.ts:88`

**Skip**

**3. Plain-language consequence.** One sentence on why it isn't worth doing.
```

Never claim all checks passed when some did not run.
