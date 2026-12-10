---
name: refine-tests
description: Use when the user has finished a TDD feature and wants its tests consolidated. Not for writing new tests.
---

# Refine Tests After a Feature

Many TDD tests are scaffolding: they pin an intermediate step or assert that something exists, and once the feature is built they add cost without catching regressions.
Consolidate the tests this branch changed into a smaller suite that still documents the behavior.

## Step 1: Refuse on the default branch

```bash
git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's|.*/||'
```

If you're on the default branch, stop: refining tests there weakens the shared suite with no PR to gate it.

## Step 2: Find the changed tests

```bash
git diff --name-only <default-branch>...HEAD
```

Keep only test files. If none changed, say so and stop.

## Step 3: Sort each test

Keep **behavior tests**: they check observable behavior from the caller's side, document a non-obvious edge case or error, would fail if the implementation broke, or exercise integration.

Remove or fold in **scaffolding**: tests that assert something merely exists, inspect internal state, duplicate another test's assertions, cover trivial getters or logging, or split one scenario into several tiny cases.
Shorten docstrings that mention removed code or outrun the test body.

## Step 4: Propose, confirm, apply

Per file, list each test with its category, then the consolidated set and the count change.
For example, three tests checking "the method exists", "it sets `_execution`" and "`was_applied` becomes true" become one test that builds the object and asserts its observable fields.

Rough target per feature: 1-2 happy-path tests, a combined-scenario and an order-independence test if relevant, one integration test, and edge cases only where they're non-obvious.

Apply after the user confirms.

## Step 5: Run what you touched

Run only the affected test files with the project's own runner, unless its `CLAUDE.md` says otherwise.
