# Agent Workflow

A disciplined, spec-driven AI coding workflow, skill library, and global ruleset designed to keep AI-assisted engineering predictable, type-safe, and human-reviewable.

Instead of letting coding agents improvise across large diffs, this workflow enforces strict phase gates: stress-test decisions first, lock TypeScript contracts before coding, slice work into single-session vertical tickets, and verify every change with TDD and scoped reviews.

---

## The Engineering Cycle

```text
/grill ──► /to-spec ──► /core-contracts ──► /to-tickets ──► /implement ──► /pr-ready
                                                                │
                                                        ┌───────┴───────┐
                                                        ▼               ▼
                                                      /tdd        /diff-review
```

1. **Stress-test (`/grill`)** — Surface one-way-door decisions, architectural trade-offs, and pre-mortem failure modes before writing a line of code.
2. **Formalize (`/to-spec`)** — Synthesize settled decisions into an engineering spec under `docs/spec/` with explicit invariants, edge cases, and non-goals.
3. **Lock Contracts (`/core-contracts`)** — Write strict TypeScript types, discriminated unions, and boundary schemas on disk and verify with the typechecker before implementation.
4. **Slice Work (`/to-tickets`)** — Break the spec into ordered, single-session vertical slices (`docs/tickets/`) with dependencies and targeted skill/tool suggestions.
5. **Execute One Slice (`/implement`)** — Implement **exactly one** ticket per session using `/tdd` and session-scoped `/diff-review`, enforcing reviewable diffs and stopping cleanly on spec drift (`BLOCKED`).
6. **Final Gate (`/pr-ready`)** — Run a cross-ticket holistic audit, full verification gate (typecheck, lint, tests, build), and generate a clean PR description.

---

## Included Skills

### Core Cycle

| Skill | Purpose |
| --- | --- |
| `grill` | Design-tree interrogation for high-impact decisions and failure modes before planning. |
| `to-spec` | Writes a structured engineering spec directly to `docs/spec/<feature>.md`. |
| `core-contracts` | Generates strict, type-first TS contracts and boundary validation schemas before coding. |
| `to-tickets` | Breaks a spec into dependency-ordered vertical slices (`docs/tickets/<feature>.md`). |
| `implement` | Executes one ticket per session with TDD, diff hygiene, review hotspots, and a hard stop. |
| `tdd` | Autonomous Red → Green loop with strict boundary-value testing and zero unrun pass claims. |
| `diff-review` | Diff-scoped architectural audit with pragmatic fixes and a simplicity bias (named to avoid collisions with external PR-review CLIs like CodeRabbit). |
| `pr-ready` | Cross-ticket audit, full verification gate, and ready-to-copy PR description. |

### Utility & Session Skills

| Skill | Purpose |
| --- | --- |
| `api-intake` | Ingests backend API docs (OpenAPI YAML or legacy HTML/MD) into `docs/api/`, diffs breaking changes, audits gaps, and drafts backend follow-up questions. |
| `init-agents-md` | Inspects a repo and generates or audits a lean, verified project-level `AGENTS.md` without duplicating global rules. |
| `repo-map` | Traces one feature or request flow in an unfamiliar repo using the minimal set of files (read-only). |
| `refactor` | Behavior-preserving Clean Code & *Tidy First?* refactoring with characterization tests and frozen-contract checks. |
| `debug` | Systematic Root Cause Analysis (RCA), failing regression test, and minimal root-cause fix. |
| `handoff` | Compacts session state, decisions, and blockers into a lean handoff doc for a fresh session. |
| `caveman` | Opt-in ultra-terse response mode to cut output noise while preserving technical accuracy. |

### Stack Guardrail Skills (Auto-Loaded On Demand)

| Skill | Purpose |
| --- | --- |
| `stack-vue-nuxt` | Vue 3 & Nuxt 4 SSR/hydration, reactivity, VueUse, and contract guardrails (loaded only in Vue/Nuxt repos). |

### Backend ↔ Frontend API Handoff

* [templates/backend-api-export-prompt.md](templates/backend-api-export-prompt.md) — Shared, model-agnostic export prompt (works identically on Claude, ChatGPT, and Gemini) so backend devs export consistent OpenAPI 3.1 YAML contracts instead of ad-hoc HTML files, feeding directly into `/api-intake` → `/core-contracts`.

---

## Global Rules (`GEMINI.md`) & Project Layering

The workflow separates universal rules from framework and repo specifics so it stays conflict-free across JS/TS stacks:

* **Global Core (`GEMINI.md`):** Always-on engineering principles (*Tidy First?*, strict TypeScript with zero type cheats, framework-agnostic domain logic, universal runtime/SSR/cleanup guardrails, and agent-safety boundaries).
* **Stack Skills (`skills/stack-*`):** Framework-specific guardrails loaded via progressive disclosure only when working in a matching stack (e.g., `stack-vue-nuxt` for Vue/Nuxt — zero token cost or conflict in React, Next.js, or Node projects).
* **Project Rules (`AGENTS.md`):** Optional repo-level rules file in each project for team-specific architecture and conventions (takes precedence over generic defaults).

---

## Installation

### Option 1: Install Skills Only (Recommended)

Compatible with Antigravity, Cursor, Claude Code, and other Agents Skills–compatible tools. This installs the skills without touching your existing global rules file.

```bash
# Install all skills
npx skills add Mohamed-Khaled-M/agent-workflow

# Or install a specific skill
npx skills add Mohamed-Khaled-M/agent-workflow --skill grill

```

### Option 2: Full Setup (Skills + `GEMINI.md` via Symlinks)

Use this if you want to manage both the skills and `GEMINI.md` from a local clone synced with GitHub.

> [!WARNING]
> Both install scripts replace your existing `GEMINI.md` and any matching skill folders with symlinks pointing to this repo (and remove conflicting copies in `~/.gemini/config/skills/` so they cannot shadow the linked skills). Back up your current `GEMINI.md` before running them.

**Linux / macOS / Ubuntu WSL**

```bash
git clone https://github.com/Mohamed-Khaled-M/agent-workflow.git ~/agent-workflow
cd ~/agent-workflow
chmod +x install.sh
./install.sh
```

**Windows (PowerShell — uses symlinks with Admin/Developer Mode, or Junctions + HardLink automatically without Admin)**

```powershell
git clone https://github.com/Mohamed-Khaled-M/agent-workflow.git "$env:USERPROFILE\agent-workflow"
cd "$env:USERPROFILE\agent-workflow"
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

---

## Multi-Environment Sync

Because the repo is symlinked into your agent directories, edits made in either environment appear immediately in `git status`:

1. Commit and push changes from the environment where you edited: `git add . && git commit -m "update: ..." && git push`
2. Pull from your other environment: `git pull` (re-run the install script when adding or renaming a skill folder).