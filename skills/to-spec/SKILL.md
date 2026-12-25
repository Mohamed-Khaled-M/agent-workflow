---
name: to-spec
description: Synthesize the current conversation and codebase context into a formal Engineering Spec and immediately write it to docs/spec/ without asking for confirmation or printing it in chat. Use ONLY when the user invokes /to-spec or explicitly asks to formalize a plan into an engineering spec.
---

# To Engineering Spec

Synthesize the agreed-upon plan from the current conversation and codebase context into a formal Engineering Spec and **write it directly to disk immediately**.

## Strict Execution Rules

- **Direct File Write Only**: Invoke your file-writing tool immediately to save the spec. Do NOT ask for permission or confirmation before saving.
- **Zero Chat Duplication**: NEVER print the spec body, draft, or summary in the chat.
- **No Interviewing**: Do NOT ask the user questions. Work strictly from established facts and decisions; record any unverified details under **Assumptions & Open Gaps** inside the file.

## Process

1. **Gap-Only Exploration** — Reuse codebase knowledge already gathered in this conversation. Only inspect the repo for missing facts: existing domain glossary terms, relevant ADRs (Architecture Decision Records), exact existing type definitions, or target file paths.
2. **Identify Testing Seams** — Sketch out the exact seams where the feature will be tested, preferring existing seams over introducing new abstractions.
3. **Write Directly to `docs/spec/`** — Generate the spec using the template below and save it to disk immediately:
   - Create `docs/spec/` if it does not exist.
   - Name the file `<kebab-case-feature-name>.md` (e.g., `docs/spec/organization-onboarding.md`).
   - If the file already exists: if it is an active draft with no completed (`DONE`) tickets built on it yet, ask whether to update it in place or save a new version (e.g., `-v2.md`); if completed tickets already reference it, save a new version (`-v2.md`) instead of overwriting.
   - Do not publish to any external issue tracker.
4. **Final Chat Reply** — Once the file is saved, reply with ONLY this single line:
   `Saved: docs/spec/<filename>.md`
   _(If the **Assumptions & Open Gaps** section is non-empty, add one short line below it flagging that open gaps were logged in the file.)_

<spec-template>

## Problem & Goal

Concise statement of the problem and the concrete technical/user outcome this feature achieves.

## Core Flows & Acceptance Criteria

Numbered, testable behavioral scenarios (happy paths and key state transitions) written so an engineer or test suite can verify completion unambiguously.

## Data Contracts & Invariants

- Critical TypeScript interfaces, API request/response schemas, or state machine transitions.
- Explicit invariants (invalid states that must be made unrepresentable).

## Architecture & Implementation Decisions

- **Settled Decisions**: Key choices made during planning and their rationale.
- **Target Files & Modules**: Specific files/modules to create or modify (no full implementation code — only critical type definitions or signatures if needed).
- **Technical Constraints** _(include ONLY if actively relevant; skip trivial boilerplate)_:
  - **Framework & Lifecycle**: Rendering/reactivity bottlenecks, SSR/CSR boundaries, state ownership, or cleanup risks.
  - **Complexity (Big O)**: Time/space complexity only for non-trivial algorithms or large datasets.
  - **Architecture Boundaries**: Decoupling of domain logic from UI/framework and adherence to project ADRs.

## Edge Cases & Failure Modes

- Network/API failures, race conditions, empty/extreme inputs, and partial states.
- Explicit fail-fast vs. graceful fallback behavior for each.

## Testing Strategy

- **Unit vs. Integration**: Which modules/behaviors get which level of coverage.
- **Testing Seams**: Exact seams to test against (preferring existing ones).

## Explicit Non-Goals

What is strictly out of scope to prevent scope creep and over-engineering.

## Assumptions & Open Gaps

_(Omit if none)_ Any minor assumptions made during synthesis that were not explicitly settled in conversation.

</spec-template>
