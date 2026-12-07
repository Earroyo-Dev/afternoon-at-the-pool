# Feature Specification: Return the bracelet

**Feature ID**: FEAT-002
**Date**: 2026-12-07
**Author**: Emmanuel Arroyo
**Status**: shipped
**GitHub**: [First Playable milestone](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1)
**Proposal**: [`sdd/proposals/dialogue.brainstorm.md`](../proposals/dialogue.brainstorm.md) (Option B — custom `.tres` resources)
**Verified against**: commit a011381
**Shipped and tested**: 2026-12-07, integrated build 4b7d1ba

---

## 1. Player experience

### Problem

The swimmer can spot a glint beneath the diving board, dive down, and recognize an orange cord bracelet with a tiny blue fish bead, but nothing can be done with it yet. There is no way to pick up the bracelet, nobody waiting by the pool who lost it, and no way to complete the First Playable encounter loop.

### Goals

- When the swimmer is close enough to recognize the bracelet underwater, pressing an interaction control (**E** on keyboard, **X** on a gamepad) picks it up: the bracelet disappears from the pool floor, its glint and light turn off, and the HUD indicates that the swimmer is carrying it.
- A poolside girl built from 3D primitives stands at the north edge of the pool near the diving board, rubbing her bare wrist, visible from afar on the live title screen and up close during play. Approaching her at the surface before picking up the bracelet displays her hint, preserving the README reference line: *“It slipped off when I jumped in.”*
- Approaching the girl at the surface while carrying the bracelet displays her question (*“Did you find my fish?”*) and prompts the player to give it back. Pressing the same interaction control hands the bracelet over.
- Upon receiving the bracelet, the girl speaks a thank-you line and shows a clear visible reaction (stopping her wrist-rubbing, wearing the bracelet on her wrist, and raising her arms happily). After a short beat so the player can read her reply and see her reaction, an encounter-complete card appears with **Return to title** (default focus) and **Keep swimming**.
- Dialogue lines live in an Inspector-editable custom Godot resource (`.tres`) read by a small dialogue reader, while live encounter state (`LOOKING`, `CARRYING`, `RETURNED`) lives in gameplay code and resets cleanly whenever a new swim starts from the title screen.

### Out of scope

- Saving or persisting encounter progress across sessions (`user://settings.cfg` continues to store only player preferences).
- Sound effects, voice acting, or music.
- Additional lost items or inventory slots beyond this single bracelet.
- Other swimmers or branching multi-choice conversations.
- Third-party plugins, 3D models, fonts, or textures.

---

## 2. Design

### Overview

`Main` (`scripts/main.gd`) owns the three-state encounter lifecycle (`LOOKING`, `CARRYING`, `RETURNED`) so state exists only for the active swim and resets automatically when returning to `title_screen.tscn` and starting again. `InputActions` registers a single new `interact` action (`E` / gamepad `X`) used both underwater to pick up the bracelet and at the surface to hand it back.

Dialogue follows the accepted Option B from `sdd/proposals/dialogue.brainstorm.md`: a typed `EncounterDialogue` resource (`scripts/dialogue/encounter_dialogue.gd`), saved as `resources/dialogue/bracelet_owner.tres`, holds English speaker lines editable in the Godot Inspector, and a small `DialogueReader` helper (`scripts/dialogue/dialogue_reader.gd`) selects the line for the current state and logs a warning if an expected line is left blank without blocking completion.

A new original primitive character scene, `scenes/bracelet_owner.tscn`, sits on the north pool coping beside the diving board inside `scenes/pool_environment.tscn` (`PoolEnvironment/BraceletOwner`). Sharing her through `PoolEnvironment` makes her visible from afar in `TitleScreen`'s orbiting pool shot as well as during gameplay in `Main`, while keeping a single canonical 3D placement and resetting her pose automatically whenever `TitleScreen` or `Main` reloads. `Bracelet` (and its glint) stays in `scenes/main.tscn` so the underwater glint remains a gameplay discovery. `BraceletOwner`'s `TalkArea` tracks when the swimmer body is inside range, while `BraceletOwner` checks `swimmer.is_at_surface()` so underwater passes never trigger surface dialogue and rising straight up in front of her engages cleanly once per surface visit.

### Scene and node structure

```
res://scenes/bracelet_owner.tscn   (new)
└── BraceletOwner (Node3D) ← scripts/bracelet_owner.gd
    ├── Model (Node3D)             ← primitive meshes (torso, head, hair, legs, arms)
    │   └── RightArm / LeftWrist   ← idle wrist-rubbing motion; happy pose on return
    │       └── ReturnedBracelet (Node3D, hidden until handover)
    └── TalkArea (Area3D, collision_layer = 0, collision_mask = 2)
        └── CollisionShape3D (SphereShape3D)

res://scenes/ui/encounter_complete.tscn   (new)
└── EncounterComplete (Control, theme = pool_menu_theme.tres, hidden) ← scripts/ui/encounter_complete.gd
    └── Card (PanelContainer)
        └── Content (VBoxContainer)
            ├── Heading (Label: "Encounter complete")
            ├── SummaryLabel (Label)
            └── Buttons (VBoxContainer)
                ├── ReturnToTitleButton (Button: "Return to title")
                └── KeepSwimmingButton (Button: "Keep swimming")

res://scenes/pool_environment.tscn   (modified)
└── PoolEnvironment (Node3D)
    ├── WorldEnvironment, Sun, Pool, Lawn, Water (unchanged)
    └── BraceletOwner (instance of bracelet_owner.tscn, near north coping beside DivingBoard)

res://scenes/main.tscn   (modified)
└── Main (Node3D) ← scripts/main.gd
    ├── PoolEnvironment (instance of pool_environment.tscn, now includes BraceletOwner)
    ├── Bracelet (instance of bracelet.tscn)
    ├── Swimmer (instance of swimmer.tscn)
    ├── CameraRig (Node3D) → Camera3D
    ├── HUD (CanvasLayer, layer = 1)
    │   ├── UnderwaterTint (ColorRect)
    │   ├── ControlsLabel (Label, updated with E / X: interact)
    │   ├── DiscoveryLabel (Label, top-center: inspection text and owner dialogue)
    │   ├── PromptLabel (Label, below DiscoveryLabel: contextual "Press E / X..." hint)
    │   ├── CarryingLabel (Label, top-right: "Carrying: Fish bracelet", hidden until pickup)
    │   └── EncounterComplete (instance of encounter_complete.tscn, hidden)
    └── PauseMenu (instance of pause_menu.tscn, layer = 4, above HUD)
```

### Flow between encounter states and scenes

```
TitleScreen ──Play──▶ Main (State.LOOKING)
  ▲                     ├── Approach girl at surface ──▶ Hint: "It slipped off when I jumped in."
  │                     ├── Dive to Bracelet + Interact (E / X)
  │                     ▼
  │                   Main (State.CARRYING) — Bracelet & glint off, HUD shows CarryingLabel
  │                     ├── Approach girl at surface ──▶ "Did you find my fish?" + handover prompt
  │                     ├── Interact (E / X) at surface
  │                     ▼
  │                   Main (State.RETURNED) — Girl wears bracelet, reacts happily, speaks reply
  │                     │   (short pause-safe beat ~1.8s)
  │                     ▼
  └────Return to title── EncounterComplete card (or PauseMenu ──Quit to title)
```

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `scripts/input_actions.gd` | modify | Add `"interact"` to `KEY_BINDINGS` (`[KEY_E]`) and `JOY_BUTTON_BINDINGS` (`JOY_BUTTON_X`). |
| `scripts/bracelet.gd` | modify | Add `collect()` / `is_collected()` to hide visuals, zero `GlintLight`, stop `_process`, and disable `InspectArea` monitoring once picked up. |
| `scenes/pool_environment.tscn` | modify | Instance `BraceletOwner` near the diving board (`Vector3(-2.4, 0.3, -12.55)`) so she appears both from afar on `TitleScreen` and in `Main`. |
| `scenes/main.tscn` | modify | Add `PromptLabel`, `CarryingLabel`, and `EncounterComplete` to `HUD`, and update `ControlsLabel`. |
| `scripts/main.gd` | modify | Track `State { LOOKING, CARRYING, RETURNED }`, handle `interact`, connect `$PoolEnvironment/BraceletOwner`, drive `DiscoveryLabel`, `PromptLabel`, `CarryingLabel`, owner dialogue via `DialogueReader`, handover reaction, and completion card. |
| `scripts/swimmer.gd` | modify | Add `var controls_enabled := true` so movement and vertical input stay idle while `EncounterComplete` owns focus in the live unpaused pool. |
| `scripts/ui/pause_menu.gd` | modify | Emit `resumed` (or preserve visible mouse mode when a HUD modal is open) so pausing and resuming over `EncounterComplete` keeps the cursor visible and button focus intact. |
| `tools/autotest.gd` | modify | Play through the surface hint, dive, pause check, bracelet pickup, resurfacing, handover, owner reaction, and encounter-complete card, saving screenshots and asserting each step. |
| `README.md` | modify | Add `Interact` (`E` / `X`) to the controls table and update the Development status paragraph once FEAT-002 ships. |

### Signals, resources, and encounter state

**`EncounterDialogue` resource** (`scripts/dialogue/encounter_dialogue.gd` → `resources/dialogue/bracelet_owner.tres`)

- `class_name EncounterDialogue extends Resource`
- Inspector properties:
  - `@export var speaker_name := "Girl"`
  - `@export_multiline var hint_line := "It slipped off when I jumped in."`
  - `@export_multiline var carrying_line := "Did you find my fish?"`
  - `@export_multiline var returned_line := "My blue fish! Thank you—I thought it was gone for good."`
  - `@export_multiline var after_return_line := "It feels much safer back on my wrist."`

**`DialogueReader` helper** (`scripts/dialogue/dialogue_reader.gd`)

- `class_name DialogueReader extends RefCounted`
- Validates an `EncounterDialogue` resource when `Main` loads (`validate(dialogue: EncounterDialogue, source: String) -> PackedStringArray`), logging `push_warning` with the missing field name if a required line (`hint_line`, `carrying_line`, `returned_line`) is blank, while returning safe trimmed strings so an empty line never blocks pickup or handover.
- Selects the surface approach line (`hint_line`, `carrying_line`, or `after_return_line`) and the handover response (`returned_line`) from the encounter state passed in by `Main`.

**`Bracelet` (`scripts/bracelet.gd`)**

- Keeps `swimmer_approached` and `swimmer_left`.
- Adds `collect() -> void` and `is_collected() -> bool`: idempotently hides the bracelet, sets `_light.light_energy = 0.0`, disables `_process`, and disables `$InspectArea` monitoring so no further proximity signals fire.

**`BraceletOwner` (`scripts/bracelet_owner.gd`)**

- `@export var dialogue: EncounterDialogue`
- Signals:
  - `swimmer_engaged_at_surface` — emitted once when the swimmer transitions into `(inside TalkArea) and swimmer.is_at_surface()`.
  - `swimmer_disengaged` — emitted once when the swimmer leaves `TalkArea` or dives below the surface (`not swimmer.is_at_surface()`).
- Methods:
  - `is_swimmer_engaged_at_surface() -> bool`
  - `show_bracelet_returned() -> void` — stops the idle wrist-rubbing animation, reveals `ReturnedBracelet` on her wrist, and moves her arms/posture into a celebratory reaction.

**`EncounterComplete` (`scripts/ui/encounter_complete.gd`)**

- Signals: `return_to_title_requested`, `keep_swimming_requested`.
- Methods: `open() -> void` (shows card, sets `Input.mouse_mode = Input.MOUSE_MODE_VISIBLE`, calls `%ReturnToTitleButton.grab_focus()`), `close() -> void`, `restore_focus() -> void`.

### States and edge cases

| Situation | `LOOKING` (before pickup) | `CARRYING` (holding bracelet) | `RETURNED` (after handover) |
| --- | --- | --- | --- |
| **Bracelet on pool floor** | Visible and glinting; `InspectArea` shows description + `"Press E / X to pick up"`. | Hidden, glint and `OmniLight3D` off, `InspectArea` disabled. | Hidden, glint and `OmniLight3D` off, `InspectArea` disabled. |
| **Carrying HUD indicator** | Hidden. | Visible (`"Carrying: Fish bracelet"`). | Hidden. |
| **Approach girl at surface** | Shows `hint_line` (*“It slipped off when I jumped in.”*); no handover prompt. | Shows `carrying_line` (*“Did you find my fish?”*) + `"Press E / X to give the bracelet"`. | Girl wears bracelet in happy pose; shows `after_return_line` if approached while swimming on, with no handover prompt. |
| **Pass beneath girl underwater** | `swimmer.is_at_surface()` is `false`: no dialogue or prompt triggers. Rising to the surface inside `TalkArea` engages once at the surface. | `swimmer.is_at_surface()` is `false`: no dialogue or handover prompt; `interact` does nothing underwater near her. | No prompt or re-trigger underwater. |
| **Remain beside girl at surface** | `_engaged_at_surface` stays `true`: hint stays steady without re-triggering every frame. | Line and prompt stay steady until the swimmer leaves, dives, or presses `interact`. | Reaction and thank-you line play once; completion beat runs once. |
| **Press `interact` twice** | First press inside `InspectArea` transitions immediately to `CARRYING` and disables `InspectArea`; second press and key-echoes are ignored. | First press at surface beside girl transitions immediately to `RETURNED`; second press during reaction or completion beat is ignored. | Ignored (`_state == RETURNED`). |
| **Pause and resume (`Esc` / `Start`)** | Freezes swimmer, glint light pulse, and girl wrist animation; resuming preserves current HUD prompt/text. | Freezes scene and preserves carrying indicator and surface prompt on resume. | Pausing during the reaction beat freezes the beat timer (`_process` delta, not an always-processing timer). Pausing and resuming while `EncounterComplete` is open restores `MOUSE_MODE_VISIBLE` and button focus. |
| **Start another game from title** | `Quit to title` → `Play` loads a fresh `main.tscn` in `LOOKING`. | `Quit to title` → `Play` discards carried state and restores the glinting bracelet on the pool floor. | `Return to title` (or `Quit to title`) → `Play` resets state to `LOOKING`, bracelet to floor, and girl to rubbing her bare wrist. |

### Input actions

| Action | Default binding | Used by |
| --- | --- | --- |
| `interact` (new) | `E`, gamepad `X` (`JOY_BUTTON_X`) | Pick up bracelet underwater; hand bracelet to its owner at the surface |
| `pause` (existing) | `Esc`, gamepad `Start` | Open and close `PauseMenu` |
| `ui_accept`, `ui_cancel`, `ui_up`, `ui_down` (existing) | Keyboard + `JOY_BUTTON_A` / `JOY_BUTTON_B` | Navigate and activate `EncounterComplete` and `PauseMenu` buttons |
| `move_*`, `dive`, `rise`, `camera_*` (existing) | Unchanged | Swimmer movement and third-person camera |

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: Interact input and bracelet pickup

- **Files**: `scripts/input_actions.gd`, `scripts/bracelet.gd`, `scenes/main.tscn`, `scripts/main.gd`, `tools/autotest.gd`, `README.md`
- **Responsibility**: Register the `interact` action (`E` and gamepad `X`); add encounter state (`LOOKING`, `CARRYING`, `RETURNED`), `PromptLabel`, and `CarryingLabel` to `Main`/`HUD`; allow picking up the bracelet inside `InspectArea` so the bracelet and its glint disappear and the HUD indicates it is carried; update `HUD/ControlsLabel` and the `README.md` controls table; extend `autotest.gd` to pick up the bracelet and verify the floor and HUD state.
- **Depends on**: nothing.

### Module 2: Dialogue resource and poolside owner hint

- **Files**: `scripts/dialogue/encounter_dialogue.gd`, `scripts/dialogue/dialogue_reader.gd`, `resources/dialogue/bracelet_owner.tres`, `scenes/bracelet_owner.tscn`, `scripts/bracelet_owner.gd`, `scenes/pool_environment.tscn`, `scripts/main.gd`, `tools/autotest.gd`
- **Responsibility**: Create the Inspector-editable `EncounterDialogue` `.tres` resource and `DialogueReader` validator/selector; build the primitive poolside girl with her wrist-rubbing idle animation and surface-gated `TalkArea`, instanced in `pool_environment.tscn` near the diving board so she is visible from afar on `TitleScreen` and during play in `Main`; display *“It slipped off when I jumped in.”* when approached at the surface before pickup and *“Did you find my fish?”* when approached at the surface while carrying, ignoring underwater passes and avoiding per-frame re-triggers; capture the surface hint in `autotest.gd`.
- **Depends on**: Module 1.

### Module 3: Bracelet return, owner reaction, and encounter completion

- **Files**: `scenes/bracelet_owner.tscn`, `scripts/bracelet_owner.gd`, `scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd`, `scenes/main.tscn`, `scripts/main.gd`, `scripts/swimmer.gd`, `scripts/ui/pause_menu.gd`, `tools/autotest.gd`, `README.md`
- **Responsibility**: Prompt and handle `interact` at the surface while carrying the bracelet to transition once to `RETURNED`, clear `CarryingLabel`, display the girl's reply, stop her wrist-rubbing, and show her visible reaction wearing the bracelet; open the `EncounterComplete` card after a pause-safe beat with **Return to title** (and **Keep swimming**), coordinating focus/cursor with `PauseMenu` and `Swimmer.controls_enabled`; verify full state reset on starting another swim from `TitleScreen`; update `README.md` status and extend `autotest.gd` through handover, reaction, and completion.
- **Depends on**: Modules 1 and 2.

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes with no script, resource, or scene errors.
- `godot --path . --always-on-top -- --autotest --shots=<folder>` plays the complete encounter in a visible window and captures:
  1. `01_start_surface` — initial view of the pool.
  2. `02_owner_hint` — at the surface beside the poolside girl before pickup, showing her rubbing her wrist and *“It slipped off when I jumped in.”*
  3. `03_going_under` — diving toward the pool floor.
  4. `04_at_bracelet` — underwater inside `InspectArea`, showing the glinting bracelet, its description, and the pickup prompt.
  5. `04b_paused` — paused underwater with the swimmer holding position.
  6. `05_picked_up` — after pressing `interact`, confirming the bracelet and glint are gone from the floor and `CarryingLabel` is visible on the HUD.
  7. `06_owner_carrying` — back at the surface beside the girl while carrying, showing *“Did you find my fish?”*, `CarryingLabel`, and the handover prompt.
  8. `07_bracelet_returned` — after pressing `interact` (including a rapid second press to confirm idempotency), showing the girl's happy reaction with the bracelet on her wrist, her thank-you line, and `CarryingLabel` hidden.
  9. `08_encounter_complete` — showing the `EncounterComplete` card with **Return to title** focused.
- Autotest asserts each state transition and exits with code `1` via `push_error` if any expected UI state, visibility change, or pause check fails.

### Playtest on Ubuntu

1. Launch with `godot --path .` on Ubuntu (Intel Iris 540, 1280×720). Confirm the poolside girl is visible from afar near the diving board in the live title camera shot, and record FPS on the title screen, beside the girl in the pool, and on the completion card.
2. Select **Play**, swim at the surface to the girl near the diving board, and confirm she is rubbing her wrist and says *“It slipped off when I jumped in.”* Stay beside her for several seconds to confirm the text does not flicker or repeat.
3. Dive straight down beneath her and swim under her underwater: confirm her surface dialogue clears and does not re-trigger while submerged.
4. Swim to the glint beneath the diving board, verify the recognition text and `E / X` pickup prompt, and press **E** twice quickly: confirm the bracelet and its glint vanish cleanly once and the HUD shows that the bracelet is carried.
5. Rise directly in front of the girl: confirm *“Did you find my fish?”* and the handover prompt appear as soon as the swimmer reaches the surface.
6. Press **Esc** to pause, resume, then press **E** twice quickly to hand over the bracelet: confirm the carrying indicator clears, the girl stops rubbing her wrist, wears the bracelet, reacts visibly, and speaks her thank-you line once.
7. Pause during the short beat before the completion card, resume, and confirm the **Encounter complete** card appears with **Return to title** focused. Test pausing and resuming once more while the card is open to confirm cursor visibility and button focus stay intact.
8. Activate **Return to title**, then select **Play** again: confirm the bracelet is glinting on the pool floor again, the HUD carrying indicator is hidden, and the girl is back to rubbing her bare wrist.
9. Exercise `interact` and `EncounterComplete` navigation with keyboard and simulated (or physical, when available) gamepad events.

### Edge cases

- Passing under `BraceletOwner/TalkArea` underwater neither triggers dialogue nor accepts handover; surfacing inside `TalkArea` triggers surface engagement without requiring exiting and re-entering the `Area3D`.
- Diving while beside the girl clears her line and handover prompt immediately so underwater inspection of the bracelet never collides with surface text.
- Rapid double-taps or key-echo events on `interact` neither trigger pickup twice nor replay handover/completion timers.
- Quitting to title via `PauseMenu` while `CARRYING` resets the encounter cleanly on the next **Play**.
- An empty optional or required field in `EncounterDialogue` emits an author-facing warning via `DialogueReader` and still lets the player pick up, return, and complete the encounter.

---

## 5. Acceptance criteria

- [x] Underwater inside the bracelet's inspection range, pressing **E** or gamepad **X** picks up the bracelet, removes it and its glint/light from the pool floor, and shows a carrying indicator on the HUD.
- [x] A primitive poolside girl stands at the pool's edge near the diving board rubbing her wrist, visible from afar on the live title screen and during play, and displays *“It slipped off when I jumped in.”* when approached at the surface before pickup.
- [x] Dialogue lines are stored in an Inspector-editable `.tres` `EncounterDialogue` resource and read through a simple reader, keeping encounter state (`LOOKING`, `CARRYING`, `RETURNED`) in gameplay code.
- [x] Approaching the girl at the surface while carrying the bracelet displays *“Did you find my fish?”* and allows handing it over with **E** or gamepad **X**.
- [x] Handing over the bracelet clears the carrying HUD indicator, plays the girl's thank-you line and visible reaction (wearing the bracelet, stopping wrist-rubbing), and then opens an encounter-complete card with **Return to title** and **Keep swimming**.
- [x] Passing beneath the girl underwater, staying beside her, double-pressing `interact`, pausing/resuming at any moment, and starting a fresh swim from the title screen behave cleanly without stuck prompts or stale state.
- [x] `tools/autotest.gd` plays and screenshots the full encounter from surface hint to encounter completion without errors.
- [x] The game imports (`godot --headless --path . --import`) and launches (`godot --path .`) without errors.
- [x] `HUD/ControlsLabel` and `README.md` document the new interaction control and updated encounter flow.

---

## Shipped build verification

The integrated Ubuntu build (`4b7d1ba`) imported and launched cleanly in Godot 4.7.2 on Wayland using the Intel Iris Graphics 540 at 1280×720. Ten rendered screenshots covered the live title screen (showing the poolside girl from afar near the diving board without exposing the underwater glint), the surface hint (*“It slipped off when I jumped in.”*), the dive, bracelet recognition with the pickup prompt, underwater pause, pickup (confirming the bracelet, glint shader quad, and omni light vanish while `"Carrying: Fish bracelet"` appears on the HUD), resurfacing beside the owner (*“Did you find my fish?”* + handover prompt), her celebratory reaction wearing the bracelet (*“My blue fish! Thank you—I thought it was gone for good.”*), and the left-aligned **Encounter complete** card (**Return to title** and **Keep swimming**). Graphical probes verified rapid duplicate `KEY_E` and `JOY_BUTTON_X` presses, leaving `InspectArea` without collecting, remaining beside the girl without repeating lines, underwater passes beneath her, vertical surfacing inside `TalkArea`, pausing during the 1.8s reaction beat and over `EncounterComplete`, arrow-key button focus without moving the swimmer, **Keep swimming** post-return revisit, **Return to title → Play** state reset, and `DialogueReader` warnings on blank fields. On the Intel Iris 540, rendering measured 63 FPS on the title screen, 60–62 FPS during swimming and poolside conversation, and 54–60 FPS on the completion card. Physical controller feel and a manual Alt-Tab check remain open for human playtesting.

---

## 6. Codebase Contract

> **Binding.** Implementers must not reference scenes, node paths, scripts,
> functions, signals, input actions, or autoloads that are not listed here
> without checking the code first and updating this section.

### Exists (verified at commit a011381)

```gdscript
# scripts/main.gd:1-35
extends Node3D
const BRACELET_DESCRIPTION := "A bracelet with a tiny blue fish bead."
@onready var _swimmer: CharacterBody3D = $Swimmer
@onready var _camera_rig: Node3D = $CameraRig
@onready var _environment: Environment = $PoolEnvironment/WorldEnvironment.environment
@onready var _underwater_tint: ColorRect = $HUD/UnderwaterTint
@onready var _discovery_label: Label = $HUD/DiscoveryLabel
func _ready() -> void:                 # connects $Bracelet.swimmer_approached / swimmer_left; "--autotest" adds tools/autotest.gd
func _process(_delta: float) -> void:  # toggles fog and _underwater_tint below Water.LEVEL
func _on_bracelet_approached() -> void:
func _on_bracelet_left() -> void:

# scripts/bracelet.gd:1-21
extends Node3D
signal swimmer_approached
signal swimmer_left
@onready var _light: OmniLight3D = $GlintLight
func _ready() -> void:                 # connects $InspectArea.body_entered / body_exited
func _process(_delta: float) -> void:  # pulses _light.light_energy

# scripts/swimmer.gd:1-73
extends CharacterBody3D
@export var camera_rig: Node3D
@onready var _model: Node3D = $Model
func float_height() -> float:          # Water.LEVEL - FLOAT_DEPTH (-0.1)
func is_at_surface() -> bool:          # global_position.y >= float_height() - 0.05
func is_underwater() -> bool:          # global_position.y < Water.LEVEL - 0.5
func _physics_process(delta: float) -> void: # reads move_*, dive, rise directly via Input

# scripts/camera_rig.gd:17-55
@export var target: Node3D
var yaw := 0.0
var pitch := -0.3
@onready var camera: Camera3D = $Camera3D
func _unhandled_input(event: InputEvent) -> void: # mouse look only when Input.mouse_mode == MOUSE_MODE_CAPTURED

# scripts/input_actions.gd:4-69
const KEY_BINDINGS := { "move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"rise": [KEY_SPACE], "dive": [KEY_CTRL, KEY_C], "pause": [KEY_ESCAPE] }
const JOY_AXIS_BINDINGS := { ... }
const JOY_BUTTON_BINDINGS := { "rise": JOY_BUTTON_A, "dive": JOY_BUTTON_B, "pause": JOY_BUTTON_START }
func _enter_tree() -> void:            # registers actions in code and ensures gamepad A/B on ui_accept/ui_cancel

# scripts/ui/pause_menu.gd:12-48
func _input(event: InputEvent) -> void:
func _pause() -> void:                 # get_tree().paused = true; MOUSE_MODE_VISIBLE; show(); %ResumeButton.grab_focus()
func _resume() -> void:                # hide(); get_tree().paused = false; MOUSE_MODE_CAPTURED
func _quit_to_title() -> void:         # get_tree().paused = false; change_scene_to_file("res://scenes/title_screen.tscn")

# scripts/title_screen.gd:4-46
const POOL_SCENE := "res://scenes/main.tscn"
func _ready() -> void:                 # if "--autotest" in OS.get_cmdline_user_args(): _start_game.call_deferred(); return
func _start_game() -> void:            # get_tree().change_scene_to_file(POOL_SCENE)

# scripts/water.gd:1-5
class_name Water
const LEVEL := 0.0

# tools/autotest.gd:11-106
@onready var _main: Node3D = get_parent()
@onready var _swimmer: CharacterBody3D = _main.get_node("Swimmer")
@onready var _rig: Node3D = _main.get_node("CameraRig")
func _run() -> void:                   # shots 01_start_surface .. 07_resurfaced + 04b_paused
func _check_pause() -> bool:
```

### Scene nodes

```
scenes/main.tscn → Main (Node3D, scripts/main.gd)
scenes/main.tscn → PoolEnvironment (instance of scenes/pool_environment.tscn)
scenes/main.tscn → Bracelet (instance of scenes/bracelet.tscn, position = (0.3, -3.5, -10.4))
scenes/main.tscn → Swimmer (instance of scenes/swimmer.tscn, position = (0, -0.1, 9))
scenes/main.tscn → CameraRig (Node3D, scripts/camera_rig.gd) → Camera3D (Camera3D, fov = 70.0)
scenes/main.tscn → HUD (CanvasLayer) → UnderwaterTint (ColorRect), ControlsLabel (Label), DiscoveryLabel (Label)
scenes/main.tscn → PauseMenu (instance of scenes/ui/pause_menu.tscn, CanvasLayer layer = 4, process_mode = 3)

scenes/bracelet.tscn → Bracelet (Node3D) → Model (Node3D), Glint (MeshInstance3D), GlintLight (OmniLight3D), InspectArea (Area3D, collision_layer = 0, collision_mask = 2, radius = 2.0)
scenes/pool_environment.tscn → Pool (CSGCombiner3D, use_collision = true): Deck (top y = 0.3), Basin (12 × 4 × 25, floor y = -3.5, north wall z = -12.5), BoardStand (0, 0.65, -13), DivingBoard (0, 1.04, -11.6)
scenes/swimmer.tscn → Swimmer (CharacterBody3D, collision_layer = 2, collision_mask = 1, radius = 0.4) → Model (Node3D)
scenes/ui/pool_menu_theme.tres → Theme (shared dark-teal PanelContainer, Button, and amber focus styles)
```

### Project settings

```
project.godot → application/run/main_scene = "res://scenes/title_screen.tscn"
project.godot → [autoload] InputActions = "*res://scripts/input_actions.gd"
project.godot → [autoload] GameSettings = "*res://scripts/game_settings.gd"
project.godot → display/window/size/viewport_width = 1280, viewport_height = 720, stretch/mode = "canvas_items"
project.godot → [layer_names] 3d_physics/layer_1 = "world", 3d_physics/layer_2 = "swimmer"
```

### Does not exist (do not reference)

- ~~`interact` input action~~: created by Module 1 in `scripts/input_actions.gd`.
- ~~`EncounterDialogue`, `DialogueReader`, `resources/dialogue/bracelet_owner.tres`~~: created by Module 2.
- ~~`scenes/bracelet_owner.tscn`, `scripts/bracelet_owner.gd`~~: created by Module 2.
- ~~`scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd`~~: created by Module 3.
- ~~`HUD/PromptLabel`, `HUD/CarryingLabel`, `HUD/EncounterComplete`~~: created across Modules 1 and 3.
- ~~An inventory or encounter autoload singleton~~: not planned; encounter state belongs on `Main` so scene reloads reset it naturally.
- ~~Save files for encounter progress~~: out of scope.
- ~~Audio buses, sound players, or third-party dialogue add-ons~~: none in the project and out of scope.

### To verify during implementation

- Exact `TalkArea` radius and center offset on `BraceletOwner` (e.g. radius `2.6` centered slightly over the water edge) so a floating swimmer stopped by the north basin wall (`z ≈ -12.1`) reliably enters range without overlapping the diving board dive path (`x = 0, z = -10.4`).
- Framing of `EncounterComplete` on `HUD` at 1280×720 so both the poolside girl's happy pose and the swimmer stay clearly visible behind or beside the card in `08_encounter_complete.png`.

---

## 7. Implementation notes

### Patterns to follow

- Register `interact` in `scripts/input_actions.gd` using `physical_keycode` and `JOY_BUTTON_X`, matching the existing binding tables rather than editing `project.godot` `[input]`.
- Keep all scripts strictly typed and documented with `##` headers.
- Reuse `res://scenes/ui/pool_menu_theme.tres` for `EncounterComplete` and call `grab_focus()` when opening so keyboard, mouse, and gamepad navigation work identically to `TitleScreen` and `PauseMenu`.
- Drive the post-return beat timer via `_process(delta)` accumulation on `Main` (or `get_tree().create_timer(duration, false)`), **not** `get_tree().create_timer(duration)` whose default `process_always = true` in Godot 4 keeps ticking while paused.
- Note that `title_screen.gd` immediately starts `main.tscn` when `--autotest` is present on the command line; `autotest.gd` should end after verifying and capturing `08_encounter_complete` rather than calling `change_scene_to_file("res://scenes/title_screen.tscn")` inside an `--autotest` run.

### Risks

| Risk | Mitigation |
| --- | --- |
| Pressing `Space` or gamepad `A` on `EncounterComplete` also drives `rise` on `Swimmer`. | Set `_swimmer.controls_enabled = false` while `EncounterComplete` is open, re-enabling it on **Keep swimming**. |
| Resuming from `PauseMenu` while `EncounterComplete` is visible recaptures the mouse and hides the cursor. | Have `PauseMenu` notify `Main` on resume (or check modal state) so `EncounterComplete` restores `MOUSE_MODE_VISIBLE` and button focus. |
| Swimming beneath the girl and rising straight up misses `Area3D.body_entered`. | Track `_swimmer_in_range` from `body_entered`/`body_exited` and compute surface engagement in `_physics_process` using `swimmer.is_at_surface()`. |
| `BraceletOwner`'s `TalkArea` overlaps the center diving board path during normal dives. | Place `BraceletOwner` offset along the north coping (around `x = -2.4, z = -12.55`) and size `TalkArea` so center-lane dives at `x = 0..0.3, z = -10.4` stay outside her talk radius unless the player swims to her. |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| none | | Built-in Godot 4.7 nodes, primitive meshes, typed `Resource`, and existing project theme only. |

---

## 8. Open questions

- [x] Dialogue format — *Owner: Emmanuel*: Option B selected (`EncounterDialogue` `.tres` resource editable in the Inspector + simple reader; encounter state in gameplay code).
- [x] Interaction bindings — *Owner: Emmanuel*: Confirmed **E** on keyboard and **X** (`JOY_BUTTON_X`) on gamepad.
- [x] Completion card actions — *Owner: Emmanuel*: Confirmed keeping both **Return to title** (default focus) and **Keep swimming**.
- [x] Owner visibility on the title screen — *Owner: Emmanuel*: Confirmed she should also be visible from afar on the live title screen (instanced via `PoolEnvironment/BraceletOwner`).

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 2026-12-07 | Emmanuel Arroyo | First draft covering pickup, `.tres` dialogue, poolside owner, handover reaction, completion UI, edge cases, and full-encounter autotest. |
| 0.2 | 2026-12-07 | Emmanuel Arroyo | Confirmed E / X bindings, Keep swimming button, and poolside owner visible from afar on the title screen; approved. |
| 1.0 | 2026-12-07 | Antigravity | Shipped Modules 1–3 through PRs #15–#17 and verified the integrated Ubuntu build (`4b7d1ba`). |
