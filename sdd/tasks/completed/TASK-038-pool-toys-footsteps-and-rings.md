# TASK-038: Add squeaky rubber duck, floating beach-ball hoop, dry deck footsteps, and splash rings

**Feature**: FEAT-023 (`sdd/specs/pool-toys-footsteps-and-rings.spec.md`)
**Issue**: #76
**Milestone**: #23 — *Pool Toys, Footsteps & Splash Rings*
**Branch**: `feat/TASK-038-pool-toys-footsteps-and-rings`

## Acceptance Criteria

- [ ] `tools/generate_sounds.py` synthesizes `duck_squeak.wav`, `hoop_score.wav`, and `deck_step.wav` without modifying existing WAVs.
- [ ] Nudging `RubberDuck` spins/bobs it, plays `duck_squeak.wav`, and emits `duck_squeaked`.
- [ ] Pushing `BeachBall` into `PoolHoop` celebrates with droplets, plays `hoop_score.wav`, emits `goal_scored`, and displays a brief localized EN/ES toast.
- [ ] Walking on the deck plays soft `deck_step.wav` footsteps in `SwimmerAudio`.
- [ ] `SwimmerVfx` spawns expanding white foam rings on diving board and deck leap-in splashes.
- [ ] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
