# TASK-022: Add poolside props, bobbing float, courtyard fence, and summer trees

**Feature**: FEAT-008 — Poolside world and atmosphere
**Spec**: `sdd/specs/poolside-world.spec.md`
**Issue**: #44
**Status**: done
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

- [x] Poolside ladders, loungers, umbrellas, bobbing pool float, white fence, hedges, and trees render cleanly on both `TitleScreen` and `Main` without blocking sunlight or overlapping swimmers/encounters.
- [x] `godot --headless --path . --import` and full 2-encounter `--autotest` pass at ~60 FPS on Intel Iris 540 with zero warnings; screenshots visually inspected.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-14
**Commits**: see PR for `feat/TASK-022-add-poolside-world-props`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with zero errors.
- Graphical title screenshot (`00_title_world.png`) and full 2-encounter `--autotest` (`01_start_surface.png`, `02_goggles_owner_hint.png`, `09_all_treasures_returned.png`) passed at **59 FPS** on Intel Iris Graphics 540 with zero warnings; visually verified sunlit shadows, ladders, loungers, umbrellas, bobbing coral pool float, courtyard fence, and trees with unobstructed swimmer zones.
**Deviations from the spec**: Built the repeated props procedurally in `scripts/poolside_props.gd` attached to `scenes/props/poolside_props.tscn` to share primitive meshes and materials cleanly without bloating `.tscn` size.
