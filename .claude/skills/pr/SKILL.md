---
name: pr
description: Use when the user wants to open or update a GitHub pull request or its description. Not for reviewing PRs (use pr-review) or addressing feedback (use pr-fix).
---

# Pull Request

Open or update a PR whose body tells reviewers what changed, why, and how to verify it.

## Step 1: Pick the mode

- **Body file**: the user gave a `.md` file. Use it and skip to Step 4.
- **Update**: the user gave a PR number or URL. Generate the body, then `gh pr edit`.
- **Create** (default): generate the body, then `gh pr create`.

```bash
IDENTIFIER=$(git branch --show-current | tr '/' '_')
BASE=$(git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@')
```

## Step 2: Link a ticket

If neither the branch name (`[A-Z][A-Z0-9]*-[0-9]+`) nor recent commits reference a ticket, run `ensure-ticket` with the diff and commits.
Put the ID in the body using the tracker's auto-link line, e.g. `Fixes ENG-123`.

## Step 3: Write the body

Use the repo's template if one exists: `.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `pull_request_template.md`, `PULL_REQUEST_TEMPLATE.md`, or the default in `.github/PULL_REQUEST_TEMPLATE/`.

```bash
git diff "$BASE"...HEAD
git log "$BASE"..HEAD --oneline
```

Write the body to `.github/pr/pr_body_${IDENTIFIER}.md`.

- Never put the title in the body, as a heading or in prose. It only goes in `--title`.
- The main section (Summary or Overview) is 2-5 bullets, one idea each.
- Lead with why the change matters.
- Keep only details the reviewer needs to understand the change, verify it, or sequence the rollout.
- Describe the final diff against the base, not how you got there: no debugging story, CI failures, review rounds or abandoned approaches.
- Bullets only, one line each, plain words. No preamble and no closing summary.
- Don't hard-wrap: GitHub renders a single newline as a line break. Each bullet or paragraph is one line.
- No em dashes.

With a template, keep every heading, checkbox and HTML comment.
Replace placeholders with real content, tick only boxes the diff clearly satisfies, and leave inapplicable sections as they are.
Extra context goes after the template.

Without a template (no title line; start at `## Summary`):

```markdown
## Summary
- 2-5 bullets: what this PR does and why.

## What changed
- `path/to/file.ts`: what changed

## Testing
- How to verify it.

Fixes TICKET-ID
```

## Step 4: Push and open

Write the title yourself in commit style, `type(scope): short description`.
When updating, keep the existing title unless the diff has clearly outgrown it.

```bash
git push -u origin HEAD
BODY_FILE=".github/pr/pr_body_${IDENTIFIER}.md"
gh pr create --title "$TITLE" --body-file "$BODY_FILE" --base "$BASE" --head "$(git branch --show-current)"
# or, in update mode:
gh pr edit "$PR_NUMBER" --title "$TITLE" --body-file "$BODY_FILE"
gh pr view --json url --jq '.url'
```

Give the user the URL.
If a step fails, show the exact error and the fix instead of retrying blindly.
