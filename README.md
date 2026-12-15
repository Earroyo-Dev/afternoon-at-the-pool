# Afternoon at the Pool

<img src="assets/branding/afternoon-at-the-pool.png" alt="An orange cord bracelet with a blue fish charm against turquoise pool water" width="128" height="128">

**Afternoon at the Pool** is a cozy third-person pool exploration game for Ubuntu. Swim across a sunlit backyard pool, climb out via chrome ladders to stroll the tile deck or relax on a lounger, launch off the diving board with a mid-air flip, and dive down to return five lost treasures as the afternoon warms into golden hour.

![Afternoon at the Pool live title screen](docs/screenshots/title-screen.png)

![Walking the diving board, flipping mid-air, and splashing into the golden-hour pool](docs/screenshots/gameplay-preview.gif)

| Exploring the pool & deck | Returning lost treasures |
| --- | --- |
| ![Sunlit pool with floating duck, beach ball, hoop, and clouds](docs/screenshots/pool-toys.png) | ![Night Swim mode with glowing underwater pool lamps, stars, and fairy lights](docs/screenshots/night-swim.png) |
| ![Climbing out via the chrome ladder to walk the sunlit deck](docs/screenshots/deck-walk.png) | ![Relaxing face-up on a poolside lounger under the yellow umbrella](docs/screenshots/lounger-rest.png) |
| ![Pool Journal Summer Memories tab](docs/screenshots/journal-memories.png) | ![The bracelet returned to its owner at golden hour under glowing fairy lights](docs/screenshots/bracelet-returned.png) |
| ![Spotting the lost red goggles in the east lane](docs/screenshots/red-goggles.png) | ![Returning the red goggles to the swimmer by the east deck](docs/screenshots/goggles-returned.png) |
| ![Spotting the brass locker key near the southwest ladder](docs/screenshots/locker-key.png) | ![Returning the locker key to the seated swimmer on the west edge](docs/screenshots/key-returned.png) |
| ![Spotting the silver starfish charm by the northeast ladder](docs/screenshots/starfish-charm.png) | ![Returning the starfish charm to the swimmer on the northeast deck](docs/screenshots/starfish-returned.png) |
| ![Spotting the painted seashell beneath the orange float](docs/screenshots/painted-shell.png) | ![Returning the painted seashell to the swimmer under the southeast umbrella](docs/screenshots/shell-returned.png) |

## Features (`v1.1.0`)

- **Midday, Golden Hour & Night Swim:** Watch the afternoon shift naturally into golden hour as treasures are returned—or pick **Auto / Midday / Sunset / Night** anytime in Settings. **Night Swim** illuminates 6 recessed underwater pool wall lamps, an overhead twinkling star field, glowing courtyard fairy lights, twilight crickets, and drifting garden fireflies.
- **Swim, climb, stroll, rest, flip & play:** Swim with articulated freestyle and underwater breaststroke animations, rising bubble trails, surface wakes, concentric expanding foam splash rings, animated underwater caustics, and a faster swim dash (**Shift** / **LT**). Climb out via either chrome pool ladder to walk or jog upright around the deck with barefoot tile footsteps, rest on any open poolside lounger (**E** / **X**), leap back into the pool from any edge, launch off the north **diving board** with an optional 360° mid-air flip (**Space** / **A**), squeak the floating yellow **rubber duck**, or push the beach ball through the floating **goal hoop**.
- **Five poolside swimmers, lost treasures & sunset epilogues:** Meet all five swimmers (each with subtle head look-at when you approach) and recover the **blue fish bracelet**, **red swimming goggles**, **brass locker key**, **silver starfish**, and **painted seashell** (with a cross-pool clue) in any order. Once everyone is reunited, swimmers share warm golden-hour epilogue lines.
- **Pool Journal, Summer Memories & automatic saving:** Open the **Pool Journal** anytime with **Tab** / **Y** (or from Pause) to switch between **Swimmers** hints and 7 unlockable **Summer Memories**. Progress saves automatically to `user://save.cfg` (**Continue** / **New swim** with inline confirmation).
- **Custom swimsuits, Photo mode, accessibility & bilingual support:** Choose from 6 swimsuit + swim-cap palettes (**Classic / Ocean / Coral / Mint / Lavender / Sunflower**), pause into **Photo mode** (free paused camera orbit, zoom, and clean HUD-free PNG captures to `~/Pictures/Afternoon at the Pool/`), adjust **Glint assist**, **Text size** (`85%–135%`), camera/gamepad sensitivity, independent volume sliders (**Master / Music / Ambience / Effects**), and live **English / Español** language switching.
- **Cross-platform & web showcase:** Includes Linux, Windows Desktop, and Web (HTML5) export presets (`export_presets.cfg`), an on-demand cross-platform GitHub Actions exporter (`.github/workflows/export-builds.yml`), and a bilingual GitHub Pages showcase at [`docs/index.html`](docs/index.html).

All 25 features are tracked in [`sdd/WORKFLOW.md`](sdd/WORKFLOW.md) across Milestones [#1](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1)–[#25](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/25).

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

Download `afternoon-at-the-pool_1.1.0_amd64.deb` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases) and install it with:

```bash
sudo apt install ./afternoon-at-the-pool_1.1.0_amd64.deb
```

### From a `.tar.gz` archive (no `sudo` required)

Download `afternoon-at-the-pool-v1.1.0-ubuntu-x86_64.tar.gz` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), extract it, and run `./tools/install-desktop.sh` (no Godot installation or `sudo` required). Then open **Afternoon at the Pool** from the Ubuntu applications menu (`Super` key).

### Portable Linux `.zip` (itch.io ready)

Download `afternoon-at-the-pool-v1.1.0-itch-linux-x86_64.zip` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), unzip it, and run `./afternoon-at-the-pool.x86_64`. Windows and Web (HTML5) builds can also be exported via `export_presets.cfg` or the **Export Cross-Platform Builds** GitHub Actions workflow. Ready-to-use store copy for itch.io lives in [`docs/itch-release-notes.md`](docs/itch-release-notes.md).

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

All rights are reserved in the *Afternoon at the Pool* name and branding, bracelet icon and artwork (`assets/branding/`), original synthesized encounter and pool audio cues (`assets/audio/glint_twinkle.wav`, `pickup_chime.wav`, `return_chime.wav`, `encounter_complete.wav`, `board_spring.wav`, `toy_bounce.wav`, `evening_crickets.wav`, `duck_squeak.wav`, `hoop_score.wav`, and `deck_step.wav`), screenshots (`docs/screenshots/`), scene compositions, and dialogue (`resources/dialogue/`). See [LICENSE-ASSETS.md](LICENSE-ASSETS.md) for details, and contact the project owner for permission to reuse or redistribute these original creative materials.

Third-party materials retain their respective licenses. Adopted CC0 1.0 pool music, water ambience, swimmer effect, and menu audio files are documented with their creators, source URLs, and licenses in [CREDITS.md](CREDITS.md).
