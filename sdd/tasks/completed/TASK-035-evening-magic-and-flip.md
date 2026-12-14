# TASK-035: Add swimmer look-at, sunset fairy lights, drifting clouds, and diving board flip

**Feature**: FEAT-020 (`sdd/specs/evening-magic-and-flip.spec.md`)
**Issue**: #70
**Milestone**: #20 — *Evening Magic & Acrobatic Dive*
**Branch**: `feat/TASK-035-evening-magic-and-flip`

## Acceptance Criteria

- [ ] All 5 poolside swimmers smoothly turn their heads toward the player when within `6.0 m` and return smoothly to their base pose when the player moves away.
- [ ] Sunset fairy lights along the north, east, and west courtyard fence glow warmly at golden hour (`progress > 0.55 → 1.0`) without adding shadow-casting lights.
- [ ] Stylized summer clouds drift smoothly overhead (`cast_shadow = OFF`) and warm toward golden-hour peach-rose.
- [ ] Pressing `Space` / `A` while airborne off the diving board executes a clean 360° forward flip with a brief localized EN/ES prompt.
- [ ] `godot --headless --path . --import` and full 5-encounter `--autotest` pass cleanly with zero warnings or errors.
