---
name: to-tickets
description: Break an Engineering Spec or plan into ordered tracer-bullet tickets (vertical slices) with explicit IDs, statuses, and dependencies, and save them to docs/tickets/<feature>.md. Use ONLY when the user invokes /to-tickets or explicitly asks to break a spec or plan into tickets.
---

# To Tickets

Break an Engineering Spec or agreed plan into a set of **tickets** — tracer-bullet vertical slices, each with a unique ID, explicit status, and the ticket IDs that **block** it.

## Process

### 1. Gather Context

Read the relevant Engineering Spec from `docs/spec/` — or work from the current conversation if no spec file exists yet.

- If core contract files already exist on disk for this feature, reference them directly in tickets instead of creating a separate "setup types" ticket.
- If any unresolved `// TODO(contract)` markers remain in the feature's contract files, surface them to the user and resolve them before finalizing the breakdown.

### 2. Gap-Only Codebase Check

Reuse codebase knowledge already gathered in this conversation or the Spec. Only inspect the repo if needed to verify existing patterns, ADRs, or prefactoring opportunities: "Make the change easy, then make the easy change."

### 3. Draft Vertical Slices

Break the work into **tracer-bullet** tickets.

<vertical-slice-rules>
- Each slice cuts a narrow but COMPLETE path through every relevant layer (types/contracts, logic/API, UI, tests) — vertical, NOT a horizontal slice of one layer.
- A completed slice is demoable or verifiable on its own.
- Each slice is sized to fit comfortably in a single fresh context window.
- Any prefactoring ("make the change easy") should be its own first ticket.
</vertical-slice-rules>

Assign sequential IDs (`T-01`, `T-02`, ...) and explicit **blocking edges** using IDs. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** Sequence them as **expand–contract**:

1. Expand: add the new form beside the old so nothing breaks.
2. Migrate: update call sites in batches, each batch its own ticket blocked by the expand.
3. Contract: delete the old form once no caller remains.

- **Targeted Skill/Plugin/MCP Matching**: Inspect ONLY the active skills, configured plugins, and connected MCP tools already visible in your current agent context (plus any project-local skill folders) — never scan outside the workspace, and skip unconfigured plugins (e.g., `Setup required`). Suggest all specialized skills, plugins, or MCP tools that add concrete, non-overlapping value to this specific ticket (e.g., stack/framework skills like `/stack-vue-nuxt` or installed library skills, security/quality plugins like `sonarqube`/`securecoder`, or `Chrome DevTools` for UI checks). Never stack redundant/overlapping skills (pick the single most relevant one), and exclude default cycle or meta/admin skills (e.g., `/tdd`, `/diff-review`, `/implement`, `/pr-ready`, `/grill`, `/to-spec`, `/to-tickets`, `/find-skills`, `/swarm*`). If no specialized tool is needed, set to `None`.

### 4. Quick Breakdown Check

Present the proposed breakdown as a concise numbered table or list in the chat:

- **ID & Title**
- **Blocked by**: Ticket IDs or `None`
- **Delivers**: One-line summary of the end-to-end behavior

Ask briefly if the granularity, ordering, or blocking edges need adjustment. Iterate until approved.

### 5. Write Directly to `docs/tickets/`

Once approved, immediately save the file without asking again:

- Create `docs/tickets/` if it does not exist.
- Name the file `<kebab-case-feature-name>.md` matching the spec filename (e.g., `docs/tickets/organization-onboarding.md`).
- If the file already exists and has no `DONE` tickets yet, ask whether to update it in place or save a new version (`-v2.md`); if any ticket is already `DONE`, append `-v2.md` instead of overwriting.
- Write tickets in dependency order (blockers first) using the exact template below.
- After saving, reply ONLY with `Saved: docs/tickets/<filename>.md`.

<tickets-file-template>

# Tickets: <Feature Name>

- **Source Spec:** `docs/spec/<feature-name>.md`
- **Execution Rule:** Implement **ONE ticket per session/run**. Pick the next unblocked `TODO` ticket, mark it `IN_PROGRESS`, complete and verify all acceptance criteria, mark it `DONE` (checking off `[x]`), then **STOP**.

---

## T-01: <Ticket Title>

- **Status:** `TODO`
- **Blocked by:** `None`
- **Spec Ref:** <Relevant sections/flows/contracts from the Source Spec>
- **Target Files:** <Specific files/modules to create or modify — no implementation code>
- **Suggested Skills/Tools:** `<comma-separated list of relevant active skills/plugins/MCP tools, or None>`

**What to build:**
The end-to-end behavior this slice makes work, from the user or caller's perspective.

**Acceptance Criteria:**

- [ ] Criterion 1 (verifiable behavior or test)
- [ ] Criterion 2

</tickets-file-template>
