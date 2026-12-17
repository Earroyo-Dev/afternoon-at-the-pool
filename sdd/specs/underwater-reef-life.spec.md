# Feature Specification: Animated underwater reef life and Marine Sightings album

**Feature ID**: FEAT-035
**Date**: 2026-12-17
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #35 — *Animated Reef Life & Marine Sightings*
**Verified against**: commit 769dadb

---

## 1. Player experience

### Goals

- **Living Underwater Coral Reef.** Diving beneath the turquoise ocean reveals vibrant marine creatures swimming smoothly across the sunlit seabed and Lighthouse Sea Cave:
  1. **Friendly Sea Turtle (*Tortuga marina*):** glides in a calm figure-eight loop over the central coral reef with 4 articulated flapping flippers.
  2. **Graceful Coastal Manta Rays (*Mantarraya costera*):** two diamond-winged rays undulating serenely over the deeper channel toward Lighthouse Island.
  3. **Clownfish & Blue Tang Schools (*Cardumen de arrecife*):** colorful darting schools of 3D reef fish circling the coral outcrops with animated tail-fin wagging.
  4. **Starlight Cave Starfish (*Estrellas bioluminiscentes*):** glowing cyan-gold sea stars clinging to the Lighthouse Sea Cave rocks.
- **Marine Sightings Guide (`4 / 4`).** Swimming up close (`<= 3.8 m`) or snapping a Photo Mode shot near each marine wonder logs it in `SaveGame` (`[marine]`), awards `+2 Sea Shells` + discovery toast, lists `"Marine Reef Life: X / 4"` in the `Resort` Journal tab, and unlocks `"Reef naturalist"`.

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/marine_life.gd` | NEW | Procedural animated 3D Sea Turtle, 2 Manta Rays, 4 Reef Fish Schools, and Cave Starfish cluster + proximity/photo sighting detection (`sighted(species_id, species_name)`). |
| `scripts/save_game.gd` | MODIFY | Add `[marine]` persistence (`has_marine_sighting`, `record_marine_sighting`, `get_marine_sightings`). |
| `scripts/resort_world.gd`, `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Instantiate `MarineLife`, award `+2 shells` & toast on new sighting, display `Marine Reef Life` card in `Resort` Journal tab, add `reef_naturalist` memory, localize EN/ES, and verify in `--autotest`. |
