---
name: stack-vue-nuxt
description: Vue 3 and Nuxt 4 architecture, reactivity, SSR/hydration, contract, and verification guardrails. Load AUTOMATICALLY whenever working in a repository that uses Vue or Nuxt (e.g., `nuxt.config.*` exists or `vue`/`nuxt` is in `package.json`). Do NOT load in non-Vue projects.
---

# Vue 3 & Nuxt 4 Guardrails

Apply these framework-specific rules alongside global `GEMINI.md` and any project-level `AGENTS.md` whenever working in a Vue 3 or Nuxt 4 codebase. If a project-level `AGENTS.md` specifies a stricter or repo-specific convention, project `AGENTS.md` takes precedence.

## SSR & Hydration Safety

- Guard browser-only APIs (`window`, `document`, `localStorage`, `navigator`) behind `import.meta.client` or client-only lifecycle hooks (`onMounted`).
- Never store per-request/user state in module-level `ref`/`reactive` singletons in Nuxt — use `useState`, Pinia stores, or request-scoped composables to prevent cross-request state leaks.
- Keep SSR-rendered markup deterministic (avoid unguarded `Date.now()`, `Math.random()`, or locale/timezone formatting differences between server and client that cause hydration mismatches).

## Reactivity & Complexity

- Prefer `computed` over `watch` for derived state; avoid `deep: true` watchers unless strictly necessary and bounded.
- Use `shallowRef` / `shallowReactive` (or `markRaw`) for large static datasets, external library instances, or non-reactive objects to avoid deep proxy overhead.
- Flag `O(n²)` loops inside `computed` properties, watchers, or template render paths; pre-index with `Map` or `Set` for `O(1)` lookups.

## Memory & Modern Patterns

- Clean up event listeners, timers, `AbortController`s, and subscriptions in `onUnmounted` (components) or `onScopeDispose` (composables).
- Use `<script setup lang="ts">` with typed `defineProps<T>()` / `defineEmits<T>()` and functional composables.
- Prefer already-installed utilities (e.g., VueUse in `package.json`, Nuxt built-ins like `useFetch` / `useAsyncData` / `useState`) over hand-rolling helpers.

## Contracts & Typechecking

- Apply `readonly` / `ReadonlyArray` to immutable DTOs, configs, and read-only composable outputs — NEVER to mutable form input state bound to `v-model`.
- In Nuxt projects, prefer running `nuxt typecheck` (or the project's configured typecheck script) over raw `tsc` so auto-imports and generated `.nuxt` types are verified accurately.
