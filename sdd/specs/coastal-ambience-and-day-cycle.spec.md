# Feature Specification: Spatial 3D ocean waves, soaring seagulls, and live continuous day/night cycle

**Feature ID**: FEAT-033
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #33 — *Coastal Ambience, Seagulls & Live Day Cycle*
**Verified against**: commit 3996f48

---

## 1. Player experience

### Goals

- **Spatial 3D Ocean Surf Audio.** As players stroll or ride south toward Golden Beach and the Wooden Sunset Pier, gentle rolling ocean surf (`ocean_waves.wav` synthesized deterministically in `tools/generate_sounds.py`) swells naturally in 3D on the `Ambience` bus and muffles automatically when diving underwater.
- **Soaring Coastal Seagulls & Breeze Calls.** Six articulated white-and-grey coastal seagulls glide in lazy figure-eight & circular thermal paths above the Sunset Pier and Turquoise Ocean with animated wing-beats during daytime and golden hour (settling down peacefully at night), accompanied by occasional soft distant coastal gull calls (`seagull_call.wav`).
- **Live Continuous Day/Night Cycle (`Live Cycle` / `Ciclo vivo`).** Settings → **Time of day** adds **`Live Cycle`** alongside `Auto / Midday / Sunset / Night`, smoothly advancing the sun, sky colors, caustics, courtyard fairy lights, resort lanterns, underwater pool lamps, stars, evening crickets, and garden fireflies through a seamless real-time summer day-and-night loop (~180 seconds per full cycle).

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `tools/generate_sounds.py` | MODIFY | Deterministically synthesize seamless looping `assets/audio/ocean_waves.wav` and `assets/audio/seagull_call.wav`. |
| `scripts/coastal_life.gd` | NEW | Six articulated 3D seagulls soaring smoothly above the pier/ocean + spatial `AudioStreamPlayer3D` shoreline surf emitters and periodic soft daytime gull calls, cleanly stopping streams on `tree_exiting` / `preparing_to_quit`. |
| `scripts/game_settings.gd` & `scripts/pool_atmosphere.gd` | MODIFY | Add `"cycle"` (`"Live Cycle"`) to `SUPPORTED_TIME_OF_DAY` and advance smooth continuous midday → sunset → night → dawn → midday lighting when `GameSettings.time_of_day == "cycle"`. |
| `scripts/resort_world.gd` & `scripts/locale.gd` | MODIFY | Attach `CoastalLife` to `ResortWorld` and add EN/ES localization for `"Live Cycle"` (`"Ciclo vivo"`). |
| `LICENSE-ASSETS.md` & `README.md` | MODIFY | List `ocean_waves.wav` and `seagull_call.wav` among the original synthesized audio cues. |
| `tools/autotest.gd` | MODIFY | Verify `CoastalLife` spatial ocean surf player, soaring seagulls, and smooth `time_of_day = "cycle"` progression with zero audio exit warnings. |
