# Examples

Invented before/after pairs for what rules alone don't convey.

## Plain voice

Before:

> Reconcile the provider outcome for the affected record before initiating any retry, and confirm expected outcomes with the relevant stakeholders.

After:

> Find the original payment in the provider's dashboard.
> If you can't tell whether it sent, send the attempt ID to the owning team and leave the record alone.

Before:

> Monitor relevant dashboards to confirm recovery.

After:

> Save the IDs of the stuck jobs now. At the next check, look up those same IDs.
> If the chart dropped but they're still stuck, they aged out of the window. They didn't recover.

## Format for scanning

Before:

```markdown
If the export is still running you should wait for it to finish, and you should
not delete the partial file because that will cause the retry to start over. Once
it finishes, check the row count, and you'll need a manager to approve re-sending.
```

After:

```markdown
- <b><span color="red">If the export is still running, wait.</span></b> Don't delete the partial file; the retry resumes from it.
- **When it finishes,** compare the row count with the source.
- **To re-send,** <b><span color="orange">get your manager's approval first.</span></b>
- <b><span color="green">Done</span></b> when the recipient confirms the file.
```

## Progressive disclosure

Before: a 40-line SQL query, a table of every config flag, and the history of the job, all inline between step 2 and step 3.

After:

```markdown
2. Find the stuck jobs. Run **Stuck jobs** below against the read-only replica.
   Expect job IDs older than 1 hour.

<toggle>
Stuck jobs query

(the query)
</toggle>

3. For each job ID, open it in the job dashboard and check **Last attempt**.
```

The flag table goes in its own toggle under Reference; the history moves to a linked design doc.
