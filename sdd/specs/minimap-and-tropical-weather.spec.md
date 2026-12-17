# Feature Specification: Toggleable GTA-style circular coastal minimap and Tropical Rain & Rainbow weather

**Feature ID**: FEAT-037
**Date**: 2026-12-17
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #37 — *Sandbox Minimap & Tropical Rain/Rainbow*
**Verified against**: commit 769dadb

---

## 1. Player experience

### Goals

- **Circular GTA/Sandbox Coastal Minimap (`M`).** A crisp circular radar in the bottom-right corner of `$HUD` (`M` key to toggle anytime, persisted as `minimap_enabled` in `GameSettings`) renders the pool courtyard, resort grounds, Golden Beach shoreline, Sunset Pier, and offshore **Lighthouse Island**, with live color-coded blips for the player's heading arrow, parked/moored vehicles (Scooter, Jet Ski, Paddleboard, Flamingo), Sunset Bar, Surf & Shell Kiosk, VIP Cabana, active race checkpoint, and unreturned resort quest treasures.
- **Tropical Sun-Shower Rain & Ocean Rainbow.** Players can toggle **Weather** (`Sunny` / `Tropical Rain`) in Settings—or ring the brass **Weather Bell** at the VIP Cabana—to summon a warm tropical sun-shower (`CPUParticles3D` raindrops around the camera) complete with a grand **7-band translucent Tropical Rainbow** arching across the sky over the Turquoise Ocean & Lighthouse Island!

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/ui/minimap_hud.gd` | NEW | Lightweight `Control._draw()` circular coastal radar displaying geography, player heading cone/arrow, vehicles, landmarks, and quest/race blips. |
| `scripts/tropical_weather.gd` | NEW | Camera-following warm summer rain emitter + grand 7-band 3D rainbow arch over the ocean synced to `GameSettings.weather`. |
| `scripts/input_actions.gd` & `scripts/game_settings.gd` | MODIFY | Register `toggle_minimap` (`KEY_M`) and persist `minimap_enabled: bool` + `weather: String` (`"sunny"`, `"rain"`). |
| `scenes/ui/settings_menu.tscn` & `scripts/ui/settings_menu.gd` | MODIFY | Add Weather cycle button / Minimap toggle cleanly into Settings. |
| `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Attach `MinimapHud` to `$HUD` and `TropicalWeather` to `ResortWorld`, handle `toggle_minimap`, localize EN/ES strings, and verify minimap toggle + rain/rainbow activation in `--autotest`. |
