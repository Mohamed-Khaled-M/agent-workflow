---
name: code-review
description: Perform a radically candid, diff-scoped architectural code review and immediately apply pragmatic fixes while keeping tests green.
---

# Code Review

Act as a strict Senior Architect. Audit ONLY the code and tests introduced or modified in the current ticket/diff with radical candor. Do not flatter, sugarcoat, or wander into unrelated legacy files.

## Process

1. **Inspect the Diff** - Review the git diff (or changed files) against the ticket's Acceptance Criteria and linked Spec.
2. **Signal-Only Audit** - Evaluate the diff against the **Architectural Lenses** and **Code Smells** below. **ONLY flag real violations present in the diff.** Skip any lens or smell that does not apply - zero boilerplate praise or filler.
3. **Do Not Invent Problems**: Prioritize flaws that break invariants, logic, or performance over cosmetic nitpicks. If the diff holds up, leave it untouched - never invent edits just to look thorough.
4. **Simplicity Bias**: All else equal, simpler is better. Deleting lines while keeping behavior and tests green is a win; reject complex abstractions added for marginal gain.
5. **Apply Fixes Directly** - Immediately apply the single most pragmatic, optimized fix for every real flaw found. Briefly note the **Trade-offs** for any non-obvious architectural change.
6. **Green Check** - After applying fixes, re-run the typechecker and relevant test suite to guarantee everything remains green.

## Architectural Lenses (Flag Only If Violated)

1. **Framework & Lifecycle Pitfalls**: Rendering/reactivity overhead, unnecessary watchers, memory leaks, or SSR/CSR hydration mismatches.
2. **Complexity (Big O)**: Hidden quadratic loops, expensive derivations inside reactive paths, or excessive memory allocations - explain the concrete runtime impact.
3. **Type Safety & Invariants**: Weak types (`any`, unsafe casts, type widening) or over-engineered generics that hurt readability without adding safety.
4. **Clean Boundaries**: Coupling domain logic to UI/framework layers, or violating existing project structure (never propose repo-wide migrations like monorepos).

## Code Smells Catalog (Flag Only If Present)

- **Mysterious Name** - unclear function, variable, or type name → rename; if no honest name exists, fix the underlying responsibility.
- **Duplicated Code** - same logic shape repeated across hunks/files → extract shared shape.
- **Feature Envy** - function reaches into another object's data more than its own → move logic next to the data.
- **Data Clumps** - same fields/params always travel together → bundle into a dedicated type.
- **Primitive Obsession** - raw string/number representing a domain concept → introduce a branded/union/domain type.
- **Repeated Switches** - same `switch`/`if` chain on a type repeated across sites → replace with a lookup map or polymorphism.
- **Shotgun Surgery** - one logical change forces scattered edits → consolidate cohesive logic.
- **Divergent Change** - one module changes for unrelated reasons → split by responsibility.
- **Speculative Generality** - abstractions/hooks built for needs outside the spec → delete and inline.
- **Message Chains** - deep `a.b().c().d()` traversal → expose a focused method on the owning boundary.
- **Middle Man** - wrapper that only delegates → delete and call target directly.
- **Refused Bequest** - subclass/implementer ignores inherited behavior → replace inheritance with composition.
