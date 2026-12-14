# TASK-024: Add brass locker key, seated west-edge swimmer, and 3-encounter autotest

**Feature**: FEAT-010 — Third swimmer and lost locker key
**Spec**: `sdd/specs/third-swimmer-and-key.spec.md`
**Issue**: #48
**Status**: in-progress
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements `FEAT-010` (`sdd/specs/third-swimmer-and-key.spec.md`), adding a third lost treasure (`brass_key`) near the southwest pool ladder and a seated swimmer (`KeyOwner`) dangling feet over the west deck edge.

---

## Acceptance criteria

- [ ] `LockerKey` (`brass_key`) sits flush near the southwest ladder `(-3.9, -3.5, 4.6)` with glint and positional `GlintAudio`.
- [ ] `KeyOwner` sits on the west deck edge `(-6.15, 0.3, -2.5)` kicking feet calmly, speaks authored `.tres` dialogue at the surface, and holds up the returned key happily.
- [ ] All 3 encounters work in any order, persist cleanly to `user://save.cfg`, restore silently on **Continue**, and pass full 3-encounter `--autotest` at ~60 FPS on Intel Iris 540.

---

## Completion note

*(Fill in when finished.)*

**Completed by**:
**Date**: YYYY-MM-DD
**Commits**:
**Playtest results**:
**Deviations from the spec**:
