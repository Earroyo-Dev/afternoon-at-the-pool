# TASK-009: Export a standalone Linux build

**Feature**: FEAT-003 — Ubuntu desktop launcher
**Spec**: `sdd/specs/ubuntu-launcher.spec.md`
**Issue**: #18
**Status**: done
**Priority**: high
**Effort**: S (< 2h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements Module 1 of `FEAT-003`. Adds a checked-in Godot 4.7 Linux `x86_64` export preset so *Afternoon at the Pool* can be exported reproducibly from the command line into a single self-contained executable and run without the Godot editor, while keeping build outputs out of Git.

---

## Scope

- Add `build/` to `.gitignore` so exported binaries and artifacts are never committed.
- Create `export_presets.cfg` with a runnable `"Linux"` (`x86_64`) preset targeting `build/linux/afternoon-at-the-pool.x86_64`, with `binary_format/embed_pck=true` and `exclude_filter="sdd/*"`.
- Verify that `godot --headless --path . --export-release "Linux" build/linux/afternoon-at-the-pool.x86_64` produces a self-contained executable that launches cleanly and completes `tools/autotest.gd` on Ubuntu.

**Out of scope:**

- Per-user `.desktop` launcher, icon installation, and `README.md` install guide (belongs to `TASK-010`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `.gitignore` | MODIFY | Ignore `build/` directory. |
| `export_presets.cfg` | CREATE | Godot 4.7 Linux `x86_64` export preset with embedded PCK. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists

Verified on `main` at `ed4a52f`:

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
assets/branding/afternoon-at-the-pool.png → 512 × 512 8-bit RGB PNG
scripts/main.gd:44 → loads res://tools/autotest.gd when "--autotest" is in OS.get_cmdline_user_args()
Godot CLI: /home/emmanuel/.local/bin/godot (4.7.2.stable.official.ed1daf0bf)
Export templates: ~/.local/share/godot/export_templates/4.7.2.stable/linux_release.x86_64
```

### Does not exist (do not reference)

- ~~`export_presets.cfg`~~ (created by this task)
- ~~`build/`~~ (created at export time, ignored in `.gitignore`)
- ~~`tools/install-desktop.sh`~~ (created in `TASK-010`)

---

## Implementation notes

- Exclude `sdd/*` from the exported PCK (`exclude_filter="sdd/*"`) while keeping `tools/autotest.gd` included so `./build/linux/afternoon-at-the-pool.x86_64 --always-on-top -- --autotest --shots=<folder>` exercises the real exported package end-to-end.
- Create `build/linux` before running `--export-release` because Godot requires the output parent directory to exist.
- Confirm `git status` shows no untracked files under `build/` after exporting.

---

## Acceptance criteria

- [x] `export_presets.cfg` defines a working `"Linux"` (`x86_64`) preset with `binary_format/embed_pck=true` targeting `build/linux/afternoon-at-the-pool.x86_64`, and `.gitignore` excludes `build/`.
- [x] `godot --headless --path . --export-release "Linux" build/linux/afternoon-at-the-pool.x86_64` finishes with exit code `0` and produces a single self-contained executable (no sidecar `.pck` required).
- [x] Running `./build/linux/afternoon-at-the-pool.x86_64` opens the live pool title screen, and running it with `--always-on-top -- --autotest --shots=<folder>` plays through the full bracelet encounter without errors.
- [x] `godot --headless --path . --import` finishes without errors.
- [x] Playtest below passes on Ubuntu.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`.
2. Run `mkdir -p build/linux && godot --headless --path . --export-release "Linux" build/linux/afternoon-at-the-pool.x86_64` and verify `git status` ignores `build/`.
3. Launch `./build/linux/afternoon-at-the-pool.x86_64` directly from a directory outside the repository (such as `$HOME`) to confirm the embedded PCK makes it self-contained, and record FPS on the Intel Iris 540.
4. Run `./build/linux/afternoon-at-the-pool.x86_64 --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the rendered frames (`01` through `08_encounter_complete`).

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/ubuntu-launcher.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-009-export-standalone-linux-build` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #18`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: See branch `feat/TASK-009-export-standalone-linux-build` and its pull request, based on `2d9e9e0`.
**Playtest results**: Imported (`godot --headless --path . --import`) and exported `build/linux/afternoon-at-the-pool.x86_64` (`71 MiB` stripped `ELF 64-bit LSB executable, x86-64` with embedded PCK and `sdd/*` excluded) in Godot 4.7.2 on Ubuntu (`Intel Iris Graphics 540`). Confirmed `git status` ignores `build/`, launched the standalone binary directly from `$HOME` outside the repository to confirm it requires no sidecar `.pck`, verified `WM_CLASS = "Godot_Engine", "Afternoon at the Pool"` for `TASK-010`, and ran the full `--autotest` directly from the exported binary (`fps=60`, inspecting `04_at_bracelet.png` and `08_encounter_complete.png`).
**Deviations from the spec**: none
