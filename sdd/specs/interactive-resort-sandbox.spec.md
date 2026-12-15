# Feature Specification: Interactive resort sandbox (scooter, soccer, bar, shower, radio, benches)

**Feature ID**: FEAT-028
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #28 — *Interactive Resort Sandbox*
**Verified against**: commit c0780fc

---

## 1. Player experience

### Goals

- **Rideable Beach Cruiser Scooter.** Parked outside the South Beach Gate (`(2.0, 0.34, 23.2)`), players press `E` / `X` to mount and cruise smoothly across the resort boardwalks, terrace bar patio, golden sand beach, and ocean pier (`~9.8 m/s`, `Shift`/`LT` boost `12.2 m/s`, `Space`/`A` bunny hop), with camera zoom-out and dismount anywhere (`E` / `X`).
- **Kickable Beach Soccer Ball & Goal.** A classic paneled soccer ball on the southwest palm lawn rolls, hops, and bounces off goalposts when kicked on foot or by scooter; scoring in the goal bursts celebratory droplets, plays `hoop_score.wav`, shows a localized goal toast, and resets the ball neatly.
- **Interactive Juice Bar, Outdoor Shower, Pool Radio & Benches.**
  - Grab a chilled lemonade cup held in hand at the Sunset Terrace Bar (`E` / `X`).
  - Toggle resort music on/off right from the retro turquoise Pool Radio on the bar (`E` / `X`), complete with floating golden music-note particles while playing.
  - Toggle a sparkling refreshing water spray from the Outdoor Rinse Shower (`E` / `X`).
  - Sit comfortably on any wooden bench across the boardwalk, terrace bar, cabanas, soccer sidelines, or Ocean Sunset Pier (`E` / `X`).
- **Expanded Summer Memories (10 total).** Add `scooter_ride`, `lemonade_break`, and `beach_soccer` memories to `JournalOverlay` (wrapped in a clean `ScrollContainer`).

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/resort_scooter.gd` | NEW | Stylized mint-aqua & cedar beach cruiser scooter mesh with spinning wheels, handlebars, and rider synchronization (`set_rider_transform`). |
| `scripts/soccer_ball.gd` | NEW | Kickable rolling/hopping soccer ball on the southwest Beach Soccer Lawn with goal detection, droplet celebration, chime, and `soccer_goal_scored` signal. |
| `scripts/resort_world.gd` | MODIFY | Instantiate `ResortScooter`, `SoccerBall`, interactive `ShowerSpray` (`CPUParticles3D`), and `RadioNotes` (`CPUParticles3D`); expose `toggle_shower()`, `set_radio_playing(playing)`, and interaction anchor coordinates. |
| `scripts/swimmer.gd` | MODIFY | Add `Locomotion.RIDING_SCOOTER` & `Locomotion.BENCH_SIT` (`mount_scooter`, `dismount_scooter`, `start_bench_sit`, `stand_up_from_bench`, `set_holding_lemonade`), plus cute held yellow lemonade cup prop on `$Model/RightShoulder`. |
| `scripts/camera_rig.gd` | MODIFY | Smoothly pull camera slightly back (`4.5 → 5.6 m`) while riding the beach scooter. |
| `scripts/pool_music.gd` | MODIFY | Add `set_radio_muted(muted)` / `is_radio_muted()` so the terrace bar radio can cleanly toggle music on/off without altering player volume slider preferences. |
| `scenes/ui/journal_overlay.tscn` | MODIFY | Wrap `JournalEntries` in a clean `ScrollContainer` so 10 Summer Memories fit smoothly at 1280×720. |
| `scripts/main.gd` & `scripts/locale.gd` | MODIFY | Dispatch localized EN/ES prompts & interactions for scooter, lemonade, radio, shower, and resort benches; add 3 new Summer Memories. |
| `tools/autotest.gd` | MODIFY | Test riding the beach scooter, grabbing lemonade, toggling shower & radio, kicking a beach soccer goal, sitting on the pier lookout bench, and verify 9/10 memories unlock cleanly! |
