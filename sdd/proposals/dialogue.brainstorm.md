# Brainstorm: Dialogue at the pool

**Date**: 2026-12-06
**Author**: Codex
**Status**: accepted
**Selected option**: B — custom Godot resources (.tres)

## Problem

The swimmer can recognize the bracelet underwater. Its owner needs to give a hint at the surface and react when the player brings it back. How easily could the team revise her lines today or write lines for a second swimmer later?

## Constraints

The encounter runs locally on Ubuntu in Godot 4.7.2. Dialogue is in English. The first encounter has one owner, one item, and three states. It needs to work with the existing pause menu and third-person controls. Save files, audio and additional characters are outside this feature. A third-party add-on needs owner approval and a credits entry.

## Options

| Option | Initial effort | Writing and editing | Growth and maintenance | Licensing |
| --- | --- | --- | --- | --- |
| **A. Lines in GDScript** | Low. Add the lines to the encounter script and select one when the player meets the girl. | A short line is easy to change. Each new speaker requires editing a script and checking its conditions. | Good for a single scene. Repeated conditions across characters would make it harder to change how encounters work. | Original project code and dialogue. No new dependency. |
| **B. Custom Godot resource** | Low to medium. Define named text fields once and a small reader that selects the line for the current encounter state. | Edit a speaker's lines in the Godot Inspector. Duplicate a resource to write another encounter with the same structure. | A good fit for several swimmers with hint, carrying and returned lines. Branching conversations would require extending the format. | Uses Godot's built-in resources. The team owns the original reader and text. |
| **C. Dialogue Manager** | Medium. Integrate the add-on, connect encounter conditions to its dialogue runner, and adapt the presentation and input to the game. | The dialogue editor and script format support longer exchanges, choices and branches. Writers would learn its syntax. | Useful for many branching conversations. Engine upgrades would also require checking add-on compatibility. | The upstream add-on uses the MIT license. Include its copyright and license notice and record the version and source in CREDITS.md if adopted. |

For B, a typed text resource saved as `.tres` gives writers named fields in the Inspector. JSON would suit a future external writing tool, at the cost of a parser and checks for missing or misspelled keys. [Godot resources](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html)

For C, the upstream project documents its editor, runtime and Godot version requirements. Integration effort is an estimate. [Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager) · [MIT license](https://github.com/nathanhoad/godot_dialogue_manager/blob/main/LICENSE)

## Recommendation

Choose **B, a custom .tres resource**. The owner can revise “Did you find my fish?” in the Inspector while the rule for handing back the bracelet stays in gameplay code. One resource is enough for this encounter. Revisit C if writers start needing player choices or long branching exchanges.

## Feature description

### What the player experiences

Approach the girl at the surface before finding the bracelet and she hints where she lost it. Return carrying the bracelet and she recognizes the swimmer's find. Hand it over and she responds once, followed by the encounter-complete message.

### How it works

The encounter owns the live state (looking, carrying, returned). The owner scene references the dialogue resource. The reader selects a line when the swimmer approaches or hands over the bracelet. The resource holds reusable English text. Starting a fresh swim resets the encounter state.

### Edge cases and failures

Remaining beside the girl should not repeat a line every frame. Passing beneath her underwater should not trigger an exchange. Resuming from pause should preserve the current interaction. A missing optional line should leave the player able to finish the encounter, and validation should identify the missing text for the author.

## Impact

| Affected part | Proposed change under option B |
| --- | --- |
| Owner scene and dialogue resource | Add an original poolside character with a reference to its text. |
| Gameplay scene and HUD | Select lines on approach and handover. Display the carrying indicator and the final response without hiding the pause menu. |
| Input actions and autotest | Exercise the same interaction for pickup and return. Verify hint, recognition and completion in the rendered game. |

## Code context

Verified on the integrated game shell at commit `bfab23f`.

- `scripts/bracelet.gd:5` and `scripts/bracelet.gd:12` expose approach and departure through the inspection area. These signals currently serve discovery.
- `scripts/main.gd:14` connects those signals. `scenes/main.tscn:60` defines the discovery label, and line 75 instantiates the pause overlay.
- `scripts/swimmer.gd:26` supplies the surface check. `scripts/input_actions.gd:32` registers input at startup.
- `tools/autotest.gd:29` begins the swim toward the board. It already records discovery, pause and resurfacing.
- The checkout has no dialogue reader, owner scene, pickup action or inventory. FEAT-002 would introduce only the state needed for this bracelet.

## Open questions

- [x] Emmanuel selected option B for FEAT-002. Write the girl's lines in a typed Godot resource and edit them in the Inspector.
