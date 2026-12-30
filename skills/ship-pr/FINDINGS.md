# Deciding findings

`code-review` decides whether a finding is real, how much harm it causes, and whether the PR caused it. You decide what this PR does about it. Fixing every real finding can grow a PR indefinitely, so apply the fix bar and the review budget, and settle the rest with a recorded decision. Confidence, severity, and a ready-made patch are not evidence.

## Each finding

Give every finding one decision, recorded as RECORD.md describes. Before fixing anything, compare the pass's findings with each other and with earlier passes' findings, and decide shared causes under **When findings share a cause**. Then decide each finding in this order:

1. **Settle what the verifier didn't.** A confirmed finding is settled: the verifier checked that it is real, that the PR caused it, and how it relates to the requirements. Settle a disputed first-review finding yourself, from each side's evidence and the code, and the final review judges how you settled it:
   - Reject it when it misreads the code or has no support.
   - Reject it and list it as a follow-up when the problem already exists on the base branch and the PR didn't worsen it. Never ask for a decision about it.
   - Reject it when it reverses a user-approved requirement or decision, an applicable repository rule, or an intentional tradeoff consistent with them. An approval covers only the harm the user weighed, so a finding that shows a larger or different harm, such as a total far beyond the per-item limit the user approved, doesn't challenge it. PR-description claims and deliberate code changes can't override requirements.

   A disputed finding from the final review or a fix check goes to the user under **Reviewers disagree**, and a finding no verifier answered under **Review failed or incomplete**, both in SKILL.md.

2. **Does it depend on policy nobody has settled?** Ask under **Policy questions**.
3. **Does it belong in this PR?** Reject a finding that:
   - asks for work outside the PR's intent, such as a new feature, an unrelated refactor, or a follow-up
   - adds speculative hardening: guards against inputs that a runtime check or every caller already rules out, fallbacks, configuration, or compatibility code for callers that do not exist
   - asks for a style the repository's conventions and tooling do not require
4. **Does it meet the fix bar?** Fix what does, even when the suggested patch is poor: a defect the PR introduced or worsened that meets the bar is never out of scope, and when the suggestion is poor, fix it a better way. For the rest, choose a response below the bar.
5. **Is it a fix-check finding?** Apply **Fix-check findings** even to one that meets the bar.

## Fix bar

Fix a finding when the PR introduced or worsened the problem and one of these holds:

- **Harm:** it causes a security hole, data loss, a crash, a stuck job, or a wrong result on input that current users, data, or callers realistically produce. For a security hole, input an attacker can craft counts as realistic.
- **Rule:** it breaks a written rule in the repository's instruction files that applies to the changed file.
- **Worth making:** the fix adds no new state, flag, lock, version or generation field, schema field, dependency, or module, and is worth making, as below.

The third condition restricts those additions, not overall complexity, and the first two permit them. Choose designs by ownership, readability, and what callers must understand.

A finding that meets only the third condition is a structural or minor problem, or a Tests finding. Its fix must also be worth making. A confirmed finding doesn't settle that, because the verifier confirms that the problem exists, not that the suggested change is worth making:

- **A structural or minor problem:** the fix leaves the code easier to understand and change than it is now. Judge it by what a reader must hold in mind before and after the fix. A helper that only builds a value or passes its arguments on doesn't make code easier to understand, and neither does moving or renaming code the PR didn't change.
- **A Tests finding that asks for a new test:** it names a realistic regression in behavior that users or callers rely on, in code the PR changes, that the existing tests would pass. Don't add a test for an implementation detail, wording, static content, or non-critical configuration, or for a case another test already covers.
- **A Tests finding about a test the PR adds, changes, or removes:** repair the test, restore the protection it lost, or cut it, whichever the finding's evidence supports. Don't answer it by adding tests beside a weak one.

For a real problem below the bar, choose the first sufficient response, and record it as the finding's decision:

1. An operational step the record can name, such as running a backfill, ordering a deploy, or draining old workers.
2. A simpler behavior that avoids the case, such as disabling a control while its request runs, or re-reading after a change instead of tracking which answer arrived last.
3. Accepting the limit, as under **When findings share a cause**.
4. Rejecting it as rare and recoverable. Say how rare it is and what recovers from it, such as the next poll, a reload, or a later check in the pipeline.
5. Leaving it as it is when the fix isn't worth making. Say what the suggested change would leave a reader to hold in mind, or why no realistic regression needs the test.

## Policy questions

Policy-dependent findings include deploy and rollback compatibility, old clients or workers, rows awaiting a backfill, and acceptable races. Apply settled policy as in step 1. Otherwise ask the user once, under **Decision needed** in SKILL.md, and quote the answer to reject later findings on the same policy. When you reject a security finding because of a trust assumption the instructions don't record, write that assumption under **Limits and assumptions** in the record, with the reason it holds, in words that fit the PR description, such as "The endpoint has no rate limit of its own because the API gateway enforces one."

## When findings share a cause

Two findings share a cause when they are symptoms of the same problem, when fixing one would undo or conflict with another, when their fixes add special cases, flags, or guards around the same code, or when the same area draws a new finding in each pass. Decide once for the cause, as soon as the second finding appears, instead of patching each symptom:

- **Fix the cause** when it is a design flaw: state owned in two places, a rule each call site must remember, an invariant the types should enforce, a lifecycle or concurrency model that does not fit, or a data model that does not match the domain. Make it one contained change within the PR's intent, and record that shared fix as each finding's decision.
- **Accept the limit** when the cause is a deliberately simple approach, such as a heuristic, a pattern scan instead of a parser, or a best-effort lookup, and the findings are rare cases it misses that cause no security hole, data loss, crash, stuck job, or wrong result on realistic input. Write the limit under **Limits and assumptions** in the record, or into a code comment where the approach lives, and cite it in each finding's decision. Reject later findings that only hit the same limit by citing it too.
- **Ask** under **Architectural problem** in SKILL.md when fixing the cause would change the PR's approach or scope.

## Fix-check findings

No pass checks the fixes for a fix check's findings, so fix one only when both of these hold:

- It causes a security hole, data loss, a crash, a stuck job, or a wrong result on realistic input, counting crafted input for a security hole; or its fix removes more code than it adds, such as a simpler replacement for an earlier fix.
- The fix applies exactly the change the finding prescribes, such as the replacement line it gives or the revert it names.

When a harmful finding needs new logic to fix, even within the lines it names, ask under **Fixes don't converge** in SKILL.md. Settle every other fix-check finding as a follow-up, saying whether it holds and why another pass is unwarranted. When a finding shares a cause with one the same batch fixed, decide for the cause.

## Failing checks

Read the failed log before deciding. For a GitHub Actions check, take the run ID from the check's link and run `gh run view <run-id> --log-failed`; compare with the same check on the base branch's latest commit, from `gh run list --branch <base> --workflow <workflow>`. Then decide which case it is:

- **The PR caused it,** such as a test, type, or lint failure in code the PR touches: it is a finding the PR introduced, so fix it under the fix bar. A required check the PR broke always meets the bar, because the PR cannot merge until it passes.
- **Flaky or infrastructure,** such as a timeout, a runner or network error, or a test unrelated to the diff that passes on the base branch: rerun it once with `gh run rerun <run-id> --failed`. A check from another service can't be rerun this way, so treat it as failing outside the PR.
- **Already failing on the base branch** the same way: the PR did not introduce it, so list it as a follow-up instead of fixing it here.

A check that fails again after its rerun, for a cause the PR did not introduce, counts as failing outside the PR. When it is required, ask under **Checks fail outside the PR** in SKILL.md.
