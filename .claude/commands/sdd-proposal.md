# /sdd-proposal — Explore options for an idea

Compare ways to build an idea that is not yet clear, following `sdd/WORKFLOW.md` (Phase 0).

## Usage
```
/sdd-proposal <slug> [-- notes about the idea]
```

## Rules
- Use the template `sdd/templates/brainstorm.md`.
- Write no implementation code.
- Write in English.

## Steps
1. If `<slug>` is missing, ask for it (kebab-case).
2. Read the README, `AGENTS.md`, related specs in `sdd/specs/`, and the code the idea would touch.
3. Describe two or three real options with pros, cons, and effort. Prefer built-in Godot features over add-ons; any third-party asset needs an entry in `CREDITS.md`.
4. Recommend one option and describe the feature from the player's point of view.
5. Record verified code references (path and line) and things that do not exist.
6. Create `sdd/proposals/<slug>.brainstorm.md` with `Status: exploration`.
7. Show the user a summary and the open questions. Do not commit until the user confirms.
8. Next step: `/sdd-spec <slug>`.
