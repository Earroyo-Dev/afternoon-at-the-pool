# Afternoon at the Pool

<img src="assets/branding/afternoon-at-the-pool.png" alt="An orange cord bracelet with a blue fish charm against turquoise pool water" width="128" height="128">

**Afternoon at the Pool** is a cozy third-person open-world beach club, ocean & pool exploration game for Ubuntu, Linux, and Windows. Swim and dive for five lost pool treasures, climb or vault out from any edge to walk and jump freely across the tropical resort, leap off the Wooden Sunset Pier into the **swimmable Turquoise Ocean** & coral reef, cruise on a **Stand-Up Paddleboard** or **Giant Pink Flamingo Float**, help three living resort characters, race the **6-gate Scooter Time Trial**, catch **5 tropical fish species** off the pier, and spend shimmering **Sea Shells** on a Straw Sun Hat, Retro Sunglasses, and custom scooter paint jobs at the **Surf & Shell Kiosk**.

![Afternoon at the Pool live title screen](docs/screenshots/title-screen.png)

![Walking the diving board, flipping mid-air, and splashing into the golden-hour pool](docs/screenshots/gameplay-preview.gif)

| Open Beach Club & Resort | Pool & Golden Hour |
| --- | --- |
| ![Cruising the turquoise ocean on the giant pink flamingo float wearing a straw sun hat](docs/screenshots/flamingo-float.png) | ![Paddling the stand-up paddleboard over coral reefs beside the Wooden Sunset Pier](docs/screenshots/ocean-paddleboard.png) |
| ![Cruising down the palm boardwalk on the beach scooter toward the ocean pier](docs/screenshots/resort-scooter.png) | ![Ordering fresh lemonade at the Sunset Terrace Bar](docs/screenshots/resort-bar.png) |
| ![Browsing the Surf & Shell Kiosk shop with collected sea shells](docs/screenshots/surf-shop.png) | ![Pool Journal Resort tab showing resort quests, scooter race time, soccer goals, and tropical fish](docs/screenshots/journal-resort.png) |
| ![Looking out over the sparkling turquoise ocean from the Wooden Sunset Pier](docs/screenshots/resort-pier.png) | ![Night Swim mode with glowing underwater pool lamps, stars, and fairy lights](docs/screenshots/night-swim.png) |
| ![Sunlit pool with floating duck, beach ball, hoop, and clouds](docs/screenshots/pool-toys.png) | ![Relaxing face-up on a poolside lounger under the yellow umbrella](docs/screenshots/lounger-rest.png) |
| ![Pool Journal Summer Memories tab](docs/screenshots/journal-memories.png) | ![The bracelet returned to its owner at golden hour under glowing fairy lights](docs/screenshots/bracelet-returned.png) |
| ![Spotting the lost red goggles in the east lane](docs/screenshots/red-goggles.png) | ![Returning the red goggles to the swimmer by the east deck](docs/screenshots/goggles-returned.png) |
| ![Spotting the brass locker key near the southwest ladder](docs/screenshots/locker-key.png) | ![Returning the locker key to the seated swimmer on the west edge](docs/screenshots/key-returned.png) |
| ![Spotting the silver starfish charm by the northeast ladder](docs/screenshots/starfish-charm.png) | ![Returning the starfish charm to the swimmer on the northeast deck](docs/screenshots/starfish-returned.png) |
| ![Spotting the painted seashell beneath the orange float](docs/screenshots/painted-shell.png) | ![Returning the painted seashell to the swimmer under the southeast umbrella](docs/screenshots/shell-returned.png) |

## Features (`v3.0.0` — Ocean & Resort Life Edition)

- **Swimmable Turquoise Ocean, Pier Dive & Stand-Up Paddleboard:** Wade down the sloped Golden Sand Beach or leap off **any** edge of the Wooden Sunset Pier straight into the ocean (`y = 0.0`) with animated wave shaders, dive to a sunlit **Coral Reef Seabed**, climb the chrome **Pier Ladder**, or glide across the waves on a **Stand-Up Paddleboard** (`E` / `X`).
- **Living Resort Characters & Coastal Quests:** Meet **Mateo** behind the Sunset Terrace Bar, **Sofía** by the Palm Cabanas, and **Capitán Leo** on the Sunset Pier—each with bilingual EN/ES dialogue and a glinting resort or underwater reef quest tracked in the new **`Resort`** tab of the Pool Journal (`Tab` / `Y`).
- **Mini-Games & Saved Personal Records:** Race the **6-gate Scooter Time Trial** around the resort for a saved personal-best lap time, rack up goals on the **3D Beach Soccer Scoreboard**, and cast a bamboo fishing rod off the Sunset Pier to reel in **5 collectible tropical fish species**.
- **Sea Shell Currency, Surf & Shell Kiosk & Customization:** Gather 18 shimmering **Sea Shells** across beach, boardwalks, and ocean reef (plus bonus shells from quests & mini-games) to unlock and equip a **Straw Sun Hat**, **Retro Sunglasses**, **4 Scooter Paint Jobs** (*Mint Classic*, *Sunset Coral*, *Golden Pineapple*, *Midnight Neon*), and a rideable **Giant Pink Flamingo Float**!
- **3D Coastal Surf, Soaring Seagulls & Live Day/Night Cycle:** Spatial 3D rolling ocean waves grow louder as you approach the shore alongside 6 soaring coastal seagulls, while Settings → **Time of day** adds **`Live Cycle`** (*Ciclo vivo*) alongside `Auto / Midday / Sunset / Night` for a continuous real-time summer day-and-night loop.
- **Five Poolside Swimmers, Lost Treasures, 15 Summer Memories & Photo Mode:** Recover the **blue fish bracelet**, **red swimming goggles**, **brass locker key**, **silver starfish**, and **painted seashell**, unlock **15 Summer Memories**, pick from 6 swimsuit palettes, capture clean PNGs in **Photo mode**, and switch live between **English / Español**.

All 33 features are tracked in [`sdd/WORKFLOW.md`](sdd/WORKFLOW.md) across Milestones [#1](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1)–[#33](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/33).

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

Download `afternoon-at-the-pool_3.0.0_amd64.deb` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases) and install it with:

```bash
sudo apt install ./afternoon-at-the-pool_3.0.0_amd64.deb
```

### From a `.tar.gz` archive (no `sudo` required)

Download `afternoon-at-the-pool-v3.0.0-ubuntu-x86_64.tar.gz` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases), extract it, and run `./tools/install-desktop.sh` (no Godot installation or `sudo` required). Then open **Afternoon at the Pool** from the Ubuntu applications menu (`Super` key).

### Portable Linux & Windows (itch.io ready)

Download `afternoon-at-the-pool-v3.0.0-itch-linux-x86_64.zip` or `afternoon-at-the-pool-v3.0.0-windows-x86_64.zip` from [Releases](https://github.com/Emmanuel-man/afternoon-at-the-pool/releases). Ready-to-use store copy for itch.io lives in [`docs/itch-release-notes.md`](docs/itch-release-notes.md).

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

All rights are reserved in the *Afternoon at the Pool* name and branding, bracelet icon and artwork (`assets/branding/`), original synthesized encounter and pool audio cues (`assets/audio/glint_twinkle.wav`, `pickup_chime.wav`, `return_chime.wav`, `encounter_complete.wav`, `board_spring.wav`, `toy_bounce.wav`, `evening_crickets.wav`, `duck_squeak.wav`, `hoop_score.wav`, `deck_step.wav`, `ocean_waves.wav`, and `seagull_call.wav`), screenshots (`docs/screenshots/`), scene compositions, and dialogue (`resources/dialogue/`). See [LICENSE-ASSETS.md](LICENSE-ASSETS.md) for details, and contact the project owner for permission to reuse or redistribute these original creative materials.

Third-party materials retain their respective licenses. Adopted CC0 1.0 pool music, water ambience, swimmer effect, and menu audio files are documented with their creators, source URLs, and licenses in [CREDITS.md](CREDITS.md).
