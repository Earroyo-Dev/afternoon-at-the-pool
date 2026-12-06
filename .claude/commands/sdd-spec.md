# /sdd-spec — Write a feature specification

Create a spec following `sdd/WORKFLOW.md` (Phase 1).

## Usage
```
/sdd-spec <slug> [-- notes about motivation or scope]
```

## Rules
- Always use the template `sdd/templates/spec.md`.
- Write no implementation code. A spec is a design document.
- Feature IDs are unique: find the highest `FEAT-NNN` in `sdd/specs/` and add one.
- If `sdd/proposals/<slug>.brainstorm.md` exists, use its recommended option.
- Write in English (see `AGENTS.md`).
- Commit only after the user confirms.

## Steps

### 1. Read the context
- README (concept, camera, engine, controls) and `AGENTS.md`.
- Existing specs, so patterns stay consistent.
- Related GitHub issues and milestones: `gh issue list`, `gh issue view <n>`.

### 2. Build the Codebase Contract
This section prevents invented code. For each script, scene, or setting the feature touches:
1. Read the real file and record exact signatures, exported variables, signals, and constants with path and line.
2. For scenes, record node paths and types from the `.tscn` file.
3. Record relevant `project.godot` settings, autoloads, and input actions. Note where input actions are registered.
4. List plausible things that **do not exist**. This is the strongest guard against invention.
5. Put anything you could not confirm under "To verify during implementation".
6. Record the commit SHA you verified against.

### 3. Write the spec
- Create `sdd/specs/<slug>.spec.md` from the template with `Status: draft`, today's date, and the user as author.
- Describe the player experience first, then scenes, nodes, signals, data, and input actions.
- Split the work into modules; each will become at least one task.
- Link the GitHub milestone or parent issue if one exists.

### 4. Confirm with the user
Show a summary, the open questions, and any decision that needs the user. Wait for confirmation or changes.

### 5. Commit
```bash
git add sdd/specs/<slug>.spec.md
git commit -m "Add spec FEAT-<NNN>: <title>"
```

### 6. Next steps
1. Resolve the open questions.
2. Change the status to `approved`.
3. Run `/sdd-task sdd/specs/<slug>.spec.md`.
