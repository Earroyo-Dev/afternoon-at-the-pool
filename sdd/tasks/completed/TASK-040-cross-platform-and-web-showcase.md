# TASK-040: Add Windows/Web export presets and bilingual GitHub Pages landing page

**Feature**: FEAT-025 (`sdd/specs/cross-platform-and-web-showcase.spec.md`)
**Issue**: #80
**Milestone**: #25 — *Cross-Platform & Web Showcase*
**Branch**: `feat/TASK-040-cross-platform-and-web-showcase`

## Acceptance Criteria

- [ ] `export_presets.cfg` includes clean `Linux`, `Windows Desktop`, and `Web` export presets with `sdd/*, docs/*, LICENSE-ASSETS.md` excluded.
- [ ] `project.godot` sets `renderer/rendering_method.web="gl_compatibility"` while keeping desktop Forward+ untouched.
- [ ] `.github/workflows/export-builds.yml` provides clean on-demand Linux/Windows/Web export artifact builds.
- [ ] `docs/index.html` is a polished, responsive, bilingual EN/ES landing page whose relative screenshot/GIF links are validated by CI.
- [ ] `godot --headless --path . --import` passes with zero warnings or errors.
