# Standalone report

How `code-review` reports when a person asked for the review.

Open with a short summary of the change so the reader knows what it does before the verdicts. Write it for a developer who has not read the diff: two or three sentences in simple, everyday words, with technical terms only where they name something exactly, such as a file, command, or API. Describe what the change does and why, as its author intends it, without judging it.

Label each kept finding:

- **Must fix:** its Outcome is a security hole, data loss, a crash, a stuck job, or a wrong result; it breaks an applicable written rule; it is a structural problem with a named, significant cost to future changes; or it is a Tests finding that names a realistic regression in important behavior that would now go uncaught, through protection the change loses, a validation claim that doesn't hold, or changed behavior no test covers.
- **Suggestion:** a smaller problem whose fix has a concrete benefit you can name.

Set two verdicts. **Correctness** covers the Requirements, Correctness, Diff read, Scenarios, Security, Blast radius, Rollout, Specification, and Tests findings, except Tests findings only about a test's maintenance cost. **Maintainability** covers the Repository rules and Simplicity findings, and those Tests findings. For each, take the first that applies:

- **Changes requested** if any must-fix finding remains; note missing information under Limitations
- **Blocked** if missing information, access, or a human decision makes approval unsafe, or the review is incomplete: a coverage gap or unanswered finding in a lens the verdict covers, or a checkout that differs after the agents ran
- **Approved** otherwise

No findings is a valid result. Do not add minor observations to fill the report.

A root `REVIEW.md` can shape this report but not shrink it. Put the opening it asks for, such as the number of findings, before **Change**, order findings within each section as it asks, and apply its limit on minor findings to Suggestions. Keep the verdicts and every section that has content, including Noticed and Limitations, even where it says to stop once there is nothing to fix.

Use this format and omit empty sections:

```markdown
**Change:** What the change does, and why, in two or three short sentences.

**Scope:** base..head (N commits), or working changes
**Correctness:** Approved | Changes requested | Blocked
**Maintainability:** Approved | Changes requested | Blocked

## Correctness

### Must fix: short title

`path/to/file.ts:42`. What happens, how this change causes it, and who is affected. The smallest fix.

## Maintainability

Same format as Correctness.

## Noticed

Problems the change doesn't cause, written as under **Noticed items** in `SKILL.md`.

## Limitations

Coverage gaps, unverified or disputed findings, reviews done in local passes instead of by independent agents, passes another model took over because an agent declined them, what differs in the checkout after the agents ran, and anything else that could not be checked, with whether it affects the verdict.

## Adversarial

Only for adversarial reviews: the intent tested, where reviewers disagreed, and dismissed leads worth a second look.
```

End by stating that the review made no changes, or by naming what differs in the checkout after its agents ran.
