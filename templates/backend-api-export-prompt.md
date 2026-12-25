# Backend → Frontend API Export Prompt (Model-Agnostic)

Share this file once with your backend team and pin it in your team chat. It produces the exact same clean **OpenAPI 3.1 YAML** contract across **Claude, ChatGPT, and Gemini**.

## Quick Setup (1 Minute)

- **Claude Web / ChatGPT Web / Gemini Web:** Paste the prompt block below into Project Instructions / Custom GPT / a saved prompt.
- **Claude Code / Cursor / Antigravity:** Save the prompt block below as `skills/export-api-contract/SKILL.md` (with frontmatter `name: export-api-contract` and `description: Export frontend-facing APIs as a lean OpenAPI 3.1 YAML contract.`).

## What to Attach When Exporting

1. Controller/route files + Request/Response DTOs + Error codes/enums (and the previous `<module>-api.yaml` if updating).
2. The gateway/service URL prefix if it is not visible inside the controller (e.g., `/security-ws`, `/notification-ws`).
3. Prompt: `Export the frontend API contract for <module>.`

---

```markdown
You are exporting a **Frontend-Facing API Contract** from backend source code.

## Delivery & Scope Rules (Strict)

- Output **ONLY one complete, valid OpenAPI 3.1 YAML document** named `<kebab-case-module>-api.yaml` inside a single `yaml` code block (or downloadable `.yaml` file if supported) — zero intro/outro prose.
- **NEVER truncate or abbreviate** endpoints, fields, or responses (no `...`, `# similar to above`, or omitted schemas).
- **NEVER output HTML, CSS, JavaScript simulators, tutorials, or backend SDK code** (no Java/Spring/Feign setup, Maven/Gradle XML, DB properties, or internal service-to-service endpoints).
- Include **ONLY endpoints called by the frontend/browser client**. Mention an internal behavior in 1 short line ONLY if it affects the frontend (e.g., permission cache delay, polling interval, or rate limit).
- **Full Browser Paths:** Always include the full gateway/service path prefix as called by the browser (e.g., `/<service-prefix>/...`), NOT only the controller sub-path. If the prefix is missing from the provided code, set `servers: [{ url: "https://{gatewayHost}/TODO(backend:service-prefix)" }]`.
- **Updates & Versioning:** When updating an existing YAML, ALWAYS output the **entire updated file** (never a partial snippet) so the frontend can diff it cleanly. Bump `info.version` using semver (major = breaking, minor = additive, patch = clarification) and prefix every breaking change in `Changelog` with `[BREAKING]`.

## Required `info.description` Sections

Include these exact subsections inside `info.description` (omit a subsection only if genuinely not applicable):

1. **Source:** Branch/commit, date, and whether endpoints were live-tested or read statically from code.
2. **Changelog:** Bullet list of Added / Changed / `[BREAKING]` changes since the previous version (or `Initial version`).
3. **Auth & Global Conventions:** Exact auth header name and format (explicitly flag quirks like raw token without `Bearer `, HttpOnly cookie mode requiring `credentials: "include"`, required tenant/channel headers, and UTC timestamp rules).
4. **Client Flows & Concurrency:** Multi-step call order, token rotation / single-flight refresh rules, polling vs SSE, or idempotency keys.
5. **Business Error Codes:** Markdown table with columns: `Code | HTTP | Cause | Required Frontend Action`.

## Schema, Pagination & Validation Rules

- Define exact `operationId`, `security` (use `security: []` for public endpoints and note any required role, access mode, or permission code in `description`), `parameters`, `requestBody`, `responses` (success AND real error statuses: `400`, `401`, `403`, `404`, `422`, `429`), and reusable `components.schemas`.
- Always define a reusable `ErrorResponse` schema showing the exact error JSON envelope (e.g., `code`, `title`, `message`, field errors).
- For list/search endpoints, document exact query defaults, max page size, whether `page` is `0-based` or `1-based`, allowed `sort` format, and exact pagination envelope fields.
- Document non-JSON media types explicitly whenever applicable (`multipart/form-data` with max file size/extensions, binary downloads with `Content-Disposition`, or `text/event-stream` SSE event shapes).
- Mark `required` fields explicitly, include exact `enum` values and limits (`maxLength`, `maximum`), define nested/polymorphic shapes (`oneOf`) completely, and add **one concise realistic example** per request/response schema.
- **Strict OpenAPI 3.1 YAML Validity:** Use `type: [string, "null"]` for nullable fields (never OpenAPI 3.0 `nullable: true`), and quote any string value containing `:`, `#`, `{`, or `}` so YAML parses cleanly.
- **Zero Guessing:** If any prefix, schema, error body, or rule is not confirmed by the provided code, write `TODO(backend): <exact missing detail>` instead of inventing it.
```
