---
name: core-contracts
description: Generate clean, strict, idiomatic TypeScript core contracts (and boundary validation schemas if a validation library is installed) from an Engineering Spec before ticket breakdown or implementation. Use ONLY when the user invokes /core-contracts or explicitly asks to generate contract files.
---

# Core Contracts (Type-First Foundation)

Translate the Engineering Spec's data contracts, invariants, and public boundaries into clean, strict TypeScript contract files on disk **before** ticket breakdown or feature implementation begins.

## Strict Execution Rules

- **Direct File Write Only:** Write the contract `.ts` files directly to disk without asking for permission or dumping full file contents in the chat.
- **Contracts Only — Zero Implementation:** Write ONLY types, interfaces, public function/hook/composable/store/service signatures, and boundary validation schemas. Never write runtime business logic, API fetch calls, or UI code.
- **Auto-Detect Validation Library:** Inspect `package.json` for an installed schema validation library (e.g., `yup`, `zod`, `valibot`).
  - **If installed:** Use it ONLY at untrusted external boundaries that require runtime validation (e.g., form inputs, external API payloads specified in the Spec). Derive TypeScript types directly from the schemas (e.g., `InferType<typeof schema>` in Yup, `z.infer<typeof schema>` in Zod) to maintain a single source of truth. Keep internal domain models, state machines, and signatures as pure TypeScript types.
  - **If none installed:** Write pure TypeScript types only. **Never install new packages.**

## Type Design Principles

- **Real Safety, Never Compiler-Silencing:**
  - Strictly forbid `any`, `Record<string, any>`, unsafe `as` casts, `@ts-ignore`, or lazy `Partial<T>` that hides required fields.
  - Make invalid states unrepresentable: use **Discriminated Unions** for mutually exclusive states (e.g., `status: 'idle' | 'loading' | 'success' | 'error'`) instead of loose boolean bags.
  - Use **Branded Types** ONLY when mixing two same-primitive IDs (e.g., `UserId` vs. `OrganizationId`) is a real risk in this feature.
- **Anti-Over-Engineering (Zero Type Gymnastics):**
  - Prioritize clarity and readability over cleverness.
  - Avoid deeply nested conditional types, recursive mapped types, or speculative Generics not actively required by the Spec.
  - Prefer flat, self-documenting `type` and `interface` definitions tailored strictly to the feature's actual needs.
- **Boundary & State Contract Discipline:**
  - Model function, hook/composable, store, and service signatures as pure `type` or `interface` contracts only — never create `.d.ts` ambient files or runtime `throw new Error()` stubs.
  - Keep API Request/Response DTOs strictly separated from UI Form State, and never store derived values in state contracts.
  - Apply `readonly` / `ReadonlyArray` to immutable DTOs, configs, and read-only outputs — NEVER to mutable form input states bound to UI controls.
  - Avoid lazy optional fields (`?`) for conditionally required/forbidden properties; model them with Discriminated Unions (using `never` if needed).

## Workflow

1. **Read Spec & Conventions**
   - Read the relevant `docs/spec/<feature>.md` (focusing on **Data Contracts & Invariants**, **Core Flows**, **Edge Cases**, and **Target Files**).
   - Inspect `package.json` (for validation library detection) and adjacent feature folders to match the project's exact directory structure, file naming, and export conventions.

2. **Write Contract Files**
   - Create or update the contract files directly on disk following the project's existing layout.
   - If the Spec leaves a critical type shape genuinely ambiguous, do NOT guess silently — add a brief `// TODO(contract): <question>` comment and flag it in the final summary.

3. **Compiler Verification**
   - Run the project's typecheck script from `package.json` (preferring the framework's typecheck command when configured, e.g., `nuxt typecheck`, `next typegen`, or `tsc --noEmit`) to confirm all new contracts compile cleanly with zero errors. Fix errors in the new contract files only — never modify unrelated files.

4. **Concise Summary Output**
   Output ONLY a tight summary in chat:
   - **Files Created/Updated:** `<relative paths>`
   - **Validation Strategy:** `<e.g., Yup schemas at form/API boundaries + Pure TS domain types>` or `<Pure TS types only>`
   - **Typecheck:** `Passed`
   - **Open Contract Flags:** `<list any TODO(contract) flags, or None>`

## Boundaries

- **Never run `git commit` or `git push`.**
- **Never install dependencies** or modify `package.json`.