---
name: create-issue
description: Use when the user wants to draft or file an issue or ticket. Not for implementing the work (use deliver).
---

# Create Issue

Write one issue that reads in 30 seconds yet lets `deliver` implement it without follow-up questions.
Cut what the implementer can derive from the code; keep what would otherwise force a guess.

## Step 1: Gather the source material

If the conversation already holds the bug, request, error output or code, draft from it without asking.

If it holds nothing relevant, don't invent a problem.
Ask one open question covering: what's broken or wanted, expected vs. actual behavior (or the outcome wanted), and any repro, error or affected file.

## Step 2: Ground it in the code

In a code project, spend a few tool calls confirming the real component behind a bug, or whether a similar feature already exists.
Skip this if the conversation already pinned it down.

## Step 3: Draft

Title above the first heading: one imperative line under 70 characters.

```markdown
# Description

<2-5 sentences: what's wrong or wanted, and why it matters. For a bug, expected vs. actual and a repro if known. For a feature, the user-facing outcome, not the implementation.>

# Acceptance Criteria

- <one independently checkable outcome per bullet, e.g. "user sees X", not a task>
- <explicit non-goals if scope could creep>

# Test Criteria

- <input or action -> expected result, concrete enough to write a test from>
- <key edge cases and error paths>
- <if a repro exists: "reproduces the original bug as a failing test before the fix">
```

Add `# Scope Notes` only for non-obvious affected files, a pattern to follow, or an external dependency.
Never skip Test Criteria, since `deliver` relies on it, and never pad a section.

## Step 4: Show it, then file it

Show the draft first.
Then, unless the user already said, ask whether they want the markdown or the issue created in a tracker.

When creating it, never let the tool pick a default destination:

- **Linear**: confirm the team (and project, if used). Suggest one from context, don't assume it.
- **Jira**: ask for the project key.
- **GitHub**: confirm `owner/repo`; use the current repo only if it's the one being discussed.

Don't re-confirm a destination the user already named.
Fill the tracker's real fields rather than one big markdown blob, and give the user the issue ID and URL.
