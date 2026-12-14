# Afternoon at the Pool

<img src="assets/branding/afternoon-at-the-pool.png" alt="An orange cord bracelet with a blue fish charm against turquoise pool water" width="128" height="128">

**Afternoon at the Pool** is a cozy third-person pool exploration game for Ubuntu. Swim across a sunlit backyard pool, climb out via chrome ladders to stroll the tile deck or relax on a lounger, launch off the diving board with a mid-air flip, and dive down to return five lost treasures as the afternoon warms into golden hour.

![Afternoon at the Pool live title screen](docs/screenshots/title-screen.png)

![Walking the diving board, flipping mid-air, and splashing into the golden-hour pool](docs/screenshots/gameplay-preview.gif)

| Exploring the pool & deck | Returning lost treasures |
| --- | --- |
| ![Climbing out via the chrome ladder to walk the sunlit deck](docs/screenshots/deck-walk.png) | ![Relaxing face-up on a poolside lounger under the yellow umbrella](docs/screenshots/lounger-rest.png) |
| ![Inspecting the lost fish bracelet underwater](docs/screenshots/underwater-bracelet.png) | ![The bracelet returned to its owner at golden hour under glowing fairy lights](docs/screenshots/bracelet-returned.png) |
| ![Spotting the lost red goggles in the east lane](docs/screenshots/red-goggles.png) | ![Returning the red goggles to the swimmer by the east deck](docs/screenshots/goggles-returned.png) |
| ![Spotting the brass locker key near the southwest ladder](docs/screenshots/locker-key.png) | ![Returning the locker key to the seated swimmer on the west edge](docs/screenshots/key-returned.png) |
| ![Spotting the silver starfish charm by the northeast ladder](docs/screenshots/starfish-charm.png) | ![Returning the starfish charm to the swimmer on the northeast deck](docs/screenshots/starfish-returned.png) |
| ![Spotting the painted seashell beneath the orange float](docs/screenshots/painted-shell.png) | ![Returning the painted seashell to the swimmer under the southeast umbrella](docs/screenshots/shell-returned.png) |

## Features (`v1.0.0`)

- **A living sunlit backyard pool:** Chrome pool ladders, wooden loungers, angled beach umbrellas, an interactive inflatable pool ring and spinning beach ball, fluttering garden dragonflies, stylized drifting summer clouds, white courtyard fencing, and festoon fairy lights that glow warmly at sunset.
- **Swim, climb, stroll, rest, and flip:** Swim with articulated freestyle and underwater breaststroke animations, rising bubble trails, surface wakes, animated underwater caustics, and a faster swim dash (**Shift** / **LT**). Climb out via either chrome pool ladder to walk or jog upright around the deck, rest on any open poolside lounger (**E** / **X**), leap back into the pool from any edge, or climb the north **diving board** and press **Space** / **A** mid-air for a 360° tucked flip.
- **Five poolside swimmers & lost treasures:** Meet all five swimmers (each with subtle head look-at when you approach) and recover the **blue fish bracelet**, **red swimming goggles**, **brass locker key**, **silver starfish**, and **painted seashell** (with a cross-pool clue) in any order. Returning treasures warms the sky, clouds, water caustics, fairy lights, and evening crickets smoothly into golden hour.
- **Pool Journal & automatic saving:** Open the **Pool Journal** anytime with **Tab** / **Y** (or from Pause) to track all five swimmers and their hints. Progress saves automatically to `user://save.cfg` (**Continue** / **New swim** with inline confirmation).
- **Layered summer audio:** Poolside water ambience, a warm looping lo-fi theme, and twilight evening crickets soften below the waterline, paired with splashes, bubbles, diving board spring thrum, inflatable vinyl toy bounces, positional treasure twinkles, encounter chimes, and quiet UI feedback.
- **Photo mode, accessibility, and bilingual support:** Press **Esc** / **Start** to pause, open **Photo mode** (paused orbit, zoom, and clean HUD-free PNG captures to `~/Pictures/Afternoon at the Pool/`), view **Controls**, or customize camera (**Mouse** & **Gamepad sensitivity**, **Field of view**, **Invert vertical look**), display, **Glint assist**, audio (**Master**, **Music**, **Ambience**, **Effects**), **Text size** (`85%–135%`), and live **Language** switching (**English** / **Español**), plus in-game **Credits**.

All 21 features are tracked in [`sdd/WORKFLOW.md`](sdd/WORKFLOW.md) across Milestones [#1](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1)–[#21](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/21).

## Controls

| Action | Keyboard and mouse | Gamepad |
| --- | --- | --- |
| Swim / walk on deck | W A S D or arrow keys | Left stick |
| Swim fast / jog | Shift | Left trigger |
| Look around | Mouse | Right stick |
| Dive | Ctrl or C | B or right trigger |
| Rise / leap in / mid-air flip | Space | A |
| Interact (pick up, give, ladder, lounger, diving board) | E | X |
| Pool Journal | Tab | Y |
| Pause or resume | Esc | Start |

## Installing on Ubuntu

### From a `.deb` package

Download `afternoon-at-the-pool_1.0.0_amd64.deb` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases) and install it with:

```bash
sudo apt install ./afternoon-at-the-pool_1.0.0_amd64.deb
```

### From a `.tar.gz` archive (no `sudo` required)

Download `afternoon-at-the-pool-v1.0.0-ubuntu-x86_64.tar.gz` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), extract it, and run `./tools/install-desktop.sh` (no Godot installation or `sudo` required). Then open **Afternoon at the Pool** from the Ubuntu applications menu (`Super` key).

### Portable Linux `.zip` (itch.io ready)

Download `afternoon-at-the-pool-v1.0.0-itch-linux-x86_64.zip` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), unzip it, and run `./afternoon-at-the-pool.x86_64`. Ready-to-use store copy for publishing on itch.io lives in [`docs/itch-release-notes.md`](docs/itch-release-notes.md).

### Running or installing from source

The game is built with **Godot 4.7.2** (standard edition, GDScript). From the repository folder:

```bash
godot --path .
```

To export a self-contained Linux build and install it into your Ubuntu applications menu (no `sudo` required):

1. Install the standard **Godot 4.7.2** export templates once—either in the Godot editor under **Editor → Manage Export Templates… → Download and Install**, or by extracting `Godot_v4.7.2-stable_export_templates.tpz` into `~/.local/share/godot/export_templates/4.7.2.stable/`.
2. Run:

   ```bash
   ./tools/install-desktop.sh
   ```

   This exports `build/linux/afternoon-at-the-pool.x86_64` if needed and installs the binary, bracelet icon, and desktop entry under `~/.local/share/`.
3. Launch **Afternoon at the Pool** from the Ubuntu applications menu (`Super` key).

To uninstall (keeping your saved settings and swim progress in `~/.local/share/godot/app_userdata/Afternoon at the Pool/`):

```bash
./tools/install-desktop.sh --uninstall
```

## Rights and credits

Source code (`scripts/`), shaders (`shaders/`), and automation/installer/generator tools (`tools/`, including `tools/generate_sounds.py`, and `export_presets.cfg`) are available under the [MIT License](LICENSE).

All rights are reserved in the *Afternoon at the Pool* name and branding, bracelet icon and artwork (`assets/branding/`), original synthesized encounter and pool audio cues (`assets/audio/glint_twinkle.wav`, `pickup_chime.wav`, `return_chime.wav`, `encounter_complete.wav`, `board_spring.wav`, `toy_bounce.wav`, and `evening_crickets.wav`), screenshots (`docs/screenshots/`), scene compositions, and dialogue (`resources/dialogue/`). See [LICENSE-ASSETS.md](LICENSE-ASSETS.md) for details, and contact the project owner for permission to reuse or redistribute these original creative materials.

Third-party materials retain their respective licenses. Adopted CC0 1.0 pool music, water ambience, swimmer effect, and menu audio files are documented with their creators, source URLs, and licenses in [CREDITS.md](CREDITS.md).
