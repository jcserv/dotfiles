---
name: delusional-prompt
description: Use when the user wants an exhaustive sweep-and-fix of a systemic mess (dead dbt models, stale runbooks, noisy alerts, flaky or redundant tests, dead code, config drift). Sets an unreasonably high bar, inventories every item, and refuses to finish until each one has an evidence-backed verdict. Not for a single bug or a one-file cleanup.
user-invocable: true
---

# Delusional prompt

The user is fed up with something systemic and wants it fixed for real, not sampled.
Two failure modes kill these sweeps:

- **Low ambition.** The agent fixes the obvious five items, calls the rest "fine", and stops.
- **Laziness.** The agent reads 20 of 600 items, writes "and similar", and reports success.

This skill counters both. The bar is delusional on purpose.
Being thorough is required. Being reckless is not allowed.

## Input

`/delusional-prompt <target> <rant>`, for example:
`/delusional-prompt dbt models I'm so pissed that we have 600 models and nobody knows which ones anything reads`.

If the target or the pain is missing, ask one question that gets both, then continue.

## Phase 0: Write the brief

Turn the rant into a brief and save it as `BRIEF.md` in a sweep directory under the scratchpad (or `.sweeps/<slug>/` if the user wants it kept).
Show the brief to the user before Phase 1. Here's the format:

```markdown
# <Target> sweep

## What's broken
<The user's rant, cleaned up but keeping its specifics and its anger. Numbers beat adjectives.>

## The delusional end state
<What "done" looks like if a world-class engineer owned this for a month.
Concrete and checkable, e.g. "every model has a named reader with a receipt from the last 90 days or it is gone".>

## Non-negotiables
- Every item in the inventory gets a verdict. No sampling, no "and similar", no "etc.".
- Every "dead" or "delete" verdict carries a receipt (see Evidence).
- <User-specific constraints: what must not break, who reads it, rollout limits.>

## Out of scope
<Adjacent messes to note but not touch.>
```

Write the end state as if nothing stood in the way, then let the evidence and the safety gates bring it back to what's real.
Don't soften the end state because it looks like a lot of work.
Development cost isn't a reason to lower the bar.

## Phase 1: Inventory everything

Enumerate the full surface **mechanically**, never from memory or a skim:
manifests (`manifest.json`, `package.json`), `git ls-files`, alert rule exports, API listings.
Write `inventory.tsv` with one row per item and these columns:

`id  path_or_location  owner_or_domain  verdict  evidence  action  status`

Record the total count and the command that produced it at the top of `BRIEF.md`.
That command is the source of truth.
If an item turns up later that the command missed, fix the command and re-run it rather than appending items by hand.

## Phase 2: Gather evidence

Use the strongest signal available, in this order:

1. **Runtime usage:** query logs, request traces, dashboard views, alert firing history, test run history.
2. **Static references:** imports, `ref()`s, config links, docs. Search by the **runtime name** too (aliases, table names, routes), not only the file name.
3. **History:** last meaningful commit, author, linked ticket.

Static absence alone is never proof that something is dead.
Aliases, dynamic SQL, BI tools and other repos hide readers.
If runtime evidence is unavailable, say so, mark affected items `unverified`, and ask the user for access rather than guessing.

For large inventories (roughly 100 items or more), split the inventory into domain chunks and fan out:
use subagents, or a Workflow if the user opted in, each owning a chunk and returning filled rows.
Brief each worker with the `BRIEF.md` non-negotiables and the verdict vocabulary.
Spot-check at least one row in every chunk against the raw evidence yourself.

## Phase 3: Verdicts

Every row gets exactly one of these verdicts:

| Verdict | Meaning | Required evidence |
| --- | --- | --- |
| `delete` | No readers, no purpose | Runtime receipt of zero use over a stated window, plus static search showing nothing |
| `merge` | Duplicates another item | The item it duplicates and the diff in behavior, if any |
| `refactor` | Used, but violates the area's patterns | The rule it breaks (link the `STYLE.md` or `AGENTS.md` line) |
| `keep` | Used and sound | Its reader |
| `unverified` | Evidence is not obtainable right now | What is missing and who can provide it |

`keep` is a real verdict, not the default.
A `keep` row without a named reader is incomplete.

## Phase 4: Findings, then approval

Publish the findings as one ranked report: the biggest wins first, grouped by domain, at most five headline items per group.
Include the verdict counts, and make sure they add up to the inventory total.
**Stop here for user approval** before changing anything.

## Phase 5: Fix in small, reversible slices

- One PR per domain or pattern. Each PR lists the inventory rows it closes.
- Delete leaf consumers before the things they read, and remove external contracts (published views, public APIs, alert routes) last.
- Verify each slice through its normal entry point (`dbt build --select model+`, the test suite, the alert's test notification).
- Update `status` in `inventory.tsv` as each row lands.
- When the sweep shows a missing convention, add it to the nearest `STYLE.md` or `AGENTS.md` in the same PR.

## Completion gate

Don't report done until all of these are true:

- [ ] The row count in `inventory.tsv` equals the Phase 1 total, and the command still reproduces it.
- [ ] Every row has a verdict and evidence. Count the empty cells and report that number (it must be 0).
- [ ] Every `delete` row has a runtime receipt or an explicit user waiver.
- [ ] `unverified` rows are listed with the access needed to resolve them.
- [ ] The final report states what was inspected, what wasn't, and why.

If you notice yourself writing "the rest look similar", "spot-checked", "for brevity", or "etc.", stop.
Open the next unreviewed row instead.

## Safety

- Read-only through Phase 4. Nothing is deleted, disabled, or force-pushed without approval.
- Follow the user's global rules for stopping services, DB resets, and PR comments.
- An unreasonably high bar applies to thoroughness, not to risk. When in doubt, verdict `unverified`.
