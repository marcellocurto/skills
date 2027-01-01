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
- **[`implement-to-pr`](skills/implement-to-pr/SKILL.md)**: Build the change, check it, and open a PR ready for review. Ask it to stop before publishing to leave the checked changes uncommitted for local review.
- **[`ship-pr`](skills/ship-pr/SKILL.md)**: Ship an issue, agreed request, or existing local branch work end to end, or take over an open PR. The main agent locks a concrete goal checklist up front and owns it throughout, while a Claude Opus 5.6 agent builds the change, proves each item directly, and handles fixes. `code-review` runs a parallel three-model council (Opus 5.6, Gemini Neon, and GPT-6.3 Astra at high effort) against one unified rubric; only real bugs, missing requirements, security flaws, and genuine design issues get fixed, with a scope-creep stop instead of endless fix loops. Before handing off, it confirms on live GitHub that the PR is open, unmerged, conflict-free, not draft/WIP, auto-merge off, and required CI checks pass (disclosing any unrelated optional failures, and marking the PR `WIP:`/draft if you push back). A Gemini Neon (high) agent writes the final report and the **Noticed, not done** list from the raw builder and reviewer notes.
- **[`create-pull-request`](skills/create-pull-request/SKILL.md)**: Publish finished work as a ready-for-review PR, committing and pushing when needed. The title and description follow the target project's contribution guidelines and PR template.
- **[`pr-audit`](skills/pr-audit/SKILL.md)**: Audit a whole PR for merge readiness across correctness, maintainability and complexity, and test quality, using `code-review`, then post one actionable comment.
- **[`audit-code-complexity`](skills/audit-code-complexity/SKILL.md)**: Find needless complexity in code and get simpler designs that keep its behavior.
- **[`blast-radius-audit`](skills/blast-radius-audit/SKILL.md)**: Find what a code change could break beyond the files it touches, across callers, data, timing, and runtime wiring.
- **[`test-quality-audit`](skills/test-quality-audit/SKILL.md)**: Audit a test suite, module, or diff with a parallel three-model council (Opus 5.6, Gemini Neon, and GPT-6.3 Astra at high effort; single focused pass when another skill runs it) to judge whether tests catch realistic regressions. Returns a numbered **Cut / Fix / Add** plan and **Noticed, not done** list written by Gemini Neon so you can pick items by number, and delegates approved non-trivial test cleanups to Opus 5.6 without hiding production bugs.
- **[`relentless-review`](skills/relentless-review/SKILL.md)**: Challenge an existing proposal or result to find its material risks and a better path.
- **[`vercel-composition-patterns`](skills/vercel-composition-patterns/SKILL.md)**: Apply Vercel's React composition patterns when designing or refactoring component interfaces.
- **[`vercel-react-best-practices`](skills/vercel-react-best-practices/SKILL.md)**: Apply Vercel's React and Next.js performance guidance while writing or reviewing application code.
- **[`code-review`](skills/code-review/SKILL.md)**: Get independent findings on a local diff, pull request, or commit range from three flagship models running in parallel at high effort—Claude Opus 5.6, Gemini Neon, and GPT-6.3 Astra. Each reviewer applies the full unified rubric (requirements, architecture and composition, correctness, security, rollout, and high-signal test checks) in one pass, and findings are verified directly against the code with cross-model agreement noted. It asks which substitute to use when a model is unavailable and leaves your files and GitHub conversations untouched.
- **[`frontend-design`](skills/frontend-design/SKILL.md)**: Get UI with a distinct point of view instead of a templated look. The agent plans a palette, type, and layout for your subject, checks the plan against common AI-generated styles, and builds the UI itself. This is Anthropic's skill as published.
- **[`design-draft`](skills/design-draft/SKILL.md)**: See design options before anything is built. The agent designs each draft with `frontend-design`, leaves your app's code untouched, and replies with screenshots and a link for each. When your project's agent instructions describe a draft setup, drafts are built there from your real components, and each one copies only the parts it changes. Without a setup, or for a look outside your design system or something that isn't a product screen, such as a slide, each draft is its own HTML file. Drafts are styled with Tailwind wherever your project's styling rules allow it. Drafts for an existing product stay in its design system unless you ask for a new direction.
- **[`redesign-from-references`](skills/redesign-from-references/SKILL.md)**: Redesign an existing screen, section, or component from how real apps on Mobbin handle the same job, inside the product's own design system, with the screens behind every change cited. Fixes chosen problems or shows up to three directions to pick from.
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
- [Anthropic's code-simplifier agent](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/code-simplifier/agents/code-simplifier.md): the readability checks and the over-simplifying test, written locally in `audit-code-complexity` and `code-review`.
- [Anthropic's code-review plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-review): checking repository rules against changed files and verifying findings against the code, written locally in `code-review`.
- [Anthropic's Claude Code Security Reviewer](https://github.com/anthropics/claude-code-security-review): the security investigation order and trust-assumption checks, written locally in `code-review` and `ship-pr`.
- [Anthropic's security-guidance plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/security-guidance): the security trust-boundary checks in `code-review`.
- [Anthropic's Claude Security plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/claude-security): the definition of when a change introduces or worsens a problem, credential-safe reporting, and reporting text addressed to reviewers, written in our own words in `code-review` and `ship-pr` without copying the plugin's text.
- [Theo's tstack skills](https://github.com/t3dotgg/tstack): `full-stop` and `council` inspired the concise structure, direct-proof emphasis, parallel three-model council, scope-creep circuit breaker, live GitHub gate check, and WIP-on-pushback behavior in `ship-pr` and `code-review`, adapted with goal checklists, Opus 5.6 implementation delegation, and Gemini Neon final reporting.
- [Matt Pocock's skills](https://github.com/mattpocock/skills): `grill-with-docs`, `improve-codebase-architecture`, `triage`, `diagnosing-bugs`, `to-tickets`, `code-review`, `codebase-design`, `domain-modeling`, `grilling`, `tdd`, and `wizard`.
- [Cursor PStack](https://github.com/cursor/plugins/tree/main/pstack/skills): `explain-codebase`, `blast-radius-audit`, and the adversarial mode in `code-review`.
- [Roark Coding Agent](https://github.com/marcellocurto/roark-coding-agent): `pr-audit`, `create-pull-request`, the review-context helper in `to-tickets`, and earlier review criteria adapted into `code-review` and `ship-pr`.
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
