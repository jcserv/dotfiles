---
name: deliver
description: Use when the user wants a feature, fix, plan, or ticket implemented end-to-end with tests and a commit. Not for quick one-off edits.
---

# Feature Delivery

Size the change first, then run the matching workflow: Lite, Standard, or Full.
Every workflow is TDD (failing test, then code) and nothing is committed until the full test suite passes.

## Step 1: Read the input

- **A ticket** (`PROJ-1234`): fetch it.
- **A plan file** (an existing `.md` path): follow it. If it names no ticket, run `ensure-ticket` first.
- **A description**: run `ensure-ticket` first, then treat the result as a ticket.

Fetch tickets through whatever Linear or Jira connector is available; without one, ask the user to paste the details.

In ticket mode, move the ticket to In Progress now and to In Review once the commit lands.
Never set it to Done: this skill stops at a local commit.
Skip any transition the ticket's workflow doesn't have.

## Step 2: Size the change

Score each factor 0, 1, or 2:

| Factor         | 0                | 1                    | 2                                      |
| -------------- | ---------------- | -------------------- | -------------------------------------- |
| Files affected | 1-2              | 3-5                  | 6+                                     |
| Critical path  | No               | Partially            | Yes (auth, public API, data integrity) |
| Pattern        | Existing pattern | Extension of pattern | New pattern                            |
| Dependencies   | None             | Internal only        | External services                      |

**0-2: Lite. 3-4: Standard. 5+: Full.**
A typo fix is Lite; a new field with mapper, loader and tests is Standard; a new authenticated, cached endpoint is Full.

## Step 3: Prepare

- Read the project's `AGENTS.md` / `CLAUDE.md` and config files to learn its package manager, test runner, linter and type checker. Use those commands throughout.
- Unless told to work elsewhere, branch from the latest default branch as `<username>/<ticket-id>-short-desc` (or `<username>/short-desc` without a ticket).
- Bring up whatever the test suite needs (database, migrations). Follow the project's migration workflow; never force-sync a schema (`prisma db push` and similar).

```bash
DEFAULT_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@')
git checkout "$DEFAULT_BRANCH" && git pull origin "$DEFAULT_BRANCH"
git checkout -b <branch>
```

## Lite (0-2)

1. Write 1-3 failing tests and watch them fail.
2. Write the minimal code to pass them.
3. Run targeted checks, then the full suite.

## Standard (3-4)

1. If there's no plan, note the 3-5 affected files, the pattern to follow, and the integration points.
2. Write failing tests for the happy path, key edge cases and errors. Delegate to a subagent if useful.
3. Implement following existing conventions, keeping tenant and auth checks on every query path.
4. Run the full suite plus lint, typecheck, formatter and codegen.
5. If more than 4 files changed, self-review for long functions, deep nesting, N+1 queries and missing auth checks.

## Full (5+)

1. If there's no plan, research the codebase and write one with explicit success criteria.
2. Write a comprehensive failing suite and confirm it fails for the right reasons.
3. Implement the minimal code to pass.
4. Loop on the quality gates until the suite, lint, types, formatting and codegen are all clean.
5. Review for security, performance, correctness and maintainability (a subagent or the `pr-review` lens). Fix Critical and High findings; note the rest.
6. Consolidate TDD scaffolding into a lean behavior suite (`refine-tests` skill if available).

## Commit and report

Commit with the `conventional-commit` skill if available, otherwise a conventional commit.
In ticket mode, move the ticket to In Review.

Then report briefly: what was built and why, files touched, tests and gates with results, the branch and commit, any ticket transition, and anything deferred.
Don't re-paste diffs or logs.

## When stuck

Try the project's recovery steps (reinstall, clear caches, regenerate codegen), search the exact error, and look for similar code in the repo.
If still blocked, stop and report what you tried.
