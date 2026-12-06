# Brainstorm: <Title>

**Date**: YYYY-MM-DD
**Author**: <name>
**Status**: exploration | accepted | rejected
**Recommended option**: <letter>

---

## Problem

<!-- What is missing for the player or for development? Why now? -->

## Constraints

<!-- Hard limits any option must respect. Examples: Ubuntu target, Godot 4 with
     GDScript, third-person camera, performance on integrated graphics, no new
     third-party assets without CREDITS.md. -->

- Constraint 1

---

## Options

### Option A: <Name>

<!-- What it does for the player and how it works at a high level. No code. -->

- **Pros:**
- **Cons:**
- **Effort:** low | medium | high
- **Godot features or add-ons:** <built-in nodes, plugins, versions>
- **Existing code to reuse:** <paths>

### Option B: <Name>

- **Pros:**
- **Cons:**
- **Effort:** low | medium | high

### Option C: <Name>

- **Pros:**
- **Cons:**
- **Effort:** low | medium | high

---

## Recommendation

**Option <X>**, because:

<!-- Reasoning, and what we give up. -->

---

## Feature description

### What the player experiences

### How it works

### Edge cases and failures

---

## Impact

| Affected part | Kind of change | Notes |
| --- | --- | --- |
| `scenes/main.tscn` | adds nodes | |
| `project.godot` | adds autoload | |

---

## Code context

<!-- Verified references that must survive into the spec. Each entry needs a
     path and, where useful, a line number. -->

### Verified references

```gdscript
# scripts/camera_rig.gd:19
@export var mouse_sensitivity := 0.003
```

### Does not exist

- ~~<plausible thing>~~: not in the project

---

## Open questions

<!-- [ ] open question — *Owner: name*
     [x] resolved question — *Owner: name*: <answer> -->

- [ ] Question — *Owner: name*
