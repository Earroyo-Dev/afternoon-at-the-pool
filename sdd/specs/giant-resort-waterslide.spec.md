# Feature Specification: Giant Spiral Resort Waterslide

**Feature ID**: FEAT-039
**Date**: 2026-12-21
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #39 — *Giant Spiral Resort Waterslide*
**Verified against**: commit 058bc66

---

## 1. Player experience

### Goals

- **Giant Spiral Resort Waterslide (`E` / `X`).** Rising `7.8 m` above Golden Sand Beach (`(-14.5, 0.295, 49.5)`), a vibrant aqua-and-coral spiral waterslide tower features a shaded summit deck, chrome entry ladder, and a smooth `420°` helical water-slicked chute spiraling down toward the Turquoise Ocean.
- **High-Speed Spiral Ride & Splashdown.** Pressing `E` / `X` at the base ladder launches the player along the curved 3D spiral chute (`Locomotion.WATERSLIDE`) in a seated feet-first cheering pose surrounded by rushing water spray, launching off the south chute lip into a crisp parabolic arc and big splash into the Turquoise Ocean!
- **Rewards & Persistence.** First ride awards `+2 Sea Shells` and unlocks `"Waterslide thrill"` (`waterslide_thrill`) in the Pool Journal.

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/resort_waterslide.gd` | NEW | Procedural `7.8 m` spiral waterslide tower, 44-segment curved U-trough helix chute, summit canopy, ladder, animated water spray particles, and `sample_slide_pose(t)` / `get_entry_anchor()` / `get_exit_launch()`. |
| `scripts/swimmer.gd` & `scripts/camera_rig.gd` | MODIFY | Add `Locomotion.WATERSLIDE`, `start_waterslide_ride(slide)`, `is_riding_waterslide()`, curved spline traversal, parabolic ocean splashdown transition into `SWIMMING`, and wide `5.8 m` follow camera. |
| `scripts/resort_world.gd`, `scripts/ui/minimap_hud.gd` | MODIFY | Spawn `ResortWaterslide`, expose `get_waterslide()`, and plot its aqua slide blip on `MinimapHud`. |
| `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Wire prompt, `+2 shells` first-ride toast, `waterslide_thrill` memory, EN/ES strings, and `05b18_waterslide` autotest check. |
