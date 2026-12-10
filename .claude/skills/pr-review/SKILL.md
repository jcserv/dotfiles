---
name: pr-review
description: Use when the user wants to review someone else's pull request. Not for writing PR descriptions (use pr) or fixing your own PR (use pr-fix).
---

# PR Review Notes

Write private notes that catch real problems in someone else's PR, plus ready-to-post comments in the user's voice.
Understand the PR before judging it, and separate real issues from taste.

If no PR is given, run `gh pr view --json number,url,title` in the repo and confirm the result in one line.
If that fails, ask for a number or URL.

## Phase 0: Understand the PR

```bash
gh pr view <N> --json title,body,headRefName,baseRefName,files,additions,deletions
gh pr diff <N>
gh pr view <N> --json commits --jq '.commits[].messageHeadline'
```

Note the stated intent and ticket.
For a stacked PR, identify the base of the stack and read companion changes that affect the behavior under review.
Rank files by risk (high: schemas, migrations, API shapes; medium: business logic; low: tests, config) and list downstream consumers, flagging unknown ones as gaps rather than asking the user.

## Phase 1: Find issues

- **Critical**: data loss, security holes, breaking changes without migration, a refactor that silently drops behavior, unhandled errors on external calls.
- **Important**: untested new paths, N+1 or unbounded work, divergence from repo patterns, leftover TODOs, unhandled edge cases.
- **Moderate / low**: naming, missing types, dead code, duplication.
- **AI slop**: comments that narrate the diff, restate the next line, or take longer to read than the code. The fix is usually deletion.

Also check, where they apply:

- **Security**: injection, path traversal, unsafe deserialization, secrets in code or logs, missing auth or cross-user access, PII exposure.
- **Performance**: queries or writes inside loops, unbounded fetches, sequential calls that could be batched. Weigh against how hot the path is.
- **Parity** (refactors and migrations): compare old and new output field by field, including nulls, empty collections and defaults.

## Phase 2: Analyze the tests

This is the most valuable part; never skip it.

- **Tested**: scenario, test, and verdict (good, weak, or missing). Weak means vague assertions or happy path only.
- **Not tested**: each gap with its risk, especially error paths, boundaries, parity, and fully mocked integrations.
- **Concerning assertions**: e.g. `assert len(results) == 1` that never checks contents.

## Phase 3: Verify findings

For each critical or important finding, trace the full flow and compare it with the PR base, or the base of the stack for stacked changes.
Check whether companion changes, nearby code, or existing tests already address it and identify the PR that introduced it, if any.
Before recommending that a finding block the PR, name the affected caller or user, the triggering conditions, and the impact.
Treat pre-existing findings as follow-ups unless the change makes them reachable or materially worse.
Drop anything you can't confirm rather than demoting it.
Cite `file:line` from the PR's head version of the file, not diff-relative line numbers.

## Phase 4: Draft comments in the user's voice

Read the user's recent review comments in this repo:

```bash
ME=$(gh api user --jq .login)
REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
for n in $(gh search prs --reviewed-by @me --repo "$REPO" --sort updated --limit 8 --json number --jq '.[].number'); do
  gh api "repos/$REPO/pulls/$n/comments" --paginate --jq ".[] | select(.user.login==\"$ME\") | .body"
  gh api "repos/$REPO/pulls/$n/reviews" --paginate --jq ".[] | select(.user.login==\"$ME\" and .body!=\"\") | .body"
done 2>/dev/null | head -c 6000
```

Match their casing, punctuation, length, and whether they ask or state.
If no samples come back, say so and keep comments short and plain.

Each comment names the concrete failure (what input or state triggers it), then the fix if it isn't obvious.
One or two sentences, longer only for a code suggestion, and no preamble.
When the user says they're new to the area, phrase findings as genuine questions.

## Phase 5: Write the notes

Save to `.github/pr/pr_review_<N>.md`:

1. **Context**: summary, files by risk, downstream impact, gaps.
2. **Issues**: ranked by impact and risk, with a suggested read order.
3. **Tests**: tested, not tested, concerning assertions.
4. **Security, performance, parity**: only the sections that apply.
5. **Ready-to-post comments**: verified findings only, as `file:line` plus the comment.
6. **Questions for the author**: specific and tied to `file:line`.
7. **Verdict**: recommendation and a short rationale.

Then ask (multi-select, if your harness has a question tool) which findings to drill into.
For each one picked, cover blast radius, worst case, related code paths with the same assumption, and alternatives to the fix.

## Phase 6: Post the review

Post only after the user approves the comments and the event (comment, approve, or request changes).
Send inline findings as a single review:

```bash
gh api repos/{owner}/{repo}/pulls/<N>/reviews --method POST --input review.json
```

`review.json` holds `commit_id` (the head SHA), `event`, an optional `body`, and `comments` with `path`, `line`, `side: "RIGHT"` and `body`.
A plain approval is just `gh pr review <N> --approve`.

Then confirm it landed and give the user its URL:

```bash
gh api repos/{owner}/{repo}/pulls/<N>/reviews --jq '.[-1] | {state, html_url}'
```

Never say a review was posted until this returns it.
