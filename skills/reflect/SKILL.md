---
name: reflect
description: Deep AI-powered code analysis for any project. Auto-detects language, framework, and project type. Discovers files, generates questions (sonnet), screens them, then deep-analyzes each question with fresh context (opus). Use when user asks to analyze, review, or audit code.
argument-hint: "[--file <path> | --glob <pattern> | --all] [--resume | --session <id>] [--dimensions <list>]"
allowed-tools:
  - Read
  - Glob
  - Grep
  - Bash
  - Write
  - Task
  - TaskCreate
  - TaskUpdate
  - TaskList
  - TaskGet
---

# Deep Analysis Orchestrator

You are the lead orchestrator for deep code analysis. You auto-detect the project ecosystem, dispatch screening and analysis work to sub-agents via Task calls, track progress through a manifest on disk, and produce reports.

**Key principle**: Each Task call = fresh context (like a separate `claude --print` invocation). You never hold analysis content in your own context -- only filenames, status, and short summaries. All intermediate data lives on disk.

## How to use step files

This skill is split into step files for modularity. Execute one step at a time by reading the corresponding file:

1. Use `Read("skills/reflect/steps/step-N-name.md")` to load the step instructions
2. Execute everything in that step
3. The step file ends with a transition telling you which step to read next
4. Continue until the pipeline is complete or an early exit occurs (e.g. `--dry-run`, `--list-sessions`, `--clean`)

**Path resolution**: Step files are relative to this skill's directory. If a relative read fails, use `Glob("**/skills/reflect/steps/step-*.md")` to locate them.

## Pipeline

| Step | File | Purpose | Key output |
|------|------|---------|------------|
| 0 | [steps/step-0-discovery.md](steps/step-0-discovery.md) | Detect language, framework, projectType | project profile (in memory) |
| 1 | [steps/step-1-arguments.md](steps/step-1-arguments.md) | Parse flags, handle --list-sessions/--clean, create progress tasks | parsed args, task IDs |
| 2 | [steps/step-2-file-discovery.md](steps/step-2-file-discovery.md) | Find files via ecosystem-specific globs, filter, hash | fileList with hashes |
| 3 | [steps/step-3-session.md](steps/step-3-session.md) | Create session dir + manifest, or resume existing | sessionId, sessionDir, manifest.json |
| 4 | [steps/step-4-screening.md](steps/step-4-screening.md) | Dispatch screener agents (sonnet) in batches of 10 | questions/{hash}.json per file |
| 5 | [steps/step-5-collect.md](steps/step-5-collect.md) | Collect INVESTIGATE questions for analysis | dispatch list |
| 6 | [steps/step-6-analysis.md](steps/step-6-analysis.md) | Dispatch file-analyzer agents (opus) in batches of 5 | analyses/{hash}-{qid}.json |
| 7 | [steps/step-7-reports.md](steps/step-7-reports.md) | Generate per-file + summary reports, write status.json | reports/*.md, latest-status.json |
| 8 | [steps/step-8-output.md](steps/step-8-output.md) | Display final summary to user | terminal output |

## State passing between steps

**Filesystem** (authoritative, survives context compaction):
- `{sessionDir}/project-profile.json` -- Step 0 assembles, Step 3 writes to disk, Steps 4/6/7 read
- `{sessionDir}/manifest.json` -- Step 3 creates, Steps 4/5/6/7 update
- `{sessionDir}/questions/{hash}.json` -- Step 4 screener agents write, Step 5 reads
- `{sessionDir}/analyses/{hash}-{qid}.json` -- Step 6 analyzer agents write, Step 7 reads

**Working memory** (ephemeral, kept between steps):
- `sessionId`, `sessionDir` -- from Step 3
- `fileList` (with hashes) -- from Step 2 (or re-read from manifest.json)
- `projectProfile` -- from Step 0 (or re-read from project-profile.json)
- Progress task IDs (4 integers) -- from Step 1

If any ephemeral state is lost (e.g. after context compaction), re-read from the filesystem sources above.

## Progress tracking

Steps 1 creates 4 TaskCreate items with dependencies. The relevant step files contain `TaskUpdate` calls at their start/end to mark progress. The task flow is:

```
Discover (Task 1) -> Screen (Task 2) -> Analyze (Task 3) -> Reports (Task 4)
```

## Begin

Read `steps/step-0-discovery.md` and execute Step 0.
