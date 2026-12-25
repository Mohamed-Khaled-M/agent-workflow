---
name: refactor
description: Safely refactor an existing component, page, or module using Tidy First? and Clean Code principles with strict behavior preservation (zero functional changes). Use ONLY when the user invokes /refactor or explicitly asks to refactor or tidy existing code.
---

# Refactor (Behavior-Preserving Tidy First)

Improve internal structure, readability, and maintainability of existing code while preserving **100% identical external behavior**. Never mix structural tidying with behavioral changes.

## Strict Execution Workflow

1. **Lock Frozen Surface & Establish Safety Net**
   - Read the target file(s), load project-level `AGENTS.md` and any matching `stack-*` skill, and search for direct callers/consumers.
   - Identify the **Frozen Surface** that MUST remain unchanged: public exports, function/hook/composable signatures, component props/emits/slots/events, return shapes, side-effect ordering, and DOM/accessibility/test hooks (`data-testid`, `aria-*`, `id`, form field names).
   - Run the project's typecheck and existing relevant tests first to confirm a green baseline. If existing tests already fail on untouched code, stop and report instead of refactoring over broken behavior.
   - **Characterization Tests:** If the project has a test runner configured and the target contains non-trivial testable logic with no coverage, write minimal characterization tests first to lock current observable behavior (including existing quirks) and verify they pass before any structural edit. Skip for pure visual/static markup.

2. **Micro Refactor Plan (Gate for Larger Changes)**
   - If the refactor splits code into new files, touches multiple files, or targets a large file (>100 lines), present a concise 3–5 bullet **Refactor Plan** (actual smells present, exact structural moves, confirmation of zero behavior/API changes) and wait for user approval before editing.
   - For small, localized single-file tidying, proceed directly.

3. **Apply Incremental Structure-Only Moves (*Tidy First?*)**
   - **Zero Behavior Changes:** Never alter business rules, edge-case outputs, API payloads, error-handling semantics, or add features. If you discover a real pre-existing bug while reading, **DO NOT fix it silently** — preserve current behavior and log it under `Bugs Spotted (Not Touched)` for a separate `/debug` pass.
   - Apply only high-ROI moves justified by real smells in the target:
     - **Flatten Control Flow & Simplify Dispatch:** Use guard clauses, early returns (max ~2 nesting levels), intent-revealing booleans, typed lookup maps instead of sprawling `if/else` or `switch` chains, and typed parameter objects when 4+ arguments travel together.
     - **Extract Pure Domain Logic:** Move calculations, validation, and data transformations out of UI components/pages into pure TypeScript modules.
     - **Deep Modules Over Shallow Wrappers:** Split only along natural responsibility/knowledge seams (avoid temporal step-1/step-2 splits). Every extracted unit must be *deep* (simple interface hiding real complexity) — never create 1-line pass-through wrappers or single-use abstractions that scatter linear reading flow.
     - **Duplication Beats the Wrong Abstraction:** Consolidate genuinely duplicated business knowledge and drop unused local code, but never merge divergent flows into one helper bloated with boolean flags (`isCompact`, `skipCheck`).
     - **Tighten Internal State & Types:** Collapse tangled internal boolean bags (`isLoading`/`isError`/`hasData`) into clean discriminated unions while keeping the external Frozen Surface unchanged. Never introduce `any`, unsafe `as` casts, or `@ts-ignore`.
   - Run typecheck and targeted tests after each meaningful structural step.

4. **Parity Verification & Scoped `/diff-review`**
   - Run typecheck, linter (if configured), and all relevant tests (existing + characterization) to guarantee 100% parity; inspect only summary lines or failing traces (last ~50 lines via `Select-Object -Last 50` in PowerShell or `tail -n 50` on Unix).
   - Confirm all callers still compile against the Frozen Surface with zero breaking signature changes.
   - Run `/diff-review` scoped strictly to the files touched by this refactor to catch accidental over-abstraction, lifecycle/reactivity regressions, or leftover noise.
   - If the target is a visible UI component/page and browser/screenshot tools are available, inspect rendered parity (desktop/mobile) so layout and styles do not regress.

5. **Concise Refactor Report**
   - **Scope & Frozen Surface:** Target files refactored and public contract confirmed intact.
   - **Structural Improvements:** Concrete moves applied with brief before/after impact.
   - **Verification:** Characterization tests added (if any) and typecheck/lint/test results.
   - **Bugs Spotted (Not Touched):** Pre-existing bugs noticed during reading (or `None`), ready for a separate `/debug` fix.

## Boundaries

- **Structure Only:** Never mix bug fixes, refactors of unrelated modules, or feature additions into this run.
- **Zero Drive-By Edits:** Do not reformat or alter untouched code outside the requested scope.
- **Clean Revert on Failure:** If a structural move breaks tests or types unexpectedly, revert that step before trying another approach — never stack speculative patches.
- **Never run `git commit` or `git push`.** Leave all git operations to the user.
