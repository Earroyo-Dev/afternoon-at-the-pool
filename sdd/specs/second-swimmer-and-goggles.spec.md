# Feature Specification: Second lost item and swimmer

**Feature ID**: FEAT-007
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #6 — *More Swimmers*
**Verified against**: commit 61da93c

---

## 1. Player experience

### Problem

*Afternoon at the Pool* currently has only one lost item (the blue fish bracelet under the diving board) and one poolside swimmer. Once the player returns the bracelet, the rest of the pool—especially the wide sunny eastern lane—has no other people to meet or glints to investigate.

### Goals

- **A second swimmer with their own story and silhouette.** Standing along the east edge of the pool (`(6.35, 0.3, 3.2)`), a second swimmer in bright teal trunks and a sunny yellow shirt shades his eyes against the afternoon glare while scanning the east lane for his lost **red swimming goggles**.
- **A second distinct lost treasure on the pool floor.** A pair of bright coral-red swimming goggles (`red_goggles`) rests on the tiled floor of the east lane (`(3.8, -3.5, 1.8)`), glinting visibly from the surface and emitting the positional underwater twinkle (`GlintAudio`) until picked up.
- **Complete encounters in any order, carrying one or both items.**
  - Players can explore freely: pick up the goggles first, the bracelet first, or carry both at once (`"Carrying: Fish bracelet, Red goggles"`).
  - Returning the first treasure plays `return_chime.wav`, triggers that swimmer's happy reaction and thank-you line, autosaves `"returned"` to `user://save.cfg`, and updates a clean subtle top-left progress counter (`"Returned: 1 / 2"`) without interrupting the swim.
  - Returning the final treasure plays `return_chime.wav`, waits the pause-safe `1.8 s` reaction beat, and opens **All treasures returned** (`EncounterComplete`) with `encounter_complete.wav` and **Return to title** / **Keep swimming**.
- **Seamless persistence and title-screen reflection.**
  - `SaveGame` already stores `[encounters]` keyed by encounter ID (`fish_bracelet`, `red_goggles`), so partial progress (e.g. `1 / 2` returned, or one returned and one carried) and full progress (`2 / 2` returned) save automatically and restore silently on **Continue** at `(0, -0.1, 9)`.
  - Both poolside swimmers appear in `PoolEnvironment` on `TitleScreen`, and any swimmer whose treasure has already been returned wears it calmly in the title background.
- **Zero third-party dependencies.** The red goggles and second swimmer are built with original procedural Godot meshes, existing shaders (`glint.gdshader`), existing encounter audio cues, and original English `EncounterDialogue` `.tres` resources.

### Out of scope

- NPC swimming AI or pathfinding inside the water.
- Branching dialogue trees or inventory menus beyond the top-right `CarryingLabel`.
- Third-party 3D models or new third-party audio downloads.
- Expanding the pool dimensions beyond the existing 12 m × 25 m basin.

---

## 2. Design

### Overview

Refactor the single-encounter wiring into a clean, reusable encounter pattern without breaking existing node names or scripts:

1. **Shared `LostItem` base script (`scripts/lost_item.gd`):** Encapsulates `encounter_id`, `item_name`, `description`, `handover_prompt`, glint light animation, `GlintAudio` stop on collect/quit, `InspectArea` enter/exit signals (`swimmer_approached`, `swimmer_left`), `is_collected()`, `collect()`, `restore_collected()`, and `stop_cues()`. `scripts/bracelet.gd` extends `LostItem` (zero breaking changes for `scenes/bracelet.tscn`), and `scenes/goggles.tscn` uses `LostItem` directly with its coral-red goggle mesh.
2. **Shared `PoolsideOwner` base script (`scripts/poolside_owner.gd`):** Encapsulates `encounter_id`, `dialogue: EncounterDialogue`, `TalkArea` surface engagement (`swimmer_engaged_at_surface`, `swimmer_disengaged`), `is_swimmer_engaged_at_surface()`, `has_item_returned()`, `show_item_returned()`, `restore_returned()`, and virtual hooks `_apply_waiting_pose(delta)` / `_apply_returned_pose(delta)` / `_set_returned_prop_visible(visible)`.
   - `scripts/bracelet_owner.gd` extends `PoolsideOwner` (keeping `has_bracelet_returned()` and `show_bracelet_returned()` as thin aliases) with her wrist-rubbing and happy bracelet-raising animations.
   - `scripts/goggles_owner.gd` extends `PoolsideOwner` with his hand-over-brow sun-shading search animation and joyful goggles-on-forehead returned pose.
3. **Multi-encounter `Main` (`scripts/main.gd`) and `TitleScreen` (`scripts/title_screen.gd`):**
   - `Main` registers all encounters in an ordered list (`fish_bracelet`, `red_goggles`), tracks per-encounter `State` (`LOOKING`, `CARRYING`, `RETURNED`), persists each to `SaveGame` on pickup/handover, formats `CarryingLabel` and `ProgressLabel` (`"Returned: X / N"`), and triggers `EncounterComplete` once all encounters reach `State.RETURNED`.
   - `TitleScreen` iterates over `PoolEnvironment`'s `PoolsideOwner` children and calls `restore_returned()` for every encounter saved as `"returned"`.

### Spatial layout

| Node | Scene | World position | Orientation / Notes |
| --- | --- | --- | --- |
| `Bracelet` (`fish_bracelet`) | `scenes/bracelet.tscn` (in `main.tscn`) | `(0.3, -3.5, -10.4)` | North deep center lane under diving board (unchanged). |
| `BraceletOwner` (`fish_bracelet`) | `scenes/bracelet_owner.tscn` (in `pool_environment.tscn`) | `(-2.4, 0.3, -12.7)` | North deck left of diving board (unchanged). |
| `Goggles` (`red_goggles`) | `scenes/goggles.tscn` (in `main.tscn`) | `(3.8, -3.5, 1.8)` | East lane mid-pool; visible glint to the right when swimming north; >12 m from `Bracelet` so `InspectArea` and `GlintAudio` never overlap. |
| `GogglesOwner` (`red_goggles`) | `scenes/goggles_owner.tscn` (in `pool_environment.tscn`) | `(6.35, 0.3, 3.2)` | East deck facing `-X` (west, toward the pool); `TalkArea` extends into the water at `(5.65, -0.1, 3.2)` (`radius = 2.1`). |

### Dialogue (`resources/dialogue/goggles_owner.tres`)

- `speaker_name`: `"Swimmer"`
- `hint_line`: `"My red goggles slipped off out in this lane—I can't see a thing in this glare."`
- `carrying_line`: `"Wait—are those my red goggles?"`
- `returned_line`: `"My red goggles! Now I can actually see underwater again—thank you!"`
- `after_return_line`: `"Everything looks twice as bright with these back on."`

### Scene and node structure

```
res://scenes/pool_environment.tscn   (modified)
└── PoolEnvironment (Node3D)
    ├── ...
    ├── BraceletOwner (instance of scenes/bracelet_owner.tscn)
    ├── GogglesOwner (instance of scenes/goggles_owner.tscn, at (6.35, 0.3, 3.2) facing -X)
    └── PoolAmbience

res://scenes/main.tscn   (modified)
└── Main (Node3D)
    ├── PoolEnvironment
    ├── Bracelet (instance of scenes/bracelet.tscn)
    ├── Goggles (instance of scenes/goggles.tscn, at (3.8, -3.5, 1.8))
    ├── Swimmer
    ├── CameraRig
    ├── HUD (CanvasLayer)
    │   ├── UnderwaterTint
    │   ├── ControlsLabel
    │   ├── DiscoveryLabel
    │   ├── PromptLabel
    │   ├── ProgressLabel       (new: top-left "Returned: 0 / 2")
    │   ├── CarryingLabel       (updated dynamically for 1 or 2 items)
    │   └── EncounterComplete   (summary updated when all treasures returned)
    ├── EncounterAudio
    └── PauseMenu
```

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `scripts/lost_item.gd` | create | Reusable `LostItem` base class for floor treasures (`glint`, `GlintAudio`, `InspectArea`, `collect`, `restore_collected`). |
| `scripts/bracelet.gd` | modify | Extend `LostItem` with default `fish_bracelet` metadata. |
| `scripts/poolside_owner.gd` | create | Reusable `PoolsideOwner` base class (`TalkArea`, surface engagement, `encounter_id`, `dialogue`, `show_item_returned`, `restore_returned`). |
| `scripts/bracelet_owner.gd` | modify | Extend `PoolsideOwner` keeping existing wrist-rubbing and happy animations + compatibility aliases. |
| `scenes/goggles.tscn` | create | Coral-red swimming goggles mesh + glint + `GlintLight` + `GlintAudio` + `InspectArea` using `LostItem`. |
| `scenes/goggles_owner.tscn`, `scripts/goggles_owner.gd` | create | East-edge swimmer in teal trunks & yellow shirt shading his eyes while searching, wearing red goggles on forehead once returned. |
| `resources/dialogue/goggles_owner.tres` | create | Authored `EncounterDialogue` lines for the goggles owner. |
| `scenes/pool_environment.tscn`, `scenes/main.tscn` | modify | Place `GogglesOwner` on east deck, `Goggles` on east pool floor, and `ProgressLabel` on HUD. |
| `scripts/main.gd`, `scripts/title_screen.gd`, `scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd` | modify | Multi-encounter tracking, save/restore for all encounters, combined `CarryingLabel`, `ProgressLabel`, completion card on final return, and title-screen owner restoration. |
| `tools/autotest.gd`, `README.md`, `docs/screenshots/` | modify | Extend `--autotest` to complete both encounters (goggles + bracelet) and verify partial & full save persistence; update `README.md` with Milestone #6. |

### Pause and audio interaction

- Both `Bracelet/GlintAudio` and `Goggles/GlintAudio` connect to `PoolAmbience.preparing_to_quit` via `Main._stop_encounter_audio()` so quitting never leaves an active 3D loop on shutdown.
- `EncounterAudio` (`Pickup`, `Return`, `Complete`) and `PoolMusic.duck_for_cue()` fire identically for both treasures; `Complete` plays only when the final treasure triggers `EncounterComplete`.

### Input actions

Unchanged.

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: Multi-encounter architecture (`LostItem`, `PoolsideOwner`, `Main`, `TitleScreen`, HUD)

- **Files**: `scripts/lost_item.gd`, `scripts/bracelet.gd`, `scripts/poolside_owner.gd`, `scripts/bracelet_owner.gd`, `scripts/main.gd`, `scripts/title_screen.gd`, `scenes/main.tscn`, `scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd`
- **Responsibility**: Generalize lost-item and poolside-owner scripts and wire `Main` + `TitleScreen` to manage an array of encounters (independent states, multi-item `CarryingLabel`, `ProgressLabel`, completion on final handover, silent multi-encounter restore on **Continue**), keeping the existing fish bracelet encounter 100% playable and passing `--autotest`.
- **Depends on**: nothing.

### Module 2: Red swimming goggles, second swimmer, full multi-encounter verification, and docs

- **Files**: `scenes/goggles.tscn`, `scenes/goggles_owner.tscn`, `scripts/goggles_owner.gd`, `resources/dialogue/goggles_owner.tres`, `scenes/pool_environment.tscn`, `scenes/main.tscn`, `tools/autotest.gd`, `README.md`
- **Responsibility**: Author the red goggles treasure and east-edge swimmer with distinct animations and `.tres` dialogue; place them in `pool_environment.tscn` and `main.tscn`; verify completing both encounters in any order, partial (`1/2`) and full (`2/2`) save/reload, source and exported Linux binary `--autotest` on Intel Iris 540, and update `README.md`.
- **Depends on**: Module 1.

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors or dialogue validation warnings.
- `godot --path . --always-on-top -- --autotest --shots=<folder>` completes **both** encounters in a single swim (swimming to east goggles owner for hint → diving for `red_goggles` → returning `red_goggles` (`1 / 2`, no premature completion card) → swimming to north bracelet owner → diving for `fish_bracelet` → returning `fish_bracelet` (`2 / 2`) → pausing during 1.8 s beat → opening `EncounterComplete` with `complete` chime), asserting `SaveGame` persistence for both `red_goggles` and `fish_bracelet` on `user://autotest_save.cfg`.
- Dedicated graphical multi-encounter save/reload probe verifies:
  - Carrying both items simultaneously shows `"Carrying: Fish bracelet, Red goggles"`.
  - Partial save (`red_goggles="returned"`, `fish_bracelet="carrying"`) restores silently on **Continue** at `(0, -0.1, 9)`: `GogglesOwner` wears goggles on title and pool, `Bracelet` is hidden, `Goggles` is hidden, `"Returned: 1 / 2"`, `"Carrying: Fish bracelet"`, zero chimes, no `EncounterComplete`.
  - Full save (`2 / 2` returned) restores both swimmers wearing their items on title and pool without reopening `EncounterComplete`.
  - **New swim** clears both encounters cleanly while preserving `user://settings.cfg`.
- Exported Linux binary (`build/linux/afternoon-at-the-pool.x86_64`) passes the full 2-encounter `--autotest` with zero exit warnings at ~60 FPS on Intel Iris 540.

### Playtest on Ubuntu

1. Start a fresh swim: confirm both the purple-swimsuit girl (north) and the yellow-shirt/teal-trunks swimmer (east) are visible, and two glints shine on the pool floor.
2. Swim to the east edge to hear the goggles hint, dive to pick up the red goggles, return them (`Returned: 1 / 2`), and verify he puts the red goggles on his forehead happily while letting you keep swimming.
3. Dive for the blue fish bracelet and return it to the girl (`Returned: 2 / 2`): verify **All treasures returned** opens after 1.8 s.
4. Test **Continue** after returning 1 of 2 treasures, and test **New swim** reset; record FPS on Intel Iris 540.

---

## 5. Acceptance criteria

- [x] `LostItem` and `PoolsideOwner` provide a clean, reusable multi-encounter architecture with zero regressions to `fish_bracelet`.
- [x] A second lost treasure (`red_goggles`, coral-red swimming goggles) rests flush on the east pool floor `(3.8, -3.5, 1.8)` with glint and positional `GlintAudio`.
- [x] A second poolside swimmer (`GogglesOwner`) stands on the east deck `(6.35, 0.3, 3.2)` with eye-shading idle animation, authored English `EncounterDialogue` (`.tres`), and goggles-on-forehead returned animation.
- [x] Both encounters can be completed in any order (including carrying both items simultaneously); `ProgressLabel` tracks `"Returned: X / 2"`; `EncounterComplete` opens only after all treasures are returned.
- [x] `SaveGame` persists and silently restores any combination of `fish_bracelet` and `red_goggles` states across relaunches, and `TitleScreen` reflects every returned swimmer's item.
- [x] `godot --headless --path . --import`, graphical save/reload probe, source `--autotest`, and exported Linux binary `--autotest` all pass on Ubuntu at ~60 FPS on Intel Iris 540 with zero exit warnings.
- [x] `README.md` documents both lost treasures, both swimmers, and Milestone #6 (*More Swimmers*).

---

## 6. Codebase Contract

### Exists (verified at commit 61da93c)

```gdscript
# scenes/pool_environment.tscn:82-120
# Deck top y=0.3 (x in [-10,10], z in [-16.5,16.5]); Basin water x in [-6,6], z in [-12.5,12.5], floor y=-3.5
# BraceletOwner at (-2.4, 0.3, -12.7)

# scenes/main.tscn:18-134
# Bracelet at (0.3, -3.5, -10.4), Swimmer at (0, -0.1, 9)
# HUD: UnderwaterTint, ControlsLabel, DiscoveryLabel, PromptLabel, CarryingLabel, EncounterComplete

# scripts/bracelet.gd:1-57
# signals: swimmer_approached, swimmer_left
# methods: is_collected(), stop_cues(), collect(), restore_collected()

# scripts/bracelet_owner.gd:1-99
# signals: swimmer_engaged_at_surface, swimmer_disengaged
# @export var dialogue: EncounterDialogue
# methods: is_swimmer_engaged_at_surface(), has_bracelet_returned(), show_bracelet_returned(), restore_returned()

# scripts/save_game.gd:65-102
# get_encounter_state(encounter_id: StringName) -> String
# set_encounter_state(encounter_id: StringName, state: String) -> void
```

### Does not exist (do not reference)

- ~~`scripts/lost_item.gd` or `scripts/poolside_owner.gd`~~: created by Module 1.
- ~~`HUD/ProgressLabel`~~: created by Module 1.
- ~~`scenes/goggles.tscn`, `scenes/goggles_owner.tscn`, `scripts/goggles_owner.gd`, `resources/dialogue/goggles_owner.tres`~~: created by Module 2.

---

## 7. Implementation notes

- Keep `BraceletOwner.has_bracelet_returned()` and `BraceletOwner.show_bracelet_returned()` delegating to `PoolsideOwner.has_item_returned()` and `PoolsideOwner.show_item_returned()` so existing tests and references never break.
- Check `CarryingLabel` horizontal width (`offset_left = -460.0`) so `"Carrying: Fish bracelet, Red goggles"` fits on one crisp line at 1280×720 without wrapping or clipping.
- Keep `GogglesOwner` `TalkArea` at local `Vector3(0, -0.4, 0.7)` (radius `2.1`), matching `BraceletOwner`, so when rotated `-90°` around Y on the east deck `(6.35, 0.3, 3.2)` the trigger sphere sits smoothly inside the east pool lane at `(5.65, -0.1, 3.2)`.

---

## 8. Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 1.0 | 2026-12-14 | Emmanuel Arroyo | Approved spec under autonomous milestone authorization: Milestone #6 (*More Swimmers*), reusable `LostItem`/`PoolsideOwner` multi-encounter core, coral-red swimming goggles, east-deck goggles owner, partial/full save restoration, and 2-encounter autotest. |
| 1.1 | 2026-12-14 | Emmanuel Arroyo | Shipped via PR #42 (`TASK-020`) and PR #43 (`TASK-021`). |
