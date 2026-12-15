# Feature Specification: Squeaky rubber duck, floating goal hoop, dry footsteps, and splash rings

**Feature ID**: FEAT-023
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #23 — *Pool Toys, Footsteps & Splash Rings*
**Verified against**: commit 7c686f1

---

## 1. Player experience

### Goals

- **Squeaky floating rubber duck.** A cheerful yellow rubber duck floats near the shallow/mid pool; nudging it makes it bob, spin, drift gently, and play a cute procedural `duck_squeak.wav` (emitting `duck_squeaked` so future Journal memories can track it!).
- **Floating beach-ball goal hoop.** A bright red-and-white floating ring goal anchors in the south-east pool; nudging the beach ball into the hoop triggers a celebratory bubble burst, bright ascending `hoop_score.wav` chime, brief localized HUD toast (`"Nice shot! Goals: %d"` / `"¡Buen tiro! Goles: %d"`), and emits `goal_scored`!
- **Dry deck footsteps.** Walking or jogging upright on the sunlit tile deck plays gentle barefoot tile taps (`deck_step.wav`, `Effects` bus) paced to walk vs. jog speed.
- **Expanding foam splash rings.** Plunging into the pool off the diving board or leaping in from the deck spawns concentric expanding white foam rings across the water surface (`SwimmerVfx`).

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `tools/generate_sounds.py` | MODIFY | Add deterministic synthesizers for `duck_squeak.wav`, `hoop_score.wav`, and `deck_step.wav`. |
| `assets/audio/duck_squeak.wav`, `hoop_score.wav`, `deck_step.wav` | NEW | Original synthesized 16-bit mono 44.1 kHz WAV cues. |
| `scripts/rubber_duck.gd` | NEW | Interactive bobbing, spinning, drifting yellow rubber duck with `duck_squeaked` signal and `duck_squeak.wav` audio. |
| `scripts/pool_hoop.gd` | NEW | Floating striped buoy goal ring tracking `BeachBall`, emitting `goal_scored`, playing `hoop_score.wav`, and firing celebratory water droplets. |
| `scripts/poolside_props.gd` | MODIFY | Build `RubberDuck` and `PoolHoop` inside `PoolsideProps`. |
| `scripts/audio/swimmer_audio.gd` | MODIFY | Play soft dry tile footsteps (`deck_step.wav`) while `is_walking_on_deck()` and moving horizontally; stop cleanly on quit. |
| `scripts/swimmer_vfx.gd` | MODIFY | Spawn expanding white foam splash rings on `diving_board_splashed` (and dive/resurface splashes). |
| `scripts/main.gd` & `scripts/locale.gd` | MODIFY | Listen to `PoolHoop.goal_scored` for a brief celebratory localized HUD toast. |
| `LICENSE-ASSETS.md` | MODIFY | Document the three new original generated WAV cues. |
| `tools/autotest.gd` | MODIFY | Test rubber duck squeak, beach-ball hoop scoring, and deck footsteps. |
