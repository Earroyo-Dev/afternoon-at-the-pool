# TASK-006: Pick up the bracelet underwater

**Feature**: FEAT-002 — Return the bracelet
**Spec**: `sdd/specs/return-the-bracelet.spec.md`
**Issue**: #12
**Status**: done
**Priority**: high
**Effort**: S (< 2h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements Module 1 of `FEAT-002`. Today the swimmer can dive beneath the diving board and recognize the lost bracelet, but cannot pick it up or carry it. This task introduces the `interact` control, the encounter's pickup state, and the HUD feedback for inspecting and carrying the bracelet.

---

## Scope

- Register the `interact` input action (`E` on keyboard, `X` / `JOY_BUTTON_X` on gamepad) in `scripts/input_actions.gd`.
- Add idempotent `collect()` and `is_collected()` methods to `scripts/bracelet.gd` that hide the bracelet, zero `GlintLight`, stop its per-frame light pulse, and disable `InspectArea` monitoring.
- Add `PromptLabel` and `CarryingLabel` to `HUD` in `scenes/main.tscn` and update `HUD/ControlsLabel` with `E / X: interact`.
- Track `State { LOOKING, CARRYING, RETURNED }` in `scripts/main.gd`: show `"Press E / X to pick up"` while inspecting the bracelet in `LOOKING`, handle `interact` (ignoring echo/repeat and duplicate presses) to collect it into `CARRYING`, and show `CarryingLabel` on the HUD.
- Update the controls table in `README.md` with the `Interact` row (`E` / `X`).
- Extend `tools/autotest.gd` to tap `interact` at the bracelet, capture `05_picked_up`, and assert that the bracelet is collected/hidden and `CarryingLabel` is visible before resurfacing.

**Out of scope:**

- Poolside girl, `.tres` dialogue resource, and surface hint (belongs to `TASK-007`).
- Handing the bracelet back, owner reaction, and encounter-complete screen (belongs to `TASK-008`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/input_actions.gd` | MODIFY | Register `interact` bound to `KEY_E` and `JOY_BUTTON_X`. |
| `scripts/bracelet.gd` | MODIFY | Add `collect()` and `is_collected()` to hide visuals, turn off glint/light, and disable `InspectArea`. |
| `scenes/main.tscn` | MODIFY | Add `HUD/PromptLabel` and `HUD/CarryingLabel`; update `HUD/ControlsLabel` text. |
| `scripts/main.gd` | MODIFY | Add encounter state, show pickup prompt inside `InspectArea`, and handle `interact` pickup. |
| `tools/autotest.gd` | MODIFY | Exercise `interact` underwater, save `05_picked_up`, and verify floor and HUD state. |
| `README.md` | MODIFY | Add `Interact` (`E` / `X`) to the controls table. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists

Verified on `main` at `b8bd0f4`:

```gdscript
# scripts/input_actions.gd:4-30
const KEY_BINDINGS := {
	"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"rise": [KEY_SPACE], "dive": [KEY_CTRL, KEY_C], "pause": [KEY_ESCAPE],
}
const JOY_BUTTON_BINDINGS := {
	"rise": JOY_BUTTON_A, "dive": JOY_BUTTON_B, "pause": JOY_BUTTON_START,
}
# scripts/input_actions.gd:32 — _enter_tree() registers KEY_BINDINGS with physical_keycode and JOY_BUTTON_BINDINGS with button_index

# scripts/bracelet.gd:5-21
signal swimmer_approached
signal swimmer_left
@onready var _light: OmniLight3D = $GlintLight
func _ready() -> void: # connects $InspectArea.body_entered and body_exited
func _process(_delta: float) -> void: # pulses _light.light_energy

# scenes/bracelet.tscn:56-104
# Bracelet (Node3D) → Model (Node3D), Glint (MeshInstance3D), GlintLight (OmniLight3D), InspectArea (Area3D, mask = 2)

# scenes/main.tscn:31-75
# HUD (CanvasLayer) → UnderwaterTint (ColorRect), ControlsLabel (Label), DiscoveryLabel (Label)
# PauseMenu (CanvasLayer, layer = 4, process_mode = 3)

# scripts/main.gd:5-35
const BRACELET_DESCRIPTION := "A bracelet with a tiny blue fish bead."
@onready var _discovery_label: Label = $HUD/DiscoveryLabel
func _on_bracelet_approached() -> void:
func _on_bracelet_left() -> void:

# tools/autotest.gd:38-41, 78-86
# Captures 04_at_bracelet, runs _check_pause() (04b_paused), and pushes InputEventAction via get_viewport().push_input(event, true)
```

### Does not exist (do not reference)

- ~~`interact` input action~~ (created by this task)
- ~~`HUD/PromptLabel`, `HUD/CarryingLabel`~~ (created by this task)
- ~~`BraceletOwner`, `EncounterDialogue`, `DialogueReader`~~ (created in `TASK-007`)
- ~~`EncounterComplete`~~ (created in `TASK-008`)
- ~~An inventory autoload~~ (not planned; state lives on `Main`)

---

## Implementation notes

- Use `set_deferred("monitoring", false)` (or disable monitoring safely outside physics callback if ever called from a signal) and `hide()` + `_light.light_energy = 0.0` + `set_process(false)` in `Bracelet.collect()`, keeping the `Bracelet` node in the tree so existing node references stay valid.
- Ignore key-repeat events (`event.is_echo()`) and guard `_collected` / `_state != State.LOOKING` so pressing `E` or `X` twice rapidly collects the bracelet once cleanly.
- Style `PromptLabel` and `CarryingLabel` with readable font outlines matching `ControlsLabel` and `DiscoveryLabel` so they stay legible over bright turquoise water and dark underwater fog.

---

## Acceptance criteria

- [x] Underwater within recognition range of the bracelet, the HUD shows its description alongside a prompt to pick it up with `E` or `X`, and leaving without pressing it clears both.
- [x] Pressing `E` or gamepad `X` inside the inspection area removes the bracelet and its glint/light from the pool floor and displays a carrying indicator on the HUD; pressing `interact` twice or revisiting the spot does nothing further.
- [x] Quitting to the title screen via `PauseMenu` while carrying the bracelet and selecting **Play** starts a fresh swim with the bracelet glinting on the pool floor again and the carrying indicator hidden.
- [x] `HUD/ControlsLabel` and `README.md` list `E` / `X` for interacting, and `tools/autotest.gd` captures `05_picked_up` with passing assertions.
- [x] `godot --headless --path . --import` finishes without errors.
- [x] Playtest below passes on Ubuntu.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`.
2. Launch `godot --path .`, press **Play**, dive under the diving board to the bracelet, verify the pickup prompt, swim out of range to see it clear, then swim back in and press **E** twice quickly: confirm the bracelet and glint disappear once and the HUD shows that you are carrying it.
3. Resurface, open **Pause** (`Esc`), choose **Quit to title**, and press **Play** again: confirm the glint is back under the board and the carrying indicator is gone.
4. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` in a visible window, inspect `04_at_bracelet.png` and `05_picked_up.png`, and record FPS on the Intel Iris 540.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/return-the-bracelet.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-006-pick-up-the-bracelet` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #12`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: See branch `feat/TASK-006-pick-up-the-bracelet` and its pull request, based on `3ed56e4`.
**Playtest results**: Imported and launched cleanly in Godot 4.7.2 on Ubuntu Wayland (`Intel Iris Graphics 540`, 1280×720). Inspected nine autotest frames (`01_start_surface` through `07_resurfaced`, including `04_at_bracelet`, `04b_paused`, and `05_picked_up`): `04_at_bracelet.png` renders `"Press E / X to pick up"` beneath the bracelet description, `05_picked_up.png` confirms the bracelet, glint quad, and omni light vanish from the floor while `"Carrying: Fish bracelet"` appears in the top-right HUD, and `07_resurfaced.png` confirms the glint stays off from the surface. A separate graphical probe exercised normal `TitleScreen → Play` boot, leaving `InspectArea` without picking up (clearing both labels), `KEY_E` pickup with echo/duplicate presses, revisiting the spot, `PauseMenu → Quit to title → Play` reset, and simulated `JOY_BUTTON_X` pickup. Measured 61–62 FPS in gameplay on the Iris 540. Physical gamepad feel remains open for human playtesting.
**Deviations from the spec**: none
