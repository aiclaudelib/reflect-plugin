# Step 7: Report Generation

Mark progress: `TaskUpdate(taskId: "4", status: "in_progress")`

After all analysis is complete, generate reports per file:

For each file that has analyses:

1. Read all `analyses/{hash}-*.json` files for that file
2. Group findings by severity (critical first, then high, medium, low, info)
3. Write a per-file report to `.reflect/sessions/{sessionId}/reports/{hash}.md`:

```markdown
# Analysis Report: {filePath}

**Analyzed**: {timestamp}
**Findings**: {count} ({critical} critical, {high} high, {medium} medium, {low} low, {info} info)

## Critical Findings

### {title}
**Severity**: critical | **Location**: {file}:{lines}

{explanation}

**Recommendation:**
{recommendation}

```{language}
{codeSnippet}
```

---

## High Findings
...
```

## Write summary report

Write `.reflect/sessions/{sessionId}/reports/summary.md`:

```markdown
# Deep Analysis Summary

**Session**: {sessionId}
**Date**: {timestamp}
**Project**: {name} ({language}/{framework}, {projectType})
**Files analyzed**: {totalFiles}
**Total questions**: {totalQuestions} ({investigateQuestions} investigated)
**Total findings**: {totalFindings}

## Findings by Severity

| Severity | Count |
|----------|-------|
| Critical | {n}   |
| High     | {n}   |
| Medium   | {n}   |
| Low      | {n}   |
| Info     | {n}   |

## Files with Most Issues

| File | Critical | High | Medium | Low | Total |
|------|----------|------|--------|-----|-------|
| ...  | ...      | ...  | ...    | ... | ...   |

## Top Findings

{list top 10 findings by severity, then by file}
```

## Write status.json for CI

Write `.reflect/latest-status.json`:

```json
{
  "sessionId": "{sessionId}",
  "timestamp": "{ISO}",
  "project": "{name}",
  "language": "{language}",
  "framework": "{framework}",
  "totalFiles": 59,
  "totalFindings": 340,
  "bySeverity": { "critical": 2, "high": 15, "medium": 45, "low": 30, "info": 10 },
  "exitCode": 3
}
```

Exit code logic:
- `0` -- no high or critical findings
- `1` -- high findings present
- `3` -- critical findings present
- `5` -- complete failure (no files analyzed)

Mark progress: `TaskUpdate(taskId: "4", status: "completed")`

---

**Step 7 complete.** Read `steps/step-8-output.md` and execute it.
