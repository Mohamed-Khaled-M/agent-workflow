---
name: handoff
description: Compact the current conversation into a lean handoff document for a fresh agent session. Use ONLY when the user invokes /handoff, asks for a session handoff, or wants to pass context to a fresh agent.
argument-hint: 'What will the next session be used for?'
---

# Handoff

Write a handoff document summarising the current conversation so a fresh agent can continue the work. Save it inside a gitignored project handoff directory (e.g., `.agent/handoffs/`), falling back to the OS temporary directory only when outside a project workspace.

Include a "suggested skills" section in the document, which suggests skills that the agent should invoke.

Do not duplicate content already captured in other artifacts (PRDs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.

## Workflow

1. **Gather context** — Review the full conversation: goal, decisions, blockers, open questions, and what was tried. Check the current diff when available to distinguish edits made in this session from pre-existing uncommitted work, and explicitly mark any facts not verified in this session.
2. **Find artifacts** — Scan the workspace and chat for PRDs, plans, ADRs, issues, branches, commits, and diffs. Note paths/URLs only; do not copy their contents.
3. **Resolve output path** — Save inside a gitignored project folder (e.g., `.agent/handoffs/` — ensure it is in `.gitignore` or `.git/info/exclude`) so the next sandboxed session can read it reliably. Fall back to the OS temp directory (`tempfile.gettempdir()`) ONLY if not inside a project workspace.
4. **Write a lean document** — Use the template below (`handoff-YYYY-MM-DD-HHMM.md`). Keep the entire file concise (~40–50 lines max) and **omit any empty section** completely.
5. **Confirm** — Tell the user the absolute file path. Do not commit the handoff file.

## Document template

```markdown
# Handoff: [short title]

**Created:** [date]
**Next session focus:** [user argument, or "continue current work" if none]

## Goal

[What the user is trying to accomplish]

## Current state

[What is done, in progress, or blocked — conversation-only facts not already in artifacts; distinguish this session's edits from pre-existing uncommitted work and mark any unverified facts]

## Key decisions

- [Decision and rationale]

## Artifacts (read these; do not duplicate)

| Kind | Path or URL |
|------|-------------|
| [PRD / plan / ADR / issue / branch / commit] | [path or URL] |

## Open questions

- [Unresolved items the next agent must answer or confirm]

## Next steps

1. [Ordered, actionable steps tailored to next-session focus]

## Suggested skills

Invoke these at the start of the next session if relevant:

| Skill | Why |
|-------|-----|
| [skill-name] | [one-line reason tied to next steps] |

## Environment notes

[Non-sensitive: branch name, smallest verification command to confirm state (e.g., test/git command), dev server port, tool versions — only if needed to continue]

## Warnings

[Gotchas, failed approaches to avoid, partial migrations, flaky tests]
```

## Suggested skills

Pick skills the **next** agent should load, not every skill used in this session:

- Match skills to the **Next session focus** and **Next steps**.
- Prefer project/global skills (`.agents/skills/`, `~/.gemini/config/skills/`) and known installed skills over generic advice.
- Name skills exactly as in their `name` frontmatter (e.g. `implement`, `core-contracts`, `pr-ready`, `debug`).
- If no skill fits, omit the row — do not invent skill names.

## Redaction

Before saving, strip or replace:

- API keys, tokens, passwords, connection strings with credentials
- Private URLs with embedded secrets
- PII unless essential for the task (prefer roles or IDs over names/emails)

Use placeholders: `[REDACTED]`, `[API_KEY]`, `user@example.com`.

## What to omit

- Full file contents, large diffs, or log dumps — reference paths instead
- Generic framework tutorials the next agent already knows
- Repeated tool-call narration; keep outcomes and blockers only
