---
name: ensure-ticket
description: Use when the user needs a Linear ticket linked to the current work. Not for drafting a new issue from scratch (use create-issue).
---

# Ensure Ticket

Make sure the work is tied to a Linear ticket, finding one before creating one.

## Step 1: Look for an existing ticket

- The branch name matches `[A-Z][A-Z0-9]*-[0-9]+`.
- Recent commits (`git log --oneline -20`) contain a bracketed ID like `[PROJ-1234]`.
- The plan file or conversation names a ticket.

Confirm any candidate with the Linear MCP's `get_issue`.
If it resolves, return its ID and URL and stop.

## Step 2: Resolve the team

Check memory for a `project`-type memory recording this repo's Linear team (and maybe project), keyed by `git remote get-url origin`, never the local path.
If none exists, call `list_teams`, ask with `AskUserQuestion`, and save the answer to memory.

## Step 3: Match a project

If memory has no project, call `list_projects` for the team and match by plain keyword overlap with the repo name and the issue you're about to file.
With exactly one confident match, use it and save it to memory.
Otherwise leave the project unset, save nothing, and mention it.

## Step 4: Create and return

Run the `create-issue` skill with the caller's source material (a description, or the diff and commits when called from `pr`), passing the team and project so it doesn't ask where to file.
It still shows its draft before filing.

Return the new ticket's ID and URL; the caller treats it as if the user had given it.
