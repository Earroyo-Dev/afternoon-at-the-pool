# Task: Add Photo Mode and native Ubuntu .deb package builder

**Task ID**: TASK-029
**Feature**: FEAT-015 ([`sdd/specs/photo-mode-and-deb.spec.md`](../../specs/photo-mode-and-deb.spec.md))
**Issue**: #58
**Status**: in-progress
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Implement interactive **Photo mode** (HUD-free paused camera orbit + zoom + PNG capture) inside `PauseMenu` / `CameraRig` / `Main` and add `tools/build-deb.sh` for native Ubuntu `.deb` packaging checked by CI.

## Acceptance criteria

- [ ] `CameraRig.set_photo_mode(true)` allows orbiting and zooming (`2.2..7.5 m`) while paused and restores original distance and `PROCESS_MODE_PAUSABLE` on exit.
- [ ] `PauseMenu` **Photo mode** hides HUD and Pause overlays, captures clean PNGs (`F12` / `Space` / `A`), toggles hint (`H`), localizes to EN/ES, and returns cleanly to Pause (`Esc` / `Start` / `B`).
- [ ] `tools/build-deb.sh` builds a valid `afternoon-at-the-pool_<version>_amd64.deb` verified with `dpkg-deb --info`, `dpkg-deb --contents`, and `desktop-file-validate`.
- [ ] `tools/autotest.gd` verifies Photo Mode entry/exit and `.github/workflows/ci.yml` checks `bash -n tools/build-deb.sh`.
