---
name: commit
description: Use when the user wants to commit changes or needs a conventional commit message. Not for opening PRs (use pr).
---

# Conventional Commit

Turn the current changes into one commit whose message a teammate understands from `git log` alone.
Treat anything the user said (a type, a ticket ID like `PROJ-1234`, a message, `--main`/`--master`) as a hint; otherwise infer from the diff.

## Step 1: Branch safety

Skip this step if the hint contains `--main` or `--master`.

If `git branch --show-current` is `main` or `master`, create a feature branch first:

- With a ticket: `proj-1234-short-description`
- Without: `<type>-short-description`, e.g. `fix-tooltip-position`

Keep it lowercase, hyphenated, 2-4 words, under 30 characters.
Never build it by extending the parent branch's name, even when stacking: long names break GitHub's branch-name copy button.

## Step 2: Read the changes

```bash
git status
git diff --cached --stat
git diff --cached
git log --oneline -5
```

If nothing is staged, say what's unstaged and ask what to stage rather than running `git add -A`.

## Step 3: Write the message

Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `style`.
Match the shape `git log` already uses, typically one of:

```
feat(scope): add cost insights banner
[PROJ-1234] - Add cost insights banner
```

Subject under 72 characters, imperative mood, no trailing period, scope taken from the directory or package touched.

Default to a subject only.
Add a body of one or two plain lines only when the *why* isn't visible in the code (a workaround, a tradeoff, a constraint).
No "Key changes" lists and no restating the diff.

For breaking changes, add a footer with the migration path:

```
BREAKING CHANGE: node data now uses camelCase keys; update consumers and rerun codegen.
```

## Step 4: Check and commit

```bash
git diff --cached | grep -iE "(password|secret|api_key|token)" || echo "no obvious secrets"
```

Run the project's fast checks (typecheck, lint) if they exist.
Then stage specific files and commit with a heredoc:

```bash
git add <specific-files>
git commit -m "$(cat <<'MSG'
<subject>

<body>
MSG
)"
git show --stat HEAD
```

If a PR is the likely next step, mention the `pull-request` or `pr` skill, but don't open one unprompted.
