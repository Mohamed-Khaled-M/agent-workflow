---
name: api-intake
description: Ingest a backend API contract file (OpenAPI YAML/JSON or legacy HTML/Markdown), store and diff it in docs/api/, audit for breaking changes and missing contract details, draft concise follow-up questions for the backend team, and prepare it for /core-contracts. Use ONLY when the user invokes /api-intake or provides a backend API doc/spec to consume.
---

# API Intake (Backend Contract Sync & Audit)

Ingest a backend API document into a single canonical OpenAPI 3.1 YAML file under `docs/api/`, detect breaking changes against the previous version, catch contract gaps before writing frontend code, and hand off cleanly to `/core-contracts` or `/grill`.

## Strict Execution Workflow

1. **Ingest & Normalize into `docs/api/`**
   - Read the backend file provided by the user (OpenAPI `.yaml`/`.json`, or legacy `.html`/`.md`).
   - Target canonical path: `docs/api/<kebab-case-module>-api.yaml` (create `docs/api/` if needed).
   - If the input is already OpenAPI 3.1 YAML, save it directly to `docs/api/<module>-api.yaml`.
   - If the input is legacy HTML, Markdown, or JSON, extract **ONLY frontend-facing endpoints**, schemas, auth/cookie quirks, client flows, and error codes into clean OpenAPI 3.1 YAML — stripping CSS, JS simulators, and backend-only SDK/internal service noise. Preserve every subtle quirk (e.g., raw token without `Bearer`, cookie mode, race windows).

2. **Local Version Diff & Blast Radius**
   - If `docs/api/<module>-api.yaml` already existed before this update, inspect `git diff docs/api/<module>-api.yaml` to isolate exact changes.
   - Classify changes into:
     - **Breaking Changes:** Removed/renamed paths or fields, narrowed types/enums, new required request fields, changed auth headers, or changed error codes.
     - **Additive / Safe Changes:** New endpoints, optional fields, or non-breaking additions.
   - For every breaking change, search the frontend repo for references to the affected endpoints or DTO fields and list the impacted files.

3. **Frontend Contract Audit (High-Signal Gaps Only)**
   Audit the normalized YAML specifically for ambiguities that would block frontend implementation or cause runtime bugs:
   - **Error Shapes:** Is the exact JSON body of `400`/`401`/`403`/`404`/`422` defined, and does every business error code map to a clear UI action?
   - **Type Precision:** Are `required` vs optional vs `nullable` fields, exact enum values, pagination wrapper fields, date/timezone formats, and polymorphic/MFA payloads (`oneOf`) explicitly defined?
   - **Auth & Lifecycle Quirks:** Are header formats (`Bearer` vs raw token), cookie/CORS (`credentials: "include"`), tenant/channel headers, and refresh/concurrency rules unambiguous?
   - **Open Markers:** Collect any `TODO(backend)` markers present or newly discovered.
   - Skip cosmetic OpenAPI nitpicks that do not affect frontend code.

4. **Draft Copy-Paste Follow-Up for Backend (Only If Gaps Exist)**
   - If blocking gaps or unexpected breaking changes were found, output ONE short, copy-pasteable message (3–6 tight numbered bullets) ready to paste directly into the backend team chat (clear enough for a backend dev to answer directly or paste into Claude/ChatGPT).
   - If zero blocking gaps exist, omit this message and mark the contract `READY`.

5. **Concise Intake Report**
   - **Saved:** `docs/api/<module>-api.yaml`
   - **Diff vs Previous:** `Initial` or concise Breaking / Additive summary (+ impacted frontend files if any)
   - **Audit Status:** `READY` or `NEEDS BACKEND CLARIFICATION`
   - **Copy-Paste Message for Backend:** *(include ONLY if gaps exist)*
   - **Next Step:** Resolve backend questions first, or proceed to `/core-contracts` (or `/grill` if new UI/state flows need design).

## Boundaries

- **Contract Intake Only:** Do NOT write TypeScript types, API clients, or UI code during `/api-intake` (leave type/schema generation to `/core-contracts` and implementation to `/implement`).
- **Never Guess Missing Backend Shapes:** Mark any undocumented payload or error shape with `TODO(backend)` in the YAML and include it in the backend follow-up message.
- **Never run `git commit` or `git push`.** Leave all git operations to the user.
