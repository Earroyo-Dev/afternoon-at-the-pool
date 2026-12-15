# TASK-041: Add 3D land jumping, solid collisions, and vault-out from any pool edge

**Feature**: FEAT-026 (`sdd/specs/open-world-locomotion.spec.md`)
**Issue**: #82
**Milestone**: #26 — *Open-World Locomotion & Vault-Out*
**Branch**: `feat/TASK-041-open-world-locomotion`

## Acceptance Criteria

- [ ] `Lawn` in `scenes/pool_environment.tscn` has `use_collision = true` on layer 1.
- [ ] On land, `Swimmer` uses a standing `CapsuleShape3D` collider with `move_and_slide()`, real gravity, and responsive `Space` / `A` jumping.
- [ ] Pressing `Space` / `A` while swimming at the surface right against any pool edge smoothly vaults the swimmer onto the deck.
- [ ] Walking or jumping back over the pool rim splashes cleanly back into `Locomotion.SWIMMING`.
- [ ] `godot --headless --path . --import` and full `--autotest` pass cleanly with zero warnings or errors.
