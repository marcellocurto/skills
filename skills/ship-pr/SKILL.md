---
name: ship-pr
description: Implement a GitHub issue or agreed request as a pull request, or take over an open PR, verify it against an explicit goal checklist, review it with a parallel three-model council, fix what meets a high bar, confirm CI and merge readiness, and return a clear report written by Gemini Neon. Use when the user asks to ship an issue or change end to end, or to review and finish an open PR. To only build and open a PR without independent review, use `implement-to-pr`.
---

# Ship PR

Take a request or an open pull request to a reviewed, conflict-free PR ready for the user to merge.

**Roles:**
- **You (orchestrator):** own the user's goal from start to finish. Lock the acceptance checklist, verify the implementation against every item before and after review, run the `code-review` skill, enforce the fix bar and scope-creep guard, and confirm live GitHub readiness.
- **Implementation agent (`Claude Opus 5.6`, high effort):** builds the change using the `implement-to-pr` skill and makes every code fix. Keeping authorship separate keeps your context on the user's goal and lets you judge findings without defending the code.
- **Review council (`code-review` skill):** `Claude Opus 5.6`, `Gemini Neon`, and `GPT-6.3 Astra` at high effort, all reviewing the full change in parallel against the same unified rubric.
- **Final writer (`Gemini Neon`, high effort):** writes the final handback report and **Noticed, not done** list from the raw inputs.

## Permissions and guardrails

- **Allowed:** create a branch, commit, push without force, merge the base branch to resolve conflicts, open/edit the PR, and run direct proof checks (running the app, browser checks, temporary repro scripts) without asking first.
- **Never merge,** enable auto-merge, enter a merge queue, push to the default branch, force-push, or delegate merging. When taking over an open PR, disable existing auto-merge and remove it from any merge queue before starting.
- **Credentials:** cite a committed credential only by its file and line; never copy its value into any brief, PR description, or report.

## 1. Lock the Goal Checklist

Before building or reviewing, distill the linked issue, the full agreed request, and every user decision, constraint, and non-goal from the conversation into a crisp, numbered **Goal Checklist** of concrete user-visible or caller-visible outcomes (quoting user decisions verbatim).

For an open PR the user names: check it out with `gh pr checkout` (pushes for a fork PR go to the fork's branch), confirm auto-merge is off, and build the Goal Checklist from the user's instructions, the linked issue, the PR description, and its commits, in that priority order.

## 2. Build and prove (Opus 5.6, high effort)

**New work:** start the implementation agent on `Claude Opus 5.6` at high effort (through the host's cross-provider delegation when running on another provider; ask the user for a substitute if Opus 5.6 is unavailable). Give it the Goal Checklist and instruct it to:

1. Follow the `implement-to-pr` skill through opening a ready-for-review PR (never a draft).
2. For larger or multi-subsystem tasks (roughly more than five checklist items or spanning multiple layers), map its plan against the Goal Checklist before editing so nothing is dropped.
3. Prove every checklist item directly (before/after repro, repo checks, running the app/browser with screenshots for UI changes) and delete temporary repro scripts unless they clear the repo's permanent testing bar.
4. Return an **item-by-item checklist status with proof**, plus any out-of-scope **Noticed** problems it encountered.
5. Return any ambiguous product, design, or policy question instead of guessing. Answer from the conversation or ask the user with the host's question tool, then continue the same agent.

**Orchestrator Goal Audit (mandatory before review):** when Opus returns, inspect the diff, validation output, and screenshots against **every item** on the Goal Checklist yourself. Do not rubber-stamp an open PR. If anything was skipped, half-done, unverified, or quietly altered, send Opus back to finish it before running review.

**Open PR takeover:** start the Opus 5.6 implementation agent only when Step 4 needs fixes (or if the Goal Audit shows missing work), instructing it to make only the changes you send.

## 3. Three-model council review

Run the `code-review` skill as a review for another skill on the PR's head. Pass the PR URL, the Goal Checklist, the PR description's risks and non-goals, and the latest validation/proof results. All three models (`Claude Opus 5.6`, `Gemini Neon`, and `GPT-6.3 Astra` at high effort) review the full diff in parallel against the same unified rubric.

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

Before starting fixes, check for conflicts with the base branch without touching the checkout (using the base repo's remote for fork PRs):

```bash
git fetch origin <base>
git merge-tree --write-tree --name-only --no-messages origin/<base> HEAD
```

Send one focused batch to the same Opus 5.6 agent (to keep its context): the findings to fix, any base-branch merge to resolve conflicts, and the checks to rerun. Never run it while reviewers are reading the checkout. Opus fixes, proves each fix, validates, and commits locally without pushing.

**Scope-creep circuit breaker:** if fixes start growing the PR meaningfully, adding new state/flags to chase narrow edge cases, or altering the agreed approach, stop and ask the user before adding more complexity.

**Re-check the Goal Checklist and run a targeted fix check:**
- Confirm every item on the Goal Checklist still holds after the fixes—a review fix must never quietly undo an agreed requirement.
- If this step added non-trivial code changes or resolved a merge conflict, run `code-review`'s **Targeted fix check** (one independent non-Opus reviewer at high effort) on just the fix commits. Skip it when nothing was fixed or fixes were trivial.
- If the targeted fix check finds a serious regression needing new logic (fixes not converging), stop and ask the user instead of starting another review loop.

## 5. Push, CI, and live gate check

1. **Push** once if there are local commits.
2. **Update the PR description** (`gh pr edit`) if any accepted limits, trust assumptions, or user decisions should be added under Risks and non-goals. Keep internal review details off GitHub.
3. **Wait for CI** only when the PR has checks (`gh pr checks <number>`). Use `watch_pull_request` in T3 Code and end your turn until woken (or `gh pr checks <number> --watch` elsewhere).
   - If a check fails because of this PR, have Opus fix it, run a targeted fix check, and push.
   - If it is flaky or infrastructure, rerun once (`gh run rerun <run-id> --failed`).
   - If it already fails the same way on the base branch, leave it out of this PR and note it in the report (ask if it is a required check blocking merge).
   - Stop watching (`unwatch_pull_request` in T3 Code) before handing back or asking a question.
4. **Live GitHub gate check:** confirm on GitHub that the PR is open, up to date and conflict-free with its base branch, mergeable, not draft or `WIP:`, auto-merge is off, and required checks are green. If the base branch moved and now conflicts, merge it via Opus, run a targeted fix check, and push.

## Asking the user and WIP on pushback

**Ask the user** with the host's question tool (keeping the run paused, never ending it) whenever a finding requires a product/design/rollout decision, fixing a cause would change the PR's scope or approach, fixes do not converge or trigger the scope-creep circuit breaker, fewer than two reviewers completed, the checkout changed unexpectedly during review, a conflict requires choosing between base and PR behavior, or a required check fails outside the PR. Make each question stand alone: plain summary, evidence, concrete options, and your recommendation first. Hold any push until answered.

**WIP on pushback:** if the PR is already open and the user pushes back, disagrees, or asks for changes, mark it WIP before editing: convert to draft (`gh pr ready --undo`), prefix the title with `WIP:`, and confirm auto-merge is off. Once resolved and re-verified, remove `WIP:` and run `gh pr ready`.

## 6. Final report and Noticed, not done (Gemini Neon, high effort)

If this session is already running on **Gemini Neon at high effort**, write the final report directly. Otherwise, delegate one read-only final-report task to `Gemini Neon` (`thought_level: "high"`) and return its output to the user **verbatim** without re-summarizing or rewriting it.

Pass the Gemini Neon writer:
- PR link, head SHA, readiness state (confirming open, unmerged, conflict-free, CI status, not draft/WIP), and the Goal Checklist
- what changed, concrete domain example, validation results (what passed and what did not run), and checked UI screenshots (absolute local paths with captions)
- what review caught and changed, any accepted limits or judgment calls, and 1–3 places in the diff to read closely
- the **raw, uncompressed** `Noticed` and deferred items from Opus and all three reviewers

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
