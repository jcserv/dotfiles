# Section template

Copy this into the system's runbook and replace every bracket.
This is Notion-flavored Markdown. For repo Markdown, use plain headings, `<details>` for toggles, and keep the bold words where color won't render.
Delete any bullet that doesn't apply rather than leaving a prompt.

~~~~markdown
## [Alert name, as it appears in the page]

<h3 color="orange">
Impact
</h3>

- [What fired and who or what might be affected. Include the threshold, window, or scope only if it changes how the responder reads the page.]

<h3 color="blue">
Triage
</h3>

- **First check.** Open [exact Grafana panel, log view, or read-only query]. In [environment and data source], filter to [value from the page] for [window relative to alert evaluation]. Look for [what tells the likely causes apart].

<toggle>
[Query name]

```sql
[read-only query]
```
</toggle>

- **[System].** [What to open and filter.] [What each result means and where it points.] Save [affected IDs, first failed step, attempt ID] for the next step.

<h3 color="purple">
Action
</h3>

<h4 color="red">
Mitigate
</h4>

- **If [result],** [verb: wait / page / pause / roll back]. [Target environment, required access.] <span color="red">[Stop condition.]</span>
- **If you can't tell [what happened],** send [IDs] to [owner] and <b><span color="red">leave it alone</span></b>.

<h4 color="green">
Resolve
</h4>

- **If [cause or state is confirmed],** [fix, reconcile, retry, or hand off]. <b><span color="orange">[Approval needed, from whom.]</span></b> Before retrying, check [how to find an active attempt or work that already landed].
- <b><span color="green">Recovery.</span></b> Check [fresh activity] and [the original affected IDs]. If [condition], escalate to [owner] or roll back with [how].

[Alert rule](link) · [Service guide](link)
~~~~
