---
name: comments
description: Use when the user wants unnecessary code comments trimmed. Not for PR review discussion.
---

# Trim Code Comments

Review the branch, pull request diff, or current working code and leave only comments that provide information a careful reader cannot infer from the code.

## Workflow

1. Identify the review scope.
   - For a branch, use the merge base with its upstream target when known.
   - For a pull request, inspect the PR diff and the local checkout.
   - For current working code, inspect the relevant files in the checkout and review comments in their surrounding code.
2. Read each in-scope file around every comment.
   - Include line comments, block comments, doc comments, TODOs, and commented-out code.
   - Inspect nearby code before deciding. A comment can be unnecessary even when its wording sounds useful.
3. Delete comments that:
   - Restate what the code, name, type, or test already makes clear.
   - Describe control flow, syntax, or an obvious implementation step.
   - Help a developer review the diff, summarize a change, or call attention to an obvious edit. These are review aids, not lasting code documentation.
   - Preserve historical context that belongs in version history, a PR, or a ticket.
   - Explain a workaround without stating the constraint that still exists.
   - Contain commented-out code, stale TODOs, vague warnings, or generated prose.
4. Keep a comment only when it explains a non-obvious fact needed to maintain or safely change the code, such as:
   - A business rule or external contract not represented in the code.
   - A security, correctness, compatibility, performance, or ordering constraint.
   - An invariant that a future edit could easily break.
   - Why an unusual approach is required when the reason cannot be encoded clearly in the code.
5. Rewrite kept comments.
   - Use plain, human-readable language.
   - Be concise and specific.
   - State the reason or constraint, not the mechanics.
   - Use active voice and present tense where possible.
   - Remove every em dash. Use a period, comma, colon, or parentheses instead.
   - Do not mention this skill, AI, the old code, the diff, or the review process.
6. Search all in-scope files for remaining em dashes in comments and remove them.
7. Review the final diff. Confirm that comment changes are limited to necessary deletion or concise rewriting, with no unrelated code changes.

## Decision test

Ask: "If this comment disappeared, would a competent maintainer miss a non-obvious fact needed to understand, safely modify, or operate this code?"

- If no, delete it.
- If yes, keep it and make the missing fact explicit.

Prefer code, names, types, tests, and small refactors over explanatory comments when they can express the same information clearly.

## Boundaries

- Do not add comments to replace clear code.
- Do not alter behavior while trimming comments.
- Do not add or post PR review comments unless the user explicitly asks.
- Do not preserve a comment merely because it describes a real detail. The detail must be non-obvious and useful to future maintainers.
- Do not leave em dashes in kept comments.
