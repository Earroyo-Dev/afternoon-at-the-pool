# TASK-022: Add poolside props, bobbing float, courtyard fence, and summer trees

**Feature**: FEAT-008 — Poolside world and atmosphere
**Spec**: `sdd/specs/poolside-world.spec.md`
**Issue**: #44
**Status**: in-progress
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements `FEAT-008` (`sdd/specs/poolside-world.spec.md`), transforming the bare lawn and deck into a warm, sunlit neighborhood pool backyard shared by `TitleScreen` and `Main`.

---

## Scope

- Create `scripts/pool_float.gd` for calm surface bobbing/tilting synced to `Water.LEVEL`.
- Create `scenes/props/poolside_props.tscn` with lightweight primitive meshes & shared `StandardMaterial3D` resources: 2 metal pool ladders, 4 loungers with colorful towels, 3 angled beach umbrellas, bobbing `PoolFloat`, warm white courtyard fence, layered hedges, and stylized summer trees.
- Instance `PoolsideProps` inside `scenes/pool_environment.tscn`.
- Verify `godot --headless --path . --import`, graphical title screenshot, and full 2-encounter `--autotest` at ~60 FPS on Intel Iris 540.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/pool_float.gd` | CREATE | Gentle bob/rock animation on `Water.LEVEL`. |
| `scenes/props/poolside_props.tscn` | CREATE | Sunlit poolside props, fence, hedges, and trees. |
| `scenes/pool_environment.tscn` | MODIFY | Instance `PoolsideProps`. |

---

## Acceptance criteria

- [ ] Poolside ladders, loungers, umbrellas, bobbing pool float, white fence, hedges, and trees render cleanly on both `TitleScreen` and `Main` without blocking sunlight or overlapping swimmers/encounters.
- [ ] `godot --headless --path . --import` and full 2-encounter `--autotest` pass at ~60 FPS on Intel Iris 540 with zero warnings; screenshots visually inspected.

---

## Completion note

*(Fill in when finished.)*

**Completed by**:
**Date**: YYYY-MM-DD
**Commits**:
**Playtest results**:
**Deviations from the spec**:
