# Feature Specification: Pool audio

**Feature ID**: FEAT-004
**Date**: 2026-12-07
**Author**: Emmanuel Arroyo
**Status**: shipped
**GitHub**: [Pool Audio milestone #3](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/3)
**Verified against**: commit ae26bb1
**Shipped and tested**: 2026-12-07, integrated build e701786

---

## 1. Player experience

### Problem

*Afternoon at the Pool* is completely silent. The pool looks alive, but nothing tells the player when they break the surface, how deep they are, that the glint is close, or that the bracelet was picked up and returned. The settings screen has no volume control, which FEAT-001 deferred until audio arrived.

### Goals

- **A pool that sounds like an afternoon outdoors.** On the title screen and at the surface, a soft looping ambience plays: gentle water lapping and a light breeze.
- **Going under sounds different.** When the camera drops below the waterline, the outdoor ambience fades into a muffled underwater bed, and every in-world sound is low-pass filtered. Rising back above the waterline restores the open sound. The change follows the same camera test that already switches the underwater fog.
- **The swimmer is audible.** Swimming at the surface produces soft stroke splashes timed to movement. Diving under plays an entry splash, resurfacing plays a surfacing splash, and moving underwater releases occasional bubbles.
- **The glint can be heard up close.** A quiet, positional twinkle loops from the bracelet and grows louder as the swimmer approaches. It stops when the bracelet is picked up.
- **The encounter has clear audio beats.** Picking up the bracelet plays a short pickup chime. Handing it back plays a brighter return chime as the girl reacts. Opening the **Encounter complete** card plays a gentle completion flourish.
- **Menus give feedback.** Moving focus between buttons, toggling a check button, and moving a slider play short, quiet UI ticks on the title, settings, pause, and completion screens, including while the game is paused.
- **The player controls loudness.** Settings gains **Master volume**, **Ambience volume**, and **Effects volume** sliders from 0 to 100%. Each applies immediately, persists in `user://settings.cfg`, and mutes its bus at 0%.

### Out of scope

- Music and a title theme belong in a future spec.
- Voice acting or vocal reactions for the girl.
- Reverb zones, Doppler, or environment-specific acoustics beyond the underwater low-pass.
- Sounds for other swimmers or items (none exist yet).
- Audio plugins and external assets outside the owner-approved source list.
- Muting audio when the window loses focus.

---

## 2. Design

### Overview

Use the chosen hybrid approach. Source water ambience and swimmer effects from selected CC0 recordings, and use Kenney Interface Sounds for menu feedback. Author the bracelet glint, pickup, return, and encounter-complete cues in the game’s own sound palette. A deterministic generator, `tools/generate_sounds.py`, produces the original cues as WAVs using the Python 3 standard library. Record each shipped external file, creator, exact source URL, license, and required credit in `CREDITS.md`. Package the reviewed edits and keep the source previews outside the repository.

Godot routes audio through a checked-in bus layout, `default_bus_layout.tres`:

```
Master  ◀─ UI           (menu ticks; never muffled)
   ▲
   └──── World          (AudioEffectLowPassFilter, enabled only while the camera is underwater)
           ▲    ▲
           │    └── Ambience   (surface and underwater loops; "Ambience volume")
           └─────── Effects    (swimmer, glint, encounter chimes)
```

- **Master volume** controls the whole mix. **Ambience volume** controls the two ambience loops. **Effects volume** controls the swimmer, bracelet, and encounter effects. The separately routed menu ticks follow **Master volume**.
- `World` holds a single `AudioEffectLowPassFilter` (cutoff ≈ 900 Hz) that `PoolAmbience` enables or disables, so ambience and effects are muffled together underwater while UI sounds stay clear.

Ambience lives in the shared pool world (`pool_environment.tscn`), so the title screen and gameplay share one implementation. A `PoolAmbience` node reads the active camera (`get_viewport().get_camera_3d()`) each frame, crossfades between the surface and underwater loops, and toggles the `World` low-pass filter. The title camera never goes underwater, so the title always sounds open. `PoolAmbience` disables the filter in `_exit_tree()`, so leaving the pool while underwater never leaves the title muffled. This mirrors the fog fix recorded in TASK-005.

Swimmer sounds live in a `SwimmerAudio` child of `swimmer.tscn` that observes its parent's state (`is_at_surface()`, `is_underwater()`, `velocity`) without changing movement code. Encounter chimes live in an `EncounterAudio` node in `main.tscn` that `main.gd` calls at the existing state transitions. The glint twinkle is an `AudioStreamPlayer3D` inside `bracelet.tscn` that `Bracelet.collect()` stops.

A new `UiSounds` autoload follows the `GameSettings` pattern of watching `get_tree().node_added`. It connects focus and activation feedback to every `BaseButton` and `Range` in menus (excluding gameplay-only nodes) and plays ticks on the `UI` bus with `process_mode = PROCESS_MODE_ALWAYS`, so menus are audible while the tree is paused.

### Sound list

| File (`assets/audio/`) | Bus | Player | Loop | Trigger |
| --- | --- | --- | --- | --- |
| `ambience_surface.wav` | Ambience | `PoolAmbience/Surface` (`AudioStreamPlayer`) | yes | Always on; full volume while the camera is above the water |
| `ambience_underwater.wav` | Ambience | `PoolAmbience/Underwater` (`AudioStreamPlayer`) | yes | Always on; full volume while the camera is below the water |
| `swim_stroke.wav` | Effects | `SwimmerAudio/Stroke` (`AudioStreamPlayer3D`) | no | Every ~0.55 s while at the surface with horizontal speed > 0.6 |
| `dive_splash.wav` | Effects | `SwimmerAudio/Splash` (`AudioStreamPlayer3D`) | no | Transition surface → `is_underwater()` |
| `surface_splash.wav` | Effects | `SwimmerAudio/Splash` | no | Transition underwater → `is_at_surface()` |
| `bubbles.wav` | Effects | `SwimmerAudio/Bubbles` (`AudioStreamPlayer3D`) | no | Every 1.6–2.6 s (seeded jitter) while underwater and moving |
| `glint_twinkle.wav` | Effects | `Bracelet/GlintAudio` (`AudioStreamPlayer3D`, `max_distance` ≈ 9 m) | yes | Playing until `collect()` |
| `pickup_chime.wav` | Effects | `EncounterAudio/Pickup` (`AudioStreamPlayer`) | no | `main.gd:_pick_up_bracelet()` |
| `return_chime.wav` | Effects | `EncounterAudio/Return` (`AudioStreamPlayer`) | no | `main.gd:_return_bracelet()` |
| `encounter_complete.wav` | Effects | `EncounterAudio/Complete` (`AudioStreamPlayer`) | no | `main.gd:_open_encounter_complete()` |
| `ui_focus.wav` | UI | `UiSounds` pool | no | A menu control gains focus by keyboard, gamepad, or mouse hover |
| `ui_accept.wav` | UI | `UiSounds` pool | no | A button is pressed or a check button toggles |
| `ui_slider.wav` | UI | `UiSounds` pool | no | A slider value changes (rate-limited to one tick per 60 ms) |

Prepare seamless loop boundaries and commit forward-loop import settings for the corresponding WAV files. Final source selections are recorded in section 8.

### Scene and node structure

```
res://scenes/pool_environment.tscn   (modified)
└── PoolEnvironment (Node3D)
    ├── WorldEnvironment, Sun, Pool, Lawn, Water, BraceletOwner (unchanged)
    └── PoolAmbience (Node) ← scripts/audio/pool_ambience.gd
        ├── Surface (AudioStreamPlayer, bus = Ambience, autoplay)
        └── Underwater (AudioStreamPlayer, bus = Ambience, autoplay, volume starts at -80 dB)

res://scenes/swimmer.tscn   (modified)
└── Swimmer (CharacterBody3D)
    └── SwimmerAudio (Node3D) ← scripts/audio/swimmer_audio.gd
        ├── Stroke (AudioStreamPlayer3D, bus = Effects)
        ├── Splash (AudioStreamPlayer3D, bus = Effects)
        └── Bubbles (AudioStreamPlayer3D, bus = Effects)

res://scenes/bracelet.tscn   (modified)
└── Bracelet (Node3D)
    └── GlintAudio (AudioStreamPlayer3D, bus = Effects, autoplay, looping twinkle)

res://scenes/main.tscn   (modified)
└── Main (Node3D)
    └── EncounterAudio (Node)
        ├── Pickup (AudioStreamPlayer, bus = Effects)
        ├── Return (AudioStreamPlayer, bus = Effects)
        └── Complete (AudioStreamPlayer, bus = Effects)

res://scenes/ui/settings_menu.tscn   (modified)
└── … Options (VBoxContainer)
    ├── MasterVolumeRow (HBoxContainer) → Label "Master volume", MasterVolumeValue (Label)
    ├── MasterVolume (HSlider, 0–100, step 5)
    ├── AmbienceVolumeRow (HBoxContainer) → Label "Ambience volume", AmbienceVolumeValue (Label)
    ├── AmbienceVolume (HSlider, 0–100, step 5)
    ├── EffectsVolumeRow (HBoxContainer) → Label "Effects volume", EffectsVolumeValue (Label)
    └── EffectsVolume (HSlider, 0–100, step 5)
```

The three volume sliders sit between the field of view slider and **Invert vertical look**, with **Back** last. Verify that every control remains reachable by mouse, keyboard, and gamepad at 1280×720 and in a smaller window.

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `default_bus_layout.tres` | create | Buses `Master`, `World` (low-pass, disabled), `Ambience` → World, `Effects` → World, `UI` → Master. Godot loads `res://default_bus_layout.tres` by default. |
| `tools/generate_sounds.py` | create | Deterministic generator for the four original bracelet cues. MIT like the rest of `tools/`. |
| `assets/audio/*.wav`, `*.wav.import` | create | Four original cues and the reviewed CC0 audio for water and menus. Commit loop import settings alongside the stream files. |
| `scripts/game_settings.gd` | modify | Add `master_volume`, `ambience_volume`, and `effects_volume` to `DEFAULTS` (0.8 each), with typed getters, 0.0–1.0 bounds, and bus updates on startup and preference changes. |
| `scripts/ui/settings_menu.gd`, `scenes/ui/settings_menu.tscn` | modify | Three sliders with percentage labels, wired through `GameSettings.set_preference()` and refreshed in `_refresh()`. |
| `scripts/ui_sounds.gd`, `project.godot` `[autoload]` | create / add | `UiSounds` autoload after `GameSettings`. |
| `scripts/audio/pool_ambience.gd`, `scenes/pool_environment.tscn` | create / modify | Ambience crossfade and `World` low-pass control in title and gameplay. |
| `scripts/audio/swimmer_audio.gd`, `scenes/swimmer.tscn` | create / modify | Stroke, splash, and bubble sounds from swimmer state. `swimmer.gd` is unchanged. |
| `scripts/bracelet.gd`, `scenes/bracelet.tscn` | modify | `GlintAudio` loops until `collect()` stops it. |
| `scripts/main.gd`, `scenes/main.tscn` | modify | `EncounterAudio` chimes at pickup, return, and completion. |
| `tools/autotest.gd` | modify | Audio assertions and `AUTOTEST audio …` log lines (see section 4). |
| `README.md`, `LICENSE-ASSETS.md`, `CREDITS.md` | modify / create | Document the controls and the licensing split. The generator is MIT, the game’s own audio is reserved, and the adopted recordings and menu samples retain CC0. |

### Settings data

`user://settings.cfg` `[settings]` gains:

| Key | Type | Default | Range | Applied to |
| --- | --- | --- | --- | --- |
| `master_volume` | float | `0.8` | 0.0–1.0 | `Master` bus |
| `ambience_volume` | float | `0.8` | 0.0–1.0 | `Ambience` bus |
| `effects_volume` | float | `0.8` | 0.0–1.0 | `Effects` bus |

`GameSettings` applies `linear_to_db()` to positive values and uses `AudioServer.set_bus_mute()` for true silence at 0%. Raising a value above zero unmutes that bus at the new gain. Each missing or invalid volume falls back to its default. Existing preferences from v0.1.0 still load when all three volume keys are absent.

### Pause behavior

- Pausing freezes gameplay sounds: swimmer, glint, and encounter players are `PROCESS_MODE_PAUSABLE` and stop advancing while the tree is paused.
- Ambience keeps playing while paused (`PoolAmbience` is `PROCESS_MODE_ALWAYS`) but drops by 8 dB so the pause screen feels calm rather than dead.
- UI ticks play while paused (`UiSounds` is `PROCESS_MODE_ALWAYS`).
- The post-return completion timer and its chime keep the existing pause-safe behavior: pausing during the 1.8 s beat delays the completion flourish.

### Input actions

Unchanged.

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: Audio buses, volume settings, and UI sounds

- **Files**: `assets/audio/ui_*.wav` (+ `.import`), `CREDITS.md`, `default_bus_layout.tres`, `scripts/game_settings.gd`, `scripts/ui/settings_menu.gd`, `scenes/ui/settings_menu.tscn`, `scripts/ui_sounds.gd`, `project.godot`, `tools/autotest.gd`
- **Responsibility**: Set up the five buses and the three persistent volume settings. Use three reviewed Kenney samples for menu feedback through `UiSounds`, including while paused. Verify bus gains, zero mute, and loading a v0.1.0 config.
- **Depends on**: nothing.

### Module 2: Pool ambience and underwater muffling

- **Files**: `assets/audio/ambience_*.wav` (+ `.import`), `CREDITS.md`, `scripts/audio/pool_ambience.gd`, `scenes/pool_environment.tscn`, `tools/autotest.gd`
- **Responsibility**: Prepare the selected recordings as seamless surface and underwater loops that crossfade with the camera's position relative to `Water.LEVEL`, the `World` low-pass toggle, pause ducking, and filter reset on scene exit. Applies to both the title screen and gameplay.
- **Depends on**: Module 1.

### Module 3: Swimmer, glint, and encounter sound effects

- **Files**: `tools/generate_sounds.py`, `assets/audio/{swim_stroke,dive_splash,surface_splash,bubbles,glint_twinkle,pickup_chime,return_chime,encounter_complete}.wav` (+ `.import`), `scripts/audio/swimmer_audio.gd`, `scenes/swimmer.tscn`, `scripts/bracelet.gd`, `scenes/bracelet.tscn`, `scripts/main.gd`, `scenes/main.tscn`, `tools/autotest.gd`, `README.md`, `LICENSE-ASSETS.md`, `CREDITS.md`
- **Responsibility**: Edit the selected water recordings for strokes, splashes, and bubbles. Generate the four original bracelet cues and tie them to the existing encounter events. Update the README, licensing notes, and credits.
- **Depends on**: Modules 1 and 2.

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors, including all WAV imports.
- `python3 tools/generate_sounds.py` reproduces the four original cues byte for byte. External edits remain separate.
- `godot --path . --always-on-top -- --autotest --shots=<folder>` still plays and screenshots the full encounter and additionally asserts:
  - The bus layout contains `Master`, `World`, `Ambience`, `Effects`, and `UI`. Verify bus gain and mute at zero, restore nonzero values, and load a v0.1.0 config without volume keys.
  - At `01_start_surface`, `PoolAmbience/Surface` is playing and the `World` low-pass filter is disabled.
  - At `04_at_bracelet`, the low-pass filter is enabled, the underwater loop dominates, and `Bracelet/GlintAudio` is playing.
  - After pickup, `GlintAudio` has stopped and `EncounterAudio/Pickup` has played.
  - After resurfacing, the low-pass filter is disabled again.
  - After handover, `EncounterAudio/Return` has played, and `EncounterAudio/Complete` plays when the card opens.
  - Each check prints an `AUTOTEST audio <step> …` line. Failures exit with code 1.
- The exported binary (`build/linux/afternoon-at-the-pool.x86_64`) passes the same autotest, proving the WAVs ship in the PCK.

### Playtest on Ubuntu (with headphones or speakers)

1. Launch `godot --path .`. The title plays soft outdoor ambience. Moving between **Play**, **Settings**, and **Quit** ticks quietly.
2. Open **Settings** from both the title and pause. Adjust all three levels and confirm immediate changes. At 0% Ambience, the pool bed falls silent. At 0% Effects, swimmer and bracelet cues fall silent. At 0% Master, everything falls silent. Relaunch and confirm all three values persist.
3. Press **Play**, swim at the surface, and listen for strokes. Stop and confirm the strokes stop.
4. Dive. Hear the entry splash, the switch to muffled underwater sound, and occasional bubbles while moving. Approach the glint and confirm the twinkle gets louder.
5. Pick up the bracelet: the twinkle stops and the pickup chime plays. Resurface: surfacing splash, open sound returns.
6. Pause while underwater: gameplay sounds freeze, ambience continues quieter, menu ticks work. Choose **Quit to title** while underwater and confirm the title is not muffled.
7. Return the bracelet: return chime, then the completion flourish when the card opens.
8. Record FPS on the Intel Iris 540 at the surface and underwater and compare with FEAT-002 (60–62 FPS).

### Edge cases

- Settings files from v0.1.0 without volume keys load with defaults and no warnings.
- Volume at 0% fully mutes its bus. Returning above zero restores it immediately.
- Rapid surface ↔ underwater bobbing near the waterline does not spam splashes: transitions require crossing the `is_underwater()` threshold (`y < -0.5`) and back to `is_at_surface()`, with a 0.4 s cooldown per splash type.
- No splash plays when a scene starts with the swimmer already floating.
- Slider ticks are rate-limited while dragging or holding an arrow key.
- Starting a new swim from the title restarts the glint twinkle.
- On a machine with no audio device, Godot falls back to its dummy driver and the game still runs (the autotest must not depend on hearing audio, only on player state).

---

## 5. Acceptance criteria

- [x] The original cues regenerate byte for byte. The selected CC0 water and menu sounds have file-level records in `CREDITS.md`. All game-ready audio ships in the exported Linux build.
- [x] The title and the pool surface play a looping outdoor ambience. Underwater, it crossfades to a muffled bed and in-world sounds are low-pass filtered; UI sounds are never muffled.
- [x] Swimming produces surface strokes, dive and surfacing splashes, and underwater bubbles without spamming at the waterline.
- [x] The bracelet's positional twinkle grows louder on approach and stops on pickup. Pickup, return, and completion each play a distinct chime.
- [x] Menus play focus, accept, and slider ticks, including while paused.
- [x] **Master volume**, **Ambience volume**, and **Effects volume** apply immediately, fully mute at 0%, and persist in `user://settings.cfg`. Settings files from v0.1.0 retain their existing preferences and gain the three defaults.
- [x] Pausing freezes gameplay sounds and ducks ambience. Leaving the pool while underwater never leaves the title muffled.
- [x] The autotest asserts the audio states listed in section 4 for both the editor run and the exported binary.
- [x] The game imports and launches without errors and keeps FEAT-002 frame rates on the Intel Iris 540.
- [x] README and `LICENSE-ASSETS.md` describe the controls and licensing. `CREDITS.md` records the source of each adopted external file.

---

## Shipped build verification

The integrated Ubuntu build (`e701786`) imported, exported, and launched cleanly in Godot 4.7.2 on Wayland (`Intel Iris Graphics 540`, 1280×720). All 13 WAV streams (3 Kenney CC0 UI cues, 6 Freesound CC0 water ambience and swimmer edits documented in `CREDITS.md`, and 4 byte-deterministic original bracelet cues from `tools/generate_sounds.py`) shipped inside the exported Linux binary and installed desktop launcher (`~/.local/share/afternoon-at-the-pool/afternoon-at-the-pool`). Full-encounter replays from both source and the installed standalone binary asserted bus routing, saved volume gains and zero-mute behavior, surface/underwater ambience crossfading and `World` low-pass toggling, -8 dB pause ducking, swimmer strokes/dive/bubbles/resurface triggers, `Bracelet/GlintAudio` playback and pickup stop, and single-shot `Pickup`, `Return`, and pause-delayed `Complete` chimes, exiting cleanly with zero audio warnings at 60 FPS on the Iris 540. Final mix balance and listening comfort over speakers/headphones remain open for human playtesting.

---

## 6. Codebase Contract

> **Binding.** Implementers must not reference scenes, node paths, scripts,
> functions, signals, input actions, or autoloads that are not listed here
> without checking the code first and updating this section.

### Exists (verified at commit ae26bb1)

```gdscript
# scripts/game_settings.gd:4-31
signal changed
const PATH := "user://settings.cfg"
const MIN_SENSITIVITY := 0.001
const MAX_SENSITIVITY := 0.010
const MIN_FOV := 55.0
const MAX_FOV := 100.0
const DEFAULTS := { "mouse_sensitivity": 0.003, "invert_look": false, "field_of_view": 70.0,
	"fullscreen": false, "shadows": true }
var _values := DEFAULTS.duplicate()
# typed getters: mouse_sensitivity, invert_look, field_of_view, fullscreen, shadows

# scripts/game_settings.gd:33-91
func _ready() -> void:                       # load_settings(); node_added → _apply_light; _apply_window_mode()
func load_settings() -> void:
func set_preference(key: String, value: Variant) -> void:   # validates, applies, saves, emits changed
func save_settings() -> void:
func _validated(key: String, value: Variant) -> Variant:    # bool keys; floats use FOV bounds for "field_of_view", otherwise sensitivity bounds
func _apply_window_mode() -> void:
func _apply_light(node: Node) -> void:

# scripts/ui/settings_menu.gd:4-53
signal closed
@onready var sensitivity: HSlider = %MouseSensitivity
@onready var fov: HSlider = %FieldOfView
func _ready() -> void:     # configures slider ranges; connects value_changed/toggled to GameSettings.set_preference
func open() -> void:
func _input(event: InputEvent) -> void:      # ui_cancel / pause closes
func _close() -> void:
func _refresh() -> void:                     # set_value_no_signal / set_pressed_no_signal + value labels

# scripts/swimmer.gd:18-36
var controls_enabled := true
func float_height() -> float:                # Water.LEVEL - FLOAT_DEPTH (-0.1)
func is_at_surface() -> bool:                # y >= float_height() - 0.05
func is_underwater() -> bool:                # y < Water.LEVEL - 0.5

# scripts/bracelet.gd:5-40
signal swimmer_approached
signal swimmer_left
var _collected := false
func is_collected() -> bool:
func collect() -> void:                      # idempotent; set_process(false); light off; InspectArea monitoring off; hide()

# scripts/main.gd:57-112
func _process(delta: float) -> void:         # camera below Water.LEVEL → fog + UnderwaterTint; completion timer
func _pick_up_bracelet() -> void:
func _return_bracelet() -> void:
func _open_encounter_complete() -> void:

# scripts/ui/pause_menu.gd:4-49
signal resumed
func _pause() -> void:                       # get_tree().paused = true
func _resume() -> void:
func _quit_to_title() -> void:               # unpauses, changes to res://scenes/title_screen.tscn

# scripts/title_screen.gd:10-46 — TitleCamera stays above the water (y ≈ 5.5–8.5)
# scripts/water.gd:5 — const LEVEL := 0.0
# tools/autotest.gd:1-175 — shots 01_start_surface … 08_encounter_complete plus 04b_paused; _tap_action(), _hold(), _wait(), _shot()
```

### Scene nodes

```
scenes/pool_environment.tscn → PoolEnvironment (Node3D): WorldEnvironment, Sun, Pool, Lawn, Water, BraceletOwner
scenes/swimmer.tscn → Swimmer (CharacterBody3D, scripts/swimmer.gd) → CollisionShape3D, Model
scenes/bracelet.tscn → Bracelet (Node3D, scripts/bracelet.gd) → Model, Glint, GlintLight, InspectArea
scenes/main.tscn → Main → PoolEnvironment, Bracelet, Swimmer, CameraRig/Camera3D, HUD (UnderwaterTint, ControlsLabel, DiscoveryLabel, PromptLabel, CarryingLabel, EncounterComplete), PauseMenu
scenes/title_screen.tscn → TitleScreen → PoolEnvironment, TitleCamera, Menu (Card/Content/Buttons: PlayButton, SettingsButton, QuitButton; SettingsMenu)
scenes/ui/settings_menu.tscn → SettingsMenu → Center/Panel/Options: Heading, MouseSensitivityRow (+MouseSensitivityValue), MouseSensitivity, FieldOfViewRow (+FieldOfViewValue), FieldOfView, InvertLook, Fullscreen, Shadows, BackButton
scenes/ui/pause_menu.tscn → PauseMenu (CanvasLayer, process_mode = 3) → Overlay/Center/Card/Buttons, SettingsMenu
scenes/ui/encounter_complete.tscn → EncounterComplete → Card/Content/Buttons: ReturnToTitleButton, KeepSwimmingButton
```

### Project settings

```
project.godot → [autoload] InputActions = "*res://scripts/input_actions.gd", GameSettings = "*res://scripts/game_settings.gd"
project.godot → no [audio] section; audio/buses/default_bus_layout uses Godot's default path res://default_bus_layout.tres
export_presets.cfg → preset "Linux", export_filter = "all_resources", exclude_filter = "sdd/*, docs/*, LICENSE-ASSETS.md"
.gitignore → .godot/, build/
assets/branding/afternoon-at-the-pool.png.import → .import files are committed alongside assets
```

### Verified Ubuntu environment

```
Python 3 with standard-library wave/struct/math/random (numpy not installed — do not depend on it)
ffmpeg present at /usr/bin/ffmpeg (optional; not required by the generator)
Audio server: PipeWire 1.0.5 with WirePlumber
```

### Does not exist (do not reference)

- ~~Any `AudioStreamPlayer`, `AudioStreamPlayer3D`, audio bus, or sound file~~: none in the project.
- ~~`default_bus_layout.tres`, `assets/audio/`, `tools/generate_sounds.py`~~: created by this feature.
- ~~`UiSounds` autoload, `scripts/ui_sounds.gd`, `scripts/audio/`~~: created by this feature.
- ~~`master_volume`, `ambience_volume`, `effects_volume` settings keys~~: created by this feature.
- ~~Music players or a music bus~~: not planned.
- ~~Audio plugins and imported third-party samples~~: none in the baseline.

### To verify during implementation

- Whether `AudioStreamPlayer`/`AudioStreamPlayer3D` with `PROCESS_MODE_PAUSABLE` pause their playback automatically when `get_tree().paused = true` in Godot 4.7.2, or whether `stream_paused` must be set explicitly.
- Exact `.wav.import` keys for forward looping in Godot 4.7.2 (`edit/loop_mode`, `edit/loop_begin`, `edit/loop_end`) after the first import.
- That `UiSounds` can distinguish menu controls from any future gameplay `Range`/`BaseButton` (scope to nodes inside a `CanvasLayer` or the `SettingsMenu`, `PauseMenu`, `EncounterComplete`, and `TitleScreen/Menu` subtrees).
- Mouse-hover focus feedback: hovering does not move keyboard focus in Godot, so decide between `mouse_entered` ticks or focus-only ticks after a quick playtest.

---

## 7. Implementation notes

### Patterns to follow

- Keep scripts typed with `##` doc comments. Follow `GameSettings` for persistence and `node_added` wiring.
- Give the original cues a shared tone with soft attacks and distinct pitch or rhythm for discovery, pickup, return, and completion. Edit recording tails with short fades and keep menu ticks quiet against the pool sound.
- Keep files small: ambience loops about 8 s at 22 050 Hz; one-shots at 44 100 Hz under 1.5 s.
- Gameplay code calls small methods (`EncounterAudio` players' `play()`), never `AudioServer` directly. Only `GameSettings` (volumes) and `PoolAmbience` (low-pass) touch `AudioServer`.

### Risks

| Risk | Mitigation |
| --- | --- |
| The low-pass filter stays enabled after leaving the pool underwater. | `PoolAmbience._exit_tree()` disables it, and the title's own `PoolAmbience` recomputes it every frame. Autotest/probe covers **Quit to title** while underwater. |
| Splashes spam when bobbing at the waterline. | Hysteresis between `is_at_surface()` and `is_underwater()` plus per-sound cooldowns. |
| Edited loops click, or the recordings sound too busy for a quiet pool. | Compare loop joins and levels by ear on Ubuntu. Screen shortlisted edits for intrusive background noise before shipping. |
| Audio adds CPU load on the Iris 540 laptop. | Few players, short streams, no reverb. Record FPS against FEAT-002. |
| `UiSounds` ticks on programmatic focus (for example `grab_focus()` when a menu opens). | Skip the tick for the first focus change after a menu becomes visible. |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| Kenney Interface Sounds | 1.0, CC0 1.0 | Three menu samples. |
| Selected Freesound recordings | CC0 1.0 per source | Edited water ambience and swimmer effects. |

---

## 8. Decisions and source review

- [x] Use the existing Pool Audio milestone #3.
- [x] Defer music to a separate spec.
- [x] Include Master volume, Ambience volume, and Effects volume.
- [x] Use the hybrid approach. Emmanuel authorized downloading the shortlisted water recordings and Kenney Interface Sounds for review.
- [x] Emmanuel approved FEAT-004 and the shortlisted sources below, choosing the dock recording for the surface loop.

| Game sounds | Approved source | Preparation notes |
| --- | --- | --- |
| Surface loop | [WavesOnTheShore.wav, richardemoore](https://freesound.org/people/richardemoore/sounds/260263/) | Gentle lapping recorded by a dock. Start with 0:09–0:19 at a stable level. |
| Underwater loop | [Aquatic sound of a water flow in a swimming pool, Félix Blume](https://freesound.org/people/felix.blume/sounds/209302/) | Start with a steady stretch around 1:21–1:31. Check the loop seam and overall tone with the in-game low-pass filter. |
| Strokes and resurfacing | [POOL SWIMMING R-L, tbsounddesigns](https://freesound.org/people/tbsounddesigns/sounds/530158/) | Audition short events in the 0:03–0:10 section for regular strokes and a distinct surfacing cue. |
| Dive splash | [Water Splash, recorded by Sara Lana and published by Félix Blume](https://freesound.org/people/felix.blume/sounds/434978/) | Strong transient in the first second. Use a short edit and set its level in context. |
| Bubbles | [Aquatic sound of some bubble in a swimming pool, Félix Blume](https://freesound.org/people/felix.blume/sounds/208816/) | Try short edits from the first few seconds, listening for clean bubbles between the louder impacts. |
| Menu focus, confirm, and slider | [Interface Sounds 1.0, Kenney](https://kenney.nl/assets/interface-sounds) | Selected clips are `select_008.ogg`, `confirmation_003.ogg`, and `tick_002.ogg`, respectively. |
| Glint, pickup, return, and completion | Original cues | Generate four coordinated cues, with distinct responses for the three encounter events. |

External candidates have CC0 1.0 source notices. Record the adopted files even when attribution is optional. The source review compared duration, levels, and transients using the public Freesound previews and the original Kenney archive. The Freesound source WAVs require sign-in. Final trims, mix levels, and loop joins require listening in the game.

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 2026-12-07 | Emmanuel Arroyo | First draft covering generated sounds, bus layout, underwater muffling, swimmer/glint/encounter effects, UI feedback, and volume settings. |
| 0.2 | 2026-12-07 | Codex | Recorded the milestone and three volume controls, plus the chosen hybrid approach and proposed CC0 shortlist. |
| 1.0 | 2026-12-07 | Emmanuel Arroyo | Approved the hybrid source list and selected the dock recording for the surface loop. |
| 1.1 | 2026-12-07 | Antigravity | Shipped Modules 1–3 through PRs #27–#31 and verified the integrated Ubuntu build (`e701786`). |
