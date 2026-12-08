# Feature Specification: Pool music

**Feature ID**: FEAT-006
**Date**: 2026-12-07
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #5 — *Pool Music*
**Verified against**: commit 7a752ff

---

## 1. Player experience

### Problem

*Afternoon at the Pool* now has water ambience, swimming effects, encounter chimes, menu feedback, and persistent save progress, yet the sunlit pool has no musical theme. Adding quiet, unhurried background music gives the title screen and swim an unmistakable afternoon mood while keeping water lapping and chimes clearly audible.

### Goals

- **Warm, unhurried poolside music.** One cohesive, calm, sunlit loop plays on the title screen and throughout the swim without overpowering the water ambience or bracelet chimes.
- **Seamless continuity across scenes.** Music lives in a persistent autoload (`PoolMusic`), so pressing **Play**, **Continue**, **New swim**, or **Return to title** never causes abrupt audio restarts or hard cuts.
- **Responsive to water, pause, and encounter moments.**
  - When the camera dips below `Water.LEVEL`, the `Music` bus softens gently through a dedicated low-pass filter (~1200 Hz) and slight level dip (`-2.5 dB`) so underwater exploration feels dreamy without losing warmth.
  - While the game is paused, music stays audible (it does not hard-stop) and ducks smoothly by `6 dB`, mirroring `PoolAmbience`'s pause attenuation.
  - When encounter chimes play (`pickup`, `return`, `complete`), music briefly ducks by `4 dB` so the chimes read clearly, then recovers smoothly.
- **Independent volume control.** Settings gains a **Music volume** slider (0–100%, step 5%, default 70%), persisted in `user://settings.cfg` alongside **Master**, **Ambience**, and **Effects volume**, and muting the `Music` bus cleanly at 0%.
- **Clean shutdown and licensing clarity.** Quitting from the title screen, pause menu, or window close stops `PoolMusic` inside `PoolAmbience.quit_game()`'s drain window with zero Godot shutdown warnings. The selected CC0 1.0 track is downloaded only after explicit owner approval and documented with creator, URL, and license in `CREDITS.md`.

### Out of scope

- Multiple distinct themes (title vs swim crossfade) or adaptive multi-stem interactive music engines.
- In-game jukebox, track selector, or streaming internet radio.
- Third-party audio plugins or non-CC0 / attribution-unclear music tracks.
- Muting music on window focus loss (consistent with `FEAT-004`).

---

## 2. Design

### Overview

Godot routes music through a new `Music` bus in `default_bus_layout.tres` sending directly to `Master`, keeping music independent of `World` (`Ambience` and `Effects`) while supporting its own gentler underwater low-pass filter:

```
Master  ◀─ UI           (menu ticks; never muffled)
   ▲    ◀─ Music        (AudioEffectLowPassFilter ~1200 Hz when underwater; "Music volume")
   └──── World          (AudioEffectLowPassFilter 900 Hz when underwater)
           ▲    ▲
           │    └── Ambience   ("Ambience volume")
           └─────── Effects    ("Effects volume")
```

A new autoload, `PoolMusic` (`scripts/pool_music.gd`), runs with `process_mode = PROCESS_MODE_ALWAYS`, plays `assets/audio/music_afternoon.ogg` in a seamless loop (Ogg Vorbis with `loop=true` in `.import` to keep repository and Linux export sizes lean), tracks the active `Camera3D` against `Water.LEVEL` to toggle the `Music` bus underwater filter and gentle underwater softening, applies smooth pause ducking (`-6 dB`) and temporary encounter-cue ducking (`-4 dB`), and exposes `stop_music()` called by `PoolAmbience.quit_game()` before `tree.quit()`.

`GameSettings` gains `"music_volume"` (default `0.7`, persisted in `user://settings.cfg`, mapped to bus `&"Music"`), and `SettingsMenu` gains a matching **Music volume** slider with verified vertical fit at 1280×720.

### Audio asset (`assets/audio/music_afternoon.ogg`)

- **Format:** Stereo Ogg Vorbis (`.ogg`, ~128–160 kbps), loudness-matched and loop-trimmed so it sits calmly beneath `ambience_surface.wav` and `EncounterAudio` chimes without loop clicks.
- **Provenance:** Curated **CC0 1.0** track from OpenGameArt selected by Emmanuel from the verified candidates below (downloaded only after owner selection) and recorded in `CREDITS.md`.

### Scene and node structure

```
Autoloads (project.godot)
├── InputActions
├── GameSettings     (modified: adds music_volume -> &"Music")
├── SaveGame
├── UiSounds
└── PoolMusic        (new: scripts/pool_music.gd, AudioStreamPlayer "Track" on bus &"Music")

res://scenes/ui/settings_menu.tscn   (modified)
└── SettingsMenu/Center/Panel/Options (VBoxContainer)
    ├── Heading
    ├── MouseSensitivityRow / MouseSensitivity
    ├── FieldOfViewRow / FieldOfView
    ├── MasterVolumeRow / MasterVolume
    ├── MusicVolumeRow / MusicVolume     (new)
    ├── AmbienceVolumeRow / AmbienceVolume
    ├── EffectsVolumeRow / EffectsVolume
    ├── InvertLook / Fullscreen / Shadows
    └── BackButton
```

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `default_bus_layout.tres` | modify | Add `Music` bus sending to `Master` with `AudioEffectLowPassFilter` (cutoff 1200 Hz, initially disabled). |
| `scripts/game_settings.gd` | modify | Add `"music_volume": 0.7` to `DEFAULTS`, map `"music_volume": &"Music"` in `VOLUME_BUSES`, expose `music_volume` property. |
| `scenes/ui/settings_menu.tscn`, `scripts/ui/settings_menu.gd` | modify | Add `MusicVolume` slider and percentage label; tune `Options` vertical separation so all 6 sliders + 3 toggles + Back button fit cleanly at 1280×720. |
| `assets/audio/music_afternoon.ogg` (+ `.import`) | create | Owner-approved CC0 1.0 loop edited for seamless wrap and calm poolside gain. |
| `scripts/pool_music.gd` | create | Autoload `PoolMusic` managing seamless looping playback, underwater filter + softening, pause ducking, encounter-cue ducking, and `stop_music()`. |
| `project.godot` → `[autoload]` | modify | Register `PoolMusic="*res://scripts/pool_music.gd"` after `UiSounds`. |
| `scripts/audio/pool_ambience.gd` | modify | Call `PoolMusic.stop_music()` inside `quit_game()` before draining audio frames. |
| `scripts/main.gd` | modify | Connect `encounter_cue_played` to `PoolMusic.duck_for_cue()` so pickup/return/complete chimes stand out clearly. |
| `tools/autotest.gd` | modify | Assert `Music` bus routing, `GameSettings.music_volume` application, `PoolMusic` playback, underwater filter toggle, pause ducking, and clean shutdown. |
| `CREDITS.md`, `README.md` | modify | Document approved CC0 1.0 music provenance in `CREDITS.md` and **Music volume** + Milestone #5 in `README.md`. |

### Pause and audio interaction

- `PoolMusic` uses `process_mode = PROCESS_MODE_ALWAYS` so music continues softly while paused and ducks smoothly by `6 dB` over `0.2 s` (mirroring `PoolAmbience`).
- Leaving the pool while underwater (`Quit to title` or `Return to title`) switches back to `TitleCamera` (above `Water.LEVEL`), so `PoolMusic._process()` disables the underwater filter and restores open tone automatically; `_exit_tree()` also resets the `Music` bus filter defensively.
- Setting **Music volume** to `0%` mutes the `Music` bus via `AudioServer.set_bus_mute()`, while keeping ambience, effects, and UI cues unaffected.

### Input actions

Unchanged.

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: `Music` audio bus and persisted **Music volume** setting

- **Files**: `default_bus_layout.tres`, `scripts/game_settings.gd`, `scenes/ui/settings_menu.tscn`, `scripts/ui/settings_menu.gd`
- **Responsibility**: Add the `Music` bus (sending to `Master`, with underwater low-pass filter at index 0), persist and validate `music_volume` in `GameSettings`, and add the **Music volume** slider to `SettingsMenu` with verified 1280×720 layout fit.
- **Depends on**: nothing.

### Module 2: Approved CC0 1.0 music loop and `PoolMusic` autoload

- **Files**: `assets/audio/music_afternoon.ogg` (+ `.import`), `scripts/pool_music.gd`, `project.godot`, `scripts/audio/pool_ambience.gd`, `scripts/main.gd`, `tools/autotest.gd`, `CREDITS.md`, `README.md`
- **Responsibility**: Prepare and verify the owner-approved CC0 1.0 loop, implement seamless `PoolMusic` playback with underwater softening, pause ducking, encounter-cue ducking, and clean quit draining; extend `tools/autotest.gd` and verify source + exported Linux binary on Ubuntu; update `CREDITS.md` and `README.md`.
- **Depends on**: Module 1 (and owner selection of the CC0 1.0 track).

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors.
- `godot --path . --always-on-top -- --autotest --shots=<folder>` verifies:
  - `Music` bus sends to `Master`, holds `AudioEffectLowPassFilter` at index 0 (disabled at surface, enabled underwater), and matches `GameSettings.music_volume` (including mute at `0.0`).
  - `PoolMusic` is playing at start, ducks smoothly during pause (`04b_paused`), enables underwater softening at `04_at_bracelet`, restores open tone at `06_owner_carrying`, and exits cleanly with zero audio warnings.
- Dedicated settings/UI probe verifies `music_volume` persistence, validation on corrupt values, muting at `0%`, and `SettingsMenu` layout screenshots at 1280×720 with zero clipping.
- Exported Linux binary (`build/linux/afternoon-at-the-pool.x86_64`) passes `--autotest` with zero exit warnings on Intel Iris 540.

### Playtest on Ubuntu

1. Launch `godot --path .`: confirm calm poolside music starts smoothly on the title screen without popping or overpowering `ambience_surface.wav`.
2. Open **Settings**: confirm all 6 sliders (**Mouse sensitivity**, **Field of view**, **Master**, **Music**, **Ambience**, **Effects**) and 3 toggles fit comfortably at 1280×720; adjust **Music volume** to `0%` (music silences while ambience/UI stay audible), then back to `70%`, restart, and verify persistence.
3. Click **Play** / **Continue**: confirm music continues seamlessly across the scene transition with no cut or restart.
4. Dive underwater and resurface: confirm music softens gently below the waterline and opens back up at the surface.
5. Press **Esc** to pause and resume: confirm music ducks smoothly without stuttering.
6. Pick up and return the bracelet: confirm music dips gently during chimes so chimes stay crisp.
7. Quit from title, from pause, and via window close: confirm clean exit with no pops or Godot audio warnings; record FPS on Intel Iris 540.

### Edge cases

- Corrupted or out-of-range `music_volume` in `user://settings.cfg` (e.g. `-1.0`, `2.5`, `"loud"`): falls back safely to default `0.7`.
- Returning to title from underwater: `Music` bus low-pass filter resets cleanly to disabled.
- Starting at `music_volume = 0.0`: `Music` bus stays muted on launch and across scene changes.

---

## 5. Acceptance criteria

- [ ] `default_bus_layout.tres` includes a `Music` bus routed to `Master` with an underwater low-pass filter at index 0.
- [ ] `GameSettings` and `SettingsMenu` provide a persisted **Music volume** slider (0–100%, default 70%, mutes at 0%), and `SettingsMenu` fits cleanly at 1280×720 with keyboard, mouse, and gamepad navigation.
- [ ] Owner-approved CC0 1.0 music loop plays seamlessly without clicks and is credited with exact creator, URL, and license in `CREDITS.md`.
- [ ] `PoolMusic` plays continuously across `TitleScreen` and `Main`, softens underwater, ducks while paused and during encounter chimes, and drains cleanly on quit with zero Godot warnings.
- [ ] `godot --headless --path . --import`, source `--autotest`, and exported Linux binary `--autotest` all pass on Ubuntu at ~60 FPS on Intel Iris 540.
- [ ] `README.md` documents **Music volume**, music credits, and Milestone #5 (*Pool Music*).

---

## 6. Codebase Contract

> **Binding.** Implementers must not reference scenes, node paths, scripts,
> functions, signals, input actions, or autoloads that are not listed here
> without checking the code first and updating this section.

### Exists (verified at commit 7a752ff)

```gdscript
# default_bus_layout.tres:1-33
# Buses: 0=Master, 1=World (effect 0: AudioEffectLowPassFilter 900 Hz, send Master),
#        2=Ambience (send World), 3=Effects (send World), 4=UI (send Master)

# project.godot:22-27
[autoload]
InputActions="*res://scripts/input_actions.gd"
GameSettings="*res://scripts/game_settings.gd"
SaveGame="*res://scripts/save_game.gd"
UiSounds="*res://scripts/ui_sounds.gd"

# scripts/game_settings.gd:11-25, 39-44, 119-126
const VOLUME_BUSES := { "master_volume": &"Master", "ambience_volume": &"Ambience", "effects_volume": &"Effects" }
const DEFAULTS := { ..., "master_volume": 0.8, "ambience_volume": 0.8, "effects_volume": 0.8 }
func _apply_volume(key: String) -> void:

# scenes/ui/settings_menu.tscn:34-161
# Center/Panel/Options (VBoxContainer, separation=11): Heading, MouseSensitivity, FieldOfView,
# MasterVolume, AmbienceVolume, EffectsVolume, InvertLook, Fullscreen, Shadows, BackButton

# scripts/audio/pool_ambience.gd:4, 39-55
signal preparing_to_quit
func quit_game(exit_code: int = 0) -> void:  # drains AUDIO_DRAIN_MILLISECONDS (120 ms) before tree.quit()

# scripts/main.gd:5, 128-130
signal encounter_cue_played(cue: StringName)

# scripts/water.gd
# Water.LEVEL

# tools/autotest.gd:196-245
func _check_audio_settings() -> bool:
func _check_ambience(step: String, underwater: bool, paused: bool = false) -> bool:
```

### Does not exist (do not reference)

- ~~`Music` audio bus~~: added by Module 1.
- ~~`GameSettings.music_volume` or `%MusicVolume` in `SettingsMenu`~~: added by Module 1.
- ~~`PoolMusic` autoload (`scripts/pool_music.gd`)~~: added by Module 2.
- ~~`assets/audio/music_afternoon.ogg`~~: added by Module 2 after owner selects the CC0 track.

### To verify during implementation

- Verify `SettingsMenu/Center/Panel` total vertical height with 6 sliders + 3 toggles + Heading + Back button fits comfortably inside 1280×720 without overlapping viewport edges.
- Verify Ogg Vorbis `.ogg.import` sets `loop=true` and loops seamlessly with no click on loop wrap.

---

## 7. Implementation notes

### Patterns to follow

- Follow `UiSounds` (`process_mode = PROCESS_MODE_ALWAYS`) and `PoolAmbience` (smooth `move_toward` dB transitions and `quit_game()` drain) for `PoolMusic`.
- Keep `Music` bus routed to `Master` (not `World`) so `Music volume` and the gentler ~1200 Hz underwater filter remain independent of `Ambience`/`Effects`.
- Use Ogg Vorbis (`.ogg`, ~128–160 kbps) for the music loop to keep git history and the standalone Linux binary lean.

### Risks

| Risk | Mitigation |
| --- | --- |
| Adding a 6th slider pushes `SettingsMenu` taller than 720 px. | Compact `Options` spacing (`separation = 7` or `8`) and inspect a 1280×720 screenshot of `SettingsMenu` during Module 1 verification. |
| Music loop has an audible seam click or overwhelms water ambience. | Crossfade loop boundary cleanly in editing, target calm playback gain (~-10 to -12 dB nominal), and verify by ear on Ubuntu speakers. |
| Unapproved third-party music download. | Wait for Emmanuel's explicit selection among the verified CC0 1.0 candidates before downloading anything. |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| Approved CC0 1.0 track from OpenGameArt (selected by Emmanuel in Module 2) | CC0 1.0 | Seamless afternoon poolside music loop (`assets/audio/music_afternoon.ogg`). |

---

## 8. Decisions & candidate tracks

Decisions approved by Emmanuel on 2026-12-07:

- [x] Milestone — Created GitHub milestone **Pool Music** (`#5`).
- [x] Music source — Curated **CC0 1.0** external track (previewed and approved by Emmanuel before download, documented in `CREDITS.md`).
- [x] Track count — **1 cohesive afternoon loop** (`assets/audio/music_afternoon.ogg`) softening underwater via the `Music` bus low-pass filter.

Verified **CC0 1.0** candidates (awaiting Emmanuel's pick before Module 2 downloads audio):

1. **Another August** by *cynicmusic* — https://opengameart.org/content/another-august (serene, calm summer-afternoon ambient)
2. **Chill Lofi Inspired** by *omfgdude* — https://opengameart.org/content/chill-lofi-inspired (warm, relaxed piano/lofi loop, `.ogg` available)
3. **Apple Cider** by *Zane Little Music* — https://opengameart.org/content/apple-cider (cozy, bright acoustic track, `.ogg`/`.wav` available)
4. **Underwater Theme** by *CleytonKauffman* — https://opengameart.org/content/underwater-theme (looped bell, flute, and arpeggios; gentle aquatic exploration)

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 2026-12-07 | Emmanuel Arroyo | First draft covering `Music` bus, `Music volume` setting, `PoolMusic` autoload, and open source/track-count choices. |
| 0.2 | 2026-12-07 | Emmanuel Arroyo | Approved spec: linked Milestone #5 (*Pool Music*), settled single cohesive CC0 1.0 afternoon loop, and listed verified OpenGameArt CC0 1.0 candidates for owner selection. |
