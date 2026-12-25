---
name: tdd
description: Implement testable seams using an autonomous, strict Red-Green Test-Driven Development loop. Use when invoked via /tdd, during /implement for testable business logic/hooks/composables/stores/utilities/services, or when explicitly asked for TDD (skip for trivial copy, config, or static markup edits).
---

# Test-Driven Development (Strict Red-Green)

Implement the current ticket's testable behaviors using an autonomous **Red → Green** loop. Execute tests directly via the terminal - do NOT stop to ask the user to run tests manually.

## The Loop (Repeat Per Behavior)

1. **RED - Write One Failing Test**
   - Pick the next untested behavior from the ticket's Acceptance Criteria at the highest clean seam (pure utility, service, store, hook, or composable).
   - Write ONE focused test verifying **behavior**, not internal implementation details.
   - Run that single test file via the terminal and confirm it fails **for the right reason** (assertion failure, not a syntax/import error).

2. **GREEN - Minimal Implementation**
   - Write the _minimal_ production code required to make that test pass. Do not anticipate future tests or add speculative abstractions.
   - Run the test file again and confirm it passes.

3. **Repeat**
   - Continue one behavior at a time until all testable Acceptance Criteria for the current ticket are green.

## Boundaries

- **Never write production logic before its failing test.**
- **One test at a time:** Never dump an entire speculative test suite upfront.
- **No mid-loop refactoring:** Keep this cycle fast and strictly Red → Green. Structural cleanup and architectural auditing belong to the `/diff-review` step once all ticket tests are green.
- **Boundary Discipline**: Cover typical inputs, empty/null inputs, and exact boundary values (e.g., for "at least 50", test 49, 50, and 51) — not just happy paths.
- **No Unrun Pass Claims**: Never report a test as passed unless you actually executed it in the terminal; label any unrun test explicitly as `proposed`.
