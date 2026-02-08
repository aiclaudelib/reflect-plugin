# Step 4: Screening Dispatch

Mark progress: `TaskUpdate(taskId: "2", status: "in_progress")`

Process files that need screening (status === "pending") in **batches of 10 parallel Task calls**.

## Build context blocks from project profile

Before dispatching, prepare the context blocks that will be injected into every Task prompt. Read these from `{sessionDir}/project-profile.json` if not already in memory.

**PROJECT_CONTEXT_BLOCK** (from project-profile.json):
```
You are analyzing code from {name} — a {language} {projectType} project using {framework} {frameworkVersion}.

Tech Stack:
- {language} + {framework} {frameworkVersion}
- Build: {buildTool}
- Key dependencies: {top 10-15 significant deps from externalDependencies}

{Browser Support: {browserSupport} — if frontend/fullstack, otherwise omit}

{projectInstructions from CLAUDE.md if present}

{Project-specific agents available: {name — description for each}, if any}
```

**DIMENSIONS_BLOCK**: List only the dimensions from the profile, e.g.:
```
TECHNICAL, COMPLETENESS, SECURITY, PERFORMANCE, DATA_INTEGRITY, BUSINESS
```

**EXTERNAL_DEPS_BLOCK**: The full externalDependencies list (or top 50 if very large).

**ALIASES_BLOCK**: The aliases map, e.g.:
```
App\ -> src/
@/ -> src/
```

## Dispatch screening batches

For each batch:

```
For files[i..i+9] where status === "pending":
  Launch up to 10 parallel Task calls:

    Task(
      subagent_type: "screener",
      description: "Screen: {fileName}",
      prompt: "filePath: {filePath}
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

Each Task uses the `screener` agent (model: sonnet) which has full question generation and screening instructions in its system prompt. The prompt passes the required parameters plus project context.

After each batch of 10 completes:
1. For each completed Task, parse the returned summary
2. Read the written `questions/{hash}.json` to get questionCount
3. Update `manifest.json`:
   - Set file status to `"questions_done"`
   - Set `questionCount` from the JSON
   - Increment `stats.totalQuestions`
4. Write updated manifest to disk

Display batch progress:
```
Screening batch 1/6: 10 files
  [1/10] src/Controller/UserController.php -> 11 questions (7 INVESTIGATE, 4 INFO_ONLY)
  [2/10] src/Service/OrderService.php -> 9 questions (5 INVESTIGATE, 4 INFO_ONLY)
  ...
```

Mark progress: `TaskUpdate(taskId: "2", status: "completed")`

---

**Step 4 complete.** Read `steps/step-5-collect.md` and execute it.
