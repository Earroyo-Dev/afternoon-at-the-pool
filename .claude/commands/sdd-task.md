# /sdd-task — Break a spec into tasks

Break an approved spec into small, independent tasks following `sdd/WORKFLOW.md` (Phase 2).

## Usage
```
/sdd-task sdd/specs/<slug>.spec.md
```

## Rules
- Only break down specs with `Status: approved`. Otherwise warn and ask before continuing.
- Each task must be buildable and checkable on its own, and take one to four hours.
- Check `sdd/tasks/active/` and `sdd/tasks/completed/` to avoid duplicates.
- Write no implementation code.
- Every task is linked to a GitHub issue.

## Steps

### 1. Read the spec
Extract the feature ID, title, design, modules, and acceptance criteria.

### 2. Plan the tasks
- One task per module or distinct deliverable.
- Order by dependency. For Godot: autoloads and shared scripts before the scenes that use them, scenes before wiring them into the flow, README last.
- Note which tasks share files (sequential) and which do not (can run in parallel).

### 3. Write each task's Codebase Contract
1. Copy the relevant entries from the spec's contract.
2. Re-check them against the code; it may have changed since the spec.
3. Add references for any file the task touches that the spec did not cover.
4. Include only what this task needs, plus its "does not exist" list.

A task without a filled-in Codebase Contract is incomplete.

### 4. Create the files and issues
1. Find the highest `TASK-NNN` and continue from there (start at `TASK-001`).
2. Create `sdd/tasks/active/TASK-<NNN>-<slug>.md` from `sdd/templates/task.md` with `Status: pending` and `Assigned-to: unassigned`.
3. For each task, find or create its GitHub issue. The issue states the player goal, acceptance criteria, and playtest; it links the task file. Ask the user before creating issues, then put the number in the task's `Issue:` field. Add the issue to the spec's milestone if there is one.

### 5. Commit
```bash
git add sdd/tasks/active/TASK-*.md
git commit -m "Add <N> tasks for FEAT-<NNN>: <title>"
```

### 6. Output
List each task with priority, effort, dependencies, and issue, plus which tasks can run in parallel.
