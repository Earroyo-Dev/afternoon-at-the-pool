# Afternoon at the Pool

<img src="assets/branding/afternoon-at-the-pool.png" alt="An orange cord bracelet with a blue fish charm against turquoise pool water" width="128" height="128">

**Afternoon at the Pool** is a cozy third-person open-world beach club & pool exploration game for Ubuntu, Linux, Windows, and Web. Swim and dive for five lost treasures, climb or vault out of the pool from any edge to walk, jump, and explore the surrounding tropical resort—cruising down the palm boardwalk on a beach scooter, ordering fresh lemonade at the Sunset Terrace Bar, playing beach soccer, lounging in cabanas, and watching the stars from the Ocean Sunset Pier.

![Afternoon at the Pool live title screen](docs/screenshots/title-screen.png)

![Walking the diving board, flipping mid-air, and splashing into the golden-hour pool](docs/screenshots/gameplay-preview.gif)

| Open Beach Club & Resort | Pool & Golden Hour |
| --- | --- |
| ![Cruising down the palm boardwalk on the beach scooter toward the ocean pier](docs/screenshots/resort-scooter.png) | ![Ordering fresh lemonade at the Sunset Terrace Bar](docs/screenshots/resort-bar.png) |
| ![Looking out over the sparkling turquoise ocean from the Wooden Sunset Pier](docs/screenshots/resort-pier.png) | ![Night Swim mode with glowing underwater pool lamps, stars, and fairy lights](docs/screenshots/night-swim.png) |
| ![Sunlit pool with floating duck, beach ball, hoop, and clouds](docs/screenshots/pool-toys.png) | ![Relaxing face-up on a poolside lounger under the yellow umbrella](docs/screenshots/lounger-rest.png) |
| ![Pool Journal Summer Memories tab](docs/screenshots/journal-memories.png) | ![The bracelet returned to its owner at golden hour under glowing fairy lights](docs/screenshots/bracelet-returned.png) |
| ![Spotting the lost red goggles in the east lane](docs/screenshots/red-goggles.png) | ![Returning the red goggles to the swimmer by the east deck](docs/screenshots/goggles-returned.png) |
| ![Spotting the brass locker key near the southwest ladder](docs/screenshots/locker-key.png) | ![Returning the locker key to the seated swimmer on the west edge](docs/screenshots/key-returned.png) |
| ![Spotting the silver starfish charm by the northeast ladder](docs/screenshots/starfish-charm.png) | ![Returning the starfish charm to the swimmer on the northeast deck](docs/screenshots/starfish-returned.png) |
| ![Spotting the painted seashell beneath the orange float](docs/screenshots/painted-shell.png) | ![Returning the painted seashell to the swimmer under the southeast umbrella](docs/screenshots/shell-returned.png) |

## Features (`v2.0.0` — Open Beach Resort Edition)

- **Open Beach Club & Resort sandbox:** Step through three open timber resort gateways (South Beach, West Bar, East Cabanas) with true 3D land physics, real gravity, solid collisions, `Space` / `A` jumping, and vault-out over **any** pool rim edge. Explore the **Sunset Terrace Bar**, **Outdoor Rinse Shower**, **3 Tropical Beach Cabanas**, **Beach Soccer Lawn**, **Golden Sand Beach**, shimmering **Turquoise Ocean**, and **Wooden Sunset Pier**.
- **Rideable Beach Cruiser Scooter & Interactive Resort Sandbox:** Hop onto the mint-aqua **Beach Cruiser Scooter** (`E` / `X`) outside the South Gate to cruise across boardwalks, patios, beach sand, and the pier with `Shift` / `LT` boost and `Space` / `A` bunny hops. Grab chilled **lemonade** at the Juice Bar, toggle music on the **Pool Radio** (with floating note sparkles), turn on the **Outdoor Rinse Shower**, sit on any of the **7 resort benches**, or kick goals with the **Beach Soccer Ball**.
- **Midday, Golden Hour & Night Swim:** Watch the afternoon shift naturally into golden hour as treasures are returned—or pick **Auto / Midday / Sunset / Night** anytime in Settings. **Night Swim** illuminates 6 recessed underwater pool wall lamps, resort pier & bar lanterns, an overhead twinkling star field, glowing courtyard fairy lights, twilight crickets, and drifting garden fireflies.
- **Five poolside swimmers, lost treasures, diving board & pool toys:** Recover the **blue fish bracelet**, **red swimming goggles**, **brass locker key**, **silver starfish**, and **painted seashell** in any order with warm sunset epilogue lines afterward. Flip 360° off the north **diving board** (`Space` / `A`), squeak the floating **rubber duck**, and score goals with the **beach ball hoop**.
- **Pool Journal, 10 Summer Memories, Custom Swimsuits & Photo Mode:** Switch between **Swimmers** and **10 unlockable Summer Memories** (`Tab` / `Y`), pick from 6 swimsuit + cap palettes, pause into **Photo mode** (clean HUD-free PNG captures to `~/Pictures/Afternoon at the Pool/`), adjust **Glint assist**, **Text size** (`85%–135%`), volumes, and live **English / Español** language switching.
- **Cross-platform & bilingual web showcase:** Ships for **Ubuntu (`.deb` / `.tar.gz`), portable Linux (`.zip`), Windows (`x86_64 .zip`), and Web (`HTML5 .zip`)**, plus a responsive bilingual GitHub Pages showcase at [`docs/index.html`](docs/index.html).

All 28 features are tracked in [`sdd/WORKFLOW.md`](sdd/WORKFLOW.md) across Milestones [#1](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1)–[#28](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/28).

## Controls

| Action | Keyboard and mouse | Gamepad |
| --- | --- | --- |
| Swim / walk / steer scooter | W A S D or arrow keys | Left stick |
| Swim fast / jog / scooter boost | Shift | Left trigger |
| Look around | Mouse | Right stick |
| Dive | Ctrl or C | B or right trigger |
| Rise / vault out / jump / hop / mid-air flip | Space | A |
| Interact (items, ladders, scooter, bar, shower, radio, benches, lounger, diving board) | E | X |
| Pool Journal & Memories | Tab | Y |
| Pause or resume | Esc | Start |

## Installing on Ubuntu

### From a `.deb` package

Download `afternoon-at-the-pool_2.0.0_amd64.deb` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases) and install it with:

```bash
sudo apt install ./afternoon-at-the-pool_2.0.0_amd64.deb
```

### From a `.tar.gz` archive (no `sudo` required)

Download `afternoon-at-the-pool-v2.0.0-ubuntu-x86_64.tar.gz` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), extract it, and run `./tools/install-desktop.sh` (no Godot installation or `sudo` required). Then open **Afternoon at the Pool** from the Ubuntu applications menu (`Super` key).

### Portable Linux, Windows & Web (itch.io ready)

Download `afternoon-at-the-pool-v2.0.0-itch-linux-x86_64.zip`, `afternoon-at-the-pool-v2.0.0-windows-x86_64.zip`, or `afternoon-at-the-pool-v2.0.0-web-html5.zip` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases). Ready-to-use store copy for itch.io lives in [`docs/itch-release-notes.md`](docs/itch-release-notes.md).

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
