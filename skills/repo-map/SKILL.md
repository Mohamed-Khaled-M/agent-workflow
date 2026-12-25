---
name: repo-map
description: Trace one feature or request flow through an unfamiliar repository using the minimal set of files. Use when the user invokes /repo-map or asks where a feature lives, how a flow works, or what could break if they change it.
---

# Repo Map (Minimal Feature Trace)

Find the smallest set of files that explain one feature or execution flow before reading or editing a large repository.

## Workflow

1. **Anchor on One Visible Action**
   - Identify one concrete entry point (UI action, route, API endpoint, command, or event) and its expected outcome.
   - Ask one clarifying question ONLY if the request leaves the target action genuinely ambiguous.

2. **Targeted Search (Skip Noise)**
   - Search for the label, route, handler, API path, or event name.
   - Skip generated files, dependencies (`node_modules`, vendor dirs), lockfiles, build output, and pass-through barrel files (`index.ts`) unless they hide wiring.

3. **Follow Only State-Changing Hops (Budgeted)**
   - Read the matching entry handler and trace ONLY calls that transform data, mutate state, cross a client/server boundary, or trigger side effects.
   - Start with a budget of **~5 files** and enforce a **hard cap of ~8 files** per pass.

4. **Resolve Indirect Boundaries Incrementally**
   - Watch for implicit framework wiring (file-based routing, auto-imports, middleware/guards, event buses, dependency injection, or client-to-server API calls).
   - If the trace hits an unresolved boundary or reaches the ~8-file cap, **stop**, report the verified partial chain, and name the exact 1–2 files needed to close the gap.

## Output (Compact — ~150–250 Words Target)

- **Execution Chain:** Ordered list of `path:line` (or `path#symbol`) hops stating what changes at each step (explicitly mark client/server or async boundaries).
- **State & Contract Ownership:** Where the source-of-truth state, cache, or API/type contract for this flow lives.
- **Test Seam:** One existing test covering this path (or, if none exists, one minimal test input and expected result).
- **First Edit & Blast Radius:** The first file/symbol to modify for a change here, and the adjacent behavior most likely to break.

## Boundaries

- **Read-Only:** Never edit files or run mutating commands.
- **Verify Every Path:** Confirm every cited file path and symbol against the actual checkout; explicitly label any unconfirmed connection (e.g., runtime config or dynamic dispatch).
