---
name: write-docs
description: Use when the user wants a guide, how-to, service doc, setup doc, or other team documentation written, rewritten, or reviewed, in Notion or Markdown. Also when they say a doc "reads like AI slop", is hard to scan, or needs to be more human readable. Not for alert runbooks (use write-runbook) or design docs (use review-architecture).
---

# Write docs

Write docs a teammate can follow without asking anyone.
The reader is mid-task, skimming, and wasn't in the room.

## Principles

1. **Lead with the action.**
   The first line under a heading is something to do or the thing to look at.
2. **Table of contents up front** on anything longer than a screen.
   Headings name the step or thing in the reader's words ("Turn on staging", "Remove access"), never "Overview" or "Considerations".
3. **Progressive disclosure.**
   Keep the main path visible.
   Put long queries, reference tables, optional paths, background, and history in toggles or a linked doc.
4. **Format for scanning.**
   Bold the condition or UI label that leads each bullet.
   Use tables for lookups, code blocks for anything typed, and color with one meaning per color: <span color="red">red</span> stop, <span color="orange">orange</span> approval, <span color="green">green</span> done, blue or gray for info.
   Pair color with bold words so the meaning survives without it.
5. **Put information where it's used.**
   A warning, approval, or cost sits on the step it governs and says the consequence.
6. **Group by category, split where the steps differ.**
   One doc per area, one section per path inside it ("Services", "Workers", "Lambdas").
   Give a path its own section only when its steps, access, or owner differ, and its own doc only when the audience does.
7. **Concrete over abstract.**
   Name the button, record, command, and expected result.
   If a sentence would fit any doc, cut it.

## Before writing

- Name the reader and the one job the doc gets them through.
- Verify every command, link, path, and UI label against code, config, or the live UI.
  If a step can't be verified, mark it and name who can confirm it.
- Update or link to the doc that already owns the topic instead of writing a parallel one.
- When rewriting, keep the human-written details that change what someone does.
- If the team has docs they consider the bar, match their shape.

## Shape

- One line under the title saying what this is, then the table of contents.
- Order by what the reader does first: setup, daily use, reference, optional paths, troubleshooting, rollback.
- Use lettered subsections (`A) Whole week`, `B) One project`) when the reader picks one path or follows a fixed order.
- Numbered steps, one action each.
  Click paths use `→` with bold labels: **Workspaces** → **New workspace**.
- Each step says what success looks like: "Wait for **Status: running** (about 5 min)", "Expect HTTP 200".
- Commands are runnable as written, with `<placeholders>`, and say where to run from.
  Dry run first when the tool has one.
- Keep an explanation only when it prevents a specific mistake ("That value does nothing unless the templates check it.").
- End with rollback for anything that changes a running system.

## Voice

Write like a teammate explaining it at their desk.
Short sentences in plain words, with nouns from the actual system.
Cut hedges, intros, summaries, "Note that", and em dashes.
Read [references/examples.md](references/examples.md) before rewriting a doc's prose, or when the user says it reads like slop.

## Syntax

- **Notion:** `<table-of-contents color="gray" />`, `<span color="red">…</span>`, `<h3 color="orange">\nImpact\n</h3>`, `<toggle>\nTitle\n\ncontent\n</toggle>`.
  Callouts only for a prerequisite, cost, or deprecation, one or two per doc.
  Skip screenshots of UIs that change; name the labels.
- **Repo Markdown:** one sentence per line, relative links, `<details><summary>` for toggles, and `> **Warning:**` in place of color.

## Review pass

1. Does each heading's first line say what to do or what you're looking at?
2. Can the reader find their section from the table of contents alone?
3. Is the main path visible, with everything else collapsed?
4. Is every warning on its step, and does each color mean the same thing everywhere?
5. Would a teammate say each sentence out loud?

When the user says it still reads like slop, change the sentences, not the layout.
Rewrite one section, get a yes, then do the rest.
