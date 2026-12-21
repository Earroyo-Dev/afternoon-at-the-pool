# Feature Specification: Lighthouse Island Tropical Hang Glider

**Feature ID**: FEAT-040
**Date**: 2026-12-21
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #40 — *Lighthouse Tropical Hang Glider*
**Verified against**: commit 058bc66

---

## 1. Player experience

### Goals

- **Cliffside Hang Glider Launch Ramp (`E` / `X`).** Built onto Lighthouse Island's elevated rocky bluff (`(21.2, 1.52, 105.6)`), a wooden takeoff ramp with a fluttering windsock holds a colorful coral-gold-aqua **Delta-Wing Tropical Hang Glider** overlooking the open sea and resort.
- **Free 3D Sky Gliding Over the Entire World.** Pressing `E` / `X` launches the swimmer skyward on a warm coastal thermal updraft (`y ≈ 11.5 m`) into full player-controlled gliding (`Locomotion.HANG_GLIDING`): steer smoothly with `WASD` / arrows / stick (`11.0–15.5 m/s`), catch breezes with `Space` / `A`, dive faster with `Ctrl` / `C`, bank the delta wing gracefully with trailing wind ribbons, and either splash cleanly into the Turquoise Ocean / Pool or touch down smoothly on Golden Beach or the Resort Lawn (`E` / `X` releases mid-air anytime).
- **Rewards & Persistence.** First takeoff awards `+3 Sea Shells` and unlocks `"Sky glider"` (`sky_glider`) in the Pool Journal.

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/hang_glider.gd` | NEW | Elevated Lighthouse cliffside wooden launch platform, fluttering windsock, resting glider display, and animated flying delta-wing mesh with wingtip wind streamers (`set_flying`, `sync_with_rider`). |
| `scripts/swimmer.gd` & `scripts/camera_rig.gd` | MODIFY | Add `Locomotion.HANG_GLIDING`, `launch_hang_glider(glider)`, `release_hang_glider()`, `is_hang_gliding()`, 3D glide physics with thermal boost, steering/banking, automatic water splashdown or land touchdown, and panoramic `6.6 m` flight camera. |
| `scripts/resort_world.gd`, `scripts/ui/minimap_hud.gd` | MODIFY | Spawn `HangGlider`, expose `get_hang_glider()`, and display its sky-gold marker on `MinimapHud`. |
| `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Wire launch/release prompts, `+3 shells` reward, `sky_glider` memory, EN/ES localization, and `05b19_hang_glider` autotest check. |
