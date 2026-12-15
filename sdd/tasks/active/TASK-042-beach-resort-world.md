# TASK-042: Build open Beach Club & Resort world with Sunset Bar, Cabanas, Beach, and Ocean Pier

**Feature**: FEAT-027 (`sdd/specs/beach-resort-world.spec.md`)
**Issue**: #84
**Milestone**: #27 — *Open Beach Club & Resort World*
**Branch**: `feat/TASK-042-beach-resort-world`

## Acceptance Criteria

- [ ] South, West, and East resort gateways open cleanly in the white courtyard fence, with solid colliders on remaining fence runs.
- [ ] `scripts/resort_world.gd` builds the Sunset Terrace Bar, Outdoor Shower, Tropical Cabanas, Palm Boardwalk, Beach Soccer Goal, Golden Sand Beach, Turquoise Ocean, Wooden Sunset Pier, and stylized palm trees with solid layer-1 colliders.
- [ ] Resort boardwalk, bar, cabana, and pier lanterns illuminate smoothly during golden hour and Night Swim via `PoolAtmosphere`.
- [ ] Moving across zones shows localized EN/ES zone names cleanly.
- [ ] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
