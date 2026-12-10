---
name: rebase
description: Use when the user needs a stacked branch rebased onto main after its base branch was squash-merged. Not for routine updates from main.
---

# Rebase Onto Main (After Squash-Merge)

When branch B is stacked on branch A and A is squash-merged, B still carries A's original commits.
A plain `git rebase main` replays them and conflicts.
`git rebase --onto` replays only B's own commits.

This rewrites history and ends in a force-push, so confirm with the user at each irreversible step.

## Step 1: Find the cutpoint

You need the old base branch name or its tip SHA.
If the user didn't name it, list recent branches and ask which one merged:

```bash
git branch --sort=-committerdate | head -10
```

## Step 2: Preview

```bash
git branch --show-current
git fetch origin
git log --oneline origin/main..HEAD
```

Show the commits that will be replayed and confirm they are B's, not A's.

## Step 3: Rebase

```bash
git rebase --onto origin/main <base-branch-or-sha> <feature-branch>
```

On conflicts, show the files and let the user resolve anything non-trivial, then `git rebase --continue`.
`git rebase --abort` returns to the pre-rebase state.

## Step 4: Verify and push

```bash
git log --oneline origin/main..HEAD
```

Show the result and ask before pushing.
Use `--force-with-lease`, never a bare `--force`, so you can't clobber upstream work you haven't seen:

```bash
git push --force-with-lease origin <feature-branch>
```
