---
name: write-runbook
description: Use when the user wants an on-call or alert runbook written, rewritten, reviewed, or consolidated, or wants an alert's runbook link pointed at one. Covers the Impact, Triage, Action (Mitigate, Resolve) section format. Not for general guides (use write-docs).
---

# Write a runbook

Someone paged at 3 a.m. opens the alert link.
They should see what's affected and their next safe move without asking in chat.

Follow [write-docs](../write-docs/SKILL.md) for principles, voice, and syntax.
Copy the skeleton from [references/section-template.md](references/section-template.md).
Read [references/example.md](references/example.md) before writing your first section.

## Where it goes

- Wherever the team already keeps runbooks, using its template if there is one. If you can't find it, ask; don't start a new location.
- **One runbook per system, one section per alert.** The alert's runbook link deep-links to its section.
  This keeps the index small; a page per alert sprawls.
  Alerts share a section when they share the first check and decision.
  An alert gets its own section when its first check, action, or owner differs, and its own page only when access or approval differs.
- Normal title case, table of contents at the top.
- If the index has types, use one icon per type and save 🚨 for on-call.
- Setup and architecture stay in the service guide, linked at the end of the section.

## Before writing

- Read the alert rule in the alerting config: condition, environment, data source, lookback, pending duration.
  The section must match what the rule measures.
  Rules that don't page get no runbook link.
  If the rule counts records the fix won't clear, say so in Resolve.
- Open the exact link a responder receives and check its panel uses the rule's filters.
- Read the old runbook and recent incidents.
  Keep details that change the next move, rewritten as general checks.
  Incident stories stay out.
- Verify links, queries, commands, owners, and retry behavior against current code and config.
  Run new SQL with read-only `EXPLAIN`.
  Name any step you couldn't verify and who can confirm it.

## The section

An H2 named after the alert, then these headings, colored the same on every runbook:

| Heading | Color | Contents |
| --- | --- | --- |
| **Impact** (H3) | orange | What fired and what might be affected, in one or two bullets. |
| **Triage** (H3) | blue | The first read-only check, then what to check next for each result. |
| **Action** (H3) | purple | Holds Mitigate and Resolve. |
| **Mitigate** (H4) | red | What to do now to limit harm: wait, pause, page the owner. |
| **Resolve** (H4) | green | The fix, retry, or handoff, ending with **Recovery**. |

**Triage**
- The first bullet is the first check: exact panel, log view, or query, with environment, data source, filter from the page, time window, and what to look for.
- Long SQL and rule details go in a toggle under the bullet that uses them.
- Then one bullet per system to check, with what each result means.
- Say what to save: affected IDs, first failed step, attempt ID.

**Mitigate and Resolve**
- Each bullet is a branch: **"If [result],"** then a verb.
- Target environment, access, approver, and stop condition go in the same bullet as the action.
- Before any retry, say how to check for an active attempt or work that already landed.
- When the evidence is unclear, hand off to the named owner and leave it alone.
- **Recovery** checks fresh activity and the original affected IDs, since a chart can drop because work aged out of the window.
  Say when to escalate or roll back.

**Cut** severity and comms policy, unlinked "check the logs" steps, screenshots, template prompts, and alert math the responder doesn't act on.

## Consolidating

- For each page removed or merged, fix every incoming link: alert runbook links, other docs, repo READMEs.
- Old pages become redirects linking the new section, with substantive notes kept in a `Previous procedure (historical)` toggle.
- Delete only blank or template-only pages with no incoming links.

## Before it goes live

1. Open the runbook link with ordinary on-call access. It lands on the right section.
2. Run the first check against a past page or safe sample. The result picks a branch.
3. Confirm it works for the next incident, not just the last one.

Draft privately.
Publishing, editing shared pages, changing alert links, and opening PRs each need the user's approval.
