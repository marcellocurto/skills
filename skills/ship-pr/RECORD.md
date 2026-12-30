# The record

The record holds the run's working state in Markdown files outside the checkout: the requirements, what each review pass returned, how each finding was settled, and the user's answers. Final reviews and fix checks get the settled findings from it, and an agent that picks up the PR later, after the conversation was compacted or on another machine, continues from it. Nothing about the reviews goes on GitHub. The PR description's risks and non-goals get only what describes the change itself: its accepted limits, its trust assumptions, and the user's policy answers. Step 7 in SKILL.md copies them there after the final review has read the PR.

## Where it lives

Each machine names its records directory once, in git's global config:

```
git config --global --get ship-pr.records
```

The PR's folder is `<records>/<owner>/<repo>/pr-<number>/`, named after the PR's base repository. When the setting is empty, use `$(git rev-parse --path-format=absolute --git-common-dir)/ship-pr/pr-<number>/` instead, which only this machine can read. A records directory that other machines can reach must be a private repository, because the record holds security findings in full.

Both places are outside the checkout, so reviewers read nothing from the record unless a brief includes it. Only the final review's second brief and fix checks may include earlier findings.

## Files

- `requirements.md`: the requirements as you give them to agents, with the PR URL and base branch. Write it in step 1, and add each answer from the user about what the change should do, quoted below its question, as soon as it comes.
- `build.md`: the implementation agent's final response, for the report. Write it in step 1.
- `first-review.md`, `final-review.md`, and `fix-check-<n>.md`, numbered from 1: what `code-review` returned for the pass, unedited, below a first line naming the pass and the commit it read. Write each as soon as the pass returns.
- `state.md`: the run's progress. Update it after you decide a pass's findings, before and after each question to the user, after each fix batch, and after each push.
- `report.md`: the final report.

`state.md` holds these sections:

```markdown
# acme/app#123

## Passes

- First review of `abc1234` for requirements, correctness, diff read, security, scenarios, repository rules, and simplicity: 3 findings.
- Final review of `def5678` for requirements and correctness: 2 findings. Security did not cover `src/a.ts`; the user accepted the gap.

## Findings

1. **Correctness: a retried import charges twice** (first review, `src/import.ts:40`) **Fixed in `def5678`.**
2. **Simplicity: two helpers build the same query** (first review, `src/query.ts:12`) **Left as is:** merging them would add an indirection every reader has to follow.
3. **Correctness: a quoted phrase is highlighted word by word** (final review, `src/search.ts:88`) **Limit accepted:** under Limits and assumptions.
4. **Rollout: old workers can't read the new job payload** (final review, `src/jobs.ts:21`) **Waiting for the user:** whether old workers must keep reading the previous payload.

## Limits and assumptions

- Search results highlight each word of the query, without parsing it, so a quoted phrase is highlighted word by word. Quoted searches are rare, and they still return the right results.

## Questions

- Must old workers keep reading the previous payload, or does the deploy drain them first?

## Noticed

Problems the implementation agent came across outside its task. The passes' Noticed items stay in their files.

## Next

Step 4: the answer to the question under Questions settles finding 4. Unpushed commits: `def5678`.
```

Each finding has one decision:

- **To fix**, until its fix is committed, then **Fixed in `<sha>`**
- **Rejected:** the reason
- **Left as is:** the response chosen below the fix bar, such as "rare and recoverable: the next poll corrects it"
- **Limit accepted:** where the limit is written
- **Follow-up:** why it stays out of this PR
- **Waiting for the user:** the question asked, until the answer settles it

**Limits and assumptions** holds each accepted limit and each trust assumption a rejection relies on, with its reason, written for the PR description.

**Questions** holds only the questions still waiting for an answer. When an answer comes, remove its question: an answer about what the change should do goes into `requirements.md`, and an answer about the run, such as accepting a review gap, goes with what it settles, such as the pass or the finding's decision.

## Syncing

When the records directory is a git repository with a remote, publish every change to the PR's folder, so another machine sees it. Other runs on this machine write to the same clone, so commit only your folder:

```
git -C <records> add -A -- <owner>/<repo>/pr-<number>
git -C <records> commit -q -m "<owner>/<repo>#<number>: <what changed>" -- <owner>/<repo>/pr-<number>
git -C <records> pull -q --rebase --autostash
git -C <records> push -q
```

When the push is rejected because another run pushed first, pull and push again.

## Picking up a PR

Pull the records repository first, then read the PR's `state.md` and continue from **Next**. Ask again about each question under **Questions**. Commits made on another machine and never pushed aren't on the PR, so when **Next** names one the PR doesn't contain, continue from the last pushed commit and make its fixes again.
