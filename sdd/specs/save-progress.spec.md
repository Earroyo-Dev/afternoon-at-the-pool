# Feature Specification: Save progress

**Feature ID**: FEAT-005
**Date**: 2026-12-07
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-07)
**GitHub**: Milestone #4 — *Save Progress*
**Verified against**: commit b95ade9

---

## 1. Player experience

### Problem

Closing *Afternoon at the Pool* or returning to the title screen always discards encounter progress. Picking up the bracelet or returning it to its owner is lost on the next launch, and the title screen has no **Continue** option to resume a swim in progress or revisit a completed pool.

### Goals

- **Automatic saving at meaningful beats.** Picking up the bracelet and returning it to its owner automatically save progress to `user://save.cfg` without interrupting play or requiring manual save menus.
- **Continue or start fresh from the title screen.** When no save exists, the title screen keeps its existing **Play**, **Settings**, and **Quit** buttons. When saved progress exists, the title screen offers **Continue** (focused by default) and **New swim** (above **Settings** and **Quit**).
- **Calm, clean restoration across states.** Choosing **Continue** always starts the swimmer floating calmly at the south end `(0, -0.1, 9)` and restores the pool silently without replaying past chimes or re-opening the completion overlay:
  - Resuming while **carrying** hides the bracelet and stops its glint/audio, shows `"Carrying: Fish bracelet"` on the HUD, and lets the swimmer return it to the girl.
  - Resuming after **returning** keeps the bracelet off the floor, puts the bracelet on the girl's wrist in her relieved pose, and lets the player keep swimming freely.
- **Confirmed reset that preserves settings.** Choosing **New swim** when saved progress exists opens an inline confirmation (*"Start a new swim?"*) with **Cancel** focused by default (and `ui_cancel` returning to the title card). Confirming clears `user://save.cfg` and starts a fresh encounter from the beginning without touching player preferences in `user://settings.cfg`.
- **Forward-compatible save format.** Progress is keyed by encounter ID under `[encounters]` (`fish_bracelet`), so adding more lost items and swimmers in a later spec requires no breaking save migration.

### Out of scope

- Multiple save slots or a slot-selection screen.
- Saving mid-swim swimmer coordinates or camera orientation (Continue always starts calmly at `(0, -0.1, 9)`).
- Cloud sync or Steam/system backup integration.
- Saving mid-frame transient UI (pause menu open, active dialogue text, or the 1.8 s completion beat countdown).
- Deleting `user://settings.cfg` when starting a new swim.
- Music or additional encounters (planned for `FEAT-006` and `FEAT-007`).

---

## 2. Design

### Overview

A new autoload, `SaveGame` (`scripts/save_game.gd`), mirrors `GameSettings` (`ConfigFile` under `user://`, strict validation, safe defaults on missing or corrupt files). `SaveGame` owns reading, validating, writing, and clearing `user://save.cfg`, plus an in-memory `pending_load_mode` (`NEW` vs `CONTINUE`) selected by `TitleScreen` before switching to `scenes/main.tscn`.

`Main` (`scripts/main.gd`) applies saved encounter states in `_ready()` when launched in `CONTINUE` mode—using silent restore methods (`Bracelet.restore_collected()`, `BraceletOwner.restore_returned()`) so no pickup/return chimes or completion cards trigger spuriously on load—and calls `SaveGame.set_encounter_state(&"fish_bracelet", ...)` on pickup and handover. `TitleScreen` checks `SaveGame.has_save()` to toggle between **Play** and **Continue** / **New swim**, shows an inline confirmation card before resetting a saved swim, and reflects a returned bracelet on the distant `PoolEnvironment/BraceletOwner` when saved progress already returned it.

During `--autotest`, `SaveGame` uses an isolated temporary path (`user://autotest_save.cfg`) removed on exit so automated runs never read, corrupt, or delete a player's real `user://save.cfg`.

### Save file format (`user://save.cfg`)

```ini
[save]
version=1

[encounters]
fish_bracelet="carrying"
```

| Section / Key | Type | Valid values / bounds | Notes |
| --- | --- | --- | --- |
| `[save] version` | `int` | `1` | Unknown or non-integer version warns and falls back to empty state. |
| `[encounters] fish_bracelet` | `String` | `"looking"`, `"carrying"`, `"returned"` | Extensible dictionary keyed by encounter ID for future swimmers/items. |

A save is considered active (`has_save() == true`) when `user://save.cfg` loads cleanly with `version == 1` and at least one encounter state is beyond `"looking"` (`"carrying"` or `"returned"`).

### Flow between scenes

```
TitleScreen
  ├── (no save)   ──Play────────────────────────────────────▶ Main (fresh State.LOOKING)
  └── (has save)  ├──Continue───────────────────────────────▶ Main (starts at (0, -0.1, 9), restores CARRYING or RETURNED silently)
                  └──New swim ──▶ ConfirmNewSwimCard
                                    ├── Cancel / ui_cancel ─▶ TitleScreen Card (focuses New swim)
                                    └── Start new swim ─────▶ clears save ─▶ Main (fresh State.LOOKING)

Main
  ├── Pick up bracelet  ──▶ SaveGame saves fish_bracelet="carrying"
  ├── Return bracelet   ──▶ SaveGame saves fish_bracelet="returned"
  └── Return to title   ──▶ TitleScreen reloads and shows Continue + New swim
```

### Scene and node structure

```
res://scenes/title_screen.tscn   (modified)
└── TitleScreen/Menu (CanvasLayer)
    ├── Card (PanelContainer, unique_name_in_owner, group "menu_audio")
    │   └── Content/Buttons (VBoxContainer)
    │       ├── ContinueButton (Button, unique_name_in_owner, visible only when SaveGame.has_save())
    │       ├── PlayButton (Button, unique_name_in_owner, text = "Play" when no save, "New swim" when save exists)
    │       ├── SettingsButton (Button)
    │       └── QuitButton (Button)
    ├── ConfirmNewSwimCard (PanelContainer, unique_name_in_owner, group "menu_audio", visible = false)
    │   └── Content (VBoxContainer)
    │       ├── Heading ("Start a new swim?")
    │       ├── Body ("This clears your saved progress. Settings are kept.")
    │       └── Buttons (VBoxContainer)
    │           ├── ConfirmNewSwimButton ("Start new swim")
    │           └── CancelNewSwimButton ("Cancel", focused by default)
    └── SettingsMenu (instance of scenes/ui/settings_menu.tscn)
```

Reusing `PlayButton` as `"Play"` (no save) or `"New swim"` (when save exists) alongside `ContinueButton` keeps `TitleScreen`'s existing `%PlayButton` node path working for keyboard/gamepad navigation without cluttering the 1280×720 layout. Giving `ConfirmNewSwimCard` its own `menu_audio` group ensures `UiSounds` gives menu ticks on navigation and suppresses the initial focus tick when opening or closing the confirmation card.

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `scripts/save_game.gd` | create | Autoload `SaveGame` managing `user://save.cfg`, validation, `has_save()`, `get_encounter_state()`, `set_encounter_state()`, `clear_save()`, `prepare_new_swim()`, `prepare_continue()`, `consume_load_mode()`, and `--autotest` path isolation. |
| `project.godot` → `[autoload]` | modify | Register `SaveGame` after `GameSettings` and before `UiSounds`. |
| `scenes/title_screen.tscn`, `scripts/title_screen.gd` | modify | Add `ContinueButton` and `ConfirmNewSwimCard`; show **Continue** (focused) + **New swim** when `SaveGame.has_save()`, otherwise **Play**; confirm before resetting a save; reflect returned bracelet on distant `PoolEnvironment/BraceletOwner`. |
| `scripts/bracelet.gd` | modify | Add `restore_collected() -> void` (silent equivalent of `collect()` used on Continue). |
| `scripts/bracelet_owner.gd` | modify | Add `restore_returned() -> void` (places owner directly in her steady returned pose wearing the bracelet, without the initial celebratory hop). |
| `scripts/main.gd` | modify | Restore saved state on `CONTINUE` without firing pickup/return/complete audio or `EncounterComplete`; autosave on pickup and return. |
| `tools/autotest.gd` | modify | Verify autosave on pickup (`"carrying"`), autosave on handover (`"returned"`), and cleanup of the isolated `--autotest` save file on exit. |
| `README.md` | modify | Document automatic saving, **Continue** / **New swim** (with confirmation), and `user://save.cfg` (preserved on `--uninstall` alongside `settings.cfg`). |

### Pause and audio interaction

- Restoring `"carrying"` or `"returned"` on **Continue** never plays `pickup_chime.wav`, `return_chime.wav`, or `encounter_complete.wav`, and stops `Bracelet/GlintAudio` immediately so no underwater twinkle bleeds for a frame.
- Starting at the calm south-end surface `(0, -0.1, 9)` guarantees open surface ambience and no underwater low-pass filter on **Continue**.
- Opening and closing `ConfirmNewSwimCard` works with `UiSounds` via group `menu_audio` and respects `ui_cancel` (Escape / gamepad B) to return to the title card without modifying the save.

### Input actions

Unchanged. Uses existing `ui_cancel` for dismissing `ConfirmNewSwimCard`.

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: `SaveGame` autoload and validated `user://save.cfg` persistence

- **Files**: `scripts/save_game.gd`, `project.godot`
- **Responsibility**: Implement the `SaveGame` autoload with versioned `ConfigFile` load/save/clear, encounter dictionary API, validation for corrupt or missing files, load-mode handoff (`NEW` vs `CONTINUE`), and `--autotest` save-path isolation.
- **Depends on**: nothing.

### Module 2: Title screen **Continue** / **New swim** confirmation and gameplay state restoration

- **Files**: `scenes/title_screen.tscn`, `scripts/title_screen.gd`, `scripts/bracelet.gd`, `scripts/bracelet_owner.gd`, `scripts/main.gd`, `tools/autotest.gd`, `README.md`
- **Responsibility**: Show **Continue** and **New swim** on `TitleScreen` when saved progress exists (keeping **Play** when empty) with an inline **New swim** confirmation card; wire autosave on pickup and handover; restore `CARRYING` and `RETURNED` silently at `(0, -0.1, 9)` without replaying chimes or re-opening `EncounterComplete`; verify full save/load/reset cycle in `tools/autotest.gd` and a graphical reload probe (source and exported Linux build); document saving in `README.md`.
- **Depends on**: Module 1.

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors.
- `godot --path . --always-on-top -- --autotest --shots=<folder>` uses an isolated temporary save path (leaving any real `user://save.cfg` untouched), completes the full encounter, and asserts:
  - Before pickup: `SaveGame.has_save() == false`.
  - After pickup: `SaveGame.has_save() == true` and `fish_bracelet == "carrying"` persisted on disk.
  - After handover: `fish_bracelet == "returned"` persisted on disk.
  - On shutdown: the isolated temporary save file is cleaned up.
- A dedicated graphical save/reload probe verifies:
  - Missing, empty, and corrupted `user://save.cfg` files fall back cleanly to **Play** with no crash.
  - Continuing from `"carrying"` starts at `(0, -0.1, 9)`, hides the bracelet & stops `GlintAudio` without playing `pickup_chime`, shows `CarryingLabel`, and completes handover cleanly.
  - Continuing from `"returned"` starts at `(0, -0.1, 9)`, shows the girl wearing her bracelet (both on `TitleScreen` and in `Main`) without playing `return_chime`/`encounter_complete` or opening `EncounterComplete`.
  - Clicking **New swim** opens `ConfirmNewSwimCard` with **Cancel** focused; pressing **Cancel** or `ui_cancel` preserves `user://save.cfg`; pressing **Start new swim** clears `user://save.cfg`, restores the glinting bracelet on the floor, and leaves `user://settings.cfg` intact.
- Exported Linux binary (`build/linux/afternoon-at-the-pool.x86_64`) passes `--autotest` and leaves any real user save file untouched.

### Playtest on Ubuntu

1. Delete `user://save.cfg` (if present) and launch `godot --path .`: confirm the title shows **Play**, **Settings**, **Quit**.
2. Press **Play**, dive and pick up the bracelet, then press **Esc → Quit to title**: confirm the title now shows **Continue** (focused) and **New swim**, and test keyboard, mouse, and gamepad navigation (with `UiSounds` menu ticks).
3. Close the game completely, relaunch, and choose **Continue**: confirm you start floating calmly at the south end, the bracelet is gone from the floor, `GlintAudio` is silent, `"Carrying: Fish bracelet"` is visible, and you can hand the bracelet to the girl at the surface.
4. After returning the bracelet, choose **Return to title**, quit and relaunch, and choose **Continue** again: confirm the girl is already wearing the bracelet happily without replaying the handover chime or reopening **Encounter complete**.
5. Return to title, choose **New swim**: confirm the *"Start a new swim?"* card opens with **Cancel** focused; press **Cancel** (or **Esc**) and verify **Continue** is still there. Choose **New swim** again and confirm **Start new swim**: verify the bracelet glints underwater again, the girl rubs her bare wrist, and your saved camera/volume preferences in `user://settings.cfg` are unchanged.
6. Record FPS on the Intel Iris 540 on title and gameplay.

### Edge cases

- Corrupted or hand-edited `user://save.cfg` (bad syntax, unknown version, invalid state string): emits a warning and shows **Play** cleanly without crashing.
- Quitting to title before picking up the bracelet: does not create a spurious **Continue** entry if no progress has been made.
- Quitting during the 1.8 s post-return reaction beat: `"returned"` is already saved atomically at handover, so **Continue** resumes cleanly in `RETURNED` state without losing the return.
- Running `./tools/install-desktop.sh --uninstall`: leaves both `user://settings.cfg` and `user://save.cfg` untouched.

---

## 5. Acceptance criteria

- [x] Picking up the bracelet and returning it automatically persist progress to `user://save.cfg` using a versioned, encounter-keyed `ConfigFile` schema.
- [x] `TitleScreen` shows **Play** when no save exists, and **Continue** (default focus) + **New swim** when saved progress exists, working with mouse, keyboard, and gamepad (including `UiSounds` cues).
- [x] Choosing **New swim** with saved progress shows an inline *"Start a new swim?"* confirmation (with **Cancel** focused and `ui_cancel` supported); confirming clears `user://save.cfg` and starts fresh while preserving `user://settings.cfg`.
- [x] **Continue** starts at the calm south-end surface `(0, -0.1, 9)` and restores `CARRYING` and `RETURNED` cleanly across relaunches without replaying past audio chimes or re-opening `EncounterComplete`.
- [x] Missing, empty, or corrupted `user://save.cfg` files fall back gracefully without errors blocking play.
- [x] `--autotest` uses an isolated save path so it never overwrites the player's save, and both source and exported Linux binary replays pass on Ubuntu at FEAT-004 frame rates on the Intel Iris 540.
- [x] `README.md` documents automatic saving, **Continue** / **New swim**, and `user://save.cfg`.

---

## 6. Codebase Contract

> **Binding.** Implementers must not reference scenes, node paths, scripts,
> functions, signals, input actions, or autoloads that are not listed here
> without checking the code first and updating this section.

### Exists (verified at commit b95ade9)

```gdscript
# project.godot:22-26
[autoload]
InputActions="*res://scripts/input_actions.gd"
GameSettings="*res://scripts/game_settings.gd"
UiSounds="*res://scripts/ui_sounds.gd"

# scripts/game_settings.gd:6, 53-86
const PATH := "user://settings.cfg"   # ConfigFile load/validate/save pattern to mirror

# scripts/ui_sounds.gd:4-5, 40-87
const MENU_GROUP := &"menu_audio"
# Nodes in group "menu_audio" automatically wire focus/hover/accept cues and suppress the initial focus tick on the frame they become visible.

# scripts/title_screen.gd:10-46
const POOL_SCENE := "res://scenes/main.tscn"
func _ready() -> void:                # "--autotest" calls _start_game.call_deferred(); connects %PlayButton, %SettingsButton, %QuitButton
func _open_settings() -> void:        # hides %Card, opens %SettingsMenu
func _return_from_settings() -> void: # shows %Card, focuses %SettingsButton
func _start_game() -> void:           # get_tree().change_scene_to_file(POOL_SCENE)

# scenes/title_screen.tscn:20-71
# Menu/Card (PanelContainer, unique_name_in_owner, groups=["menu_audio"], offset_top=-209, offset_bottom=209, offset_right=335)
# Menu/Card/Content/Buttons (VBoxContainer): PlayButton, SettingsButton, QuitButton
# Menu/SettingsMenu (unique_name_in_owner, visible=false)

# scripts/main.gd:5-119
enum State { LOOKING, CARRYING, RETURNED }
func _pick_up_bracelet() -> void:
func _return_bracelet() -> void:
func _open_encounter_complete() -> void:

# scripts/bracelet.gd:27-46
func is_collected() -> bool:
func stop_cues() -> void:
func collect() -> void:

# scripts/bracelet_owner.gd:63-77
func has_bracelet_returned() -> bool:
func show_bracelet_returned() -> void:

# scripts/audio/pool_ambience.gd:39-55
signal preparing_to_quit
func quit_game(exit_code: int = 0) -> void:
```

### Does not exist (do not reference)

- ~~`SaveGame` autoload or `scripts/save_game.gd`~~: created by Module 1.
- ~~`user://save.cfg`~~: written by Module 1.
- ~~`ContinueButton` or `ConfirmNewSwimCard` in `scenes/title_screen.tscn`~~: created by Module 2.
- ~~`Bracelet.restore_collected()` or `BraceletOwner.restore_returned()`~~: created by Module 2.
- ~~Swimmer position persistence (`[swimmer]`)~~: out of scope (Continue starts at `(0, -0.1, 9)`).
- ~~Multiple save slots or cloud saves~~: out of scope.

### To verify during implementation

- Verify `TitleScreen/Menu/Card` vertical sizing (`offset_top`, `offset_bottom`) with 4 buttons (**Continue**, **New swim**, **Settings**, **Quit**) so all buttons fit cleanly without clipping at 1280×720.
- Verify `UiSounds` skips the initial focus tick on `%ContinueButton.grab_focus()` and `%CancelNewSwimButton.grab_focus()` when `TitleScreen` or `ConfirmNewSwimCard` opens.

---

## 7. Implementation notes

### Patterns to follow

- Mirror `GameSettings`'s strict `ConfigFile` validation style in `scripts/save_game.gd` so malformed saves never break startup.
- Keep `SaveGame` decoupled from scene node paths: `Main` and `TitleScreen` read/write plain encounter state strings (`"looking"`, `"carrying"`, `"returned"`), never passing Node references into `SaveGame`.
- Call `DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))` when clearing a save, ignoring absence cleanly.
- Place `ConfirmNewSwimCard` directly under `TitleScreen/Menu` in group `menu_audio`, matching `EncounterComplete/Card` layout (`anchor_left = 0.055`, `anchor_top = 0.5`, `anchor_bottom = 0.5`, `pool_menu_theme.tres`).

### Risks

| Risk | Mitigation |
| --- | --- |
| `--autotest` fails or wipes the developer's personal `user://save.cfg`. | Detect `"--autotest"` in `OS.get_cmdline_user_args()` inside `SaveGame` and redirect to an isolated temporary file removed at shutdown. |
| Continuing a saved `CARRYING` or `RETURNED` swim replays chimes or opens `EncounterComplete` unexpectedly. | Use dedicated silent restore paths (`restore_collected()`, `restore_returned()`) that never emit encounter audio cues or start `_completion_pending`. |
| Player accidentally wipes saved progress by pressing **New swim**. | Require explicit confirmation via `ConfirmNewSwimCard` with **Cancel** focused by default and `ui_cancel` bound to cancel. |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| none | | Built-in Godot `ConfigFile` and `DirAccess` only. |

---

## 8. Open questions

All open questions resolved by Emmanuel on 2026-12-07:

- [x] Milestone — *Owner: Emmanuel*: Created GitHub milestone **Save Progress** (`#4`).
- [x] Swimmer position on **Continue** — *Owner: Emmanuel*: Always start floating calmly at the south end `(0, -0.1, 9)` while restoring the encounter state (`CARRYING` / `RETURNED`).
- [x] Confirmation on **New swim** — *Owner: Emmanuel*: Show an inline confirmation step (*"Start a new swim?"*, **Cancel** focused by default) before clearing saved progress.

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 2026-12-07 | Emmanuel Arroyo | First draft covering versioned `user://save.cfg`, encounter-keyed schema ready for future swimmers/items, Continue / New swim on TitleScreen, silent state restoration, and isolated autotest checks. |
| 0.2 | 2026-12-07 | Emmanuel Arroyo | Approved spec: linked Milestone #4 (*Save Progress*), settled Continue spawn at south-end surface `(0, -0.1, 9)`, and added inline confirmation card for **New swim**. |
| 1.0 | 2026-12-07 | Emmanuel Arroyo | Shipped via PR #34 (`TASK-016`) and PR #35 (`TASK-017`). |
