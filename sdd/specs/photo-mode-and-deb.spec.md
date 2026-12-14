# Feature Specification: Photo Mode and Debian .deb packaging

**Feature ID**: FEAT-015
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #14 — *Photo Mode & Debian Packaging*
**Verified against**: commit 8069380

---

## 1. Player experience

### Problem

Players who want to admire or capture clean screenshots of the sunlit or golden-hour pool cannot hide the HUD or freely orbit the camera while paused, and Ubuntu users who prefer native system packages (`apt install ./afternoon-at-the-pool_*.deb`) only have a `.tar.gz` archive.

### Goals

- **Interactive Photo Mode.** Add a **Photo mode** button to `PauseMenu` that hides the pause menu and gameplay HUD while keeping the world paused, allows free camera orbiting (`Mouse` / `Right stick`) and zooming (`Mouse wheel`, `2.2–7.5 m`), toggles the minimal bottom-left hint bar (`H`), snaps clean PNG photos into `~/Pictures/Afternoon at the Pool/` (`F12` / `Space` / `A`) with a brief confirmation toast, and returns cleanly to `PauseMenu` (`Esc` / `Start` / `B`).
- **Native Ubuntu `.deb` builder.** Add `tools/build-deb.sh <version> [output-dir]` producing a clean, self-contained `afternoon-at-the-pool_<version>_amd64.deb` package validated by `dpkg-deb` and `desktop-file-validate`, and syntax-checked by GitHub Actions CI.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/camera_rig.gd` | MODIFY | Add `set_photo_mode(enabled: bool)` toggling `PROCESS_MODE_ALWAYS`, mouse-wheel zoom (`2.2..7.5`), and restoring distance + `PROCESS_MODE_PAUSABLE` on exit. |
| `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd` | MODIFY | Add **Photo mode** button, minimal `%PhotoOverlay` hint/toast bar, HUD visibility signals (`photo_mode_changed`), and clean PNG capture via `RenderingServer.frame_post_draw`. |
| `scripts/main.gd` | MODIFY | Connect `_pause_menu.photo_mode_changed` to hide/restore `$HUD` and toggle `_camera_rig.set_photo_mode()`. |
| `scripts/locale.gd` | MODIFY | Add Spanish translations for Photo Mode hints and `"Photo saved!"` toast. |
| `tools/build-deb.sh` | CREATE | Builds `afternoon-at-the-pool_<version>_amd64.deb` with `/opt/afternoon-at-the-pool`, `/usr/bin/afternoon-at-the-pool`, desktop entry, icon, docs, and `postinst`/`postrm` cache refreshers. |
| `.github/workflows/ci.yml` | MODIFY | Add `bash -n tools/build-deb.sh` to shell checks. |

---

## 3. Acceptance criteria

- [x] **Photo mode** hides Pause and HUD, orbits & zooms smoothly around the frozen pool, hides its own hint bar during capture (`H` or capture frame), saves a valid PNG photo, and restores HUD & Pause cleanly on exit.
- [x] All Photo Mode strings localize cleanly between English and Spanish via `Locale`.
- [x] `tools/build-deb.sh` produces a valid `.deb` verified with `dpkg-deb --info`, `dpkg-deb --contents`, and `desktop-file-validate`, and passes `bash -n`.
- [x] Full 4-encounter `--autotest` verifies Photo Mode entry, HUD hiding, and clean exit with zero warnings.
