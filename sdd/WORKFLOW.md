# Afternoon at the Pool: Spec-Driven Development (SDD)

Specs are the source of truth for how a feature is built. Before starting a new system or a large change, write a spec, then break it into small tasks that a person, Claude Code, or Codex can pick up on its own.

## Features

| ID | Feature | Spec | Milestone | Status |
| --- | --- | --- | --- | --- |
| `FEAT-001` | Game shell (live title, settings, pause) | [`sdd/specs/game-shell.spec.md`](specs/game-shell.spec.md) | [First Playable](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/1) | `shipped` |
| `FEAT-002` | Return the bracelet (`.tres` dialogue, owner, completion) | [`sdd/specs/return-the-bracelet.spec.md`](specs/return-the-bracelet.spec.md) | [First Playable](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/1) | `shipped` |
| `FEAT-003` | Ubuntu desktop launcher (Linux export & user `.desktop`) | [`sdd/specs/ubuntu-launcher.spec.md`](specs/ubuntu-launcher.spec.md) | [Ubuntu Launcher](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/2) | `shipped` |
| `FEAT-004` | Pool audio (ambience, muffling, swimmer & encounter cues, volume) | [`sdd/specs/pool-audio.spec.md`](specs/pool-audio.spec.md) | [Pool Audio](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/3) | `shipped` |
| `FEAT-005` | Save progress (`user://save.cfg`, Continue / New swim, silent restore) | [`sdd/specs/save-progress.spec.md`](specs/save-progress.spec.md) | [Save Progress](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/4) | `shipped` |
| `FEAT-006` | Pool music (`Music` bus, `Music volume`, seamless CC0 loop) | [`sdd/specs/pool-music.spec.md`](specs/pool-music.spec.md) | [Pool Music](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/5) | `shipped` |
| `FEAT-007` | Second lost item and swimmer (red goggles, east-edge swimmer, multi-encounter loop) | [`sdd/specs/second-swimmer-and-goggles.spec.md`](specs/second-swimmer-and-goggles.spec.md) | [More Swimmers](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/6) | `shipped` |
| `FEAT-008` | Poolside world (ladders, loungers, umbrellas, pool float, courtyard fence, trees) | [`sdd/specs/poolside-world.spec.md`](specs/poolside-world.spec.md) | [Poolside World](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/7) | `shipped` |
| `FEAT-009` | Swim feel (articulated limb animations, underwater bubbles, surface splash VFX) | [`sdd/specs/swim-feel.spec.md`](specs/swim-feel.spec.md) | [Swim Feel](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/8) | `shipped` |
| `FEAT-010` | Third swimmer (seated west-edge swimmer, brass locker key, 3-encounter loop) | [`sdd/specs/third-swimmer-and-key.spec.md`](specs/third-swimmer-and-key.spec.md) | [Third Swimmer](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/9) | `shipped` |
| `FEAT-011` | Controls polish and CI (gamepad sensitivity, 2-column Settings, Pause Controls, GitHub Actions) | [`sdd/specs/polish-and-ci.spec.md`](specs/polish-and-ci.spec.md) | [Polish & CI](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/10) | `shipped` |
| `FEAT-012` | Living afternoon (golden-hour progression, underwater caustics, interactive pool float, foot ripples) | [`sdd/specs/living-afternoon.spec.md`](specs/living-afternoon.spec.md) | [Living Afternoon](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/11) | `shipped` |
| `FEAT-013` | Pool Journal and fourth swimmer (`Tab`/`Y` journal overlay, silver starfish charm, northeast swimmer) | [`sdd/specs/pool-journal-and-fourth-swimmer.spec.md`](specs/pool-journal-and-fourth-swimmer.spec.md) | [Pool Journal & Fourth Swimmer](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/12) | `shipped` |
| `FEAT-014` | Localization and accessibility (live English / Spanish switcher, HUD text size scaling) | [`sdd/specs/localization-and-accessibility.spec.md`](specs/localization-and-accessibility.spec.md) | [Localization & Accessibility](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/13) | `shipped` |
| `FEAT-015` | Photo Mode and Debian `.deb` packaging (free paused camera orbit/zoom + PNG capture, `build-deb.sh`) | [`sdd/specs/photo-mode-and-deb.spec.md`](specs/photo-mode-and-deb.spec.md) | [Photo Mode & Debian Packaging](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/14) | `shipped` |
| `FEAT-016` | Diving board and pool toys (playable diving board arc, `Shift`/`LT` swim dash, beach ball, dragonflies) | [`sdd/specs/diving-board-and-toys.spec.md`](specs/diving-board-and-toys.spec.md) | [Diving Board & Pool Toys](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/15) | `shipped` |
| `FEAT-017` | Fifth mystery and in-game Credits (painted seashell cross-pool clue, 5-row Journal, EN/ES Credits card) | [`sdd/specs/fifth-mystery-and-credits.spec.md`](specs/fifth-mystery-and-credits.spec.md) | [Fifth Mystery & In-Game Credits](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/16) | `shipped` |
| `FEAT-018` | Glint Assist (optional relaxed treasure shimmer & glint audio range boost in Settings) | [`sdd/specs/glint-assist.spec.md`](specs/glint-assist.spec.md) | [Glint Assist](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/17) | `shipped` |
| `FEAT-019` | Playable pool ladders, deck walking, and lounger resting | [`sdd/specs/deck-walking-and-ladders.spec.md`](specs/deck-walking-and-ladders.spec.md) | [Deck Walking & Pool Ladders](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/19) | `shipped` |
| `FEAT-020` | Evening magic, living swimmers, and acrobatic dive (head look-at, sunset fairy lights, clouds, board flip) | [`sdd/specs/evening-magic-and-flip.spec.md`](specs/evening-magic-and-flip.spec.md) | [Evening Magic & Acrobatic Dive](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/20) | `shipped` |
| `FEAT-021` | Tactile summer audio (diving board spring, inflatable toy bounce, golden-hour evening crickets) | [`sdd/specs/tactile-summer-audio.spec.md`](specs/tactile-summer-audio.spec.md) | [Tactile Summer Audio](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/21) | `shipped` |
| `FEAT-022` | Night Swim, time-of-day selector, underwater lamps, stars, fireflies, and swimmer outfit colors | [`sdd/specs/night-swim-and-customization.spec.md`](specs/night-swim-and-customization.spec.md) | [Night Swim & Swimmer Customization](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/22) | `shipped` |
| `FEAT-023` | Squeaky rubber duck, floating beach-ball goal hoop, dry deck footsteps, and splash rings | [`sdd/specs/pool-toys-footsteps-and-rings.spec.md`](specs/pool-toys-footsteps-and-rings.spec.md) | [Pool Toys, Footsteps & Splash Rings](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/23) | `shipped` |
| `FEAT-024` | Sunset epilogue dialogues and Summer Memories tab in Pool Journal | [`sdd/specs/epilogue-and-memories.spec.md`](specs/epilogue-and-memories.spec.md) | [Sunset Epilogue & Summer Memories](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/24) | `shipped` |
| `FEAT-025` | Cross-platform export presets (Windows & Web) and bilingual GitHub Pages landing site | [`sdd/specs/cross-platform-and-web-showcase.spec.md`](specs/cross-platform-and-web-showcase.spec.md) | [Cross-Platform & Web Showcase](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/25) | `shipped` |
| `FEAT-026` | Open-world 3D land physics, jumping, solid ground collision, and vault-out from any pool edge | [`sdd/specs/open-world-locomotion.spec.md`](specs/open-world-locomotion.spec.md) | [Open-World Locomotion & Vault-Out](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/26) | `shipped` |
| `FEAT-027` | Open Beach Club & Resort world (Sunset Terrace Bar, Palm Cabanas, Beach, Turquoise Ocean, Wooden Pier) | [`sdd/specs/beach-resort-world.spec.md`](specs/beach-resort-world.spec.md) | [Open Beach Club & Resort World](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/27) | `shipped` |
| `FEAT-028` | Interactive Resort Sandbox (rideable beach scooter, beach soccer, juice bar, outdoor shower, radio, benches) | [`sdd/specs/interactive-resort-sandbox.spec.md`](specs/interactive-resort-sandbox.spec.md) | [Interactive Resort Sandbox](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/28) | `shipped` |
| `FEAT-029` | Swimmable ocean, pier dive & ladder, coral seabed, and stand-up paddleboard | [`sdd/specs/ocean-swimming-and-paddleboard.spec.md`](specs/ocean-swimming-and-paddleboard.spec.md) | [Swimmable Ocean & Paddleboard](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/29) | `shipped` |
| `FEAT-030` | Living resort NPCs (bartender, cabana guest, pier fisherman) and 3 beach & ocean quests | [`sdd/specs/living-resort-npcs.spec.md`](specs/living-resort-npcs.spec.md) | [Living Resort NPCs & Beach Quests](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/30) | `shipped` |
| `FEAT-031` | Resort mini-games (scooter checkpoint race, beach soccer scoreboard, pier fishing) | [`sdd/specs/resort-minigames.spec.md`](specs/resort-minigames.spec.md) | [Resort Mini-Games & Saved Records](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/31) | `shipped` |
| `FEAT-032` | Sea shell currency, Surf & Shell Kiosk shop, sun hat, sunglasses, scooter skins, and flamingo float | [`sdd/specs/resort-shop-and-customization.spec.md`](specs/resort-shop-and-customization.spec.md) | [Resort Shop, Sea Shells & Customization](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/32) | `shipped` |
| `FEAT-033` | Spatial 3D ocean surf audio, soaring seagulls, and live continuous day/night cycle | [`sdd/specs/coastal-ambience-and-day-cycle.spec.md`](specs/coastal-ambience-and-day-cycle.spec.md) | [Coastal Ambience, Seagulls & Live Day Cycle](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/33) | `shipped` |
| `FEAT-034` | Rideable Jet Ski, floating wave ramps, and offshore Lighthouse Island with sea cave chest | [`sdd/specs/jet-ski-and-lighthouse-island.spec.md`](specs/jet-ski-and-lighthouse-island.spec.md) | [Jet Ski, Wave Ramps & Lighthouse Island](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/34) | `shipped` |
| `FEAT-035` | Animated underwater sea turtle, manta rays, tropical fish schools, and Marine Sightings album | [`sdd/specs/underwater-reef-life.spec.md`](specs/underwater-reef-life.spec.md) | [Animated Reef Life & Marine Sightings](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/35) | `shipped` |
| `FEAT-036` | Oceanfront VIP Player Cabana, 4 physical 3D trophies, cabana themes, and beach crab pet | [`sdd/specs/vip-cabana-and-beach-pet.spec.md`](specs/vip-cabana-and-beach-pet.spec.md) | [VIP Player Cabana, 3D Trophies & Beach Pet](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/36) | `shipped` |
| `FEAT-037` | Toggleable GTA-style circular coastal minimap (`M`) and Tropical Rain & Rainbow weather | [`sdd/specs/minimap-and-tropical-weather.spec.md`](specs/minimap-and-tropical-weather.spec.md) | [Sandbox Minimap & Tropical Rain/Rainbow](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/37) | `shipped` |
| `FEAT-038` | Evening beach bonfire with marshmallow roasting and 3 buildable shoreline sandcastles | [`sdd/specs/beach-bonfire-and-sandcastles.spec.md`](specs/beach-bonfire-and-sandcastles.spec.md) | [Beach Bonfire, Marshmallows & Sandcastles](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/38) | `shipped` |
| `FEAT-039` | Giant spiral resort waterslide with water spray and ocean splashdown | [`sdd/specs/giant-resort-waterslide.spec.md`](specs/giant-resort-waterslide.spec.md) | [Giant Spiral Resort Waterslide](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/39) | `approved` |
| `FEAT-040` | Launchable tropical hang glider atop Lighthouse Island for panoramic sky gliding | [`sdd/specs/lighthouse-hang-glider.spec.md`](specs/lighthouse-hang-glider.spec.md) | [Lighthouse Tropical Hang Glider](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/40) | `approved` |
| `FEAT-041` | Interactive beach fireworks show and illuminated Sunset Bar dance floor | [`sdd/specs/fireworks-and-dance-floor.spec.md`](specs/fireworks-and-dance-floor.spec.md) | [Beach Fireworks & Sunset Bar Dance Floor](https://github.com/Earroyo-Dev/afternoon-at-the-pool/milestone/41) | `approved` |

## When to use SDD

Use it for:

- New game systems, such as menus, saving, dialogue, or audio.
- Changes that touch more than three files or several scenes.
- Work that will be split across sessions or agents.

Go straight to code for:

- Isolated bugs.
- Tuning numbers, such as speeds, colors, or camera distance.
- Text and documentation fixes.

## How SDD fits with GitHub

GitHub issues describe **what the player can do** and how to playtest it. SDD files describe **how it is built**.

| Level | GitHub | SDD |
| --- | --- | --- |
| Feature | Milestone or parent issue | `sdd/specs/<slug>.spec.md` (`FEAT-NNN`) |
| Unit of work | Issue with player goal and acceptance criteria | `sdd/tasks/active/TASK-NNN-<slug>.md` |

- A task names its issue in its header (`Issue: #N`). If no issue exists yet, create one when the task is created, so the two lists never disagree.
- Player-facing acceptance criteria live in the issue. The task repeats them and adds technical checks.
- A pull request links both the task file and the issue (`Closes #N`).

## Cycle

```
[Idea]
   │
   ├─ /sdd-proposal <slug>   → sdd/proposals/<slug>.brainstorm.md   (optional: explore options, no code)
   │
   ├─ /sdd-spec <slug>       → sdd/specs/<slug>.spec.md             (design and Codebase Contract)
   │
   ├─ /sdd-task <spec>       → sdd/tasks/active/TASK-NNN-<slug>.md  (small tasks linked to issues)
   │
   └─ Implement a task       → move it to sdd/tasks/completed/ and open a pull request to main
```

The `/sdd-*` commands are defined for Claude Code in `.claude/commands/` and for Codex in `.agents/skills/`. The Codex skills point to the Claude Code files, so edit only `.claude/commands/`.

| Command | Purpose |
| --- | --- |
| `/sdd-proposal <slug>` | Compare options for an unclear idea (Phase 0). |
| `/sdd-spec <slug>` | Write a spec (Phase 1). |
| `/sdd-task <spec>` | Break an approved spec into tasks (Phase 2). |
| `/sdd-status` | Summarize specs and tasks. |
| `/sdd-next` | Suggest unblocked tasks to pick up. |

## Branches

| Branch | Role |
| --- | --- |
| `main` | Always launches and plays. |
| `feat/TASK-NNN-<slug>` | One branch per task, from `main`, merged back by pull request. |

Documentation-only changes, such as a new spec, may be committed straight to `main`.

## Phase 0: Proposal (optional)

Useful when the idea is still vague. Explore options A, B, and C, recommend one, and feed it into the spec. Template: `sdd/templates/brainstorm.md`.

## Phase 1: Spec

Template: `sdd/templates/spec.md`. A spec covers:

1. Player experience and goals
2. Design: scenes, nodes, scripts, signals, and data
3. Modules (each becomes at least one task)
4. Playtest and automated checks
5. Acceptance criteria
6. **Codebase Contract**
7. Implementation notes
8. Open questions

A spec starts as `draft`. When the owner approves it, its status becomes `approved` and it can be broken into tasks. When every task is done, it becomes `shipped`.

### Codebase Contract: the most important section

The contract lists the scenes, node paths, scripts, functions, signals, input actions, and autoloads the feature will use, each checked against the code with `grep` or by reading the file. It also lists what **does not exist**, so nobody invents it.

```
### Exists (verified at commit abc1234)
- scripts/camera_rig.gd:19 → @export var mouse_sensitivity := 0.003
- scenes/main.tscn → node HUD (CanvasLayer) with DiscoveryLabel

### Does not exist (do not reference)
- ~~GameSettings autoload~~ (created by this feature)
- ~~res://scenes/title_screen.tscn~~
```

## Phase 2: Tasks

Template: `sdd/templates/task.md`. Each task:

- Can be built and checked on its own.
- Takes one to four hours.
- Has acceptance criteria and a playtest section.
- Declares `Depends-on` when it needs another task first.
- Names its GitHub issue.

Task IDs are global and incremental: `TASK-001`, `TASK-002`, and so on.

## Phase 3: Implementation

1. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
2. Set the header to `Status: in-progress` and fill in `Assigned-to`.
3. Create the branch `feat/TASK-NNN-<slug>` from `main`.
4. Implement only the task's scope. Record extra work you discover as a new task.
5. Check the acceptance criteria and run the playtest.
6. Move the file to `sdd/tasks/completed/` and fill in the completion note.
7. Open a pull request to `main` that links the task and closes the issue.

## Phase 4: Validation

When every task of a spec is complete:

- Change the spec to `Status: shipped` with the date.
- Update the README if launch steps, controls, or decisions changed.

## Quality rules

1. **Respect the scope.** Extra work becomes a new task, not part of this change.
2. **Follow existing patterns.** Read the code before adding new abstractions.
3. **The Codebase Contract is binding.** Do not use a node path, function, signal, or action that is not listed without checking it first, and update the contract when you do.
4. **Keep it playable.** `main` must launch with `godot --path .` and import without errors after every merge.
5. **Write in English.** Specs, tasks, code, and commit messages follow the language rule in `AGENTS.md`.

## Standard checks for any Godot change

- `godot --headless --path . --import` finishes with no script or scene errors.
- The game launches with `godot --path .` and the changed feature can be tried from the player's perspective.
- For visual changes, `godot --path . --always-on-top -- --autotest --shots=<folder>` produces screenshots without errors. Extend `tools/autotest.gd` when a task adds a step to the encounter.

## Folders

```
sdd/
├── WORKFLOW.md          ← this file
├── templates/
│   ├── brainstorm.md    ← Phase 0
│   ├── spec.md          ← Phase 1
│   └── task.md          ← Phase 2
├── proposals/           ← brainstorms in progress
├── specs/               ← specs (draft, approved, shipped)
└── tasks/
    ├── active/          ← pending or in progress
    └── completed/       ← finished, kept as history
```

## IDs

- **FEAT-NNN**: one per spec, global and incremental.
- **TASK-NNN**: one per task, global and incremental.
- Before assigning a new ID, find the highest one in `sdd/specs/` or `sdd/tasks/`.
