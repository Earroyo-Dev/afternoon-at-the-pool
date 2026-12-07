# TASK-010: Install and uninstall the Ubuntu desktop launcher

**Feature**: FEAT-003 — Ubuntu desktop launcher
**Spec**: `sdd/specs/ubuntu-launcher.spec.md`
**Issue**: #19
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-009
**Assigned-to**: antigravity

---

## Context

Implements Module 2 of `FEAT-003`. Lets Ubuntu players install *Afternoon at the Pool* into their user applications menu with its bracelet icon (without `sudo`), launch it like a native desktop game, and uninstall it cleanly, with clear instructions in `README.md`.

---

## Scope

- Create executable `tools/install-desktop.sh` (`#!/usr/bin/env bash`, `set -euo pipefail`) supporting:
  - `install` (default when called with no arguments): exports `build/linux/afternoon-at-the-pool.x86_64` automatically via `godot --headless --path . --export-release "Linux"` if missing (with an actionable error if `godot` or `4.7.2.stable` templates are missing), installs the binary to `${XDG_DATA_HOME:-$HOME/.local/share}/afternoon-at-the-pool/afternoon-at-the-pool`, copies `assets/branding/afternoon-at-the-pool.png` to `${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/512x512/apps/afternoon-at-the-pool.png`, writes `${XDG_DATA_HOME:-$HOME/.local/share}/applications/afternoon-at-the-pool.desktop`, validates it with `desktop-file-validate` when available, and refreshes desktop/icon caches (`update-desktop-database`, `gtk-update-icon-cache`) when available.
  - `--uninstall` / `uninstall`: idempotently removes the installed binary directory, `.desktop` file, and icon file under `${XDG_DATA_HOME:-$HOME/.local/share}` and refreshes desktop/icon caches while leaving `user://settings.cfg` intact.
  - `--help` / `-h`: prints usage help.
- Verify the window `app_id` / `StartupWMClass` on Ubuntu GNOME Wayland so the running window associates cleanly with the installed `.desktop` launcher and bracelet icon.
- Update `README.md` with instructions for installing Godot 4.7.2 export templates, installing the Ubuntu desktop launcher, opening the game from the Ubuntu applications menu, and uninstalling it.

**Out of scope:**

- System-wide root installation (`/usr/share/applications`), `.deb` / Flatpak / Snap packages, or deleting `user://settings.cfg`.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `tools/install-desktop.sh` | CREATE | Per-user Ubuntu desktop installer and uninstaller script (`chmod +x`). |
| `README.md` | MODIFY | Document export template prerequisites, desktop install, launching from Ubuntu's applications menu, and uninstalling. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists

Verified on `main` at `ed4a52f` (plus `TASK-009` additions):

```
export_presets.cfg (from TASK-009) → preset "Linux" writing build/linux/afternoon-at-the-pool.x86_64
assets/branding/afternoon-at-the-pool.png → 512 × 512 PNG icon
project.godot:13-14 → config/name="Afternoon at the Pool", config/description="Find the owner of something lost at the bottom of the pool."
scripts/game_settings.gd:6 → const PATH := "user://settings.cfg" (~/.local/share/godot/app_userdata/Afternoon at the Pool/settings.cfg)
Ubuntu utilities verified present: /usr/bin/desktop-file-validate, /usr/bin/update-desktop-database, /usr/bin/gtk-update-icon-cache
```

### Does not exist (do not reference)

- ~~`tools/install-desktop.sh`~~ (created by this task)
- ~~System-level `/usr/share/applications/afternoon-at-the-pool.desktop`~~ (out of scope; per-user XDG install only)

---

## Implementation notes

- Resolve the repository root from `BASH_SOURCE[0]` (`REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"`) so `./tools/install-desktop.sh` and `bash /path/to/tools/install-desktop.sh` work from any working directory.
- Quote `Exec="..."` properly inside `afternoon-at-the-pool.desktop` in case `$XDG_DATA_HOME` or `$HOME` contains spaces, and verify `desktop-file-validate` passes with zero warnings.
- Test with an isolated temporary `XDG_DATA_HOME` (including a space in its path) as well as the real `~/.local/share` on Ubuntu GNOME, launching via `gtk-launch afternoon-at-the-pool` (or GIO desktop launch) to verify end-to-end desktop launch!

---

## Acceptance criteria

- [x] `./tools/install-desktop.sh` installs the standalone binary, `512×512` bracelet icon, and `.desktop` launcher under `${XDG_DATA_HOME:-$HOME/.local/share}` without `sudo`, auto-exporting the Linux build if `build/linux/afternoon-at-the-pool.x86_64` does not exist yet.
- [x] `desktop-file-validate` passes with zero errors or warnings on the installed `afternoon-at-the-pool.desktop`, and launching the desktop entry opens *Afternoon at the Pool* on Ubuntu GNOME with its icon and preserved `user://settings.cfg`.
- [x] `./tools/install-desktop.sh --uninstall` removes the installed binary, icon, and `.desktop` entry cleanly (even when run twice in a row) while preserving `user://settings.cfg`.
- [x] `README.md` clearly documents Godot 4.7.2 export template setup, installation, launching from the Ubuntu applications menu, and uninstallation.
- [x] Playtest below passes on Ubuntu.

---

## Playtest on Ubuntu

1. Remove `build/` if present and run `./tools/install-desktop.sh` as a normal user: confirm it exports the Linux binary automatically, installs the desktop entry and icon, and passes `desktop-file-validate`.
2. Launch the installed desktop entry on Ubuntu (`gtk-launch afternoon-at-the-pool` / Ubuntu applications menu): confirm the live pool title screen opens with existing `user://settings.cfg` intact, record FPS on the Intel Iris 540, and play through picking up or pausing.
3. Run `./tools/install-desktop.sh --uninstall` twice: confirm `~/.local/share/applications/afternoon-at-the-pool.desktop`, `~/.local/share/icons/hicolor/512x512/apps/afternoon-at-the-pool.png`, and `~/.local/share/afternoon-at-the-pool/` are gone, the second run exits `0`, and `~/.local/share/godot/app_userdata/Afternoon at the Pool/settings.cfg` is untouched.
4. Test `XDG_DATA_HOME="<temp path with spaces>" ./tools/install-desktop.sh` and `--uninstall` to confirm path-quoting safety.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/ubuntu-launcher.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-010-install-ubuntu-desktop-launcher` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #19`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: See branch `feat/TASK-010-install-ubuntu-desktop-launcher` and its pull request, stacked on `feat/TASK-009-export-standalone-linux-build` (`0a78297`).
**Playtest results**: Verified on Ubuntu GNOME (`XDG_CURRENT_DESKTOP=ubuntu:GNOME`, Godot 4.7.2, `Intel Iris Graphics 540`). Deleted `build/` and ran `tools/install-desktop.sh` from `$HOME` outside the repository: confirmed automatic CLI export of `build/linux/afternoon-at-the-pool.x86_64`, installation of the executable, `512×512` bracelet icon, and `afternoon-at-the-pool.desktop` (`StartupWMClass=Afternoon at the Pool`), and zero errors/warnings from `desktop-file-validate`. Launched the installed desktop entry via `gtk-launch afternoon-at-the-pool` on Ubuntu GNOME (running on Vulkan Forward+ on the Iris 540 at 60 FPS), tested an isolated `XDG_DATA_HOME` path containing spaces, and ran `./tools/install-desktop.sh --uninstall` twice in a row—confirming all three installed paths were removed cleanly while `~/.local/share/godot/app_userdata/Afternoon at the Pool/settings.cfg` matched its pre-test SHA-256 hash (`fae7f544...`). Re-installed at the end so the launcher is ready in the Ubuntu applications menu.
**Deviations from the spec**: none
