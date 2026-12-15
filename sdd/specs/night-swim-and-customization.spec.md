# Feature Specification: Night swim, time-of-day picker, and swimmer customization

**Feature ID**: FEAT-022
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #22 — *Night Swim & Swimmer Customization*
**Verified against**: commit b2756bf

---

## 1. Player experience

### Goals

- **Time-of-day selector (`Auto` / `Midday` / `Sunset` / `Night`).** Players can keep the default story-driven progression (`Auto`) or switch anytime in Settings to bright **Midday**, warm **Sunset**, or cozy **Night** swim.
- **Night Swim atmosphere.** At night, the sky deepens to moonlit twilight-indigo, a twinkling overhead star field appears, 6 recessed underwater pool wall lamps illuminate the basin in glowing aqua-turquoise (with 2 lightweight non-shadow underwater `OmniLight3D`s), courtyard fairy lights shine at full brightness, evening crickets sing above water, and glowing warm-chartreuse garden fireflies drift over the hedges in place of daytime dragonflies.
- **Swimmer outfit customization.** Players can cycle six curated swimsuit + swim-cap color palettes (`Classic`, `Ocean`, `Coral`, `Mint`, `Lavender`, `Sunflower`) in Settings, persisted to `user://settings.cfg` and applied immediately to the swimmer mesh.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/game_settings.gd` | MODIFY | Add persisted `time_of_day` (`"auto"`, `"midday"`, `"sunset"`, `"night"`) and `swimmer_style` (`"classic"`, `"ocean"`, `"coral"`, `"mint"`, `"lavender"`, `"sunflower"`) preferences + `SWIMMER_STYLES` palette table. |
| `scenes/ui/settings_menu.tscn` & `scripts/ui/settings_menu.gd` | MODIFY | Add localized `Time of day` and `Swimsuit` cycle buttons to the two-column Settings panel. |
| `scripts/locale.gd` | MODIFY | Add Spanish translations for Time of day, Swimsuit, and all preset labels. |
| `scripts/night_details.gd` | NEW | Builds recessed underwater pool wall lamps (6 emissive lamp bezels + 2 non-shadow aqua `OmniLight3D`s inside the basin) and an overhead star field controlled by `set_night_intensity(intensity)`. |
| `scripts/garden_life.gd` | MODIFY | Add glowing drifting garden fireflies that fade in smoothly during sunset/night while dragonflies gently settle away at night (`set_night_intensity(intensity)`). |
| `scripts/poolside_props.gd` | MODIFY | Instantiate `NightDetails` as child of `PoolsideProps`. |
| `scripts/pool_atmosphere.gd` | MODIFY | Respect `GameSettings.time_of_day`, support smooth transition into Night Swim (`night_mix` 0→1), drive `NightDetails`, `GardenLife`, `FairyLights`, `SkyClouds`, and expose `get_night_mix()` and `get_evening_factor()`. |
| `scripts/audio/pool_ambience.gd` | MODIFY | Use `PoolAtmosphere.get_evening_factor()` so crickets also sing during Night Swim mode. |
| `scripts/swimmer.gd` | MODIFY | Listen to `GameSettings.changed` and apply the active `swimmer_style` swimsuit and cap colors to duplicated `Torso` and `Head` materials. |
| `tools/autotest.gd` | MODIFY | Verify switching `time_of_day` to `"night"` activates underwater lights & `night_mix > 0.8`, verify `swimmer_style` updates materials, capture `09d_night_swim.png`, and restore `"auto"` + `"classic"` before exiting. |
