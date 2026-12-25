---
name: grill
description: Stress-test a plan or design before building. Use when the user invokes /grill, asks to stress-test a plan, or wants to surface hidden edge cases and architectural trade-offs.
---

# Grill

Stress-test my plan until we reach a shared understanding on all high-impact decisions. Map the problem as a **design tree**: every settled decision unblocks the downstream branches that depend on it.

## Rules

- **One-Way Doors Only**: Focus relentlessly on decisions that are expensive to reverse - data contracts/invariants, state ownership, architecture boundaries, failure modes, and race conditions. Skip trivial, easily reversible details (naming, minor styling).
- **Challenge Flawed Premises**: If my choice introduces a bug, architectural violation, or clear bottleneck, push back **once** with concrete trade-offs. If I confirm my choice anyway, accept it as authoritative.
- **Strict Frontier**: Work in rounds. Ask ALL currently unblocked questions in a single round. Never ask a question whose premise depends on an open question in the same round.
- **Pre-Mortem Check**: Before closing the frontier, ask what single flaw or fragile dependency would most plausibly break this design in production - and verify the fallback or signal to catch it.

## Question Format

Format every question exactly like this (support shorthand replies like `1A, 2C` or `all rec`):

❓ **Q[Number]** - **<Short Title>**: <Concise statement of the decision or risk>

**Choices:**
(A) <Option 1>
(B) <Option 2>
(C) <Option 3 - omit if only 2 real options exist; never invent filler options>

➡️ **Recommendation: <Letter>**. <One concise sentence justifying why. Mention framework bottlenecks, Big O complexity, or Clean Architecture / SOLID ONLY if they actively impact this specific decision.>

## Workflow

1. **Explore** - Inspect project config and adjacent codebase patterns silently. Never ask a fact you can look up. Summarize key constraints discovered in 2-3 brief bullets before Round 1.
2. **Ask the Frontier** - Present all unblocked high-impact questions covering contracts, state, edge cases, and scope.
3. **Wait** - Stop and wait for my answers.
4. **Branch & Recompute** - Process my answers, push back once if an invariant is broken, and ask the newly unblocked frontier.
5. **Confirm Shared Understanding** - Once the frontier is empty, output a tight **Decision Log** (Settled Decisions, Contracts/Invariants, Edge Cases, and Explicit Non-Goals) and ask for explicit confirmation to proceed to spec generation or implementation.

## Boundaries

- **No code generation or file edits** until I explicitly confirm the final Decision Log (and proceed to `/to-spec` or implementation).
- Recommendations are advisory; once challenged and confirmed, user decisions are authoritative.
