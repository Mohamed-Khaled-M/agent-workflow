---
name: init-agents-md
description: Inspect a repository and generate or update a lean, high-signal project-level AGENTS.md tailored to its exact stack, scripts, architecture, and conventions (without duplicating global GEMINI.md or active stack-* skills). Use ONLY when the user invokes /init-agents-md or explicitly asks to create or refresh a project AGENTS.md.
---

# Init Project `AGENTS.md`

Generate or refresh a lean, repo-specific `AGENTS.md` (~60–110 lines max) containing ONLY verified project truths, commands, architectural boundaries, and local overrides that cannot be inferred from global rules.

## Strict Execution Workflow

1. **Targeted Primary-Source Recon (Read-Only)**
   Inspect only high-signal root files and a tiny sample of real code (never scan the whole repo):
   - **Manifest & Tooling:** Project manifest (`package.json`, or language equivalent), lockfile (to confirm exact package manager), `tsconfig.json`, linter/formatter configs, and test runner config.
   - **Framework & Layout:** Framework config file(s) and top-level directory tree (depth 2, skipping `node_modules`, `.git`, vendor, and build/generated directories).
   - **Existing Agent/Doc Rules:** Check for existing `AGENTS.md`, `GEMINI.md`, `CLAUDE.md`, `.cursorrules`, or `docs/adr/`.
   - **Convention Sampling (2–4 Real Files):** Read 1 representative UI/entry file, 1 domain/service/state module, and 1 test file to verify *actual* import aliases, API client wrappers, state patterns, validation library, and naming — never guess from dependencies alone.

2. **Layering & Anti-Bloat Filter**
   - **Zero Global Duplication:** Never repeat general principles already covered by global `GEMINI.md` (DRY, Tidy First, strict typing basics, git safety, communication style).
   - **Zero Generic Framework Tutorials:** Never explain how the detected framework works in general, and never repeat rules already covered by any matching `stack-*` skill active in context. Document ONLY this repository's concrete conventions, wrappers, and local overrides.

3. **Existing-File, Monorepo & Ambiguity Handling**
   - **Scope:** Default to `<repo-root>/AGENTS.md`. If the user specifies a monorepo subfolder (e.g., `/init-agents-md apps/admin`), write `<subfolder>/AGENTS.md` covering only package-local overrides.
   - **Existing `AGENTS.md`:** Audit instead of overwriting blindly — preserve human-written team rules/decisions, flag stale paths or broken scripts, and show a concise proposed diff for approval before editing.
   - **Ambiguity Gate:** If two conflicting patterns coexist (e.g., an active migration) or critical boundaries are unclear, ask at most 2–3 short questions before writing. Otherwise proceed directly for a new `AGENTS.md`.

4. **Write Lean `AGENTS.md`**
   Save directly to disk using the template below. **Omit any section that does not apply** and keep the entire file under ~110 lines:

   - **Project Snapshot (2–3 lines):** What the repo does, detected framework/mode, runtime, and exact package manager.
   - **Verified Commands:** Copy-pasteable commands verified directly in the manifest (`dev`, `typecheck`, `lint`, `test` + single-file test command, `build`). Never invent scripts.
   - **Architecture & Folder Boundaries:** Where domain logic, API/data layer, state, UI, and tests live, plus actual path aliases.
   - **Repo-Specific Conventions:** Concrete patterns observed in real files (API wrapper, validation library, state/styling pattern, naming conventions).
   - **Gotchas & Danger Zones:** Generated/do-not-edit paths, legacy zones, SSR/env caveats, or active migration rules.
   - **Stack Skills & Local Overrides (1–2 lines):** Note any matching `stack-*` skill detected for this repo (if present) and where project rules override it.

5. **Verify & Summarize**
   - Verify every file path, alias, and script cited in `AGENTS.md` exists in the repo.
   - Output ONLY a tight summary in chat (do not dump the full file):
     - **Saved/Updated:** `<relative path>` (`<N>` lines)
     - **Detected Stack & Package Manager:** `<...>`
     - **Key Truths Captured:** 3–5 bullets of the highest-impact repo rules documented
     - **Suggested Human Additions:** 1–2 items only a human knows (e.g., deploy caveats, backend quirks, or team preferences) worth adding manually if relevant

## Boundaries

- **Never hallucinate scripts, paths, or conventions** not verified in primary sources.
- **Never install dependencies** or modify source/config files outside `AGENTS.md`.
- **Never run `git commit` or `git push`.** Leave all git operations to the user.
