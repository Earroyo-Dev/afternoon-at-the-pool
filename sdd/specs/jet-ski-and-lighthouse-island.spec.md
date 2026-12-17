# Feature Specification: Rideable Jet Ski, floating wave ramps, and offshore Lighthouse Island

**Feature ID**: FEAT-034
**Date**: 2026-12-17
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #34 — *Jet Ski, Wave Ramps & Lighthouse Island*
**Verified against**: commit 769dadb

---

## 1. Player experience

### Goals

- **High-Speed Rideable Jet Ski (`E` / `X`).** Moored off the east side of the Wooden Sunset Pier (`(5.2, 0.08, 66.8)`), players mount a turquoise-and-gold watercraft that rockets across the ocean (`13.5 m/s`, `Shift` / `LT` turbo `17.2 m/s`) leaving a frothy white rooster-tail foam wake (`CPUParticles3D`), hopping waves (`Space` / `A`), and launching airborne off **two floating ocean wave ramps**!
- **Offshore Lighthouse Island & Bioluminescent Sea Cave.** South-southeast across the open sea (`(18.0, 0.0, 108.0)`), a rocky tropical cove island rises with:
  - A sloped golden-sand landing beach (`z = 96.5 .. 103.5`) where players can dismount watercraft or wade ashore on foot.
  - A classic **red-and-white striped Lighthouse** (`8.8 m` tall) with a rotating golden evening/night beacon beam and a scenic lookout bench overlooking the entire resort.
  - A **Bioluminescent Sea Cave** carved beneath the western rock arch (`(11.5, -1.65, 108.5)`) illuminated by glowing cyan-and-violet crystals and holding a **Sunken Captain's Treasure Chest** (`+12 Sea Shells` + `"Lighthouse explorer"` memory).

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/jet_ski.gd` | NEW | Stylized watercraft mesh, handlebars, stern rooster-tail spray particles, and rider transform sync (`sync_with_rider`, `set_ridden`). |
| `scripts/lighthouse_island.gd` | NEW | Sloped island beach & bluff colliders, red-and-white lighthouse + rotating evening beacon, lookout bench, 2 floating ocean wave ramps, and bioluminescent sea cave + interactive treasure chest (`open_treasure_chest`). |
| `scenes/pool_environment.tscn` | MODIFY | Expand `Lawn/OceanOpening` south (`z = 118, size.z = 136`) so `Lawn/Ground` stays clear of the expanded open sea. |
| `scripts/resort_world.gd` | MODIFY | Expand `OceanWater` and `Seabed` south to `z = 148`, spawn `JetSki` and `LighthouseIsland`, register the lighthouse bench, and return `"Lighthouse Island"` in `get_zone_for_position`. |
| `scripts/swimmer.gd` & `scripts/camera_rig.gd` | MODIFY | Expand `WORLD_LIMIT_SOUTH_Z` to `136.0` and `WORLD_LIMIT_X` to `58.0`; allow wading onto/off Lighthouse Island beach; add `Locomotion.RIDING_JET_SKI` (`mount_jet_ski`, `dismount_jet_ski`, wave hops & automatic ramp launches, wider `6.1 m` camera). |
| `scripts/save_game.gd`, `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Persist `cave_chest_opened`, wire Jet Ski & Sea Cave chest prompts/rewards, add `lighthouse_explorer` & `wave_jumper` memories, localize EN/ES strings, and verify in `--autotest`. |
