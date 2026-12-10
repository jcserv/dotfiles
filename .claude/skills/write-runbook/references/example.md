# Example section

An invented alert, written to the bar.

## Payouts pending over seven days

**Impact**
- A payout record is more than seven days old with no linked payment. The original attempt may still have sent at the provider.

**Triage**
- **First check.** Open the alert's dashboard panel. Run **Oldest unpaid payouts** on the read-only replica. Check the payouts channel for an active run.
- *Toggle: Oldest unpaid payouts*
  ```sql
  SELECT id, created_at, amount, status, attempt_id, failure_reason
  FROM payouts
  WHERE payment_id IS NULL AND created_at < now() - interval '7 days'
  ORDER BY created_at LIMIT 100;
  ```
- **Provider dashboard.** Look up each `attempt_id`. A null `payment_id` can mean not run, still running, or sent but not reconciled.

**Action**

*Mitigate*
- <span style="color:red">**If a payout run is active, wait.**</span> Let it finish before changing a record.
- **If you can't tell whether it sent,** send the attempt ID to the payments team and <span style="color:red">**leave the record alone**</span>.

*Resolve*
- **If the provider confirms it never sent,** an operator with payout permission clicks **Payouts** → **Mark unsent** in the admin tool, which queues it to pay again. <span style="color:orange">**Get finance approval first.**</span>
- **If there's no attempt ID,** ask the payments team why it wasn't picked up. Give them the record ID and failure reason.
- <span style="color:green">**Recovery.**</span> The original record has a provider receipt, or the payments team recorded why it won't be paid. Voided records keep the alert firing until the rule excludes them.

## Why it works

- Triage opens with a panel, a data source, and where to look. No preamble.
- The button that could double-pay sits beside the check and the approval it needs.
- Unclear evidence defaults to "leave it alone", in red.
- Recovery checks the original record, not the chart.
