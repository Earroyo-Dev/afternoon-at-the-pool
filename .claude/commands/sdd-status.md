# /sdd-status — Summarize specs and tasks

## Usage
```
/sdd-status [--feature <slug>]
```

## Steps
1. Read the header of each `sdd/specs/*.spec.md`: Feature ID, title, status, date.
2. Read the header of each file in `sdd/tasks/active/` and `sdd/tasks/completed/`: ID, feature, issue, status, priority, effort, dependencies, assignee.
3. Optionally check issue state with `gh issue list --state all`, and flag mismatches (for example, a done task whose issue is still open).
4. Show:
   - Specs with their status and task counts.
   - Tasks in progress, pending, and blocked (with what blocks them).
   - Tasks ready to pick up.
   - Files with missing metadata, listed separately.

With `--feature <slug>`, show only that spec and its tasks.
