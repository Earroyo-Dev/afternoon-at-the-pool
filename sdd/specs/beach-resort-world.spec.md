# Feature Specification: Open Beach Club & Resort world

**Feature ID**: FEAT-027
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #27 — *Open Beach Club & Resort World*
**Verified against**: commit d77cfef

---

## 1. Player experience

### Goals

- **Open resort gateways.** Replace the sealed white courtyard fence with three wide inviting resort gateways (South Beach Gate, West Bar Gate, East Cabana Gate) framed by timber arch posts, with solid physics layer-1 colliders along the remaining fence segments.
- **Explorable Beach Club & Resort zones:**
  - **Sunset Terrace Bar & Pool House (West):** Warm sandstone terrace, shaded pergola, tiled juice bar counter with stools, lemonade pitcher/cups, retro pool radio, and outdoor rinse shower cabana.
  - **Tropical Beach Cabanas (East):** Three colorful striped beach club cabanas along a wooden boardwalk with cozy benches and warm sunset lanterns.
  - **Palm Lawn & Beach Soccer Pitch (Southwest):** Sunlit garden field with a beach soccer goal and sidelines bench.
  - **Golden Sand Beach, Turquoise Ocean & Wooden Sunset Pier (South):** Wide palm-lined boardwalk descending onto golden sand with colorful beach umbrellas, gentle animated shoreline sea-foam, shimmering turquoise ocean, and a solid wooden pier extending out over the water with evening lanterns and a sunset lookout bench at the tip.
- **Living zone banner.** Moving between resort zones briefly updates a subtle localized zone indicator (*Pool Courtyard*, *Sunset Terrace Bar*, *Palm Cabanas*, *Beach Soccer Lawn*, *Golden Beach & Pier*).

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/poolside_props.gd` | MODIFY | Open South, West, and East gateways in the courtyard fence with solid fence colliders, clear south boardwalk sightline, and instantiate `ResortWorld`. |
| `scripts/resort_world.gd` | NEW | Procedural Beach Club & Resort builder using shared meshes, layer-1 `StaticBody3D` colliders, stylized palm trees, animated shoreline foam, sunset/night lantern illumination (`set_evening_intensity(intensity)`), and `get_zone_for_position(pos)`. |
| `scripts/pool_atmosphere.gd` | MODIFY | Drive `ResortWorld.set_evening_intensity(evening)` so beach bar, cabana, boardwalk, and pier lanterns glow warmly at golden hour and Night Swim. |
| `scripts/main.gd` & `scripts/locale.gd` | MODIFY | Show a subtle localized zone toast when walking into a new resort area. |
| `tools/autotest.gd` | MODIFY | Walk/position the player onto the Beach & Ocean Pier and Sunset Terrace Bar, verify solid floor collision (`is_on_floor()`), zone detection, and capture `05b3_resort_pier.png` and `05b4_resort_bar.png` before returning to the pool. |
