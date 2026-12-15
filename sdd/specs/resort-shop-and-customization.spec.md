# Feature Specification: Sea shell currency, Surf & Shell Kiosk shop, and avatar/scooter/float customization

**Feature ID**: FEAT-032
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #32 — *Resort Shop, Sea Shells & Customization*
**Verified against**: commit 3996f48

---

## 1. Player experience

### Goals

- **Collectible Shimmering Sea Shells.** Discover 18 pastel-and-gold **Sea Shells** scattered along the Golden Sand Beach, boardwalks, pool deck, and coral ocean seabed—plus earn bonus shells from completing resort quests (`+5`), finishing scooter races (`+3`), scoring beach soccer goals (`+2`), and catching tropical fish (`+2`). Live shell balance appears cleanly on the HUD and persists in `SaveGame`.
- **Surf & Shell Kiosk Shop (`E` / `X`).** Visit the colorful thatched **Surf & Shell Kiosk** beside the South Boardwalk (`(6.8, LAWN_Y, 27.0)`) to open a crisp bilingual shop overlay (`ShopOverlay`) where shells unlock and toggle/equip:
  1. **Straw Sun Hat** worn on the swimmer's head (`4 shells`).
  2. **Retro Resort Sunglasses** worn on the swimmer's face (`4 shells`).
  3. **Scooter Paint Jobs:** *Mint Classic* (free), *Sunset Coral* (`5 shells`), *Golden Pineapple* (`5 shells`), and *Midnight Neon* (`6 shells`).
  4. **Giant Pink Flamingo Float** (`8 shells`) — spawns/moors a rideable giant pink inflatable flamingo float in the turquoise ocean cove (`(-6.5, 0.0, 54.0)`) that players can mount (`E` / `X`) and cruise across the sea!

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/sea_shell_pickup.gd` | NEW | Gently spinning shimmering sea-shell pickup collected on touch or proximity, persisted by shell ID in `SaveGame`. |
| `scripts/flamingo_float.gd` | NEW | Rideable giant pink inflatable flamingo float moored off Golden Beach once unlocked (`Locomotion.RIDING_PADDLEBOARD` / float cruise mode). |
| `scenes/ui/shop_overlay.tscn` & `scripts/ui/shop_overlay.gd` | NEW | Clean keyboard/gamepad/mouse shop overlay using `pool_menu_theme.tres` with Buy / Equip / Unequip buttons and live shell counter. |
| `scripts/save_game.gd` & `scripts/game_settings.gd` | MODIFY | Persist shell balance, collected shell IDs, unlocked shop items (`[shop]`), and equipped hat, sunglasses, and scooter paint job. |
| `scripts/swimmer.gd` & `scripts/resort_scooter.gd` | MODIFY | Attach toggleable 3D Straw Sun Hat and Sunglasses props to `$Model/Head`, apply selected paint palette to `ResortScooter`, and support riding the Pink Flamingo Float. |
| `scripts/resort_world.gd`, `scripts/main.gd`, `scripts/locale.gd` | MODIFY | Build the 3D Surf & Shell Kiosk, spawn 18 sea shells + Flamingo Float, show HUD shell counter, award bonus shells on activities, and localize all EN/ES shop strings. |
| `tools/autotest.gd` | MODIFY | Collect sea shells, open the Surf & Shell Kiosk, buy & equip Sun Hat, Sunglasses, a Scooter Paint Job, and the Pink Flamingo Float, and test riding the Flamingo Float. |
