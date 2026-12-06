# Working on Afternoon at the Pool

Start with the [README](README.md) for the game concept, camera, target platform, and open design decisions. The third-person camera is settled. Before adding engine-specific files or build commands, check whether the engine choice has been recorded in the README.

## Spec-driven development

Larger features follow the method in [sdd/WORKFLOW.md](sdd/WORKFLOW.md): a spec in `sdd/specs/`, broken into tasks in `sdd/tasks/` that are linked to GitHub issues. When a task comes from a spec, read the whole spec and check its Codebase Contract against the code before writing any. The `/sdd-*` commands live in `.claude/commands/` and, for Codex, in `.agents/skills/`.

## Making changes

- Write player-facing text, code identifiers, comments, documentation, and commit messages in English.
- Use the current issue's acceptance criteria to decide what belongs in a change. The [First Playable milestone](https://github.com/Emmanuel-man/afternoon-at-the-pool/milestone/1) describes the full encounter across issues.
- Follow the README's [rights and credits guidance](README.md#rights-and-credits) when introducing third-party assets.

## Checking gameplay

For a playable change, launch the game on Ubuntu and try the actions in the issue from the player's perspective. For swimming or camera changes, watch the swimmer at the surface, through the waterline, and underwater.

Report the actions you tried, what you observed, and anything that still needs a playtest. Add launch instructions to the README when the first runnable prototype is available.
