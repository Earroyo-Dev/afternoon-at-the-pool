# /sdd-next — Suggest the next tasks

## Usage
```
/sdd-next [--for <name>]
```

## Steps
1. Load every task in `sdd/tasks/active/` and `sdd/tasks/completed/` with its status, priority, effort, dependencies, assignee, and feature.
2. A task can be picked up when:
   - `Status: pending`
   - `Assigned-to: unassigned` (or matches `--for <name>`)
   - every task in `Depends-on` is in `sdd/tasks/completed/` with `Status: done`
   - its spec is `approved` (ignore `draft` specs)
3. Sort by priority (high first), then effort (small first), then lowest ID.
4. Show the top three to five, each with its file, issue, and dependencies, and the steps to start:
   ```
   git checkout main && git pull
   git checkout -b feat/TASK-<NNN>-<slug>
   # set Status: in-progress and Assigned-to in the task header
   ```
5. If nothing is ready, say why (all blocked, all assigned, or backlog empty) and suggest `/sdd-status` or `/sdd-spec`.

Never suggest a blocked task.
