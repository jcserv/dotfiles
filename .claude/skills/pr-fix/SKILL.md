---
name: pr-fix
description: Use when the user wants review feedback or failing CI on their own pull request fixed. Not for reviewing others' PRs (use pr-review) or opening PRs (use pr).
---

# Address PR Feedback

Resolve a PR's review comments and CI failures without blindly obeying them.
Automated reviewers produce false positives and humans misread context, so **prove each issue is real before changing code**.

If the user gives no PR, use the current branch's (`gh pr view --json number,url`).
If they name a reviewer, handle only that reviewer's comments plus CI.

## Phase 0: Gather everything

```bash
gh pr view <N> --json title,body,headRefName,baseRefName,state,reviewDecision
gh api repos/{owner}/{repo}/pulls/<N>/comments --paginate   # inline comments
gh api repos/{owner}/{repo}/pulls/<N>/reviews --paginate    # review summaries
gh api repos/{owner}/{repo}/issues/<N>/comments --paginate  # conversation
gh pr checks <N> --json name,state,conclusion,detailsUrl
gh run view <RUN_ID> --log-failed                            # each failing run
```

Each failing or timed-out check is a HIGH item; read its logs for the real cause.

## Phase 1: Categorize and get sign-off

| Category | Priority | Action |
| --- | --- | --- |
| CI failure, bug, security, missing edge case | HIGH | Verify, then fix |
| Performance | MEDIUM | Fix if the impact is significant |
| Style, naming, nitpick | LOW | Apply only one-line, behavior-neutral changes |
| False positive | NONE | Skip and say why |

Show the categorized list, including what you'll skip and why, and wait for the user's go-ahead.

## Phase 2: Verify HIGH and MEDIUM items

Read the code around each claim.
Prove it, ideally with a minimal test that fails.
When a test is impractical (races, infra, types), trace the triggering input through the code and write the proof down.
A passing test with clean analysis means a false positive; anything ambiguous goes to the user.

## Phase 3: Fix minimally

One small change per verified issue, with no drive-by refactors.
The reproduction test must pass, and so must the rest of its file.

## Phase 4: Validate

Run the project's own typecheck, tests for the affected files, and lint.

## Phase 5: Commit and push

Once validation passes, commit and push without waiting to be asked.
Skip only if the user says to keep changes local, or validation still fails (report that instead).

1. Confirm `git branch --show-current` equals `headRefName`. If not, stop and say so.
2. Stage changed files by name, never `git add -A` or `git add .`.
3. Commit with a conventional message naming the fixes (`commit` skill format).
4. `git push`. Use `--force-with-lease` only after a rebase; never a plain `--force`.
5. Confirm the PR reflects the push:

```bash
git rev-parse HEAD
gh pr view <N> --json headRefOid,mergeable,mergeStateStatus
```

`headRefOid` must equal local `HEAD`.
After resolving conflicts, `mergeable` must not be `CONFLICTING`; re-query if it's `UNKNOWN`.
Don't call a conflict resolved or a PR fixed until this passes, and report CI as pending until the new checks finish.
When asked to babysit the PR, watch CI and review through the requested outcome, address authorized fixes, and recheck the new head after each push.

## Replying to reviewers

When asked to reply, draft in the user's voice from their recent review comments:

```bash
ME=$(gh api user --jq .login)
REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
for n in $(gh search prs --reviewed-by @me --repo "$REPO" --sort updated --limit 8 --json number --jq '.[].number'); do
  gh api "repos/$REPO/pulls/$n/comments" --paginate --jq ".[] | select(.user.login==\"$ME\") | .body"
done 2>/dev/null | head -c 6000
```

Match their casing, length and tone, one or two sentences per reply.
Post only after the user approves, then read the thread back to confirm each reply landed.

## Phase 6: Report

```
## PR #<N> feedback addressed

Fixed (CI):
- lint: removed unused variable in sourceAppliedState.ts:89

Fixed (with tests):
- pagination count now accounts for filtered items
  test: .../sourceAppliedStateNode.test.ts   fix: .../sourceAppliedState.ts:142

Skipped (false positive):
- "unused import" is used as a type annotation at line 45

Pushed: <sha>, mergeable: MERGEABLE
```

Never fix an unverified issue, blanket-apply automated suggestions, or drop a HIGH item without the user's approval.
