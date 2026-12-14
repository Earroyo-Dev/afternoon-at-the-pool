# Feature Specification: Controls polish and GitHub Actions CI

**Feature ID**: FEAT-011
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #10 — *Polish & CI*
**Verified against**: commit ef91032

---

## 1. Player experience

### Problem

Gamepad players cannot adjust right-stick camera look speed in `SettingsMenu`, paused players have no full keyboard+gamepad reference overlay inside `PauseMenu`, and pull requests have no automated CI workflow checking scripts, scene references, and headless Godot import.

### Goals

- **Gamepad look sensitivity setting.** Add `gamepad_sensitivity` (`1.0..5.0` rad/s, default `2.5`) to `GameSettings`, wired live to `CameraRig.stick_speed`, persisted in `user://settings.cfg`, and editable via a **Gamepad sensitivity** slider inside a clean two-column `SettingsMenu` layout (`Camera & Display` | `Audio`) that fits spaciously inside 1280×720.
- **In-game Controls reference in `PauseMenu`.** Add a **Controls** button in `PauseMenu` opening a clean overlay listing Keyboard/Mouse and Gamepad bindings (`UiSounds` compatible, dismissible with **Back**, **Esc**, or **Start**).
- **Automated GitHub Actions CI.** Add `.github/workflows/ci.yml` validating shell syntax (`tools/install-desktop.sh`), Python syntax (`tools/generate_sounds.py`), `res://` reference integrity, and Godot 4.7.2 headless `--import` on every push and pull request.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/game_settings.gd`, `scripts/camera_rig.gd` | MODIFY | Add validated `gamepad_sensitivity` (`1.0..5.0`, default `2.5`) wired to `CameraRig.stick_speed`. |
| `scenes/ui/settings_menu.tscn`, `scripts/ui/settings_menu.gd` | MODIFY | Organize Settings into a clean two-column layout (`Camera & Display` + `Audio`) with **Gamepad sensitivity** slider fitting spaciously at 1280×720. |
| `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd` | MODIFY | Add **Controls** button and `%ControlsOverlay` card with keyboard/mouse & gamepad bindings. |
| `.github/workflows/ci.yml` | CREATE | Automated CI running shell/Python checks, `res://` reference check, and Godot 4.7.2 headless `--import`. |

---

## 3. Acceptance criteria

- [x] `GameSettings.gamepad_sensitivity` persists cleanly in `user://settings.cfg`, validates bounds `[1.0, 5.0]`, and updates `CameraRig.stick_speed` live.
- [x] Two-column `SettingsMenu` and `PauseMenu` **Controls** overlay render cleanly with zero clipping at 1280×720 (screenshots inspected) and support keyboard, mouse, gamepad, and `UiSounds`.
- [x] `.github/workflows/ci.yml` runs cleanly on GitHub Actions without errors.
- [x] `godot --headless --path . --import` and full 3-encounter `--autotest` pass at ~60 FPS on Intel Iris 540.
