---
name: ensure-ticket
description: Use when the user needs a Linear ticket linked to the current work. Not for drafting a new issue from scratch (use create-issue).
---

# Ensure Ticket

Make sure the work is tied to a Linear ticket, finding one before creating one.
The Linear calls below (`get_issue`, `list_teams`, `list_projects`) come from Linear's MCP server.
Without Linear access, ask the user for the ticket ID.

## Step 1: Look for an existing ticket

- The branch name matches `[A-Z][A-Z0-9]*-[0-9]+`.
- Recent commits (`git log --oneline -20`) contain a bracketed ID like `[PROJ-1234]`.
- The plan file or conversation names a ticket.

Confirm any candidate with `get_issue`.
If it resolves, return its ID and URL and stop.

## Step 2: Resolve the team

Team and project are stored in global git config, keyed by the origin's `owner/repo` so every clone and harness resolves the same way:

```bash
repo=$(git remote get-url origin | sed -E 's#\.git$##; s#^.*[:/]([^/]+/[^/]+)$#\1#')
git config --global --get "ensure-ticket.$repo.team"
git config --global --get "ensure-ticket.$repo.project"
```

If no team is stored, call `list_teams`, ask the user, and save the answer:
`git config --global "ensure-ticket.$repo.team" "<team key>"`.

## Step 3: Match a project

If none is stored, call `list_projects` for the team and match by plain keyword overlap with the repo name and the issue you're about to file.
With exactly one confident match, use it and save it to `ensure-ticket.$repo.project`.
Otherwise leave the project unset, save nothing, and mention it.

## Step 4: Create and return

Run the `create-issue` skill with the caller's source material (a description, or the diff and commits when called from `pr`), passing the team and project so it doesn't ask where to file.
It still shows its draft before filing.

Return the new ticket's ID and URL; the caller treats it as if the user had given it.
