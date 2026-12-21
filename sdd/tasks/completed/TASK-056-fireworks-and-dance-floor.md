# TASK-056: Add interactive beach fireworks launcher and Sunset Bar dance floor

**Feature**: FEAT-041 (`sdd/specs/fireworks-and-dance-floor.spec.md`)
**Issue**: #110
**Milestone**: #41 — *Beach Fireworks & Sunset Bar Dance Floor*
**Branch**: `feat/TASK-056-fireworks-and-dance-floor`

## Acceptance Criteria

- [x] Interactive Beach Fireworks Launcher (`(4.2, 0.295, 49.2)`) fires a 5-rocket multicolored fireworks display soaring over the ocean (`fireworks_show` memory + `+2 shells`).
- [x] Illuminated 4×4 color-pulsing Dance Floor beside Sunset Terrace Bar (`(-19.2, 0.34, 2.8)`) lets the player dance (`E` / `X`, `Locomotion.DANCING`, `sunset_dancer` memory + `+2 shells`).
- [x] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
