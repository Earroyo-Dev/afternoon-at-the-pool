# TASK-044: Add swimmable turquoise ocean, pier dive & ladder, coral seabed, and rideable paddleboard

**Feature**: FEAT-029 (`sdd/specs/ocean-swimming-and-paddleboard.spec.md`)
**Issue**: #88
**Milestone**: #29 — *Swimmable Ocean & Paddleboard*
**Branch**: `feat/TASK-044-ocean-swimming-and-paddleboard`

## Acceptance Criteria

- [x] Ocean water sits at `Water.LEVEL (0.0)` using `water.gdshader` wave shader with a sloped sandy shore entry and sunlit coral reef seabed (`y = -2.45`).
- [x] Players can wade into and out of the ocean from Golden Beach, leap off any side or tip of the Wooden Sunset Pier directly into the ocean, and climb back up via the Pier Ladder (`E` / `X`).
- [x] Rideable Stand-Up Paddleboard (`E` / `X`) glides across the ocean with held wooden paddle, stroke animation, and `Shift` / `LT` sprint.
- [x] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
