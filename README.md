# Afternoon at the Pool

<img src="assets/branding/afternoon-at-the-pool.png" alt="An orange cord bracelet with a blue fish charm against turquoise pool water" width="128" height="128">

Afternoon at the Pool is an exploration game for Ubuntu. As you swim, something glints on the pool floor. Dive down, pick it up, and talk to the other swimmers to find out who lost it.

![Afternoon at the Pool live title screen](docs/screenshots/title-screen.png)

| Diving for lost treasures | Returning them at the surface |
| --- | --- |
| ![Inspecting the lost fish bracelet underwater](docs/screenshots/underwater-bracelet.png) | ![The bracelet returned to its owner at golden hour](docs/screenshots/bracelet-returned.png) |
| ![Spotting the lost red goggles in the east lane](docs/screenshots/red-goggles.png) | ![Returning the red goggles to the swimmer by the east deck](docs/screenshots/goggles-returned.png) |
| ![Spotting the brass locker key near the southwest ladder](docs/screenshots/locker-key.png) | ![Returning the locker key to the seated swimmer on the west edge](docs/screenshots/key-returned.png) |
| ![Spotting the silver starfish charm by the northeast ladder](docs/screenshots/starfish-charm.png) | ![Returning the starfish charm to the swimmer on the northeast deck](docs/screenshots/starfish-returned.png) |

## Development status

The Ubuntu prototype opens on a live sunlit view of a backyard pool—framed by chrome pool ladders, wooden loungers, angled beach umbrellas, a gently bobbing inflatable float you can push across the water, white courtyard fencing, and summer trees—where four swimmers wait along the deck: a girl near the diving board rubbing her bare wrist, a swimmer along the east edge shading his eyes from the glare, a seated swimmer kicking his feet over the west edge with water ripples below, and a swimmer in a straw sunhat by the northeast ladder. Select **Play** to swim in third person with animated freestyle and underwater breaststroke strokes, rising bubble trails, surface wakes, dive/resurface splashes, and animated underwater caustics across the pool tiles. Dive for all four lost treasures (the blue fish bracelet under the diving board, the bright red swimming goggles in the east lane, the brass locker key on a green wrist coil near the southwest ladder, and the silver starfish charm near the northeast ladder) in any order—as you return each treasure, the afternoon sunlight gradually warms from bright mid-afternoon into golden hour. Open the **Pool Journal** anytime with **Tab** / **Y** (or from Pause) to review everyone you have met and their hints. Progress saves automatically to `user://save.cfg`—when saved progress exists, the title screen offers **Continue** and **New swim** (with inline confirmation that keeps your settings). Poolside ambience and a warm looping music theme soften below the waterline, paired with swimming splashes, bubbles, positional treasure twinkles, encounter chimes, and quiet menu feedback. Press **Esc** or **Start** to pause, enter **Photo mode** (free paused camera orbit, zoom, and clean HUD-free PNG captures saved to `~/Pictures/Afternoon at the Pool/`), view **Controls**, or adjust camera (**Mouse sensitivity**, **Gamepad sensitivity**, **Field of view**, **Invert vertical look**), display, audio (**Master**, **Music**, **Ambience**, **Effects**), **Text size** (`85%–135%`), and **Language** (**English** / **Español**) settings. Milestones [First Playable](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1) through [Photo Mode & Debian Packaging](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/14) track this build.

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
| Pool Journal | Tab | Y |
| Pause or resume | Esc | Start |

## Installing on Ubuntu

### From a `.deb` package

Download the latest `afternoon-at-the-pool_*_amd64.deb` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases) and install it with:

```bash
sudo apt install ./afternoon-at-the-pool_*_amd64.deb
```

### From a `.tar.gz` archive (no `sudo` required)

Download the latest `afternoon-at-the-pool-v*-ubuntu-x86_64.tar.gz` bundle from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), extract it, and run `./tools/install-desktop.sh` (no Godot installation or `sudo` required). Then open **Afternoon at the Pool** from the Ubuntu applications menu (`Super` key).

### From source

You can also export a self-contained Linux build from the repository and install **Afternoon at the Pool** into your Ubuntu applications menu (no `sudo` required):

1. Install the standard **Godot 4.7.2** export templates once—either in the Godot editor under **Editor → Manage Export Templates… → Download and Install**, or by extracting `Godot_v4.7.2-stable_export_templates.tpz` into `~/.local/share/godot/export_templates/4.7.2.stable/`.
2. From the repository folder, run:

   ```bash
   ./tools/install-desktop.sh
   ```

   This exports `build/linux/afternoon-at-the-pool.x86_64` if needed and installs the binary, bracelet icon, and desktop entry under `~/.local/share/`.
3. Open the Ubuntu applications menu (`Super` key) and launch **Afternoon at the Pool**.

To remove the installed binary, icon, and menu entry (while keeping your saved settings and swim progress in `~/.local/share/godot/app_userdata/Afternoon at the Pool/settings.cfg` and `save.cfg`), run:

```bash
./tools/install-desktop.sh --uninstall
```

## Rights and credits

Source code (`scripts/`), shaders (`shaders/`), and automation/installer/generator tools (`tools/`, including `tools/generate_sounds.py`, and `export_presets.cfg`) are available under the [MIT License](LICENSE).

All rights are reserved in the *Afternoon at the Pool* name and branding, bracelet icon and artwork (`assets/branding/`), original bracelet and encounter audio cues (`assets/audio/glint_twinkle.wav`, `pickup_chime.wav`, `return_chime.wav`, and `encounter_complete.wav`), screenshots (`docs/screenshots/`), scene compositions, music, and dialogue (`resources/dialogue/`). See [LICENSE-ASSETS.md](LICENSE-ASSETS.md) for details, and contact the project owner for permission to reuse or redistribute these original creative materials.

Third-party materials retain their respective licenses. Adopted CC0 1.0 pool music, water ambience, swimmer effect, and menu audio files are documented with their creators, source URLs, and licenses in [CREDITS.md](CREDITS.md). Record any new third-party asset in `CREDITS.md` when adding it.
