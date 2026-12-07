# Feature Specification: Ubuntu desktop launcher

**Feature ID**: FEAT-003
**Date**: 2026-12-07
**Author**: Emmanuel Arroyo
**Status**: shipped
**GitHub**: [Ubuntu Launcher milestone](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/2)
**Verified against**: commit fa0648b
**Shipped and tested**: 2026-12-07, integrated build dc202c4

---

## 1. Player experience

### Problem

Playing *Afternoon at the Pool* currently requires opening a terminal and running `godot --path .` from the repository or launching the project inside the Godot 4.7 editor. There is no Linux export preset, no standalone binary build, and no entry in the Ubuntu applications menu with the game's bracelet icon.

### Goals

- Export a standalone 64-bit Linux executable of *Afternoon at the Pool* from the repository with a single repeatable Godot CLI command using a checked-in `export_presets.cfg`.
- Install the game per-user on Ubuntu (without `sudo`) via `tools/install-desktop.sh` so **Afternoon at the Pool** appears in the Ubuntu applications menu (GNOME Overview / Show Apps) and dock with its orange-cord and blue-fish bracelet icon.
- Launching the installed entry opens the live pool title screen directly and plays identically to running from the project, sharing the same persistent player preferences (`user://settings.cfg`).
- Running `tools/install-desktop.sh --uninstall` cleanly removes the user's installed binary, `.desktop` launcher, and icon entry without requiring root privileges or deleting saved player settings.
- Document how to export, install, launch from the Ubuntu applications menu, and uninstall in `README.md`.

### Out of scope

- System-wide installation under `/usr` or `/opt` requiring `sudo`.
- `.deb`, Snap, Flatpak, AppImage, or Steam distribution packages.
- Code signing, auto-updaters, or remote downloaders inside the installer script.
- Windows, macOS, or ARM64 builds.

---

## 2. Design

### Overview

`export_presets.cfg` defines a single `"Linux"` (`x86_64`) export preset targeting `build/linux/afternoon-at-the-pool.x86_64` with `binary_format/embed_pck=true`, producing one self-contained executable while excluding authoring documentation (`sdd/*`). `build/` is added to `.gitignore` so local binaries stay out of Git history.

`tools/install-desktop.sh` manages per-user XDG desktop integration under `${XDG_DATA_HOME:-$HOME/.local/share}`:
1. If `build/linux/afternoon-at-the-pool.x86_64` is absent on `install`, it exports it automatically via `godot --headless --path . --export-release "Linux"` (or prints clear instructions if Godot 4.7.2 export templates are not installed).
2. Copies the executable to `~/.local/share/afternoon-at-the-pool/afternoon-at-the-pool` (`chmod 755`), installs `assets/branding/afternoon-at-the-pool.png` (`512×512`) to `~/.local/share/icons/hicolor/512x512/apps/afternoon-at-the-pool.png`, and writes `~/.local/share/applications/afternoon-at-the-pool.desktop`.
3. Validates the generated desktop file with `desktop-file-validate` and refreshes desktop/icon caches (`update-desktop-database`, `gtk-update-icon-cache`) when those standard Ubuntu tools are present.
4. On `--uninstall` (or `uninstall`), deletes those three installed paths idempotently and refreshes the caches while preserving `~/.local/share/godot/app_userdata/Afternoon at the Pool/settings.cfg`.

### Installed file layout

```
${XDG_DATA_HOME:-$HOME/.local/share}/
├── afternoon-at-the-pool/
│   └── afternoon-at-the-pool                              (self-contained x86_64 binary + embedded PCK)
├── applications/
│   └── afternoon-at-the-pool.desktop                      (Freedesktop Desktop Entry)
└── icons/hicolor/512x512/apps/
    └── afternoon-at-the-pool.png                          (512×512 bracelet icon)
```

### Flow

```
godot --headless --path . --export-release "Linux"
   │
   ▼
build/linux/afternoon-at-the-pool.x86_64   (git-ignored)
   │
   ├─ ./tools/install-desktop.sh ──────────▶ Ubuntu Applications menu ("Afternoon at the Pool" + icon)
   │                                            └── Click icon ──▶ TitleScreen ──▶ Pool encounter
   │
   └─ ./tools/install-desktop.sh --uninstall ▶ Removes binary, .desktop entry, and icon cleanly
```

### Desktop entry fields (`afternoon-at-the-pool.desktop`)

| Key | Value | Purpose |
| --- | --- | --- |
| `Type` | `Application` | Standard desktop application entry |
| `Version` | `1.0` | Desktop Entry Specification version |
| `Name` | `Afternoon at the Pool` | Matches `project.godot` `application/config/name` |
| `Comment` | `Find the owner of something lost at the bottom of the pool.` | Matches `project.godot` `application/config/description` |
| `Exec` | `"<XDG_DATA_HOME>/afternoon-at-the-pool/afternoon-at-the-pool"` | Quoting handles spaces in custom `XDG_DATA_HOME` paths |
| `Icon` | `afternoon-at-the-pool` | Resolves from `hicolor/512x512/apps/afternoon-at-the-pool.png` |
| `Terminal` | `false` | Launches directly as a GUI window without a terminal |
| `Categories` | `Game;AdventureGame;` | Standard Freedesktop categories registered with `desktop-file-validate` |
| `Keywords` | `pool;swimming;exploration;bracelet;` | Search terms in Ubuntu's GNOME launcher |
| `StartupNotify` | `true` | Shows launch feedback in Ubuntu GNOME |
| `StartupWMClass` | `Afternoon at the Pool` | Associates the running window with the bracelet icon in the dock |

### Integration points

| Existing part | Kind of change | Notes |
| --- | --- | --- |
| `export_presets.cfg` | create | Linux `x86_64` preset writing `build/linux/afternoon-at-the-pool.x86_64` with `embed_pck = true` and `exclude_filter = "sdd/*"`. |
| `.gitignore` | modify | Ignore `build/` so exported binaries are never committed. |
| `tools/install-desktop.sh` | create | Executable Bash script supporting `install` (default), `--uninstall` / `uninstall`, and `--help`. |
| `README.md` | modify | Add an **Installing on Ubuntu** section covering export templates, installing the desktop launcher, opening from the applications menu, and uninstalling. |

### Signals, autoloads, and data

- No new autoloads, scenes, or GDScript files.
- Player settings remain in `user://settings.cfg` (`~/.local/share/godot/app_userdata/Afternoon at the Pool/settings.cfg`), which Godot resolves identically between `godot --path .` and the exported executable because `application/config/name` is `"Afternoon at the Pool"`.

### Input actions

Unchanged (`WASD` / arrows, mouse / right stick, `Ctrl` / `C` / `B` / RT, `Space` / `A`, `E` / `X`, `Esc` / `Start`).

---

## 3. Modules

> Each module becomes at least one task.

### Module 1: Linux export preset and standalone build

- **Files**: `export_presets.cfg`, `.gitignore`
- **Responsibility**: Configure the Godot 4.7 Linux `x86_64` export preset (`build/linux/afternoon-at-the-pool.x86_64`, embedded PCK, `sdd/*` excluded), ignore `build/` in Git, and verify headless CLI export plus running the standalone binary through `--autotest` on Ubuntu.
- **Depends on**: Godot 4.7.2 standard export templates installed in `~/.local/share/godot/export_templates/4.7.2.stable/`.

### Module 2: Ubuntu per-user desktop installer and README instructions

- **Files**: `tools/install-desktop.sh`, `README.md`
- **Responsibility**: Provide per-user install and `--uninstall` for the binary, `512×512` bracelet icon, and validated `.desktop` entry under `${XDG_DATA_HOME:-$HOME/.local/share}`; document prerequisite export templates, installation, launching from the Ubuntu applications menu, and uninstallation in `README.md`.
- **Depends on**: Module 1.

---

## 4. Checks

### Automated

- `godot --headless --path . --import` finishes without errors.
- `mkdir -p build/linux && godot --headless --path . --export-release "Linux" build/linux/afternoon-at-the-pool.x86_64` produces an executable ELF binary with exit code `0`.
- `./build/linux/afternoon-at-the-pool.x86_64 --always-on-top -- --autotest --shots=<folder>` runs the full encounter from the exported standalone binary and produces screenshots `01` through `08_encounter_complete` without errors.
- `./tools/install-desktop.sh` installs the binary, icon, and `.desktop` file, and `desktop-file-validate ~/.local/share/applications/afternoon-at-the-pool.desktop` passes with zero errors or warnings.
- `./tools/install-desktop.sh --uninstall` removes all three installed artifacts, and running `--uninstall` a second time exits `0` cleanly.

### Playtest on Ubuntu

1. Run `./tools/install-desktop.sh` from the repository root as a normal Ubuntu user (no `sudo`).
2. Open the Ubuntu applications overview (`Super` key) and search for **Afternoon at the Pool**: confirm the entry appears with the orange-cord and blue-fish bracelet icon.
3. Launch **Afternoon at the Pool** from the applications menu (or via `gtk-launch afternoon-at-the-pool`): confirm the window opens on the live pool title screen, shows the bracelet icon, runs at comparable FPS on the Intel Iris 540, preserves existing `user://settings.cfg` preferences, and plays through returning the bracelet.
4. Quit the game and run `./tools/install-desktop.sh --uninstall`: confirm the entry disappears from `~/.local/share/applications/` and the Ubuntu applications menu while `user://settings.cfg` remains intact.

### Edge cases

- Running `./tools/install-desktop.sh` before manually exporting builds `build/linux/afternoon-at-the-pool.x86_64` automatically when `godot` and 4.7.2 export templates are present, or exits with a clear message explaining how to install the 4.7.2 export templates if they are missing.
- Custom `XDG_DATA_HOME` paths (including paths containing spaces) are quoted safely in both `tools/install-desktop.sh` and the generated `Exec=` line.
- Re-running `./tools/install-desktop.sh` over an existing installation overwrites the binary, icon, and `.desktop` file cleanly without errors.
- Running `./tools/install-desktop.sh --uninstall` when nothing is installed succeeds silently/cleanly (idempotent).

---

## 5. Acceptance criteria

- [x] `export_presets.cfg` defines a working `"Linux"` (`x86_64`) preset that exports a standalone binary to `build/linux/afternoon-at-the-pool.x86_64` (ignored by `.gitignore`).
- [x] The exported Linux binary launches and completes `tools/autotest.gd` on Ubuntu without the Godot editor.
- [x] `tools/install-desktop.sh` installs the game, `512×512` bracelet icon, and a `desktop-file-validate`-clean `.desktop` entry for the current user without `sudo`, making **Afternoon at the Pool** launchable from the Ubuntu applications menu with its icon.
- [x] `tools/install-desktop.sh --uninstall` cleanly and idempotently removes the installed binary, icon, and `.desktop` entry while keeping `user://settings.cfg`.
- [x] `README.md` documents how to install the Godot 4.7.2 export templates, export/install the Ubuntu launcher, open the game from the applications menu, and uninstall it.

---

## Shipped build verification

The integrated Ubuntu build (`dc202c4`) exported a `71 MiB` self-contained `x86_64` ELF executable (`build/linux/afternoon-at-the-pool.x86_64`) with an embedded PCK using Godot 4.7.2 standard export templates on Ubuntu GNOME (`Intel Iris Graphics 540`). The standalone binary launched from `$HOME` outside the repository, emitted `WM_CLASS = "Afternoon at the Pool"`, and completed `--autotest` at 60 FPS across all ten encounter steps. Running `tools/install-desktop.sh` from a clean build tree exported the binary automatically, installed the executable, `512×512` bracelet icon, and `afternoon-at-the-pool.desktop` under `~/.local/share/`, passed `desktop-file-validate` with zero warnings, and launched via `gtk-launch afternoon-at-the-pool` on Ubuntu GNOME. Path-quoting checks with spaces in `XDG_DATA_HOME` and back-to-back `--uninstall` runs succeeded cleanly while preserving `user://settings.cfg` byte-for-byte.

---

## 6. Codebase Contract

> **Binding.** Implementers must not reference scenes, node paths, scripts,
> functions, signals, input actions, or autoloads that are not listed here
> without checking the code first and updating this section.

### Exists (verified at commit fa0648b)

```ini
# project.godot:13-20
config/name="Afternoon at the Pool"
config/description="Find the owner of something lost at the bottom of the pool."
run/main_scene="res://scenes/title_screen.tscn"
boot_splash/image="res://assets/branding/afternoon-at-the-pool.png"
config/features=PackedStringArray("4.7", "Forward Plus")
config/icon="res://assets/branding/afternoon-at-the-pool.png"

# .gitignore:1-2
# Godot 4 cache and imported assets
.godot/
```

```
assets/branding/afternoon-at-the-pool.png → 512 × 512 8-bit RGB PNG (original project artwork)
scripts/game_settings.gd:6 → const PATH := "user://settings.cfg"
tools/autotest.gd:1-139 → full-encounter automated verification (--autotest --shots=<folder>)
```

### Verified Ubuntu environment

```
Godot CLI: /home/emmanuel/.local/bin/godot (4.7.2.stable.official.ed1daf0bf)
Desktop session: DESKTOP_SESSION=ubuntu, XDG_CURRENT_DESKTOP=ubuntu:GNOME (Wayland)
System utilities present: /usr/bin/desktop-file-validate, /usr/bin/update-desktop-database, /usr/bin/gtk-update-icon-cache, /usr/bin/curl, /usr/bin/unzip
```

### Does not exist (do not reference)

- ~~`~/.local/share/godot/export_templates/4.7.2.stable/`~~: verified absent on this machine (`~/.local/share/godot/export_templates/` is empty and `/usr/share/godot/export_templates/` does not exist). Must be installed after owner permission before Module 1 can run `--export-release`.
- ~~`export_presets.cfg`~~: created by Module 1.
- ~~`build/` directory~~: created at export time and ignored in `.gitignore` by Module 1.
- ~~`tools/install-desktop.sh`~~: created by Module 2.

### To verify during implementation

- Exact Wayland `app_id` / X11 `WM_CLASS` emitted by the Godot 4.7.2 exported binary on Ubuntu GNOME (`Afternoon at the Pool` vs `afternoon-at-the-pool`) so `StartupWMClass` in `afternoon-at-the-pool.desktop` matches the running window in the Ubuntu dock.

---

## 7. Implementation notes

### Patterns to follow

- Write `tools/install-desktop.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`, resolving the repository root relative to `BASH_SOURCE[0]` so it works regardless of the caller's current directory.
- Keep `tools/autotest.gd` inside the exported PCK (`exclude_filter="sdd/*"`) so the exported standalone executable can be smoke-tested directly with `--autotest`.
- Guard `desktop-file-validate`, `update-desktop-database`, and `gtk-update-icon-cache` with `command -v` so the script also works on minimal Ubuntu setups where optional desktop-file utilities are absent.

### Risks

| Risk | Mitigation |
| --- | --- |
| Export fails because Godot 4.7.2 export templates are missing. | Obtain owner permission to install `4.7.2.stable` templates first, and make `install-desktop.sh` check `~/.local/share/godot/export_templates/4.7.2.stable/linux_release.x86_64` with a clear error message. |
| GNOME Wayland shows a generic dock icon for the running window. | Verify the exported window's `app_id` / `WM_CLASS` on Ubuntu GNOME and set `StartupWMClass` (or matching `.desktop` basename) accordingly. |
| Exported binaries accidentally get staged in Git. | Add `build/` to `.gitignore` in Module 1 before running the first export. |

### Dependencies

| Add-on or asset | Version | Reason |
| --- | --- | --- |
| Godot standard export templates | `4.7.2.stable` | Official Godot Linux `x86_64` release template required by `--export-release "Linux"` (installed into `~/.local/share/godot/export_templates/4.7.2.stable/`, not committed to the repo). |

---

## 8. Open questions

- [x] Milestone creation — *Owner: Emmanuel*: Approved and created the [Ubuntu Launcher milestone](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/2) (milestone #2).
- [x] Export templates download — *Owner: Emmanuel*: Authorized downloading and installing the official Godot `4.7.2.stable` export templates into `~/.local/share/godot/export_templates/4.7.2.stable/`.
- [x] Uninstalling user settings — *Owner: Emmanuel*: Approved keeping `user://settings.cfg` intact on `--uninstall`.

---

## Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 0.1 | 2026-12-07 | Emmanuel Arroyo | First draft covering Linux export preset, per-user Ubuntu desktop installer/uninstaller, and README documentation. |
| 0.2 | 2026-12-07 | Emmanuel Arroyo | Linked Ubuntu Launcher milestone (#2), authorized Godot 4.7.2 export templates installation, and approved spec. |
| 1.0 | 2026-12-07 | Antigravity | Shipped Modules 1–2 through PRs #20–#21 and verified the integrated Ubuntu desktop build (`dc202c4`). |
