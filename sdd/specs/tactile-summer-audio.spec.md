# Feature Specification: Tactile summer audio cues

**Feature ID**: FEAT-021
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #21 — *Tactile Summer Audio*
**Verified against**: commit 5fbcc6d

---

## 1. Player experience

### Goals

- **Diving board spring thrum.** Launching off the diving board plays an original warm springy board *boing/thrum* (`assets/audio/board_spring.wav`) routed through the `Effects` bus.
- **Inflatable pool toy bounce.** Bumping into the floating beach ball or orange pool ring plays a soft, hollow vinyl *plop* (`assets/audio/toy_bounce.wav`, `Effects` bus) with a brief cooldown and distinct pitch range per toy.
- **Golden-hour evening crickets.** As `PoolAtmosphere` progresses into golden hour (`progress > 0.55 → 1.0`), a seamless twilight cricket chorus (`assets/audio/evening_crickets.wav`, `Ambience` bus) fades gently into the above-water ambience, ducks underwater and when paused, and stops cleanly on quit.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `tools/generate_sounds.py` | MODIFY | Add deterministic synthesizers for `board_spring.wav`, `toy_bounce.wav`, and looping `evening_crickets.wav` alongside existing cues. |
| `assets/audio/board_spring.wav` | NEW | Generated 16-bit mono 44.1 kHz WAV. |
| `assets/audio/toy_bounce.wav` | NEW | Generated 16-bit mono 44.1 kHz WAV. |
| `assets/audio/evening_crickets.wav` | NEW | Generated seamless 4.0 s looping 16-bit mono 44.1 kHz WAV (imported with `edit/loop_mode=1`). |
| `scripts/swimmer.gd` | MODIFY | Emit `diving_board_launched` when transitioning from `BoardPhase.CROUCH` to `BoardPhase.AIRBORNE`. |
| `scripts/audio/swimmer_audio.gd` | MODIFY | Play `board_spring.wav` on `diving_board_launched`, emit `cue_played(&"board_spring")`, and stop cleanly in `stop_cues()`. |
| `scripts/beach_ball.gd` | MODIFY | Play `toy_bounce.wav` on swimmer contact with cooldown and quit-safe cleanup. |
| `scripts/pool_float.gd` | MODIFY | Play lower-pitched `toy_bounce.wav` on swimmer nudge with cooldown and quit-safe cleanup. |
| `scripts/audio/pool_ambience.gd` | MODIFY | Blend `EveningCrickets` (`Ambience` bus) with `PoolAtmosphere` golden-hour progress, above-water mix, and pause attenuation; expose `get_crickets_db()`. |
| `LICENSE-ASSETS.md` | MODIFY | Document the three additional original synthesized WAV cues. |
| `tools/autotest.gd` | MODIFY | Assert `board_spring` cue fires on diving board launch and `evening_crickets` fades in smoothly at golden hour. |

---

## 3. Codebase Contract

### Exists (verified at commit 5fbcc6d)
- `tools/generate_sounds.py` → deterministic stdlib-only WAV generator.
- `scripts/audio/pool_ambience.gd` → manages `Surface` & `Underwater` players, pause attenuation, `preparing_to_quit`, and `quit_game()`.
- `scripts/audio/swimmer_audio.gd` → plays 3D swimmer cues on `Effects` bus and exposes `stop_cues()`.
- `scripts/beach_ball.gd` & `scripts/pool_float.gd` → interactive floating pool toys.

### Does not exist (added by this feature)
- `assets/audio/board_spring.wav`
- `assets/audio/toy_bounce.wav`
- `assets/audio/evening_crickets.wav`
