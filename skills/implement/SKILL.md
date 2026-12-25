---
name: implement
description: Implement exactly ONE ticket from a docs/tickets/ file using TDD and session-scoped diff review, enforce human-reviewable diffs, handle spec drift by blocking cleanly, update status to DONE, and stop immediately. Use ONLY when the user invokes /implement or explicitly asks to implement a ticket.
---

# Implement (Single-Ticket Execution)

Execute **EXACTLY ONE** ticket per run, then stop. Never chain multiple tickets in a single run unless explicitly instructed with multiple ticket IDs.

## Strict Execution Workflow

1. **Select Target Ticket**
   - If the user specified a Ticket ID (e.g., `T-02`), select that ticket.
   - If a ticket is already marked `IN_PROGRESS` (e.g., from an interrupted session), stop and ask whether to resume it or pick the next `TODO` ticket.
   - Otherwise, open the relevant `docs/tickets/<feature>.md` file and pick the **first unblocked `TODO` ticket** (all IDs in `Blocked by` are `DONE`, or `None`). Skip `DONE` and `BLOCKED` tickets.
   - If no unblocked `TODO` tickets remain, report the current status and stop.

2. **Load Context & Lock State**
   - Read the ticket's requirements, Acceptance Criteria, Target Files, and ONLY the referenced sections of its linked `Source Spec`.
   - Immediately update the ticket's status in the tickets file from `TODO` to `IN_PROGRESS`.
   - If the ticket specifies `Suggested Skills/Tools` (other than `None`), load or invoke those skills, plugins, or MCP tools at the relevant step of implementation or verification.

3. **Implement the Vertical Slice**
   - Use the `/tdd` skill for all testable seams (business logic, hooks/composables, stores, utilities, services, API contracts).
   - Implement thin UI/wiring code directly where TDD does not apply, keeping it strictly aligned with the Spec's Data Contracts and Edge Cases.
   - **Human-Reviewability & Diff Hygiene:**
     - **Boring, linear code:** Prefer explicit, readable logic over clever one-liners, nested ternaries, or speculative abstractions.
     - **Flat control flow:** Use guard clauses and early returns; avoid nesting deeper than 2 levels.
     - **Small, intent-revealing units:** Extract complex boolean conditions into named variables and keep business-logic functions focused (~30 lines max where practical).
     - **Zero drive-by edits:** Do not reformat, reorder imports, or refactor untouched code outside this ticket's exact scope. Keep the diff minimal and noise-free.
     - **Comments explain "why", never "what":** Only add brief comments for non-obvious business rules, invariants, or edge-case workarounds.
   - Run typechecking and targeted single test files regularly as you build. If existing tests already fail on untouched code before your edits, stop and report the broken baseline rather than fixing unrelated failures.
   - **Spec Drift Stop Rule:** If you hit a contradiction between the Spec/Ticket and actual codebase/API reality (e.g., mismatched backend contract, framework constraint, missing dependency), **DO NOT hack around it silently**. Immediately change the ticket status to `BLOCKED`, document the exact conflict in a short note under the ticket, report it to the user, and **STOP**.

4. **Verify & Session-Scoped Review**
   - Run the project's typechecker and all relevant tests to confirm everything passes.
   - Invoke the `/diff-review` skill scoped **strictly to the files and hunks modified during THIS ticket run** - explicitly ignore any pre-existing uncommitted changes from earlier tickets in the working tree.
   - Apply pragmatic must-fix refactors and re-run typecheck + tests to guarantee everything remains green.
   - If this ticket modifies visible UI and browser/screenshot tools are available, inspect the rendered result across desktop and mobile viewports before closing the ticket.
   - When running typecheck or tests, inspect only summary lines or failing traces (e.g., the last ~50 lines via `Select-Object -Last 50` in PowerShell or `tail -n 50` on Unix) - never flood context with verbose passing output.

5. **Close Ticket & HARD STOP**
   - In `docs/tickets/<feature>.md`, check off `[x]` every verified Acceptance Criterion and change the ticket's status from `IN_PROGRESS` to `DONE`.
   - Output a tight completion summary:
     - **Completed:** `<Ticket ID>: <Title>`
     - **Files Touched:** `<list>`
     - **Review Hotspots (Where to Look First):** 2-4 bullets pointing to the highest-risk lines/functions - state mutations, reactive effects/watchers, async flows, permission checks, or non-obvious edge cases - so a human can audit the architecture in minutes.
     - **Verification:** Typecheck & test results
     - **Review Notes:** Key fixes applied (or `Clean`)
     - **Next Unblocked Ticket:** `<Next ID>` (or `All tickets complete`)
   - **HARD STOP.** Do NOT start, plan, or edit files for the next ticket. Wait for the user's next command.

## Boundaries

- **Never run `git commit`, `git push`, or destructive git commands.** Leave all git operations to the user.
- **Do not touch or revert uncommitted changes** from previously completed tickets unless strictly required by the current ticket's scope.
- **Core Contracts are Source of Truth:** Never weaken existing contract types (e.g., adding `?`, `| any`, or `as` casts) just to silence the compiler. If reality contradicts a contract, trigger the Spec Drift Stop Rule (`BLOCKED`).
- **Scope Bloat Guardrail:** Minor supporting edits (e.g., barrel exports, test files, or i18n keys) are fine, but if implementing this ticket requires modifying unrelated modules/layers or significantly expanding beyond `Target Files`, stop and report the scope expansion before proceeding.
