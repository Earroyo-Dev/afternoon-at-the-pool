# TASK-037: Add Night Swim mode, time-of-day picker, and swimmer outfit colors

**Feature**: FEAT-022 (`sdd/specs/night-swim-and-customization.spec.md`)
**Issue**: #74
**Milestone**: #22 — *Night Swim & Swimmer Customization*
**Branch**: `feat/TASK-037-night-swim-and-customization`

## Acceptance Criteria

- [ ] `GameSettings` validates and persists `time_of_day` (`auto`/`midday`/`sunset`/`night`) and `swimmer_style` (`classic`/`ocean`/`coral`/`mint`/`lavender`/`sunflower`).
- [ ] `SettingsMenu` exposes localized EN/ES `Time of day` and `Swimsuit` buttons cleanly within the 1280×720 layout.
- [ ] Night Swim illuminates recessed underwater pool wall lamps, twinkling overhead stars, glowing courtyard fairy lights, evening crickets, and garden fireflies without adding shadow-casting lights.
- [ ] Changing `swimmer_style` immediately recolors the swimmer's swimsuit and cap.
- [ ] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
