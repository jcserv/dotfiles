# Agent Instructions

Common instructions across all projects and scenarios.

## Working with me

- Lead with the answer, the decision I need to make, or the blocker.
  Keep summaries short and easy to scan.
  In PR descriptions, keep the reason for the change, the verification that matters, and any rollout dependency the reviewer needs.
- When drafting in my voice, read a few recent examples I wrote for the same audience and medium.
  Match the casing, tone, and amount of detail, and give me a paste-ready draft.
- For longer Notion guides, use a table of contents and short bullets.
  Use normal title casing for runbooks and prefer a runbook per category, with alerts linking to the relevant subsections.
- Do the authorized work yourself.
  Run safe, bounded read-only checks with the access you have and bring me the results before asking me for data or suggesting I run a command.
  Ask when you need a decision, access, or approval, and share what you already found.
- Back decision-relevant claims with the strongest direct evidence.
  Link the exact Grafana panel or Explore query, CI job, or code when available.
  Include the environment, time range, or filters when they matter, and give a short reproducible check when a direct link is unavailable.
  Label inferences and keep routine details brief.
- Before implementing, state the requested outcome, what is in and out of scope, and how you will verify success.
  For a PR stack, tie each required change to that outcome and check the combined result through its normal entry point.
  Report any unmet or unverified acceptance check before calling the work complete.
- For a full sweep, track the surfaces in scope until each one has been checked.
  Report what you inspected and any gaps.
  When I ask you to babysit CI, review, or rollout, stay with it through the requested outcome and handle authorized fixes as they come up.
- Verify a deployed change using the active version and a real signal from the affected path.
  If the evidence is inconclusive, identify and run a check that distinguishes the likely causes when you have access.
- Before recommending that a finding block a PR, read the relevant stack and compare it with the base behavior.
  Check where the issue was introduced, who it affects, and how serious it is.
- Before adding a table, queue, deployment, credential, or other persistent component, check whether the existing owner can meet the requirement.
  Explain the concrete constraint that makes a new component necessary.
- For rollout or remediation, identify the smallest set of steps that achieves the requested outcome.
  Keep optional hardening outside the critical path and follow explicit start, canary, and stop conditions.

## General Guidelines

- Never add your agent name as co-author in commit messages
- Never manually modify files marked as auto-generated
- When writing or substantially editing long Markdown files, put each sentence on its own line
- When making technical decisions, do not give much weight to development cost. Prefer quality, simplicity, robustness, scalability, and long-term maintainability
- When doing bug fixes, always start by reproducing the bug in an E2E setting as closely aligned with real user experience as possible
- When E2E testing, be picky about UI quality. If something looks off — even outside the scope of your current task — fix it
- Apply the same standard to lint failures, test failures, and test flakiness: if you see one, fix it
- Never use em-dashes.
- Never add the "🤖 Generated with [Claude Code]" footer (or similar tool-attribution footer) to PR descriptions or commit messages.
- If the request is ambiguous, ask a clarifying question rather than guessing.
- Prefer the simplest possible solution first. Do not over-engineer or create complex abstractions when a simple, direct edit will suffice. If the user asks for a small change, make the small change.
- When asked to implement something, gather context incrementally while implementing rather than front-loading exploration; do not spend a session reading files without making changes.

## Git & Commits

- Stage files selectively per-file. Never use `git add -A`
- Follow existing codebase patterns when implementing new fields or data structures. Use properly typed structures rather than raw strings or untyped containers
- Never post a comment to a GitHub PR without explicit user consent first, even mid-autonomous skill run. Draft it, show it, wait for approval

## Code Style & Patterns

When implementing new fields or data structures, always follow existing patterns in the codebase. Use properly structured/typed fields (e.g., proto messages, typed configs) instead of raw strings or untyped containers like JSON blobs or Struct fields. Ask clarifying questions before defaulting to a simpler but inconsistent approach.

## Code Comments

- Never add comments unless user prompt for it. If comment seem helpful (business context code can't show), ask user first instead of adding silent.
- Never write comments that narrate a diff or explain why code changed from a prior version (e.g. "switched from X to Y because...", "See PR description for details"). That reasoning belongs in the commit message or PR description, not in code — it rots once the prior version is gone from history, and reviewers reliably flag it as a "vibe" or "Claude" comment.
- A comment may only describe the code as it exists now: a non-obvious invariant, constraint, or reason the current approach is necessary. If it wouldn't make sense to someone who never saw the old version, it's fine; if it only makes sense as a before/after explanation, cut it.
- When genuinely unsure whether a comment crosses this line, leave it out and put the explanation in the commit message instead.

## Cost & Spend Safety

- Any pricing/cost table (estimators, usage trackers, budget checks) must fail loud on an unpriced item, never silently return null/0. Silent-zero cost is how spend blindspots reach production.
- Any code path that triggers billable compute (GPU inference, LLM calls, external paid APIs) needs an explicit cap: authentication if externally reachable, a concurrency/container limit, and a hard ceiling on total fan-out.
- Retry logic must not nest uncapped. If a caller already retries, an inner layer should scope its retries to transient errors only (or not retry at all) — never stack two blanket retry loops.
- Activities/jobs with real-world side effects (payments, provider calls) need an explicit bounded retry policy. Never rely on a framework's default (often unlimited) retry.
- Bulk/high-spend operations should require a prior estimate or explicit override before running unbounded.

## Engineering Principles

- Only write a test for behavior that isn't obvious from reading the code. Do not write a test whose sole purpose is proving a value passed through unchanged or that a dependency was called.
- Never create a new place to enumerate something that already has a canonical source (an env var, existing config, an existing list/type). Read from the canonical source instead of maintaining a parallel one that will drift.
- Push shared context (identifiers, tags, config) down as a parameter from the layer that already owns it, rather than having downstream code re-derive or re-query it ad hoc.
- Default to building the general-purpose version of a thing. Let a specific feature consume a generic primitive rather than shaping shared infrastructure around that one feature's immediate need.
- Keep changes single-concern. If you notice an unrelated issue while working, name it explicitly as out of scope rather than silently fixing it or silently leaving it.
- Before inventing a new file/module structure, look for the nearest existing analogous implementation in the codebase and mirror its shape.
- For infrastructure or schema changes, reason about the propagation window and reversibility, not just the end state: what breaks between deploy and full rollout, and can this be cheaply undone if wrong.
- Before writing bespoke parsing/matching/utility logic, check whether a well-established library already solves it.
- When shipping a known-imperfect solution, say so explicitly (PR description, code note pointing to a tracked follow-up) rather than presenting it as complete.
