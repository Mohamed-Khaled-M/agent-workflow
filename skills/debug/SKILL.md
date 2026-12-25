---
name: debug
description: Diagnose and fix bugs using systematic Root Cause Analysis (RCA), a failing regression test, a minimal root-cause fix, and a scoped diff review. Use when the user invokes /debug or asks to investigate and fix a bug.
---

# Debug (Root Cause & Regression Fix)

Fix bugs by finding and eliminating the **root cause** — never patch symptoms or apply band-aid workarounds.

## Strict Execution Workflow

1. **Gather Evidence & Trace**
   - Inspect the error message, stack trace, logs, or reproduction steps provided by the user.
   - Trace the exact execution path through the codebase (including reactive state derivations, async race conditions, lifecycle hooks, or SSR/CSR boundaries where relevant).
   - When the root cause is not immediately obvious, list at least two plausible hypotheses and pick a single discriminating check that produces different results for each before editing code.
   - Identify the exact **Root Cause** — why the bug happens, not just where it throws.
   - *Unreproducible Stop Rule:* If you cannot reproduce the failure or trace where the value diverges, state exactly where the evidence stops and ask for the single missing input before recommending a patch.
   - *Escalation Rule:* If fixing the root cause requires breaking a public contract, changing an API schema, or touching high-blast-radius architecture, **STOP**, state the Root Cause and options, and wait for user approval before editing code. Otherwise, proceed directly.

2. **Reproduce with a Failing Regression Test**
   - Write ONE focused test at the cleanest seam that reproduces the exact bug.
   - Run the test via the terminal and confirm it **fails for the exact reported reason**.
   - *(Exception: If the bug cannot be meaningfully unit/integration tested — e.g., pure CSS layout or browser-only timing — state why briefly and define a concrete manual verification step.)*

3. **Apply Minimal Root-Cause Fix**
   - Implement the smallest, cleanest fix that resolves the root cause without speculative refactoring or touching unrelated files.
   - Re-run the regression test AND at least one nearby/adjacent test case to confirm the fix passes without breaking neighboring behavior.

4. **Scoped Review & Verification**
   - Run `/diff-review` scoped strictly to the files changed by this fix.
   - Run the project's typechecker and all related test files to guarantee zero regressions.

5. **Concise Fix Report**
   Output a short summary:
   - **Root Cause:** 1–2 sentences explaining the exact underlying flaw
   - **Fix:** What changed and why
   - **Regression Test:** Test file path and verified pass status
   - **Verification:** Typecheck and test suite results

## Boundaries

- **Zero Band-Aid Fixes:** Never silence errors with empty `catch` blocks, arbitrary `setTimeout` delays, `@ts-ignore`, or `as any` casts to mask the real problem.
- **No Unrelated Edits:** Do not refactor surrounding legacy code outside the bug's blast radius.
- **Never run `git commit` or `git push`.** Leave all git operations to the user.
- **Clean Hypothesis Retries:** If a fix attempt fails to resolve the regression test, revert that attempt before trying a new hypothesis — never stack speculative patches.
- **Evidence & Verification Hygiene:** Inspect only relevant stack traces or the last ~50 lines of logs (e.g., `Select-Object -Last 50` in PowerShell or `tail -n 50` on Unix) instead of dumping verbose output. Never report a regression test as passed without actually running it; for browser/CSS bugs, verify via browser/DevTools tools if available before falling back to manual checks.