# TASK-048: Add spatial 3D ocean surf audio, soaring seagulls, and live continuous day/night cycle

**Feature**: FEAT-033 (`sdd/specs/coastal-ambience-and-day-cycle.spec.md`)
**Issue**: #92
**Milestone**: #33 — *Coastal Ambience, Seagulls & Live Day Cycle*
**Branch**: `feat/TASK-048-coastal-ambience-and-day-cycle`

## Acceptance Criteria

- [x] `tools/generate_sounds.py` synthesizes `ocean_waves.wav` and `seagull_call.wav` wired into spatial 3D shoreline audio on the `Ambience` bus with zero exit warnings.
- [x] Six articulated 3D coastal seagulls soar smoothly above the Sunset Pier and Turquoise Ocean by day and golden hour.
- [x] Settings `Time of day` adds `Live Cycle` (`Ciclo vivo`) advancing a smooth real-time summer day-and-night cycle.
- [x] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
