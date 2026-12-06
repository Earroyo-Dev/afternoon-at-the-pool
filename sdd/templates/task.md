# TASK-<NNN>: <Title>

**Feature**: FEAT-<NNN> — <feature title>
**Spec**: `sdd/specs/<feature-slug>.spec.md`
**Issue**: #<N>
**Status**: pending | in-progress | done
**Priority**: high | medium | low
**Effort**: S (< 2h) | M (2–4h) | L (4–8h)
**Depends-on**: TASK-<X> *(or "none")*
**Assigned-to**: emmanuel | claude-code | codex | unassigned

---

## Context

<!-- Why this task exists and which spec section it implements. -->

---

## Scope

- Implement ...
- Add ...

**Out of scope:**

- Thing A (belongs to TASK-???)

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/<file>.gd` | CREATE | |
| `scenes/<file>.tscn` | MODIFY | |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists

```gdscript
# scripts/<file>.gd:<line>
<signature>
```

### Does not exist (do not reference)

- ~~<plausible thing>~~

---

## Implementation notes

<!-- Technical guidance, patterns to copy, pitfalls. -->

---

## Acceptance criteria

<!-- Player-facing criteria copied from the issue, then technical checks. -->

- [ ] ...
- [ ] `godot --headless --path . --import` finishes without errors.
- [ ] Playtest below passes.

---

## Playtest on Ubuntu

1. Launch with `godot --path .`.
2. ...

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-<NNN>-<slug>` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #<N>`.

---

## Completion note

*(Fill in when finished.)*

**Completed by**:
**Date**: YYYY-MM-DD
**Commits**:
**Playtest results**: what was tried and what was observed
**Deviations from the spec**: none | <describe>
