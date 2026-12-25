---
name: pr-ready
description: Run a holistic cross-ticket audit, full verification gate (typecheck, lint, tests, build), and generate a clean PR description after all feature tickets are complete. Use ONLY when the user invokes /pr-ready or explicitly asks to verify PR readiness.
---

# PR Ready (Final Feature Gate)

Perform a holistic final audit of the entire completed feature before the user commits/pushes and opens a Pull Request.

## Strict Execution Workflow

1. **Ticket & Scope Check**
   - If a `docs/tickets/<feature>*.md` file exists for this branch (use the latest active version if versioned), verify that every ticket is marked `DONE`. If any ticket is still `TODO`, `IN_PROGRESS`, or `BLOCKED`, flag it immediately and ask whether to proceed or stop.
   - Detect the repository's default base branch (e.g., via `git symbolic-ref refs/remotes/origin/HEAD`, falling back to `main` or `develop`, or asking if ambiguous), check `git status`, and inspect the **entire feature diff** against that base branch (capturing committed changes, uncommitted changes, and untracked files).

2. **Cross-Ticket Holistic Audit**
   Scan the full diff specifically for issues that isolated per-ticket reviews miss:
   - **Cross-Ticket Duplication:** Similar helpers, types, or logic written independently across different tickets → consolidate cleanly.
   - **Leftover Artifacts:** Stray `console.log`, debug comments, unused imports/exports/types, dead code, or temporary files.
   - **Secrets & Safety Check:** Hardcoded API keys/tokens/credentials, accidentally staged `.env` files, or leftover temporary debug/feature flags.
   - **Spec Alignment:** Verify no `Explicit Non-Goals` leaked in and all core `Data Contracts` stay consistent across modules.
   - **Integration Boundaries:** Check for hidden lifecycle/reactivity leaks, SSR/CSR mismatches, or loose types where slices connect.
   - Apply only safe, localized cleanup fixes directly. If a major architectural refactor is needed, **DO NOT apply it silently** - flag it to the user.

3. **Full Verification Gate**
   Run all applicable project verification scripts from `package.json` via the terminal:
   - Typecheck
   - Linter
   - Full test suite (not just single files)
   - Production build (if fast/applicable)
   - If anything fails, fix the issue (or report it if it requires a design decision) and re-run until 100% green. Never declare PR-ready with a failing check.
   - Keep command output concise: capture full output only on failure, and inspect failing traces rather than dumping full passing logs into context.

4. **Output Final Report & PR Description**
   Output a concise readiness verdict followed by a ready-to-copy PR description:
   - **Status:** `READY` or `BLOCKED`
   - **Cleanup Applied:** Brief list of cross-ticket cleanups (or `None`)
   - **Verification Results:** Exact pass/fail status for typecheck, lint, tests, and build
   - **PR Description (Markdown code block):**
     - **Summary:** 2-3 lines on what changed and why
     - **Key Changes:** Bullet list of main modules/behaviors
     - **Trade-offs / Notes:** Any non-obvious decisions (omit if none)
     - **Verification:** Commands run and confirmed passing

## Boundaries

- **Never run `git commit`, `git push`, or `gh pr create`.** Leave all git publishing actions to the user.
- **No feature creep:** Do not add new functionality or refactor unrelated legacy files outside this feature's diff.