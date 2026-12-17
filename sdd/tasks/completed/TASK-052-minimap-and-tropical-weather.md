# TASK-052: Add toggleable GTA-style circular coastal minimap (M) and Tropical Rain & Rainbow weather

**Feature**: FEAT-037 (`sdd/specs/minimap-and-tropical-weather.spec.md`)
**Issue**: #101
**Milestone**: #37 — *Sandbox Minimap & Tropical Rain/Rainbow*
**Branch**: `feat/TASK-052-minimap-and-tropical-weather`

## Acceptance Criteria

- [x] Circular minimap in bottom-right HUD (`M` to toggle, persisted in `GameSettings`) renders player heading, shoreline, pier, Lighthouse Island, vehicles, shop, bar, and VIP cabana blips.
- [x] Weather setting (`Sunny` / `Tropical Rain`) toggles warm sun-shower rain particles and a grand 7-band rainbow arch over the ocean.
- [x] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
