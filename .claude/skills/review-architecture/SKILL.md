---
name: review-architecture
description: Use when the user wants a design doc, RFC, or ADR reviewed. Not for code diffs (use pr-review).
---

# Architecture Review

Produce staff-level review notes on a design document, aimed at making the design better before it's built.
That means reasoning from this system's real context rather than generic best practice, attacking the decision rather than the prose, designing the failure case first, labelling what's blocking versus preference, and asking where the doc is silent instead of guessing.

## Phase 0: Get the document

- **Notion URL**: `notion-fetch`, plus `notion-get-comments` so you don't repeat points already raised.
- **Google Docs URL**: the Google Drive MCP.
- **Local path**: read it.
- **PR number or GitHub URL**: `gh pr view <n> --json title,body,files` and `gh pr diff <n>`. Review the design; code is evidence, not the target.
- **Nothing given**: use a doc already in the conversation, or ask. Don't guess.

Also fetch any parent RFC, ticket or ADR the design depends on.

## Phase 1: System context

Fill this from the doc, and the codebase if the design targets the current repo:

```
- What it does:
- Architecture:
- Key components:
- Scale: (requests/day, data size, growth)
- Tech stack:
- Team: (size, who operates it)
- Constraint: (the forcing factor: deadline, cost, compliance, migration)
```

**Every blank is a finding**; put those first among the questions.
Calibrate everything to this block: an internal batch job doesn't get a microservices lecture, and a 10k req/s payment path doesn't get a pass on idempotency.

## Phase 2: Review passes

Run only the passes that apply, and cite the doc section (or its silence) for each finding.

- **Boundaries**: can you name each component's single responsibility and its inputs and outputs from the doc? Separate product ambiguities from technical gaps.
- **Alternatives**: were real options weighed? Compare the choice with the strongest alternative on complexity, operations, scaling ceiling, time to ship, team fit, consistency and reversibility. If there's no alternatives section, sketch the strongest one yourself.
- **10x scale**: for each component that breaks, give the failure mode, how close it is, and a mitigation. Top 5 only.
- **Single points of failure**: failure mode, blast radius, minimal mitigation. Include human ones (the one person who knows the migration, the missing runbook).
- **Contracts**: are errors, idempotency, versioning and auth specified for every API, event or schema boundary? What does the caller do on timeout, 500 or double delivery?
- **Service splits**: judge on deployment coupling, ownership, shared tables, load profiles and the cost of another service. Ask for the condition that would flip the decision.
- **NFRs**: find the measurable target ("200ms P99 at 10k req/s"). A missing one is a top finding. Check the design meets it and is the cheapest design that does.
- **Decision record**: status, forcing context, rejected alternatives with reasons, consequences, and a revisit trigger. Propose a trigger if it's missing.

## Phase 3: Pre-mortem

It's 12 months later and the system failed badly.
List the 5 most plausible causes (data loss, cascades, performance cliffs, operational load, concurrency or hostile data), ranked by likelihood times impact, each with a one-line mitigation.
Don't skip this for high-stakes designs.

## Phase 4: Write it up

Give the notes in chat and save them to `.github/reviews/arch_<slug>.md`:

1. **Verdict**: proceed, proceed with conditions, or not yet reviewable, and the one thing that most needs to change.
2. **Blocking risks**: ranked, each with why it matters at this system's scale and a concrete suggestion.
3. **Questions for the author**.
4. **Non-blocking suggestions**, labelled as optional.
5. **Pre-mortem top 5**.
6. **What's good**, only if genuine.

Anchor every finding to the doc.
Cut generic advice that would apply to any system.
Don't inflate preferences into risks or soften real risks.
If asked, add a stakeholder translation for the named audience: what, why, cost, cost of inaction, remaining risk.

Don't post anything to Notion, Google Docs or GitHub unless the user asks.
