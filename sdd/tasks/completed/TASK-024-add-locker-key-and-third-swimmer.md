# TASK-024: Add brass locker key, seated west-edge swimmer, and 3-encounter autotest

**Feature**: FEAT-010 — Third swimmer and lost locker key
**Spec**: `sdd/specs/third-swimmer-and-key.spec.md`
**Issue**: #48
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements `FEAT-010` (`sdd/specs/third-swimmer-and-key.spec.md`), adding a third lost treasure (`brass_key`) near the southwest pool ladder and a seated swimmer (`KeyOwner`) dangling feet over the west deck edge.

---

## Acceptance criteria

- [x] `LockerKey` (`brass_key`) sits flush near the southwest ladder `(-3.9, -3.5, 4.6)` with glint and positional `GlintAudio`.
- [x] `KeyOwner` sits on the west deck edge `(-6.15, 0.3, -2.5)` kicking feet calmly, speaks authored `.tres` dialogue at the surface, and holds up the returned key happily.
- [x] All 3 encounters work in any order, persist cleanly to `user://save.cfg`, restore silently on **Continue**, and pass full 3-encounter `--autotest` at ~60 FPS on Intel Iris 540.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-14
**Commits**: see PR for `feat/TASK-024-add-locker-key-and-third-swimmer`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with zero errors or dialogue warnings.
- Full 3-encounter `--autotest` passed at **60 FPS** on Intel Iris 540 (`red_goggles` → `Returned: 1 / 3` → `brass_key` → `Returned: 2 / 3` → `fish_bracelet` → `Returned: 3 / 3` → **All treasures returned**, `pickup=3 return=3 complete=1`, `strokes=41 dive=3 bubbles=3 resurface=3`, zero exit warnings); visually verified `01_start_surface.png`, `05b_key_owner_hint.png`, `05c_at_locker_key.png`, and `05d_key_returned.png`.
**Deviations from the spec**: none.
