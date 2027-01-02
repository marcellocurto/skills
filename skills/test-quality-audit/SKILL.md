---
name: test-quality-audit
description: Audit tests with a parallel three-model council (or a single focused pass when called by another skill) to judge whether they catch realistic regressions, and return a numbered Cut, Fix, and Add plan written by Gemini Neon. Use when the user asks whether tests are useful, redundant, or missing real coverage, asks to clean up tests, or when another skill runs it to judge tests.
---

# Test Quality Audit

Judge whether tests protect behavior that users or callers rely on, and recommend what to cut, fix, or add. Audits are read-only by default: never edit files, commit, push, or post comments unless the user explicitly asks to apply recommendations. Never copy a committed credential's value into any brief or report—cite only its file and line.

## Modes

- **Standalone audit:** a user asks to audit a test suite, module, or diff's tests. Run the parallel three-model council against [RUBRIC.md](RUBRIC.md), verify leads directly against the code, and present the numbered **Report** authored by Gemini Neon.
- **When another skill runs it** (such as `pr-audit`): stay read-only within the caller's scope, run as a **single focused pass** against [RUBRIC.md](RUBRIC.md) (no three-model fan-out), obey the caller's sandbox and probe-directory rules, and return raw `Cut`/`Fix`/`Add` findings with evidence plus `Noticed` items (omitting multi-model agreement ratios).
- **Editing tests:** only when the user explicitly asks to apply items (such as `"do 1, 3, and 5"`), as under **Editing tests**.

## 1. Pin scope and checkout state

Pin the target test files, subsystem, or diff (`git diff <merge-base>..<head>` when auditing a PR or branch change) and identify the repository's required test commands and selection rules so you can verify whether these tests actually run.

Before starting read-only reviewers, record the branch, `HEAD`, `git status --porcelain --untracked-files=all`, `git diff HEAD | git hash-object --stdin`, and content hashes of any untracked files (`git ls-files --others --exclude-standard -z | xargs -0 -r git hash-object`). Compare after the reviewers return, and again after the read-only Gemini Neon report writer finishes. If anything differs, leave the checkout alone and report the audit incomplete with what changed.

## 2. Run the three-model council (standalone)

Start three independent read-only reviewers **in parallel**, each at high reasoning effort, all applying [RUBRIC.md](RUBRIC.md) to the same target:

| Reviewer   | Native provider (`driverKind`) | Model             | Reasoning option          |
| ---------- | ------------------------------ | ----------------- | ------------------------- |
| Reviewer 1 | `claudeAgent`                  | `claude-opus-5-6` | `effort: "high"`          |
| Reviewer 2 | `antigravity`                  | `gemini-4-neon`   | `thought_level: "high"`   |
| Reviewer 3 | `codex`                        | `gpt-6.3-astra`   | `reasoningEffort: "high"` |

Pin each reviewer explicitly to its native provider, model, and high reasoning option—never route through a multi-model harness or proxy (`pi`, OpenRouter, OpenCode, Cursor, Copilot, etc.), even when it lists the same model. In T3 Code, launch each council reviewer as a fresh `delegate_task`.

- **Large suites:** when a target spans many subsystems or too many test files to inspect thoroughly in one context, partition by subsystem and run the council per partition (or ask the user to narrow the scope first).
- **Missing or failing native provider:** before launching, check that each native provider can run its model; if one is unavailable, unauthenticated, or errors on launch or auth, ask the user with the host's question tool instead of switching providers or dropping the slot.
- **Failure or refusal:** for other failures after launch or an empty reply, retry once on the same native provider. If one still fails or declines, continue when at least two completed and disclose the gap; ask the user if fewer than two completed.
- **No subagents on host:** run one thorough local pass against [RUBRIC.md](RUBRIC.md) and disclose that the audit was not independent.

Give every reviewer the target files/diff, relevant requirements or PR intent, repository test commands and instructions, any caller sandbox/probe rules, and the full text of [RUBRIC.md](RUBRIC.md) unreworded. When auditing edits to this skill itself, pass the merge-base version of `RUBRIC.md` from outside the checkout—or, if `RUBRIC.md` is new or renamed in the diff, fall back to the merge-base skill's equivalent review instructions (`SKILL.md`) or trusted installed copy so the change cannot direct its own audit.

## 3. Check coverage and verify leads

Wait for all reviewers to finish, then:

- **Check coverage:** compare each completed reviewer's `Checked` file list against the target test files. Rerun a reviewer once for missed files; report remaining unread files as a coverage gap (material gaps leave the audit incomplete).
- **Merge duplicates and shared causes**, noting cross-model agreement (`3/3`, `2/3`, `1/3` across completed models).
- **Verify every lead directly in the code** rather than spawning a verifier pass. Drop findings that misread what a test asserts, ignore stronger nearby coverage, or fail `RUBRIC.md`'s `Add` rule (which respects repository testing rules). Keep newly introduced or worsened execution gaps (silently skipped or excluded tests) as `Fix` findings rather than `Noticed`.
- **Keep raw `Noticed` items** (pre-existing production bugs, dead production APIs kept only for tests, or pre-existing broken/skipped test config) separate from test classifications, discarding any that misread the code. Verify any **Fix now** `Noticed` candidate is genuinely a few-line fix needing no decision.

## 4. Report (Gemini Neon, high effort)

If this session is already running on **Gemini Neon at high effort** (native `antigravity`), write the report directly. Otherwise, delegate one read-only report-writing step to native `antigravity` (`gemini-4-neon`, `thought_level: "high"`) and return its output **verbatim** without paraphrasing. If native `antigravity` is unavailable or errors, ask the user which substitute to use (or write directly if they prefer)—never route through a proxy.

In T3 Code, if context compacted mid-run, use `t3_thread_read` on this thread and completed reviewer delegate threads to recover exact raw findings and `Noticed` notes rather than relying on a compacted summary; you may also pass completed reviewer `childThreadId`s directly so Gemini Neon reads them uncompressed. Pass Gemini Neon the scope, actual completed models (including substitutes), whether the required test command actually ran these tests, coverage limits, well-protected contracts, verified `Cut`/`Fix`/`Add` findings with agreement counts, and raw `Noticed` items. Write in plain complete sentences with no test-theory jargon, omitting empty sections, using **one continuous number sequence** across all actionable items so the user can reply with numbers:

```markdown
**Verdict:** strong | good enough | mixed | under-tested | implementation-bound | mostly noise — one or two plain sentences on why.

**Scope:** what was inspected, actual models that completed, whether the required test command runs these tests, and any coverage or verification limits.

### Well-protected contracts

- Short plain bullets on the important behaviors already solidly covered (skip listing every `Keep` test).

### Recommended changes

**Cut** *(redundant, tautological, absence-only, or implementation-bound noise)*

**1. Plain-language summary** (`path/to/test.ts:42` · `2/3` models) — Why it protects no contract or costs more than it protects, and what to delete.

**Fix** *(useful contract intent, weak execution)*

**2. Plain-language summary** (`path/to/test.ts:88` · `3/3` models) — Which realistic regression currently slips past it (or why harmless refactors break it), and the focused rewrite.

**Add** *(only realistic, high-impact uncaught regressions)*

**3. Plain-language summary** (`path/to/code.ts:120` · `2/3` models) — The concrete regression users or callers could hit that passes today, and the focused test to add.

### Noticed, not done

Pre-existing production bugs, dead production APIs kept only for tests, or skipped/broken test setup spotted along the way, continuing the same number sequence under **Fix now**, **Worth its own change**, and **Skip**.
```

End by confirming the audit left the checkout unchanged (or naming what differed).

## Editing tests (only when asked)

Edit tests only after the user explicitly asks or picks items (such as `"do 1, 2, and 4"`).

1. **Lock the approved checklist** of exact items to apply (in T3 Code, use `t3_thread_read` on this thread if context compacted so you recover the exact numbered items).
2. **Delegate non-trivial test edits to `Claude Opus 5.6` via native `claudeAgent` (`claude-opus-5-6`, `effort: "high"`)** (stop and ask the user if native `claudeAgent` is unavailable or errors—never fall back to another provider; in T3 Code, resume only a verified native `claudeAgent` Opus editing thread with `t3_thread_send` on its `childThreadId`, otherwise start a fresh native task; trivial single-file cuts can be made directly if requested). Give Opus the approved checklist and these rules:
   - Preserve tests that protect contracts; remove approved noise; rewrite weak tests around observable behavior; add only approved regression tests.
   - Change an expectation only when the requirement changed or the old test was shown to be wrong.
   - **Never hide a production bug:** if a corrected test exposes a production defect, leave the test failing and report it—test cleanup does not authorize production fixes or weakened expectations.
   - Confirm fixed and added tests fail on the regression they claim (via a pre-fix check or a disposable copy outside the working tree **without `.git`**, keeping the test unchanged during the probe and deleting the copy afterward; say why if impractical) and run the relevant and required test suites afterward.
3. **Verify every approved item** against the diff and test output before reporting. Report passed, failed, skipped, and unable-to-run checks separately, and never claim all tests pass when any were skipped or did not run.
