---
name: worktree
description: Use when the user wants a git worktree for a named branch, with dependencies installed. Not for switching branches in the current checkout.
---

# Create a worktree

`scripts/create-worktree.sh`, in this skill's directory, does all the work: location, branch, worktree, dependencies.
Run it rather than reimplementing it:

```bash
cd [repo-root]
bash [skill-dir]/scripts/create-worktree.sh [branch] [start-point]
```

- `[branch]` is the branch name and the directory under the worktree root (slashes nest).
- `[start-point]` is optional: the commit, branch or tag a *new* branch starts from. Pass `HEAD` to branch from the user's current work.

It can be run from inside another worktree; it always creates the new one beside its siblings.

## Location

By default `~/code/acme` gets worktrees under `~/code/worktrees/acme/[branch]`.
To override per repo, set `worktree.root` (absolute, `~`-prefixed, or relative to the repo root):

```bash
git config worktree.root .worktrees
```

A root inside the repo is added to `.git/info/exclude`.

## Branch resolution

1. An existing local branch is checked out as-is.
2. Otherwise an existing `origin/[branch]` is fetched and tracked.
3. Otherwise a new branch is created from `[start-point]`, or from `origin/HEAD` (falling back to `origin/main`, `origin/master`, then `HEAD`). It gets no upstream.

## Dependencies

The script initializes submodules if `.gitmodules` exists, then installs every ecosystem it finds at the worktree root: pnpm, bun, yarn or npm (by lockfile), uv, pipenv or pip, bundler, go, cargo, composer.
It ignores nested packages, so run the repo's own setup script (e.g. `pnpm repo:setup`) afterwards if it has one.

## After it finishes

Tell the user the path and branch.
Stay in the main checkout unless asked; offer to switch the session into the worktree if your harness supports it.
