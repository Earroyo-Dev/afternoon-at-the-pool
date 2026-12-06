# Feature Specification: <Feature name>

**Feature ID**: FEAT-<NNN>
**Date**: YYYY-MM-DD
**Author**: <name>
**Status**: draft | approved | shipped
**GitHub**: <milestone or parent issue link>
**Verified against**: commit <short SHA>

---

## 1. Player experience

### Problem

<!-- What the player cannot do today, or what gets in their way. -->

### Goals

- Goal 1

### Out of scope

- Thing that will not be done in this feature

---

## 2. Design

### Overview

<!-- High-level description of the solution. -->

### Scene and node structure

```
res://scenes/<scene>.tscn
└── Root (Type) ← script
    ├── Child (Type)
    └── ...
```

### Flow between scenes

```
Title ──Play──▶ Pool ──Esc──▶ Pause ──Resume──▶ Pool
```

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `scripts/main.gd` | modify | |
| `project.godot` | add | autoload, setting, or input action |

### Signals, autoloads, and data

<!-- New signals with their arguments, autoload names and responsibilities,
     files written under user://, and their format. -->

### Input actions

| Action | Default binding | Used by |
| --- | --- | --- |

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: <Name>

- **Files**: `scripts/<file>.gd`, `scenes/<file>.tscn`
- **Responsibility**:
- **Depends on**:

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors.
- <autotest steps or screenshots to add to `tools/autotest.gd`>

### Playtest on Ubuntu

1. Launch with `godot --path .`.
2. ...

### Edge cases

- ...

---

## 5. Acceptance criteria

- [ ] ...
- [ ] The game imports and launches without errors.
- [ ] README updated if launch steps or controls changed.

---

## 6. Codebase Contract

> **Binding.** Implementers must not reference scenes, node paths, scripts,
> functions, signals, input actions, or autoloads that are not listed here
> without checking the code first and updating this section.

### Exists (verified at commit <SHA>)

```gdscript
# scripts/<file>.gd:<line>
<signature>
```

### Scene nodes

```
scenes/main.tscn → <NodePath> (<Type>)
```

### Project settings

```
project.godot → <section>/<key>
```

### Does not exist (do not reference)

- ~~<plausible thing>~~: created by this feature
- ~~<plausible thing>~~: not planned

### To verify during implementation

- <anything that could not be confirmed>

---

## 7. Implementation notes

### Patterns to follow

- ...

### Risks

| Risk | Mitigation |
| --- | --- |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| none | | |

---

## 8. Open questions

- [ ] Question — *Owner: name*

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | YYYY-MM-DD | <name> | First draft |
