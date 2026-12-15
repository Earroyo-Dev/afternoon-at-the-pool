# Feature Specification: Cross-platform export presets and bilingual GitHub Pages showcase

**Feature ID**: FEAT-025
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #25 — *Cross-Platform & Web Showcase*
**Verified against**: commit dbf39ce

---

## 1. Player experience

### Goals

- **Windows Desktop & Web (HTML5) export presets.** Configure clean `Windows Desktop` and `Web` presets in `export_presets.cfg` alongside `Linux`, plus `rendering/renderer/rendering_method.web="gl_compatibility"` in `project.godot` so WebGL2 exports render cleanly while desktop builds stay on Vulkan Forward+.
- **Cloud cross-platform export workflow.** Add `.github/workflows/export-builds.yml` (`workflow_dispatch`) to export Linux, Windows, and Web ZIPs cleanly on GitHub Actions runners without consuming local disk space for extra export templates.
- **Bilingual GitHub Pages showcase (`docs/index.html`).** Provide a warm, sunlit, zero-dependency responsive landing page in `docs/index.html` with a live English / Español toggle, animated gameplay preview GIF, screenshot showcase (including Night Swim, Pool Toys, Deck Walk, Lounger Rest, Diving Board Flip, and Summer Memories), controls guide, and direct GitHub Release download buttons.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `export_presets.cfg` | MODIFY | Add `preset.1` (`Windows Desktop`) and `preset.2` (`Web`) matching `preset.0` (`Linux`) exclusion filters. |
| `project.godot` | MODIFY | Set `[rendering]` `renderer/rendering_method.web="gl_compatibility"` for WebGL2 export compatibility. |
| `.github/workflows/export-builds.yml` | NEW | On-demand GitHub Actions workflow exporting Linux, Windows, and Web ZIP artifacts using Godot 4.7.2 export templates. |
| `docs/index.html` | NEW | Self-contained, responsive, bilingual (EN/ES) GitHub Pages landing page referencing `screenshots/*` and latest Releases. |
| `.github/workflows/ci.yml` | MODIFY | Verify `docs/index.html` exists and all local relative `screenshots/...` image references inside it resolve on disk. |
