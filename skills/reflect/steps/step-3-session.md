# Step 3: Session Management

## Create session directory

Generate a session ID: `{timestamp}-{random-hex}` (e.g., `1707300622-a1b2c3d4`).

Create this directory structure using Bash:

```
.reflect/sessions/{sessionId}/
  manifest.json
  project-profile.json   (written in Step 0)
  questions/              (screener writes per-file JSON here)
  analyses/               (analyzer writes per-question JSON here)
  reports/                (lead writes per-file markdown here)
```

## Write initial manifest.json

```json
{
  "sessionId": "{sessionId}",
  "createdAt": "{ISO timestamp}",
  "updatedAt": "{ISO timestamp}",
  "projectProfile": {
    "language": "{language}",
    "framework": "{framework}",
    "projectType": "{projectType}"
  },
  "options": {
    "glob": "{pattern or null}",
    "all": true/false,
    "file": "{file or null}",
    "dimensions": ["{list}"]
  },
  "files": [
    {
      "filePath": "src/Controller/UserController.php",
      "status": "pending",
      "questionCount": 0,
      "analyzedCount": 0
    }
  ],
  "stats": {
    "totalFiles": 59,
    "completedFiles": 0,
    "totalQuestions": 0,
    "completedAnalyses": 0
  }
}
```

File status values: `pending` -> `questions_done` -> `analysis_done` | `error`

Now also write `project-profile.json` to the session directory (the profile assembled in Step 0).

## Resume logic (--resume or --session)

For `--resume`: Find the latest session by scanning `.reflect/sessions/*/manifest.json` (and legacy `scripts/deep-analysis/output/intermediate/*/manifest.json`), sorting by `createdAt` descending, and picking the first one where `completedFiles < totalFiles`.

For `--session <id>`: Try `.reflect/sessions/{id}/manifest.json` first, then legacy path.

After loading the manifest:
1. Files with `status === "analysis_done"` -- skip entirely
2. Files with `status === "questions_done"` -- skip screening, proceed to analysis
3. Files with `status === "pending"` -- start from screening
4. For questions_done files: check which questions already have analysis files on disk (`analyses/{hash}-{qid}.json`) and skip those

Also load `project-profile.json` from the session directory. If resuming a legacy session without a profile, run Step 0 discovery and write the profile.

Display resume progress:
```
Resuming session: {sessionId}
  Project: {language}/{framework} ({projectType})
  Files: 32/59 complete
  In progress: 5 files (questions done, analysis pending)
  Questions: 370 generated
  Analyses: 210/370 complete
```

---

**Step 3 complete.** Read `steps/step-4-screening.md` and execute it.
