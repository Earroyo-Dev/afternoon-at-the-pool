# TASK-036: Add diving board spring, toy bounce, and golden-hour evening crickets audio

**Feature**: FEAT-021 (`sdd/specs/tactile-summer-audio.spec.md`)
**Issue**: #72
**Milestone**: #21 — *Tactile Summer Audio*
**Branch**: `feat/TASK-036-tactile-summer-audio`

## Acceptance Criteria

- [ ] `tools/generate_sounds.py` deterministically synthesizes `board_spring.wav`, `toy_bounce.wav`, and seamless looping `evening_crickets.wav` (passing `python3 -m py_compile`).
- [ ] Diving board launch plays `board_spring.wav` on `Effects` bus via `SwimmerAudio`.
- [ ] Bumping the beach ball or orange pool float plays `toy_bounce.wav` on `Effects` bus with cooldown.
- [ ] `evening_crickets.wav` loops cleanly on `Ambience` bus, fades in during golden hour (`progress > 0.55 → 1.0`), ducks underwater and when paused, and stops cleanly on quit with zero audio exit warnings.
- [ ] `LICENSE-ASSETS.md` lists the three new original generated WAVs.
- [ ] Full 5-encounter `--autotest` passes with zero warnings or errors.
