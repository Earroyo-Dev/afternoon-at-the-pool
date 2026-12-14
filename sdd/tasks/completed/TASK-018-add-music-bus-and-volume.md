# TASK-018: Add Music audio bus and persisted Music volume setting

**Feature**: FEAT-006 — Pool music
**Spec**: `sdd/specs/pool-music.spec.md`
**Issue**: #36
**Status**: done
**Priority**: high
**Effort**: S (< 2h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements Module 1 of `FEAT-006` (`sdd/specs/pool-music.spec.md`). Adds the dedicated `Music` audio bus (routed directly to `Master` with a gentler ~1200 Hz underwater low-pass filter at index 0), persists and validates `music_volume` in `GameSettings` (`user://settings.cfg`), and adds a **Music volume** slider to `SettingsMenu` while ensuring the 6-slider settings panel fits cleanly at 1280×720.

---

## Scope

- Update `default_bus_layout.tres` to add bus `Music` sending to `Master` with `AudioEffectLowPassFilter` (`cutoff_hz = 1200.0`, `enabled = false`) at effect index `0`.
- Update `scripts/game_settings.gd`:
  - Add `"music_volume": &"Music"` to `VOLUME_BUSES`.
  - Add `"music_volume": 0.7` to `DEFAULTS`.
  - Expose `music_volume: float` property.
- Update `scenes/ui/settings_menu.tscn` and `scripts/ui/settings_menu.gd`:
  - Add `MusicVolumeRow` (`"Music volume"` + `%MusicVolumeValue`) and `%MusicVolume` (`HSlider`, `0..100`, `step = 5.0`) between **Master volume** and **Ambience volume**.
  - Wire `%MusicVolume.value_changed` to `GameSettings.set_preference("music_volume", value / 100.0)` and refresh it in `_refresh()`.
  - Adjust `Options` vertical separation so all 6 sliders, 3 check buttons, heading, and Back button fit cleanly within 1280×720 with zero clipping.

**Out of scope:**

- Downloading/importing the music audio file or implementing the `PoolMusic` autoload (belongs to `TASK-019`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `default_bus_layout.tres` | MODIFY | Add `Music` bus sending to `Master` with disabled `AudioEffectLowPassFilter` (`1200 Hz`) at index 0. |
| `scripts/game_settings.gd` | MODIFY | Persist, validate, and apply `music_volume` (default `0.7`) to bus `&"Music"`. |
| `scenes/ui/settings_menu.tscn` | MODIFY | Add **Music volume** row/slider and tune vertical spacing for 1280×720 fit. |
| `scripts/ui/settings_menu.gd` | MODIFY | Connect and refresh `%MusicVolume` and `%MusicVolumeValue`. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists (verified at commit 7a752ff)

```gdscript
# default_bus_layout.tres:1-33
# Buses: 0=Master, 1=World (effect 0: AudioEffectLowPassFilter 900 Hz, send Master),
#        2=Ambience (send World), 3=Effects (send World), 4=UI (send Master)

# scripts/game_settings.gd:11-25, 39-44, 119-126
const VOLUME_BUSES := { "master_volume": &"Master", "ambience_volume": &"Ambience", "effects_volume": &"Effects" }
const DEFAULTS := { ..., "master_volume": 0.8, "ambience_volume": 0.8, "effects_volume": 0.8 }
func _apply_volume(key: String) -> void:

# scenes/ui/settings_menu.tscn:34-161
# Center/Panel/Options (VBoxContainer, separation=11): Heading, MouseSensitivity, FieldOfView,
# MasterVolume, AmbienceVolume, EffectsVolume, InvertLook, Fullscreen, Shadows, BackButton

# scripts/ui/settings_menu.gd:19-21, 54-56
# %MasterVolume, %AmbienceVolume, %EffectsVolume wired to GameSettings.set_preference(...)
```

### Does not exist (do not reference)

- ~~`Music` audio bus~~: created by this task.
- ~~`GameSettings.music_volume` or `%MusicVolume`~~: created by this task.
- ~~`PoolMusic` autoload or `assets/audio/music_afternoon.ogg`~~: created by `TASK-019`.

---

## Implementation notes

- Verify `SettingsMenu/Center/Panel` fits with comfortable top and bottom margins at 1280×720 (e.g., reducing `Options` `separation` from `11` to `7` or `8` and slider `custom_minimum_size.y` if needed).
- Preserve all existing audio bus indices/names (`World`, `Ambience`, `Effects`, `UI`) and add `Music` as `bus/5` so nothing relying on bus routing shifts unexpectedly.
- Ensure `GameSettings._validated()` accepts `[0.0, 1.0]` for `"music_volume"` and falls back to `0.7` on corrupt or out-of-range values.

---

## Acceptance criteria

- [x] `default_bus_layout.tres` defines bus `Music` sending to `Master` with a disabled `AudioEffectLowPassFilter` (1200 Hz) at index 0.
- [x] `GameSettings.music_volume` defaults to `0.7`, persists in `user://settings.cfg`, falls back cleanly on invalid values, applies `linear_to_db()` to bus `Music`, and mutes bus `Music` at `0.0`.
- [x] `SettingsMenu` displays **Music volume** (`70%` by default), updates `GameSettings` live, plays `UiSounds` slider ticks, and fits cleanly inside 1280×720 without clipping or overflow.
- [x] `godot --headless --path . --import` finishes without errors.
- [x] Playtest below passes.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import` and confirm zero errors.
2. Run a graphical probe opening `SettingsMenu` at 1280×720, capturing a screenshot to verify layout fit and zero clipping, testing `music_volume` persistence/validation/mute-at-0, and restoring the user's real `settings.cfg` cleanly.
3. Run `godot --path . --always-on-top -- --autotest --shots=<temp-folder>` and confirm the existing encounter still passes cleanly at ~60 FPS on Intel Iris 540.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/pool-music.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-018-add-music-bus-and-volume` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #<N>`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: see PR for `feat/TASK-018-add-music-bus-and-volume`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with no errors.
- Graphical Ubuntu probe (Intel Iris Graphics 540, Vulkan 1.4 Forward+) verified: `Music` bus sends to `Master` with disabled 1200 Hz `AudioEffectLowPassFilter` at index 0; `GameSettings.music_volume` defaults to `0.7` (`70%`), mutes bus cleanly at `0.0` and persists across `load_settings()`, falls back cleanly to `0.7` on out-of-range (`2.5`) values, and restores the user's original `user://settings.cfg`; `SettingsMenu` panel rendered at `440×677` (`y = 21..698`) inside `1280×720` with zero clipping (screenshot inspected) and exited cleanly with zero warnings.
**Deviations from the spec**: none.
