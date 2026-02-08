---
name: reflect-status
description: Manage analysis sessions. List sessions, show progress, clean old sessions. Use when user asks about analysis sessions or wants to see what sessions exist.
argument-hint: "[--list | --session <id> | --clean]"
allowed-tools:
  - Read
  - Glob
  - Bash
  - Write
---

# Session Status Manager

You manage Reflect analysis sessions. Sessions are stored under `.reflect/sessions/` (primary) or `scripts/deep-analysis/output/intermediate/` (legacy fallback).

Parse `$ARGUMENTS` to determine the action:

## --list (default if no arguments)

1. Use Glob to find all session directories in both locations:
   - `Glob(".reflect/sessions/*/manifest.json")`
   - `Glob("scripts/deep-analysis/output/intermediate/*/manifest.json")` (legacy fallback)
2. Read each `manifest.json`
3. Display a table:

```
| Session ID              | Date                | Files | Status      | Findings |
|-------------------------|---------------------|-------|-------------|----------|
| 20260207-143022-a1b2c3  | 2026-02-07 14:30:22 | 59    | analyzed    | 47       |
| 20260206-091500-d4e5f6  | 2026-02-06 09:15:00 | 12    | screening   | 0        |
```

- **Files**: `stats.totalFiles` from manifest
- **Status**: Derive from file statuses — if all files are "analyzed" show "complete", if any are still in progress show the current phase (e.g., "screening", "analyzing"), if any are "error" show "error"
- **Findings**: `stats.totalFindings` from manifest

## --session <id>

1. Try to read `.reflect/sessions/<id>/manifest.json` first
2. If not found, try `scripts/deep-analysis/output/intermediate/<id>/manifest.json` (legacy)
3. Show detailed progress:

```
Session: <id>
Created: <createdAt>
Overall: <screenedFiles>/<totalFiles> screened, <analyzedFiles>/<totalFiles> analyzed

Files:
| File                                          | Status   | Questions | Investigate | Analyzed | Findings |
|-----------------------------------------------|----------|-----------|-------------|----------|----------|
| src/routes/_authenticated/domains/new.tsx      | analyzed | 12        | 7           | 7        | 5        |
| src/routes/_authenticated/settings/index.tsx   | screening| 0         | 0           | 0        | 0        |
```

- Show counts from each file entry in manifest
- Show aggregate stats at the bottom: `stats.bySeverity` breakdown

## --clean

1. Find all session directories in both locations
2. Sort by name (newest first)
3. If there are more than 5 sessions:
   - List the sessions that will be removed (all except the latest 5)
   - **Ask the user for confirmation before deleting**
   - If confirmed, use Bash to `rm -rf` the old session directories
   - Report how many sessions were cleaned
4. If 5 or fewer sessions exist, report "Nothing to clean — only {N} session(s) exist."
