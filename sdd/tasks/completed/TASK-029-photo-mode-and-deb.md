# Task: Add Photo Mode and native Ubuntu .deb package builder

**Task ID**: TASK-029
**Feature**: FEAT-015 ([`sdd/specs/photo-mode-and-deb.spec.md`](../../specs/photo-mode-and-deb.spec.md))
**Issue**: #58
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Implement interactive **Photo mode** (HUD-free paused camera orbit + zoom + PNG capture) inside `PauseMenu` / `CameraRig` / `Main` and add `tools/build-deb.sh` for native Ubuntu `.deb` packaging checked by CI.

## Acceptance criteria

- [x] `CameraRig.set_photo_mode(true)` allows orbiting and zooming (`2.2..7.5 m`) while paused and restores original distance and `PROCESS_MODE_PAUSABLE` on exit.
- [x] `PauseMenu` **Photo mode** hides HUD and Pause overlays, captures clean PNGs (`F12` / `Space` / `A`), toggles hint (`H`), localizes to EN/ES, and returns cleanly to Pause (`Esc` / `Start` / `B`).
- [x] `tools/build-deb.sh` builds a valid `afternoon-at-the-pool_<version>_amd64.deb` verified with `dpkg-deb --info`, `dpkg-deb --contents`, and `desktop-file-validate`.
- [x] `tools/autotest.gd` verifies Photo Mode entry/exit and `.github/workflows/ci.yml` checks `bash -n tools/build-deb.sh`.

## Completion note

Added interactive Photo Mode (`PauseMenu` + `CameraRig.set_photo_mode`) with paused orbit/zoom, clean HUD-free PNG captures saved to `~/Pictures/Afternoon at the Pool/`, and EN/ES localization, plus `tools/build-deb.sh` verified with `dpkg-deb` (`25 MiB` `.deb`) and `desktop-file-validate`. Verified visually and via full 4-encounter `--autotest`.
