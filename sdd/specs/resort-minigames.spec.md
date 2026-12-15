# Feature Specification: Resort mini-games (scooter time trial, beach soccer scoreboard, pier fishing)

**Feature ID**: FEAT-031
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #31 — *Resort Mini-Games & Saved Records*
**Verified against**: commit 3996f48

---

## 1. Player experience

### Goals

- **Scooter Checkpoint Time Trial.** Interact with the glowing **Race Starter Arch** along the South Boardwalk (`E` / `X`) to auto-mount the scooter (if on foot) and race through **6 glowing aqua checkpoint gates** looping around the Boardwalk, Golden Beach, Soccer Lawn, Sunset Terrace Bar, North Promenade, and Palm Cabanas. Displays a live timer & gate counter, plays chimes on each gate, celebrates finishes, and saves the best lap time in `SaveGame`.
- **Beach Soccer Scoreboard & Record.** A physical wooden 3D scoreboard beside the Beach Soccer Goal displays live goals (`0–99` LED-style blocks / pips) and persists career/best beach soccer goals in `SaveGame`.
- **Relaxed Pier Fishing.** Interact (`E` / `X`) at the bamboo fishing stand near the end of the Sunset Pier (`(-1.85, PIER_Y, 64.8)`) to cast a bobber into the turquoise ocean, watch gentle water ripples, wait for a bite tug + chime (`"Fish on the line! Press E / Space to reel in!"`), and collect **5 tropical fish species** (*Sunny Tang*, *Coral Clownfish*, *Azure Damselfish*, *Golden Butterflyfish*, *Starlight Angelfish*) recorded in `SaveGame` and shown in the `Resort` Journal tab!

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/scooter_race.gd` | NEW | Starter signboard/arch + 6 glowing checkpoint ring gates, active timer, gate detection, and `race_finished(elapsed, is_record)` signal. |
| `scripts/pier_fishing.gd` | NEW | Pier rod stand, held bamboo rod & floating bobber line, cast → wait → bite → catch loop, and 5 tropical fish species table. |
| `scripts/soccer_ball.gd` | MODIFY | Update 3D wooden goal scoreboard visual pips/digits and emit persisted goal updates. |
| `scripts/save_game.gd` | MODIFY | Persist `[records]` (`best_scooter_time`, `soccer_goals`) and `[fish]` (`caught_fish` species flags) in `user://save.cfg`. |
| `scripts/ui/journal_overlay.gd`, `scripts/main.gd`, `scripts/locale.gd` | MODIFY | Show mini-game personal bests and tropical fish collection in the `Resort` Journal tab; add `scooter_champion` and `master_angler` memories and full EN/ES translations. |
| `tools/autotest.gd` | MODIFY | Run a checkpoint race finish, score a soccer goal, cast & reel in a tropical fish on the pier, and verify saved records in `SaveGame`. |
