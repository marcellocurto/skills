# Skills

Agent skills for better outcomes working with LLMs.

I use most of them daily and refine them as gaps surface — by judgment, not benchmarks (for now). 🤞

## Install

```bash
bunx skills add marcellocurto/skills
# or: npx skills add marcellocurto/skills
```

## Available Skills

Skills for planning, building, reviewing, and improving software. You can run any skill by name. Agents also start **model-invoked** skills on their own when a request matches the description's "Use when" clause; **user-invoked** skills run only when you select them.

**User-invoked (explicit only)**

- **[`merge-and-migrate`](skills/merge-and-migrate/SKILL.md)**: Merge pull requests into the main branch in dependency order, review the whole release for rollout problems, promote it through each deployment branch with pull requests, and run pending migrations at the correct point for each environment.

**Model-invoked (implicit allowed)**

- **[`diagnosing-bugs`](skills/diagnosing-bugs/SKILL.md)**: Reproduce, isolate, and fix difficult bugs or performance regressions with a feedback loop that proves the fix.
- **[`explain-codebase`](skills/explain-codebase/SKILL.md)**: Trace and explain how an existing code path or subsystem works, from its entry point to its final effect.
- **[`to-tickets`](skills/to-tickets/SKILL.md)**: Turn approved work into well-scoped GitHub issues after checking for duplicates.
- **[`triage`](skills/triage/SKILL.md)**: Assess one GitHub issue for implementation readiness, ask only the questions that block it, and update it after approval.
- **[`valid-issue`](skills/valid-issue/SKILL.md)**: Quickly judge whether one GitHub issue is valid, still relevant, aligned with the project, and worth implementing.
- **[`implement-to-pr`](skills/implement-to-pr/SKILL.md)**: Implement a GitHub issue or the work agreed in the conversation, run the repository's checks, and open a pull request that is ready for review.
- **[`ship-pr`](skills/ship-pr/SKILL.md)**: Implement an issue or agreed work as a pull request, then run `babysit-pr` to review it with independent agents, settle every comment, and check each round of fixes before it is pushed.
- **[`create-pull-request`](skills/create-pull-request/SKILL.md)**: Open a ready-for-review GitHub pull request for finished local changes, committing and pushing when needed. `implement-to-pr` runs it to publish its work.
- **[`babysit-pr`](skills/babysit-pr/SKILL.md)**: Review a pull request with `code-review` when it has no review yet, settle its open comments from reviewers and people and its failing CI checks, and check each round of fixes with an independent reviewer before pushing, until every thread is answered and the required checks pass, or something needs you. It fixes what meets a fix bar, settles the rest by reply, and stops pushing once late rounds find nothing that matters.
- **[`pr-audit`](skills/pr-audit/SKILL.md)**: Audit a whole PR for merge readiness across correctness, maintainability and complexity, and test quality, using `code-review`, then post one actionable comment.
- **[`audit-code-complexity`](skills/audit-code-complexity/SKILL.md)**: Find needless complexity in code and get simpler designs that keep its behavior.
- **[`blast-radius-audit`](skills/blast-radius-audit/SKILL.md)**: Find what a code change could break beyond the files it touches, across callers, data, timing, and runtime wiring.
- **[`test-quality-audit`](skills/test-quality-audit/SKILL.md)**: Judge whether tests catch realistic regressions, and recommend what to keep, change, or remove. `code-review` runs it for its Tests lens.
- **[`relentless-review`](skills/relentless-review/SKILL.md)**: Challenge an existing proposal or result to find its material risks and a better path.
- **[`vercel-composition-patterns`](skills/vercel-composition-patterns/SKILL.md)**: Apply Vercel's React composition patterns when designing or refactoring component interfaces.
- **[`vercel-react-best-practices`](skills/vercel-react-best-practices/SKILL.md)**: Apply Vercel's React and Next.js performance guidance while writing or reviewing application code.
- **[`code-review`](skills/code-review/SKILL.md)**: Review a specific diff, pull request, or commit range with independent reviewers for correctness, security, maintainability, and repository rules, and check each finding against the code. `babysit-pr` runs it for first reviews and for checking fixes. Whole-codebase and current-state subsystem audits fall outside this skill.
- **[`frontend-design`](skills/frontend-design/SKILL.md)**: Get UI with a distinct point of view instead of a templated look. The agent plans a palette, type, and layout for your subject, checks the plan against common AI-generated styles, and builds the UI itself. This is Anthropic's skill as published.
- **[`design-draft`](skills/design-draft/SKILL.md)**: See design options before anything is built. The agent designs each draft with `frontend-design` as its own HTML file, leaves your app's code untouched, and replies with a screenshot and link for each. Drafts for an existing product stay in its design system unless you ask for a new direction.
- **[`redesign-from-references`](skills/redesign-from-references/SKILL.md)**: Redesign an existing screen, section, or component from how real apps on Mobbin handle the same job, inside the product's own design system, with the screens behind every change cited. Fixes chosen problems or shows up to three directions to pick from.
- **[`design-critique-loop`](skills/design-critique-loop/SKILL.md)**: Improve an existing interface in rounds until every reviewer rates it at a target score, 9 out of 10 by default. The agent redesigns the real code as a skilled designer and commits each round, and three reviewers (Claude Opus 5.5, GPT-6.2 Sol, and Grok 4.7) compare the new version with the best one so far from two desktop screenshots, rate both, and name what holds the better one back. A new version is kept when most reviewers prefer it.
- **[`codebase-design`](skills/codebase-design/SKILL.md)**: Design small, type-safe interfaces that hide complexity from callers and give domain logic a clear home.
- **[`improve-codebase-architecture`](skills/improve-codebase-architecture/SKILL.md)**: Find high-value ways to deepen a codebase's modules, present them visually, and explore the chosen change with you.
- **[`domain-modeling`](skills/domain-modeling/SKILL.md)**: Define and maintain the codebase's shared domain terms and the architectural decisions behind them.
- **[`grilling`](skills/grilling/SKILL.md)**: Stress-test an idea or decision through focused questions about the assumptions and tradeoffs that matter.
- **[`grill-with-docs`](skills/grill-with-docs/SKILL.md)**: Stress-test a plan through questions while recording the resulting domain terms and lasting architectural decisions in the project's docs.
- **[`tdd`](skills/tdd/SKILL.md)**: Build features and bug fixes test-first. Agents load it before implementing behavior that users or callers rely on, even when the request does not mention tests. Not for removals, behavior-preserving refactors, design exploration, prototypes, styling, copy, configuration that leaves relied-on behavior unchanged, or data cleanup.
- **[`wizard`](skills/wizard/SKILL.md)**: Create an interactive Bash wizard for setup steps that only a person can complete, such as credentials, dashboards, or cutovers.

## Sources and Attribution

Several skills are forked, adapted, or inspired by other projects:

- [Anthropic's frontend-design skill](https://github.com/anthropics/skills/tree/main/skills/frontend-design): `frontend-design`, copied unchanged except for a "Use when" clause in its description. The original license is retained.
- [Mobbin's skills](https://github.com/mobbin/skills) (MIT): `redesign-from-references`, adapted from `redesign-screen` and `search`, with their method, taste rules, and search guidance rewritten more compactly, and `design-draft`'s draft and screenshot steps in place of their HTML boards.
- [t3dotgg's tstack council skill](https://github.com/t3dotgg/tstack/tree/main/skills/council): `design-critique-loop`'s three reviewers from different providers who score each round out of 10 until all reach a target, with the lead acting only on feedback it agrees with, written locally. Hiding the target score from reviewers comes from his video on running that loop for UI design.
- [Anthropic's code-simplifier agent](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/code-simplifier/agents/code-simplifier.md): the readability checks and the over-simplifying test, written locally in `audit-code-complexity` and `code-review`.
- [Anthropic's code-review plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-review): the independent check of findings, the Repository rules and Diff read lenses, and the lighter review of trivial diffs, written locally in `code-review`, and commit-pinned links in review comments, written locally in `babysit-pr`.
- [Anthropic's Claude Code Security Reviewer](https://github.com/anthropics/claude-code-security-review): the Security lens's investigation order, independent checks of security findings, and project trust assumptions with their reasons, written locally in `code-review` and `babysit-pr`.
- [Anthropic's security-guidance plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/security-guidance): the Security lens's wider boundaries and named checks, and the Verifier's attacker-and-victim test, written locally in `code-review`.
- [Anthropic's Claude Security plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/claude-security): the ideas behind the definition of when a change takes part in a problem, the Verifier's impact check, legitimate-input checks on fixes, test-exercise evidence, credential-safe reporting, and reporting text addressed to reviewers, written in our own words in `code-review` and `babysit-pr` without copying the plugin's text.
- [Matt Pocock's skills](https://github.com/mattpocock/skills): `grill-with-docs`, `improve-codebase-architecture`, `triage`, `diagnosing-bugs`, `to-tickets`, `code-review`, `codebase-design`, `domain-modeling`, `grilling`, `tdd`, and `wizard`.
- [Cursor PStack](https://github.com/cursor/plugins/tree/main/pstack/skills): `explain-codebase`, `blast-radius-audit`, and the adversarial mode in `code-review`.
- [Roark Coding Agent](https://github.com/marcellocurto/roark-coding-agent): `pr-audit`, `create-pull-request`, the comment-audit workflow in `babysit-pr`, the review-context helper shared by `babysit-pr` and `to-tickets`, and the review lenses in `code-review`.
- [Vercel Agent Skills](https://github.com/vercel-labs/agent-skills): `vercel-composition-patterns` and `vercel-react-best-practices`.

## Development

Bun project. Install and check with:

```bash
bun install
bun run check
```

Installable skills: [`skills/`](skills/). Automation: [`scripts/`](scripts/).
Tooling: TypeScript 7, Oxlint, Oxfmt. `bun run format` formats files; `bun run lint:fix` applies safe lint fixes.

After editing React performance/composition rules or their section/document metadata, run `bun run react-guidance:build` to regenerate compiled references (`bun run check` catches drift via `react-guidance:check`).

Install all published skills globally for Codex and Claude Code, and remove obsolete skills tracked as belonging to this repository:

```bash
bun run skills:install
```

The installer uses one published Git revision for installation and cleanup, preserves skills from other sources, and removes obsolete entries only after verifying the new installation. It does not install unpublished changes from this checkout. The plain `bunx skills add` command above only adds or updates skills; use `bun run skills:install` from this repository for reconciliation.

List installed skills:

```bash
bunx skills ls -g
```
