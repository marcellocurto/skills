---
name: babysit-pr
description: Publish independent reviews on an open PR, fix failing CI checks, check fixes before pushing, and reply to and resolve review threads. Use when the user asks to babysit or watch a PR, to handle, address, or settle its review comments, or to fix its failing checks, or when another skill runs it to publish reviews and settle feedback.
---

# Babysit PR

Continue until all reviewers are answered, the head is reviewed, and required checks pass. Run each review with the `code-review` skill as [REVIEWS.md](REVIEWS.md) describes, within the **Review budget**. Judge agent and human comments on their merits; fix what qualifies and answer every comment. Work without approval unless the user requested it. Needing the user never ends babysitting: ask as under **Ask the user**, wait for the answer, and continue. End only under **Finish**. Never force-push or merge. Name a credential committed to the code only by its file and line, never copying its value into a brief, comment, reply, or report.

Fixing every real finding can grow the PR indefinitely. Apply the fix bar, the review budget, and the round limits; settle the rest by reply.

## Review budget

Agents review a PR in these passes and no others, counted across the whole PR rather than per round:

| Pass         | Covers                                    | Runs                                      |
| ------------ | ----------------------------------------- | ----------------------------------------- |
| First review | the whole PR                              | once                                      |
| Final review | the whole PR, and the first round's fixes | once, in the first round, before its push |
| Fix check    | commits no pass has reviewed              | at most once per round                    |

That is at most seven passes: two of the whole PR, and one fix check in each of the five rounds **No convergence** allows. A typical PR gets three. Only two things add a pass: the user's answer to a question, and a rebase, which repeats the first review. Rerunning a reviewer that failed is not a new pass.

## Start

1. **Find the PR.** Use the PR from the conversation, otherwise the current branch's PR. Ask only if neither is clear. If the working tree is not on the PR's head branch, check it out with `gh pr checkout`; for a PR from a fork, pushes go to the fork's branch.
2. **Record intent before reading comments:** the problem, approach, known limits, and non-goals. Use the user's instructions, linked issue, PR description, then commits, in that order. Judge comments against this intent. Prepare what `code-review` needs, as listed under **What to give `code-review`** in [REVIEWS.md](REVIEWS.md).
3. **Check the state.** Run the watcher once, without waiting:

   ```
   python3 "<skill-path>/scripts/watch_pr.py" [--pr URL_OR_NUMBER] --timeout 0
   ```

   Keep its `checked_at` for a later `--since`. `reviews` gives `first_reviewed_commit`, `final_reviewed_commit`, `last_reviewed_commit`, and `fix_checks`; the head is reviewed when `last_reviewed_commit` equals `pull_request.head_sha`. `checks` lists the head's `failing` and `pending` checks, each marked `required` when branch protection requires it. `pull_request.mergeable` is `MERGEABLE`, `CONFLICTING`, or `UNKNOWN` while GitHub is still computing it.

4. **Act on the first case that applies:**
   - The PR is closed: finish under **Finish**.
   - `first_reviewed_commit` is empty, or the branch was rebased so that `last_reviewed_commit` is not an ancestor of the head: run the first review in [REVIEWS.md](REVIEWS.md) on the head commit, post it, and check the state again.
   - Feedback is open, as step 1 of **Run a round** collects it, or `final_reviewed_commit` is empty: run a round.
   - The head is not reviewed, because someone pushed commits after the last review: run a round to fix-check those commits.
   - `mergeable` is `CONFLICTING`: ask under **Conflict**.
   - A check is pending, `mergeable` is `UNKNOWN`, or the user asked you to wait for a person's review that hasn't arrived: wait for feedback.
   - A required check failed for a reason the PR didn't introduce: ask under **Checks fail outside the PR**.
   - Otherwise the PR is done: finish under **Finish**.

## Wait for feedback

Agent reviews finish within the round. Wait only for pending head checks, unknown mergeability, or a human review or interval the user requested.

**With the host's pull-request watch,** when the host can watch a PR and wake you with a message, such as `watch_pull_request` in T3 Code. It needs no running command, has no timeout, and sets its own interval, so the user's interval does not apply.

1. Start the watch unless it is already running. It keeps running across wakes until the PR closes or you stop it. If the host refuses, for example because you run as a subagent, wait with the script.
2. Collect the open feedback once more as in step 1 of **Run a round**, because the watch reports only comments posted after it starts. If any is open, run a round.
3. Otherwise end your turn. The watch wakes you when someone comments, when checks pass or fail, and when the branch starts to conflict with its base. On each wake, check the state as under **Start** and act on it: a failing check is open feedback for a round, and a conflict is a question under **Conflict**.

**With the script,** on any other host or when the watch refuses: follow [WAITING.md](WAITING.md).

## Run a round

1. **Collect the open feedback.** If the PR's head on GitHub is ahead of your checkout, pull it first. Fetch the feedback with `python3 "<skill-path>/scripts/fetch_review_context.py" [--pr URL_OR_NUMBER]`. Open feedback is:
   - every unresolved review thread, and every resolved one that someone else replied in after it was resolved. GitHub keeps showing such a thread as resolved, so compare the reply time with the resolution.
   - every conversation comment or review body from someone else that you have not answered yet
   - every review that requests changes and that you have not answered, whoever wrote it
   - every failing check on the head that you have not decided in an earlier round

   Then, from the PR's head checkout, run `python3 "<skill-path>/scripts/review_round_code.py" [--pr URL_OR_NUMBER]`. It marks each open thread on lines added after the first review with `added_after_first_review: true` and the commits that introduced them, tracking moves across refactors. For a marked thread, consider shrinking or reverting the earlier fix first. The mark prompts reconsideration; it neither proves nor disproves that a finding meets the fix bar.

2. **Group the batch by cause.** Compare the batch with itself and with earlier rounds' threads, and decide shared causes before fixing anything (see **When findings share a cause**).
3. **Decide each comment,** and each failing check as under **Failing checks**. Check the code to decide whether the comment is correct, then whether it meets the fix bar and whether its suggestion is the right fix (see **Decide each comment**). If the concern meets the bar but the suggestion is poor, fix it a better way.
4. **Fix in one batch.** Make every fix that meets the bar, run the relevant checks, check again end to end each flow the fixes change, and commit. Draft the reply for each thread. In a late round, fix only what **Late rounds** allows.
5. **Check the fixes** before pushing, within the **Review budget**:
   - **First round,** when `final_reviewed_commit` is empty: run the final review in [REVIEWS.md](REVIEWS.md) on the round's head, even if the round committed nothing. Decide its findings like any comment, fix what qualifies, rerun step 4's checks for what those fixes change, and commit. Then run the fix check in [REVIEWS.md](REVIEWS.md) on those new commits only, if there are any.
   - **Later rounds:** run the fix check on every commit since `last_reviewed_commit`, which includes commits someone else pushed. Skip it when there are none.
   - **A fix check's findings** are decided under **Late rounds** in every round, and no pass checks their fixes. So fix a qualifying one only when the fix applies exactly the change the finding prescribes, such as the replacement line it gives or the revert it names. When the fix would need new logic, even within the lines the finding names, ask under **Fixes don't converge** for a security hole, data loss, a crash, a stuck job, or a wrong result, and list anything else under follow-ups. When a finding shares a cause with one the round fixed, decide for the cause under **When findings share a cause**.
6. **Push once** if the round committed anything, then post the round's review from [REVIEWS.md](REVIEWS.md), pinned to the head: the final review in the first round, otherwise the fix check. A later round that settled every comment by reply and found no unreviewed commits posts nothing.
7. **Reply and resolve.** In each thread, reply with what changed and the commit, or with why nothing changed, then resolve it. Conversation comments and review bodies have no thread to resolve, so answer them with one reply that addresses each point. Keep replies to one or two sentences. Failing checks get no reply; their outcomes go in the report.
8. Check the state as under **Start** again and act on it.

## Decide each comment

Confidence, severity, and a ready-made patch are not evidence. Decide each comment in this order, and when a step rejects it, reply with the reason, explaining the PR's intent, and resolve the thread. For a finding `code-review`'s verifier confirmed, start at step 4, because the verifier has settled its validity, cause, and requirements, but still ask under **Policy questions** when it depends on policy nobody has settled.

1. **Is it right?** Check the evidence in the code. Reject a comment that misreads the code or has no support.
2. **Did the PR cause it?** Reject a problem that already exists on the base branch and that the PR did not worsen. List it under follow-ups in the report, and never ask for a decision about it.
3. **Does it fit the requirements?** Apply the user's latest approved requirements and decisions, then applicable repository rules, then PR intent. Reject a comment that reverses an approved decision or intentional tradeoff consistent with them. An approval covers only the harm the user weighed: a finding that shows a larger or different harm, such as a total far beyond the per-item limit the user approved, doesn't challenge it. PR-description claims or deliberate code changes cannot override requirements. If missing policy prevents a verdict, ask under **Policy questions**.
4. **Does it belong in this PR?** Reject a comment that:
   - asks for work outside the PR's intent, such as a new feature, an unrelated refactor, or a follow-up
   - adds speculative hardening: guards against inputs that a runtime check or every caller already rules out, fallbacks, configuration, or compatibility code for callers that do not exist
   - asks for a style the repository's conventions and tooling do not require
5. **Does it meet the fix bar?** Fix what does, even when the suggested patch is poor: a defect the PR introduced or worsened that meets the bar is never out of scope. For the rest, choose a response below the bar.
6. **Is the round late?** Apply **Late rounds** even to qualifying fixes: a rule violation alone cannot justify a late-round push. Settle ineligible findings by reply or, before posting, drop and report them.

If a rejected point recurs, link the earlier answer once and resolve it without reopening the argument.

### Fix bar

Fix a finding when the PR introduced or worsened the problem and one of these holds:

- **Harm:** it causes a security hole, data loss, a crash, a stuck job, or a wrong result on input that current users, data, or callers realistically produce. For a security hole, input an attacker can craft counts as realistic.
- **Rule:** it breaks a written rule in the repository's instruction files that applies to the changed file.
- **Worth making:** the fix adds no new state, flag, lock, version or generation field, schema field, dependency, or module, and is worth making, as below.

The third condition restricts those additions, not overall complexity, and the first two permit them. Choose designs by ownership, readability, and what callers must understand.

A finding that meets only the third condition is a structural or minor problem, or a Tests finding. Its fix must also be worth making. A confirmed finding doesn't settle that, because the verifier confirms that the problem exists, not that the suggested change is worth making:

- **A structural or minor problem:** the fix leaves the code easier to understand and change than it is now. Judge it by what a reader must hold in mind before and after the fix. A helper that only builds a value or passes its arguments on doesn't make code easier to understand, and neither does moving or renaming code the PR didn't change.
- **A Tests finding that asks for a new test:** it names a realistic regression in behavior that users or callers rely on, in code the PR changes, that the existing tests would pass. Don't add a test for an implementation detail, wording, static content, or non-critical configuration, or for a case another test already covers.
- **A Tests finding about a test the PR adds, changes, or removes:** repair the test, restore the protection it lost, or cut it, whichever the finding's evidence supports. Don't answer it by adding tests beside a weak one.

For a real problem below the bar, choose the first sufficient response:

1. An operational step the reply can name, such as running a backfill, ordering a deploy, or draining old workers.
2. A simpler behavior that avoids the case, such as disabling a control while its request runs, or re-reading after a change instead of tracking which answer arrived last.
3. Accepting the limit, as under **When findings share a cause**.
4. Rejecting it as rare and recoverable. Say how rare it is and what recovers from it, such as the next poll, a reload, or a later check in the pipeline.
5. Leaving it as it is when the fix isn't worth making. Say what the suggested change would leave a reader to hold in mind, or why no realistic regression needs the test.

### Policy questions

Policy-dependent findings include deploy/rollback compatibility, old clients or workers, rows awaiting a backfill, and acceptable races. Apply **Decide each comment** to settled policy. Otherwise leave the thread open and ask the user once, as under **Ask the user**. Record the answer in the PR's risks and non-goals with `gh pr edit`; quote it to reject later findings on the same policy. When you reject a security finding because of a trust assumption the instructions don't record, record that assumption there too, with the reason it holds, such as "Missing rate limiting is not a finding: the API gateway enforces it."

### Failing checks

Read the failed log before deciding. For a GitHub Actions check, take the run ID from the check's `url` and run `gh run view <run-id> --log-failed`; compare with the same check on the base branch's latest commit, from `gh run list --branch <base> --workflow <workflow>`. Then decide which case it is:

- **The PR caused it,** such as a test, type, or lint failure in code the PR touches: it is a finding the PR introduced, so fix it under the fix bar. A required check the PR broke always meets the bar, because the PR cannot merge until it passes.
- **Flaky or infrastructure,** such as a timeout, a runner or network error, or a test unrelated to the diff that passes on the base branch: rerun it once with `gh run rerun <run-id> --failed`. A check from another service can't be rerun this way, so treat it as failing outside the PR.
- **Already failing on the base branch** the same way: the PR did not introduce it, so list it under follow-ups instead of fixing it here.

A check that fails again after its rerun, for a cause the PR did not introduce, counts as failing outside the PR. When it is required, ask under **Checks fail outside the PR**.

## When findings share a cause

Two findings share a cause when they are symptoms of the same problem, when fixing one would undo or conflict with another, when their fixes add special cases, flags, or guards around the same code, or when the same area draws a new finding after each push or fix check. Decide once for the cause, as soon as the second finding appears, instead of patching each symptom:

- **Fix the cause** when it is a design flaw: state owned in two places, a rule each call site must remember, an invariant the types should enforce, a lifecycle or concurrency model that does not fit, or a data model that does not match the domain. Make it one contained change within the PR's intent, and reply on each affected thread that the shared fix in that commit covers it.
- **Accept the limit** when the cause is a deliberately simple approach, such as a heuristic, a pattern scan instead of a parser, or a best-effort lookup, and the findings are rare cases it misses that cause no security hole, data loss, crash, stuck job, or wrong result on realistic input. Write the limit into the PR description's risks and non-goals with `gh pr edit`, or into a code comment where the approach lives, reply on each thread with a link to it, and resolve. Reject later findings that only hit the same limit with that link.
- **Ask** under **Architectural problem** when fixing the cause would change the PR's approach or scope.

## Late rounds

A round is late once the final review and at least one fix check are posted, which the watcher shows as a set `final_reviewed_commit` and `fix_checks >= 1`. A fix check's findings are late in every round. Push only for security holes, data loss, crashes, stuck jobs, or wrong results on realistic input, counting crafted input for security holes as under **Fix bar**; failing checks the PR caused; or changes removing more code than they add, including simpler replacements for earlier fixes. For every other finding, reply with whether it holds and why another round is unwarranted, list it under follow-ups, and resolve it.

## Ask the user

Each case below pauses babysitting, and none of them ends it. Ask with the host's question tool, which T3 Code shows as a question in the thread, and keep your turn open until the user answers. Then act on the answer and continue from the step that paused, with the results of every review that has already returned. Never end your turn to ask, and never leave the question for the report. Only when the host has no question tool, ask in one message and continue when the user replies.

The user may see nothing but the question, so make it stand alone: what happened in plain words, the evidence the case names, the options with what each leads to, and the one you recommend first. Ask about everything that is open in one go. Where a case says to hold the round, don't push it, and leave its threads open without replies until the answer.

- **Decision needed:** a comment needs a product, design, or policy decision you cannot make. Leave its thread open.
- **Architectural problem:** fixing a finding would change the PR's approach or scope. Leave its threads open. Name the root cause, the comments that point to it, and the change you recommend, and ask whether to make that change in this PR, accept the limit, or leave it for a separate change.
- **Fixes don't converge:** a fix check finds a security hole, data loss, a crash, a stuck job, or a wrong result on realistic input whose fix needs new logic, which no pass would check. Hold the round. Name the problem, its cause, and the unpushed commits, and ask whether to fix it and run one more fix check, or to revert the fix it sits in and leave that finding open.
- **Review failed or incomplete:** `code-review` reports either, and says why: reviewers that returned nothing, a coverage gap, a finding no verifier answered, or a checkout that differs after its agents ran. Post no review, so the head stays unreviewed, and for a final review or fix check hold the round. Name the reviewers that failed, each gap with its lens and files, each unanswered finding, what differs in the checkout, and any unpushed commits. Ask whether to run the review again or accept the gaps, how to decide each unanswered finding, and what to keep of a checkout that differs. With accepted gaps, continue with the review's results and name the gaps in the posted review's first line. Record the accepted lens and files in the PR's risks and non-goals with `gh pr edit`; the acceptance covers the same lens and files in this PR's later rounds.
- **Reviewers disagree:** `code-review` returns a final-review or fix-check finding as disputed after one exchange of counterevidence. Hold the round. Give the finding and each side's evidence, and ask the user to decide it.
- **Conflict:** the PR conflicts with its base branch. Ask whether you should merge the base branch in and resolve the conflicts, or wait while they do. When you merge, treat the resolution as a round's fixes, from step 4 of **Run a round**.
- **Checks fail outside the PR:** a required check fails for a cause the PR did not introduce, after one rerun or because it fails the same way on the base branch. Give the check, the lines of its log that show the cause, and why the PR did not cause it. Ask whether to wait until it is fixed on the base branch, fix it in this PR, or finish with the check failing.
- **No convergence:** five rounds without being done, or twelve hours since the first check. Say what is still open and ask whether to keep going.

## Finish

Babysitting ends only in these cases:

- **Done:** no unresolved thread, unanswered comment, or unanswered changes-requested review remains, the final review is posted, the head commit has a first review, final review, or fix check pinned to it, no check on it is pending, every required check on it passed, and `mergeable` is `MERGEABLE`. A changes-requested review you have answered counts as answered; its author re-reviews on their own schedule.
- **Closed:** the PR was merged or closed.
- **The user ends it:** answering a question, the user tells you to leave the rest open.

Before you report, stop the host's pull-request watch if it is running, with `unwatch_pull_request` in T3 Code, so the thread returns to the user's inbox.

## Report

The PR's threads and review bodies hold the history of what was fixed, so report what they don't show:

- whether the PR is done, was closed, or what the user chose to leave open, with the head commit, the number of rounds, and how many comments were fixed, rejected, or left open
- each question you asked, with the user's answer quoted. For an architectural problem, also name the root cause, the comments that point to it, and the change you recommended.
- each security finding kept off GitHub because posting it would disclose it, with its outcome or what is still unsettled
- each finding that never became a thread: left below the fix bar or dropped before posting or fixing, with its lens, the response you chose, and the reason
- each rejection and accepted limit that rests on judgment rather than proof that the comment is wrong, with the reason, where a limit is written down, and any user decision you used as counterevidence, quoted
- what wasn't verified: each coverage gap with its lens and files, each finding no verifier answered, and any review that ran as local passes instead of independent agents
- each failing check with its outcome: fixed (with the commit), passed after a rerun, or failing outside the PR (with the evidence)
- the follow-ups, such as problems that predate the PR and findings answered by reply in late rounds, together with the problems kept under [Noticed problems](REVIEWS.md#noticed-problems), as one list, written, grouped, and numbered the way the `code-review` skill writes Noticed items. For a follow-up, link its thread and say why it stays out of this PR, such as that another round is unwarranted.
