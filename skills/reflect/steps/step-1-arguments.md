# Step 1: Parse Arguments

Parse `$ARGUMENTS` for the following flags:

| Flag | Type | Description |
|------|------|-------------|
| `--file <path>` | string | Analyze a single file |
| `--glob <pattern>` | string | Analyze files matching glob pattern |
| `--all` | boolean | Analyze all project source files |
| `--resume` | boolean | Resume the latest incomplete session |
| `--session <id>` | string | Resume a specific session by ID |
| `--list-sessions` | boolean | List all sessions and exit |
| `--clean` | boolean | Remove all output files and exit |
| `--dry-run` | boolean | Show what would be analyzed without running |
| `--dimensions <list>` | string | Comma-separated dimension list (overrides auto-detection) |

**Validation rules:**
- Exactly one of `--file`, `--glob`, `--all` must be provided (unless `--resume`, `--session`, `--list-sessions`, or `--clean` is used)
- `--file`, `--glob`, `--all` are mutually exclusive
- If no valid arguments are provided, show usage help and stop
- If `--dimensions` is provided, override the auto-detected dimensions

## Handle utility flags first

**--list-sessions**: Use `Glob(".reflect/sessions/*/manifest.json")` and `Glob("scripts/deep-analysis/output/intermediate/*/manifest.json")` (legacy fallback) to find all sessions. Read each manifest and display a table:

```
Session ID            | Created              | Progress        | Target
----------------------|----------------------|-----------------|--------
1707300622-a1b2c3d4   | 2026-02-07 14:30:22  | 47/59 files     | all routes
```

Then stop.

**--clean**: Delete `.reflect/sessions/` and `.reflect/latest-status.json`. Also delete legacy dirs `scripts/deep-analysis/output/reports/`, `scripts/deep-analysis/output/intermediate/`, and `scripts/deep-analysis/output/summaries/` if they exist. Then stop.

## Create progress tasks

After parsing arguments -- and only if the invocation is NOT `--list-sessions`, `--clean`, or `--dry-run` -- create task items to track pipeline progress:

```
TaskCreate(subject: "Discover source files", description: "Find all analyzable files based on ecosystem and framework", activeForm: "Discovering source files")
TaskCreate(subject: "Screen files — generate questions", description: "Run screener agent on each file to generate and screen analysis questions", activeForm: "Screening files")
TaskCreate(subject: "Deep-analyze INVESTIGATE questions", description: "Run file-analyzer agent on each INVESTIGATE question with fresh context", activeForm: "Analyzing questions")
TaskCreate(subject: "Generate reports", description: "Compile per-file and summary reports from analysis results", activeForm: "Generating reports")
```

Set up dependencies so they execute in order:
```
TaskUpdate(taskId for "Screen", addBlockedBy: [taskId for "Discover"])
TaskUpdate(taskId for "Analyze", addBlockedBy: [taskId for "Screen"])
TaskUpdate(taskId for "Reports", addBlockedBy: [taskId for "Analyze"])
```

**When resuming** (`--resume` / `--session`): create the same 4 tasks, then immediately mark already-completed phases based on the loaded manifest state:
- If ALL files have `status !== "pending"` -> mark Task 1 (Discover) as `completed`
- If ALL files have `status === "questions_done"` or `status === "analysis_done"` -> mark Task 2 (Screen) as `completed`
- If ALL files have `status === "analysis_done"` -> mark Task 3 (Analyze) as `completed`

---

**Step 1 complete.** Read `steps/step-2-file-discovery.md` and execute it.
