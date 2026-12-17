# Feature Specification: Oceanfront VIP Player Cabana, 3D trophies, cabana themes, and beach crab pet

**Feature ID**: FEAT-036
**Date**: 2026-12-17
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #36 — *VIP Player Cabana, 3D Trophies & Beach Pet*
**Verified against**: commit 769dadb

---

## 1. Player experience

### Goals

- **Personal VIP Oceanfront Cabana.** Positioned on a prime timber deck overlooking Golden Beach (`(-12.5, BEACH_Y, 31.5)`), the player's own VIP Cabana features a `"VIP CABANA"` plaque, restable oceanfront lounger/bench, warm lanterns, and a **3D Cedar Trophy Pedestal** where **4 physical 3D trophies** materialize automatically as feats are achieved:
  1. *Golden Pool Chalice* (all 5 pool treasures returned)
  2. *Aqua Scooter Trophy* (completed Scooter Time Trial)
  3. *Golden Soccer Ball* (scored in Beach Soccer)
  4. *Crystal Lighthouse Miniature* (opened Lighthouse Sea Cave chest)
- **Customizable VIP Cabana Decor Themes.** Unlock and switch between *Sunset Gold* (free), *Ocean Breeze* (`4 shells`), and *Neon Party* (`5 shells`) right in the **Surf & Shell Kiosk** (`ShopOverlay`)!
- **Loyal Tropical Beach Pet — *Coralito the Hermit Crab*.** Unlock **Friendly Beach Crab Pet** (`5 shells`) in `ShopOverlay` to summon an adorable articulated coral crab wearing a spiral pastel shell who trots happily beside the player across dry land and perches right on the front of the player's Scooter, Paddleboard, Flamingo Float, or Jet Ski!

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/vip_cabana.gd` | NEW | Oceanfront VIP Cabana structure, 4 dynamic 3D trophy meshes synced to `SaveGame`, and live canopy/cushion/lantern theme application (`apply_theme(theme_id)`). |
| `scripts/beach_pet.gd` | NEW | Articulated coral hermit-crab companion with scuttling legs & eye stalks that follows the player on land and rides on watercraft/scooter decks when equipped. |
| `scripts/save_game.gd` & `scripts/ui/shop_overlay.gd` | MODIFY | Persist `cabana_theme` (`sunset_gold`, `ocean_breeze`, `neon_party`) and `pet_equipped` (`crab_pet`), adding them to `ShopOverlay.CATALOG`. |
| `scripts/resort_world.gd`, `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Spawn `VipCabana` and `BeachPet`, unlock `beach_companion` memory, localize EN/ES strings, and verify trophy display, theme swap, and pet following/riding in `--autotest`. |
