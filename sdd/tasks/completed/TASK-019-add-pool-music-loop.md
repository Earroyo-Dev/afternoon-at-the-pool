# TASK-019: Add PoolMusic autoload and approved CC0 afternoon music loop

**Feature**: FEAT-006 — Pool music
**Spec**: `sdd/specs/pool-music.spec.md`
**Issue**: #37
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-018
**Assigned-to**: antigravity

---

## Context

Implements Module 2 of `FEAT-006` (`sdd/specs/pool-music.spec.md`). Imports the owner-selected CC0 1.0 music track as a seamless Ogg Vorbis loop (`assets/audio/music_afternoon.ogg`), adds the persistent `PoolMusic` autoload (`scripts/pool_music.gd`) for continuous title-to-swim playback with underwater softening, pause ducking, encounter-cue ducking, and clean quit draining, extends `tools/autotest.gd`, verifies source and exported Linux builds on Ubuntu, and documents provenance in `CREDITS.md` and `README.md`.

---

## Scope

- Download and prepare the owner-approved CC0 1.0 track (**Chill Lofi Inspired** by *omfgdude*, `https://opengameart.org/content/chill-lofi-inspired`, `ChillLofi.ogg`) into `assets/audio/music_afternoon.ogg` (seamless loop, calm loudness matched to `ambience_surface.wav`, `.ogg.import` with `loop=true`).
- Create `scripts/pool_music.gd` and register `PoolMusic="*res://scripts/pool_music.gd"` in `project.godot` after `UiSounds`:
  - `process_mode = PROCESS_MODE_ALWAYS`.
  - Plays `assets/audio/music_afternoon.ogg` on bus `&"Music"` at calm nominal gain (e.g., `-10 dB` to `-12 dB`, tuned by ear against ambience).
  - Tracks active `Camera3D` vs `Water.LEVEL`: toggles `Music` bus effect `0` (low-pass 1200 Hz) and smoothly applies `-2.5 dB` underwater softening; resets filter on `_exit_tree()`.
  - Smoothly ducks by `-6 dB` while `get_tree().paused` is `true`.
  - Exposes `duck_for_cue(duration: float = 1.8) -> void` (ducks `-4 dB`, then recovers smoothly) and `stop_music() -> void` (stops playback and disables `_process` before shutdown).
- Wire `PoolAmbience.quit_game()` (`scripts/audio/pool_ambience.gd`) to call `PoolMusic.stop_music()` during the existing 120 ms quit drain.
- Wire `Main._ready()` (`scripts/main.gd`) to connect `encounter_cue_played` to `PoolMusic.duck_for_cue`.
- Extend `tools/autotest.gd` to assert `Music` bus routing/volume/effect, `PoolMusic` playback, underwater filter toggle at `04_at_bracelet`, pause attenuation at `04b_paused`, and open tone restoration at `06_owner_carrying`.
- Update `CREDITS.md` with exact creator, source URL, CC0 1.0 license, and edits; update `README.md` with **Music volume**, music credits summary, and Milestone #5 (*Pool Music*).

**Out of scope:**

- Multiple music tracks or adaptive stem crossfading.
- Unapproved third-party audio assets.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `assets/audio/music_afternoon.ogg` | CREATE | Seamless stereo Ogg Vorbis loop edited from the owner-approved CC0 1.0 source. |
| `assets/audio/music_afternoon.ogg.import` | CREATE | Godot import settings with `loop=true`. |
| `scripts/pool_music.gd` | CREATE | Persistent `PoolMusic` autoload with underwater softening, pause ducking, cue ducking, and clean quit stop. |
| `project.godot` | MODIFY | Register `PoolMusic` autoload after `UiSounds`. |
| `scripts/audio/pool_ambience.gd` | MODIFY | Call `PoolMusic.stop_music()` in `quit_game()`. |
| `scripts/main.gd` | MODIFY | Connect `encounter_cue_played` to `PoolMusic.duck_for_cue`. |
| `tools/autotest.gd` | MODIFY | Verify `Music` bus, `GameSettings.music_volume`, `PoolMusic` playback, underwater filter, and pause ducking. |
| `CREDITS.md` | MODIFY | Document approved CC0 1.0 music provenance. |
| `README.md` | MODIFY | Mention background music, **Music volume**, and Milestone #5 (*Pool Music*). |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists (verified at commit 7a752ff, plus TASK-018 outputs)

```gdscript
# default_bus_layout.tres (updated by TASK-018)
# Bus "Music" -> send "Master", effect 0: AudioEffectLowPassFilter (cutoff_hz=1200, enabled=false)

# scripts/game_settings.gd (updated by TASK-018)
# GameSettings.music_volume (float, default 0.7), mapped to &"Music"

# project.godot:22-27
[autoload]
InputActions="*res://scripts/input_actions.gd"
GameSettings="*res://scripts/game_settings.gd"
SaveGame="*res://scripts/save_game.gd"
UiSounds="*res://scripts/ui_sounds.gd"

# scripts/audio/pool_ambience.gd:39-55
func quit_game(exit_code: int = 0) -> void:

# scripts/main.gd:5, 42-65, 128-130
signal encounter_cue_played(cue: StringName)

# scripts/water.gd
# Water.LEVEL

# tools/autotest.gd:196-245
func _check_audio_settings() -> bool:
func _check_ambience(step: String, underwater: bool, paused: bool = false) -> bool:
```

### Does not exist (do not reference)

- ~~`PoolMusic` autoload or `scripts/pool_music.gd`~~: created by this task.
- ~~`assets/audio/music_afternoon.ogg`~~: created by this task after owner track selection.

---

## Implementation notes

- Do **not** download any external track until Emmanuel confirms his chosen candidate from `sdd/specs/pool-music.spec.md` §8.
- Use `ffmpeg` (or Python/sox if needed) to verify seamless loop wrap, normalize loudness gently (e.g. `-18 LUFS` / calm level), and encode clean stereo Ogg Vorbis (`libvorbis`, `-q:a 4` ≈ 128 kbps). Keep any temporary downloaded source file outside the repository (e.g. in `/tmp/` or scratch) and delete it after encoding.
- Track `scripts/pool_music.gd.uid` generated by Godot `--import`.
- Ensure `PoolMusic.stop_music()` stops the player and disables `_process(false)` so no audio restarts during `PoolAmbience.quit_game()`'s 120 ms drain.

---

## Acceptance criteria

- [x] Owner-approved CC0 1.0 track is imported as `assets/audio/music_afternoon.ogg` with seamless `loop=true` and documented in `CREDITS.md`.
- [x] `PoolMusic` plays continuously across `TitleScreen` and `Main` with no restart or cut on **Play**, **Continue**, **New swim**, or **Return to title**.
- [x] Going underwater enables `Music` bus effect `0` (low-pass) and softens level smoothly; resurfacing or returning to title restores open tone.
- [x] Pausing ducks music smoothly by `6 dB`; encounter chimes briefly duck music by `4 dB`; setting **Music volume** to `0%` mutes music cleanly.
- [x] Quitting from title, pause, or window close drains cleanly with zero Godot audio shutdown warnings.
- [x] `godot --headless --path . --import`, source `--autotest`, and exported Linux binary `--autotest` all pass on Ubuntu at ~60 FPS on Intel Iris 540.
- [x] `README.md` documents background music, **Music volume**, and Milestone #5 (*Pool Music*).

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import` and confirm exit code `0` with no errors.
2. Run `godot --path . --always-on-top -- --autotest --shots=<temp-folder>` and verify `Music` bus, underwater filter, pause ducking, and zero exit warnings; record FPS on Intel Iris 540.
3. Re-export `build/linux/afternoon-at-the-pool.x86_64` and verify `--autotest` passes from the standalone binary with zero exit warnings.
4. Human check remaining: listen on Ubuntu speakers across title → swim → underwater → pause → pickup/return chimes → loop wrap → **Music volume** slider to confirm pleasant musical balance and seamless looping.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/pool-music.spec.md`) and confirm Emmanuel's selected CC0 1.0 track.
2. Check that `TASK-018` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-019-add-pool-music-loop` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #<N>`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-14
**Commits**: see PR for `feat/TASK-019-add-pool-music-loop`
**Playtest results**:
- Prepared approved CC0 1.0 source (`ChillLofi.ogg` by *omfgdude*) trimmed to `1.90 s–122.40 s` (`120.50 s`) with gentle boundary fades and clean PCM→Vorbis re-encode (`1.7 MiB`, 44.1 kHz stereo, zero `ffmpeg`/`ffprobe` warnings, `loop=true` in `assets/audio/music_afternoon.ogg.import`).
- `godot --headless --path . --import` exited `0` with no errors.
- Continuity probe on Ubuntu (`Vulkan 1.4 Forward+`, Intel Iris 540) verified `loop=true`, uninterrupted playback across `TitleScreen` → `Main` → `TitleScreen` (`0.69 s` → `1.08 s` → `1.49 s`), and clean quit with zero warnings.
- Full `--autotest` passed at **60 FPS** from both source and exported standalone Linux binary (`build/linux/afternoon-at-the-pool.x86_64`, `75 MiB`), asserting `Music` bus routing/volume (`0.70`), surface gain (`-10.0 dB`), underwater softening + low-pass (`-12.5 dB`), pause ducking (`-18.5 dB`), pickup chime ducking (`-16.5 dB`), surface recovery (`-10.0 dB`), zero exit warnings, and inspected screenshots (`04_at_bracelet.png`, `08_encounter_complete.png`).
- Human check remaining: listen on Ubuntu speakers across title, swim, dive, pause, chimes, loop wrap, and **Music volume** slider to confirm pleasant musical balance.
**Deviations from the spec**: none.
