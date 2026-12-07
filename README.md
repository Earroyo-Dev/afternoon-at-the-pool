# Afternoon at the Pool

<img src="assets/branding/afternoon-at-the-pool.png" alt="An orange cord bracelet with a blue fish charm against turquoise pool water" width="128" height="128">

Afternoon at the Pool is an exploration game for Ubuntu. As you swim, something glints on the pool floor. Dive down, pick it up, and talk to the other swimmers to find out who lost it.

## Development status

The Ubuntu prototype opens on a live view of the pool. Select **Play** to swim in third person, dive under the board and inspect the bracelet. Press **Esc** or **Start** to pause, change settings or return to the title. Picking up the bracelet and returning it to the girl are planned for the next encounter update. The [First Playable](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1) milestone covers one encounter on Ubuntu, from spotting a lost item underwater to returning it to its owner.

## A possible first swim

At the edge of the pool, a girl rubs her wrist. “It slipped off when I jumped in.” Beneath the diving board, you spot a bracelet with a tiny blue fish bead. When you come up for air, she calls out, “Did you find my fish?”

This scene is a first prototype idea. One lost item is enough to try the whole loop, from spotting the glint to returning the bracelet.

## Camera

The game uses a third-person camera. The swimmer stays in view both at the surface and underwater while the player searches for lost items.

## Project language

Use English for dialogue, menus, controls, code identifiers, comments, documentation, and new commit messages.

## Engine

The game is built with Godot 4, with gameplay code written in GDScript.

## Running the prototype

Install [Godot 4.7](https://godotengine.org/download/linux/) (the standard edition, not .NET). From the repository folder, run:

```bash
godot --path .
```

You can also open `project.godot` in the Godot editor and press F5.

| Action | Keyboard and mouse | Gamepad |
| --- | --- | --- |
| Swim | W A S D or arrow keys | Left stick |
| Look around | Mouse | Right stick |
| Dive | Ctrl or C | B or right trigger |
| Rise | Space | A |
| Interact | E | X |
| Pause or resume | Esc | Start |

## Rights and credits

All rights reserved in the project’s original code, artwork, music, sound effects, dialogue, and documentation. Contact the project owner for permission to reuse or distribute this material.

Third-party materials retain their respective licenses. When adding an asset, record its filename, creator, source URL, license, and required credit in `CREDITS.md`. Create that file with the first third-party asset.
