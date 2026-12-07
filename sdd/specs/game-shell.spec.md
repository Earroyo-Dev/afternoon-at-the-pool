# Feature Specification: Game shell

**Feature ID**: FEAT-001
**Date**: 2026-12-06
**Author**: Emmanuel Arroyo
**Status**: shipped
**GitHub**: [First Playable milestone](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1)
**Design baseline**: commit c21aafd
**Shipped and tested**: 2026-12-06, integrated build bfab23f

---

## 1. Player experience

### Problem

The game drops the player straight into the pool. There is no title screen, no way to pause, and no settings. Esc only releases the mouse, and the only way to quit is to close the window. Mouse sensitivity is fixed in code, and players on integrated graphics cannot turn off expensive effects.

### Goals

- Launching the game shows a title screen over a slow, live camera shot of the pool, with the game's name and the options **Play**, **Settings**, and **Quit**.
- During play, Esc (or Start on a gamepad) pauses the game and opens a pause menu: **Resume**, **Settings**, **Quit to title**, and **Quit game**.
- A single settings screen, reachable from both menus, lets the player change:
  - mouse sensitivity
  - invert vertical look
  - field of view
  - fullscreen or windowed
  - shadows on or off
- Settings are saved and restored the next time the game starts.
- Every menu works with the mouse, the keyboard, and a gamepad.

### Out of scope

- Save slots, a "Continue" option, or a game selector. There is no progress to save until the bracelet can be returned (later First Playable issues).
- Audio volume. The game has no sound yet; add a volume control when audio arrives.
- Rebinding controls.
- An Ubuntu launcher, desktop entry, or exported build. These belong in a separate spec.
- Translations. All text is English.

---

## 2. Design

### Overview

Two autoloads hold state that every scene needs: `InputActions` registers the input map, and `GameSettings` loads, applies, and saves player settings. The pool's static world (sky, light, basin, lawn, water) moves into its own scene, `pool_environment.tscn`, so the gameplay scene and the title screen share it. A new title scene becomes the project's main scene and shows that world through a slowly moving camera. The settings screen is one reusable scene. The pause menu lives inside the pool scene and keeps working while the scene tree is paused.

### Flow between scenes

```
Boot splash (bracelet art)
   │
   ▼
Title screen ──Play──▶ Pool (main.tscn) ──Esc / Start──▶ Pause menu
   │    ▲                                                   │
   │    └─────────────────Quit to title─────────────────────┤
   ├──Settings──▶ Settings screen ◀──Settings───────────────┤
   └──Quit──▶ exit                         Resume ◀─────────┘
```

### Scene and node structure

```
res://scenes/pool_environment.tscn   (moved out of main.tscn, unchanged)
└── PoolEnvironment (Node3D)
    ├── WorldEnvironment
    ├── Sun (DirectionalLight3D, group shadow_casters)
    ├── Pool (CSGCombiner3D): Deck, Basin, BoardStand, DivingBoard
    ├── Lawn (CSGCombiner3D): Ground, DeckOpening
    └── Water (MeshInstance3D)

res://scenes/title_screen.tscn
└── TitleScreen (Node3D) ← scripts/title_screen.gd
    ├── PoolEnvironment (instance of pool_environment.tscn)
    ├── TitleCamera (Camera3D, current) ← moves slowly along a path above the water
    └── Menu (CanvasLayer)
        ├── Logo (TextureRect: assets/branding/afternoon-at-the-pool.png)
        ├── Title (Label: "Afternoon at the Pool")
        ├── Buttons (VBoxContainer): PlayButton, SettingsButton, QuitButton
        └── SettingsMenu (instance of settings_menu.tscn, hidden)

res://scenes/ui/settings_menu.tscn
└── SettingsMenu (Control) ← scripts/ui/settings_menu.gd
    ├── MouseSensitivity (HSlider)
    ├── InvertLook (CheckButton)
    ├── FieldOfView (HSlider)
    ├── Fullscreen (CheckButton)
    ├── Shadows (CheckButton)
    └── BackButton (Button)

res://scenes/ui/pause_menu.tscn
└── PauseMenu (CanvasLayer, process_mode = Always, layer above HUD) ← scripts/ui/pause_menu.gd
    ├── Dim (ColorRect)
    ├── Buttons (VBoxContainer): ResumeButton, SettingsButton, QuitToTitleButton, QuitButton
    └── SettingsMenu (instance of settings_menu.tscn, hidden)
```

`scenes/main.tscn` replaces its world nodes with a `PoolEnvironment` instance and gains a `PauseMenu` instance. `Bracelet`, `Swimmer`, `CameraRig`, and `HUD` stay in `main.tscn`.

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `project.godot` → `application/run/main_scene` | modify | Points to `res://scenes/title_screen.tscn` instead of `main.tscn`. |
| `project.godot` → `[autoload]` | add | `InputActions` and `GameSettings`. |
| `project.godot` → `application/boot_splash/*` | add | Boot splash shows the bracelet art on a turquoise background. |
| `scripts/main.gd` | modify | Input registration moves to `InputActions`. The Esc handler that frees the mouse is replaced by the pause menu. The `--autotest` hook stays. |
| `scripts/camera_rig.gd` | modify | Reads sensitivity, inverted look, and field of view from `GameSettings` instead of only the exported default. |
| `scenes/main.tscn` | modify | World nodes move to `pool_environment.tscn`. Adds `PauseMenu`. Updates `HUD/ControlsLabel` text (Esc now pauses). |
| `scripts/main.gd:35` | modify | `$WorldEnvironment` becomes `$PoolEnvironment/WorldEnvironment`. |
| `Sun` | read | `GameSettings` toggles `shadow_enabled` through the `shadow_casters` group, not a hard-coded path. |
| `tools/autotest.gd` | modify | Still starts in the pool (see section 4). |
| `README.md` | modify | Controls table: Esc and Start pause. |

### Autoloads and data

**`InputActions`** (`scripts/input_actions.gd`)

- Registers every action in `_enter_tree`, so the actions exist before any scene loads. The binding tables move unchanged from `scripts/main.gd`.
- Adds the action `pause`, bound to Esc and the gamepad Start button.

**`GameSettings`** (`scripts/game_settings.gd`)

- Properties: `mouse_sensitivity: float` (default `0.003`, the current value in `camera_rig.gd`), `invert_look: bool` (default `false`), `field_of_view: float` (degrees, default `70.0` as in `main.tscn`, range 55 to 100), `fullscreen: bool` (default `false`), `shadows: bool` (default `true`).
- Signal: `changed`, emitted after any value changes.
- `load_settings()` at startup and `save_settings()` after each change, using `ConfigFile` at `user://settings.cfg` under the section `[settings]`. A missing or unreadable file falls back to the defaults.
- Applies `fullscreen` through `DisplayServer.window_set_mode`.
- Applies `shadows` to every `DirectionalLight3D` in the group `shadow_casters` when the setting changes and when a scene loads.
- The gameplay camera (`CameraRig/Camera3D`) applies `field_of_view` on `changed` and at startup. The title camera keeps its own fixed framing.

### Title camera

- `TitleCamera` glides slowly and continuously above the water, for example along a wide loop around the diving board end, always looking at the pool. One loop takes about a minute and repeats without a visible jump.
- It stays above the water, so the underwater fog never turns on in the title screen.
- The bracelet is not part of the title scene; the glint stays a discovery for play.
- The `shadows` setting applies to the title screen as it does to gameplay, which helps on integrated graphics.

### Input actions

| Action | Default binding | Used by |
| --- | --- | --- |
| `pause` (new) | Esc, gamepad Start | Pause menu (open and close) |
| `ui_accept`, `ui_cancel`, `ui_up`, `ui_down` (built in) | Godot defaults | Menu navigation; `ui_cancel` acts as Back in settings |
| Existing movement, camera, `dive`, `rise` | unchanged | Swimmer and camera |

### Pause behavior

- Opening the pause menu sets `get_tree().paused = true`, shows the mouse, and focuses **Resume**.
- Resuming unpauses and captures the mouse again.
- **Quit to title** unpauses before changing scenes, so the title screen is not frozen.
- The pause menu does not open from the title screen or while the settings screen is showing.

---

## 3. Modules

### Module 0: Shared pool world

- **Files**: `scenes/pool_environment.tscn`, `scenes/main.tscn`, `scripts/main.gd`
- **Responsibility**: move `WorldEnvironment`, `Sun`, `Pool`, `Lawn`, and `Water` out of `main.tscn` into their own scene without changing how the pool looks or plays; add `Sun` to the `shadow_casters` group.
- **Depends on**: nothing. The autotest screenshots before and after should match.

### Module 1: Autoloads

- **Files**: `scripts/input_actions.gd`, `scripts/game_settings.gd`, `project.godot`, `scripts/main.gd`
- **Responsibility**: register input actions and the `pause` action globally; load, apply, and save settings.
- **Depends on**: nothing.

### Module 2: Settings screen

- **Files**: `scenes/ui/settings_menu.tscn`, `scripts/ui/settings_menu.gd`, `scripts/camera_rig.gd`
- **Responsibility**: edit the five settings and apply them immediately; emit `closed` on Back.
- **Depends on**: Modules 0 and 1.

### Module 3: Title screen and boot splash

- **Files**: `scenes/title_screen.tscn`, `scripts/title_screen.gd`, `project.godot`
- **Responsibility**: first screen of the game over the live pool shot; slow title camera; Play, Settings, and Quit; boot splash; main scene change; route `--autotest` straight to the pool.
- **Depends on**: Modules 0, 1, and 2.

### Module 4: Pause menu

- **Files**: `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd`, `scenes/main.tscn`, `scripts/main.gd`, `README.md`
- **Responsibility**: pause and resume, settings from the pause menu, quit to title, quit the game; update the controls text and README.
- **Depends on**: Modules 1 and 2. Can run in parallel with Module 3.

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors.
- `godot --path . --always-on-top -- --autotest --shots=<folder>` still plays the encounter. Because the title screen becomes the main scene, `title_screen.gd` must change straight to `main.tscn` when `--autotest` is in `OS.get_cmdline_user_args()`.
- Add an autotest step that opens the pause menu (by pressing `pause`) and saves a screenshot, then resumes.

### Playtest on Ubuntu

1. Launch with `godot --path .`. The boot splash shows the bracelet, then the title screen. Watch a full camera loop: it moves smoothly, stays above the water, and repeats without a jump.
2. Use only the keyboard to reach Settings, change the mouse sensitivity, go back, and press Play.
3. In the pool, check that looking around uses the new sensitivity, that inverted look works when enabled, and that changing the field of view widens or narrows the view.
4. Press Esc: the game freezes, the mouse appears, and the pause menu shows with Resume focused.
5. Toggle shadows and fullscreen from the pause menu's Settings and check that both apply immediately.
6. Resume, then pause again and choose Quit to title. The title screen responds normally.
7. Quit and relaunch. The changed settings are still applied.
8. Repeat steps 2 to 6 with a gamepad, if one is available.

### Edge cases

- `user://settings.cfg` missing, empty, or containing invalid values: the game starts with defaults and no errors.
- Pressing Esc while the settings screen is open goes back to the pause menu, not straight to the game.
- Pausing while diving and resuming: the swimmer keeps its position and does not jump.
- Alt-Tab while paused: the game stays paused.

---

## 5. Acceptance criteria

- [x] The game opens on a title screen with Play, Settings, and Quit.
- [x] Esc or Start pauses the game; the pause menu offers Resume, Settings, Quit to title, and Quit game.
- [x] The title screen shows the pool through a slow, looping live camera that stays above the water.
- [x] Mouse sensitivity, inverted look, field of view, fullscreen, and shadows can be changed from both menus and apply immediately.
- [x] The pool looks and plays the same after its world moves into `pool_environment.tscn`.
- [x] Settings persist across launches in `user://settings.cfg`.
- [x] Every menu can be used with mouse, keyboard, and gamepad.
- [x] The autotest still plays the encounter and also captures the pause menu.
- [x] The game imports and launches without errors.
- [x] README controls table and in-game controls text are updated.

---

## Shipped build verification

The integrated Ubuntu build imported and launched in Godot 4.7.2 on an Intel Iris 540. Eight inspected frames covered surface swimming, the dive, bracelet recognition, pause and resurfacing. The paused swimmer held position. Returning to the title from underwater cleared the fog. At 1280×720 the live title averaged 59.4 FPS with shadows and 60.1 without. Separate samples measured 50 FPS in Settings and 59 FPS while paused. Menu tests exercised keyboard, mouse and simulated gamepad input. Hardware controller feel and a manual Alt-Tab round trip remain for human playtesting. Window focus loss and regain were exercised through engine notifications.

## 6. Codebase Contract

### Exists (verified at commit c21aafd)

```gdscript
# scripts/main.gd:1
extends Node3D

# scripts/main.gd:7-31 — binding tables to move into InputActions
const KEY_BINDINGS := { "move_forward": [KEY_W, KEY_UP], "move_back": [...], "move_left": [...],
	"move_right": [...], "rise": [KEY_SPACE], "dive": [KEY_CTRL, KEY_C] }
const JOY_AXIS_BINDINGS := { ...movement, camera_up/down/left/right, "dive": [JOY_AXIS_TRIGGER_RIGHT, 1.0] }
const JOY_BUTTON_BINDINGS := { "rise": JOY_BUTTON_A, "dive": JOY_BUTTON_B }

# scripts/main.gd:40
func _enter_tree() -> void:          # calls _register_input_actions()

# scripts/main.gd:44
func _ready() -> void:               # connects Bracelet signals; "--autotest" adds tools/autotest.gd, otherwise captures the mouse

# scripts/main.gd:60
func _unhandled_input(event: InputEvent) -> void:   # ui_cancel frees the mouse; a mouse click captures it

# scripts/main.gd:75
func _register_input_actions() -> void:
# scripts/main.gd:96
func _ensure_action(action: StringName) -> void:    # InputMap.add_action(action, 0.2)

# scripts/camera_rig.gd:19
@export var mouse_sensitivity := 0.003
# scripts/camera_rig.gd:22-23
var yaw := 0.0
var pitch := -0.3
# scripts/camera_rig.gd:42 — mouse look only while the mouse is captured
func _unhandled_input(event: InputEvent) -> void:

# scripts/swimmer.gd:30
func is_underwater() -> bool:

# scripts/water.gd:1
class_name Water   # const LEVEL := 0.0

# tools/autotest.gd:11 — assumes its parent is the pool's Main node
@onready var _main: Node3D = get_parent()
```

### Scene nodes

```
scenes/main.tscn → Main (Node3D, scripts/main.gd)
scenes/main.tscn → WorldEnvironment (WorldEnvironment)
scenes/main.tscn → Sun (DirectionalLight3D, shadow_enabled = true)
scenes/main.tscn → Swimmer (instance of scenes/swimmer.tscn)
scenes/main.tscn → CameraRig (Node3D, scripts/camera_rig.gd) → Camera3D (current = true, fov = 70.0)
scenes/main.tscn → Pool (CSGCombiner3D, use_collision) → Deck, Basin, BoardStand, DivingBoard
scenes/main.tscn → Lawn (CSGCombiner3D) → Ground, DeckOpening
scenes/main.tscn → Water (MeshInstance3D, shaders/water.gdshader)
scenes/main.tscn → HUD (CanvasLayer) → UnderwaterTint (ColorRect), ControlsLabel (Label), DiscoveryLabel (Label)
scenes/main.tscn → Bracelet (instance of scenes/bracelet.tscn)
```

### Project settings

```
project.godot → application/run/main_scene = "res://scenes/main.tscn"
project.godot → application/config/icon = "res://assets/branding/afternoon-at-the-pool.png"
project.godot → display/window/size/viewport_width = 1280, viewport_height = 720
project.godot → config/features = PackedStringArray("4.7", "Forward Plus")
```

### Does not exist (do not reference)

- ~~`[autoload]` section in `project.godot`~~: there are no autoloads yet.
- ~~`InputActions`, `GameSettings`~~: created by this feature.
- ~~`pause` input action~~: created by this feature.
- ~~`scenes/title_screen.tscn`, `scenes/pool_environment.tscn`, `scenes/ui/`, `scripts/ui/`~~: created by this feature.
- ~~A camera path, `Path3D`, or `AnimationPlayer` in any scene~~: none yet; the title camera adds whichever it uses.
- ~~`user://settings.cfg`~~: written by this feature.
- ~~Audio buses, sounds, or music~~: none in the project.
- ~~`shadow_casters` group~~: created by this feature.
- ~~A theme resource (`.tres`) for UI~~: none; the HUD uses per-node theme overrides.
- ~~Input actions in `project.godot` `[input]`~~: actions are registered in code, not in the project file.

### To verify during implementation

- Whether `CanvasLayer.process_mode = PROCESS_MODE_ALWAYS` is enough for the pause menu's buttons to receive input while paused in Godot 4.7, or whether its child `Control` nodes also need it.
- Whether the glint shader in `shaders/glint.gdshader` keeps animating while paused (it uses `TIME`). Acceptable either way; note the result.

---

## 7. Implementation notes

### Patterns to follow

- Keep scripts typed and documented with `##` comments, as in `scripts/swimmer.gd` and `scripts/camera_rig.gd`.
- Register actions in code with `physical_keycode`, following `scripts/main.gd:75`.
- Menus set initial focus with `grab_focus()` so keyboard and gamepad navigation work without the mouse.
- Reuse the HUD label style (outline, size overrides) or introduce one shared theme. If a theme is added, list it in this contract.
- Use signals between the settings screen and its parent (`closed`) instead of reaching into parents with `get_parent()`.

### Risks

| Risk | Mitigation |
| --- | --- |
| Moving input registration breaks the swimmer or camera. | Move the tables unchanged and run the autotest before and after. |
| The autotest starts on the title screen and stalls. | Route `--autotest` from the title screen straight to the pool. |
| Fullscreen on Wayland behaves differently from X11. | Playtest on the user's Wayland session. |
| Moving the world nodes changes node paths used by scripts or the autotest. | Search for `WorldEnvironment`, `Sun`, `Pool`, and `Water` paths before moving, and compare autotest screenshots. |
| The live title scene is slow on integrated graphics. | Measure fps on the Intel Iris 540; the `shadows` setting also applies to the title. |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| none | | Built-in Godot nodes only. The existing bracelet art is original. |

---

## 8. Open questions

- [x] Title screen background — *Owner: Emmanuel*: a slow, live camera over the pool.
- [x] GitHub tracking — *Owner: Emmanuel*: add the issues to the First Playable milestone.
- [x] Settings list — *Owner: Emmanuel*: add field of view to the original four.

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 2026-12-06 | Emmanuel Arroyo | First draft (written with Claude Code) |
| 0.2 | 2026-12-06 | Emmanuel Arroyo | Live pool title camera, field of view setting, First Playable milestone; approved |
| 1.0 | 2026-12-06 | Codex | Shipped modules 0–4 through PRs #7–#11 and verified the integrated Ubuntu build. |
