# Step 6: Analysis Dispatch

Mark progress: `TaskUpdate(taskId: "3", status: "in_progress")`

Process INVESTIGATE questions in **batches of 5 parallel Task calls** (smaller batches because Opus analysis is heavier).

For each batch:

```
For questions[i..i+4] not yet analyzed:
  Launch up to 5 parallel Task calls:

    Task(
      subagent_type: "file-analyzer",
      description: "Analyze: {shortQuestion} in {fileName}",
      prompt: "filePath: {filePath}
question: {question}
questionId: {questionId}
sessionDir: .reflect/sessions/{sessionId}
fileHash: {hash}

--- PROJECT CONTEXT ---
{PROJECT_CONTEXT_BLOCK}

--- ANALYSIS DIMENSIONS ---
{DIMENSIONS_BLOCK}

--- EXTERNAL DEPENDENCIES (do NOT read source) ---
{EXTERNAL_DEPS_BLOCK}

--- PATH ALIASES ---
{ALIASES_BLOCK}"
    )
```

Each Task uses the `file-analyzer` agent (model: opus) which has full deep analysis instructions in its system prompt. The prompt passes the specific question, file parameters, and project context.

After each batch of 5 completes:
1. Parse each Task's returned summary line
2. Update `manifest.json`:
   - Increment file's `analyzedCount`
   - When `analyzedCount === questionCount` (all INVESTIGATE questions for that file are done), set status to `"analysis_done"` and increment `stats.completedFiles`
   - Increment `stats.completedAnalyses`
3. Write updated manifest

Display batch progress:
```
Analysis batch 1/68: 5 questions
  [1/5] HIGH: SQL injection via string concatenation (UserController.php:45-67)
  [2/5] MEDIUM: Missing input validation on email parameter (UserController.php:120-135)
  ...
```

Mark progress: `TaskUpdate(taskId: "3", status: "completed")`

---

**Step 6 complete.** Read `steps/step-7-reports.md` and execute it.
