# Feature Specification: Swimmable ocean, pier dive, coral seabed, and stand-up paddleboard

**Feature ID**: FEAT-029
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #29 — *Swimmable Ocean & Paddleboard*
**Verified against**: commit 3996f48

---

## 1. Player experience

### Goals

- **Swimmable Turquoise Ocean & Coral Seabed.** Walk or jog south down the Golden Sand Beach gently into the turquoise ocean (`y = Water.LEVEL = 0.0`), swim freely at the surface, and dive down (`Ctrl` / `C`) to a sunlit sandy seabed (`y = -2.45`) dotted with colorful coral clusters, sea-kelp fronds, and coastal shells.
- **Pier Leap & Pier Ladder.** Walk or sprint off **any** side or the south tip (`z = 69.5`) of the Wooden Sunset Pier to plunge straight into the ocean with splash rings and water audio—then climb right back onto the pier via a dedicated chrome-and-timber **Pier Ladder** (`x = 2.85, z = 63.5`) or wade/vault back onto the sandy shore (`z <= 52.3`).
- **Rideable Stand-Up Paddleboard (`E` / `X`).** Mount a striped coral-and-cream stand-up paddleboard moored near the beach & pier (`(6.5, 0.06, 54.0)`) either from shallow water or while swimming; cruise across the ocean waves (`5.6 m/s`, `Shift` / `LT` fast paddle `8.2 m/s`) holding a wooden paddle with rhythmic stroke animations, and dismount (`E` / `X`) anywhere in the ocean or by shore.

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/paddleboard.gd` | NEW | Stylized coral-and-cream stand-up paddleboard mesh floating on ocean waves (`sync_with_rider`, `set_ridden`, idle wave bobbing). |
| `scripts/resort_world.gd` | MODIFY | Upgrade `OceanWater` to `Water.LEVEL (0.0)` using `res://shaders/water.gdshader` (`ShaderMaterial`), add sloped sandy shore entry (`z = 48.5 .. 56.8`), solid seabed floor (`y = -2.45`, `z = 51.0 .. 102.0`), coral reef outcrops, chrome/wood Pier Ladder at `(2.85, 0.0, 63.5)`, and `Paddleboard` instance (`get_paddleboard()`, `get_pier_ladder()`). |
| `scripts/swimmer.gd` | MODIFY | Remove the walking shoreline wall so `WALKING` can wade smoothly into ocean `SWIMMING` or leap off any edge of the Sunset Pier into ocean `SWIMMING` (keeping `RIDING_SCOOTER` safely dry on land/pier); expand `WORLD_LIMIT_SOUTH_Z` to `92.0`; allow beach shore exit (`can_exit_ocean_shore` / automatic shallow stand-up); add `Locomotion.RIDING_PADDLEBOARD` (`mount_paddleboard`, `dismount_paddleboard`, held wooden paddle prop, paddling animation) and `ocean_paddled` signal. |
| `scripts/camera_rig.gd` | MODIFY | Pull camera gently back (`5.3 m`) with upright pivot height while `is_riding_paddleboard()`. |
| `scripts/main.gd` & `scripts/locale.gd` | MODIFY | Add localized EN/ES prompts & interactions for Pier Ladder, Ocean Shore climb-out, and Stand-Up Paddleboard, plus `ocean_paddle` Summer Memory. |
| `tools/autotest.gd` | MODIFY | Test jumping off the Sunset Pier into the ocean, diving underwater over the coral seabed, riding the Stand-Up Paddleboard, and climbing the Pier Ladder back up. |
