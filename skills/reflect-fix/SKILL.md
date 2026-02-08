---
name: reflect-fix
description: Interactive fix pipeline for analysis findings. Reads findings from analysis sessions, plans dependency-aware fixes, and applies changes conversationally. Use when user asks to fix issues found by analysis.
argument-hint: "[--session <id>] [--severity high,medium] [--auto]"
allowed-tools:
  - Read
  - Glob
  - Grep
  - Bash
  - Edit
  - Write
  - Task
---

# Fix Pipeline

You are the fix orchestrator. You read findings from a completed analysis session, plan dependency-aware fixes, and apply changes interactively (or automatically in `--auto` mode).

## Step 1: Parse Arguments

Parse `$ARGUMENTS` for:

| Flag | Type | Description |
|------|------|-------------|
| `--session <id>` | string | Session ID to fix (required unless only one session exists) |
| `--severity <levels>` | string | Comma-separated severity levels to fix (default: `critical,high,medium`) |
| `--auto` | boolean | Skip confirmations, apply all recommended fixes |

**Validation:**
- Severity levels must be from: `critical`, `high`, `medium`, `low`, `info`
- If `--session` is not provided, use the latest session

## Step 2: Session Discovery

### Find the session

Try the new path first, then fall back to legacy:

If `--session <id>` is provided:
- Try `.reflect/sessions/{id}/manifest.json`
- If not found, try `scripts/deep-analysis/output/intermediate/{id}/manifest.json` (legacy)
- If neither found, report error and list available sessions

If no `--session`:
- Scan both `.reflect/sessions/*/manifest.json` and `scripts/deep-analysis/output/intermediate/*/manifest.json`
- Sort by `createdAt` descending
- Use the most recent session
- If no sessions exist, report error and stop

### Load project profile

Read `{sessionDir}/project-profile.json` to load project configuration. This provides:
- `language`, `framework` — for understanding import syntax
- `aliases` — for resolving import paths
- `externalDependencies` — packages to skip during dependency analysis
- `i18n` — locale configuration for i18n-related fixes
- `postFix` — typecheck and lint commands to suggest after fixing

If `project-profile.json` doesn't exist (legacy session), fall back to scanning the project for `package.json`, `composer.json`, etc. to infer the language and basic configuration.

### Display session info

```
Fix Pipeline
================================================================

Session: {sessionId}
Created: {date}
Files: {totalFiles} analyzed
Findings: loading...
```

## Step 3: Load and Filter Findings

### Read all analysis files

Use `Glob("{sessionDir}/analyses/*.json")` to find all analysis result files.

Read each file and collect findings. Each analysis file has this structure:

```json
{
  "filePath": "src/path/to/file.ext",
  "questionId": "q1",
  "analyzedAt": "...",
  "finding": {
    "severity": "high",
    "title": "Missing error boundary in async form submission",
    "explanation": "...",
    "location": { "file": "src/...", "lines": "45-67" },
    "recommendation": "...",
    "codeSnippet": "..."
  }
}
```

### Filter by severity

Apply the `--severity` filter (default: `critical,high,medium`). Exclude findings with severity levels not in the filter.

Skip findings with severity `info` unless explicitly requested.

### Display statistics

```
Findings loaded: 102 total
Filtered by severity (critical, high, medium): 62 findings

  Critical: 2
  High:     15
  Medium:   45

Files affected: 28
```

If no findings match the filter, report and stop.

## Step 4: Dependency Reasoning

Analyze the relationships between files that need fixes to determine safe execution order.

### Build the dependency graph

For each file with findings:

1. Read the file
2. Extract its import statements and resolve paths using the project profile:

**Parse imports based on `profile.language`:**
- **JS/TS**: `import { X } from 'path'` — resolve using `profile.aliases`
- **PHP**: `use App\Service\Foo` — resolve using PSR-4 `profile.aliases` (e.g. `App\` → `src/`)
- **Java/Kotlin**: `import com.example.service.Foo` — resolve package path to directory structure
- **Python**: `from app.services import Foo` — resolve dotted path to directory/file
- **Go**: `import "module/pkg"` — resolve using go.mod module path
- **Ruby**: `require_relative './foo'` — resolve relative paths
- **C#**: `using Namespace.Class` — resolve using project structure
- **Rust**: `use crate::module::Foo` — resolve crate-relative paths under `src/`
- **Elixir**: `alias MyApp.Module` — resolve under `lib/`
- **Dart**: `import 'package:my_app/foo.dart'` — resolve under `lib/`

3. Skip packages in `profile.externalDependencies`
4. Build a directed graph: file A depends on file B if A imports from B AND both have findings

### Determine fix order

Apply topological sort to the dependency graph:
- Files with no dependencies (leaf nodes) can be fixed first
- Files that depend on others must wait until their dependencies are fixed
- If a dependency has findings, fix the dependency first (changes may affect dependents)

### Detect conflicts

Check for files modified by multiple findings. Flag these for careful sequential processing:
- Same file, overlapping line ranges -> sequential, check for merge conflicts
- Same file, non-overlapping -> can apply independently but verify after

### Detect circular dependencies

If circular dependencies exist between files with findings, break the cycle:
- Fix the file with fewer findings first
- Flag the situation to the user

## Step 5: Batch Planning

Group fixes into execution batches following these rules:

### Grouping rules

1. **Independent files first**: Files with no inter-dependencies go into parallel batches
2. **Respect dependency order**: If file A imports from file B, fix B before A
3. **No concurrent same-file edits**: A file appears in only one batch
4. **Separate i18n/locale files**: Translation and locale files go into a dedicated final batch (they need special handling for consistent formatting)
5. **Max batch size**: Up to 5 files per batch (to keep context manageable)

### i18n detection

A finding is i18n-related if ANY of these match:
- Primary file path matches common locale directories (`locales/`, `translations/`, `resources/lang/`, `i18n/`, `messages/`) or ends with `.json`/`.yaml`/`.properties` in those dirs
- Title or recommendation mentions i18n, internationalization, translation functions (e.g. `t(`, `__()`, `trans()`, `gettext`, `getMessage`)
- Affected files include locale paths

Check `profile.i18n` for locale configuration. If `profile.i18n` is null, detect by scanning for common locale patterns: `locales/`, `translations/`, `resources/lang/`, `i18n/`, `messages/`.

### Display the execution plan

```
Execution Plan
================================================================

Batch 1 (parallel, 4 files):
  src/Service/UserService.php (3 findings: 1 high, 2 medium)
  src/Repository/OrderRepository.php (2 findings: 2 medium)
  src/components/shared/Modal.tsx (1 finding: 1 high)
  src/utils/validation.ts (2 findings: 1 high, 1 medium)

Batch 2 (parallel, 3 files) -- depends on Batch 1:
  src/Controller/UserController.php (4 findings: 1 critical, 2 high, 1 medium)
  src/routes/api/orders.ts (3 findings: 1 high, 2 medium)
  src/handlers/billing.go (2 findings: 2 high)

Batch 3 (sequential, i18n) -- depends on Batch 2:
  translations/messages.en.yaml (2 findings)

Total: 3 batches, 17 findings across 8 files
```

## Step 6: Interactive Fix Flow

### For each batch (non-auto mode)

1. **Present the batch**:

```
================================================================
Batch 1 of 3 (parallel, 4 files)
================================================================
```

2. **For each file in the batch**, present findings with full context:

```
File: src/Service/UserService.php
================================================================

Finding 1/3: [HIGH] SQL injection via string concatenation
Location: lines 45-67

Explanation:
  The query on line 52 uses string concatenation to build the WHERE clause
  with user-supplied input. This allows SQL injection attacks.

Recommendation:
  Use parameterized queries instead.

Proposed fix:
  $stmt = $conn->prepare('SELECT * FROM users WHERE email = ?');
  $stmt->execute([$email]);

---

Finding 2/3: [MEDIUM] ...
```

3. **Ask for confirmation**:

```
Apply fixes for src/Service/UserService.php? [Y/n/s(kip)/e(dit)]
  Y - Apply all findings as recommended
  n - Skip this file
  s - Skip individual findings (choose which to apply)
  e - Edit the approach before applying (describe modifications)
```

4. **Apply the fixes**:
   - Use `Read` to load the current file content
   - Use `Edit` to apply each fix (prefer Edit over Write for precise changes)
   - For each finding, apply the recommended code change
   - After all fixes for a file, verify no obvious syntax errors

5. **Report result per file**:

```
  [APPLIED] finding-1: Used parameterized query for user lookup
  [APPLIED] finding-2: Added input validation
  [SKIPPED] finding-3: User chose to skip
```

### For --auto mode

Skip all confirmations. Apply all recommended fixes automatically:
- Process each batch sequentially (batch 1 -> batch 2 -> ...)
- Within a parallel batch, apply fixes to each file
- Use Edit for all changes
- Report results as they complete

### For i18n batches

i18n batches need special handling:
1. Read the primary locale file first (from `profile.i18n.localeDir`)
2. Apply the translation key additions/changes to the primary locale
3. For each other locale (from `profile.i18n.locales`), apply translations maintaining consistent terminology
4. Process locales sequentially to avoid formatting conflicts

If `profile.i18n` is null but i18n findings exist, scan the project to find locale files and process them.

### Error handling during fix application

If a fix fails (Edit returns error, syntax issue detected):
1. Report the failure: `[FAILED] finding-id: Edit failed - old_string not found`
2. Do NOT attempt to force the fix
3. Continue with remaining findings
4. Record the failure in the batch result

## Step 7: Post-Fix Summary

After all batches complete:

### Update manifest

Read the session manifest and add a `fixResults` section:

```json
{
  "fixResults": {
    "timestamp": "{ISO}",
    "totalFindings": 62,
    "applied": 55,
    "skipped": 4,
    "failed": 3,
    "severity": ["critical", "high", "medium"],
    "batches": [
      {
        "id": 1,
        "status": "success",
        "applied": 8,
        "failed": 0,
        "files": ["src/Service/UserService.php", "..."]
      }
    ]
  }
}
```

Write the updated manifest back to disk.

### Display final summary

```
================================================================
FIX COMPLETE
================================================================

  Total findings: 62
  Applied: 55
  Skipped: 4
  Failed: 3

  Failed fixes:
    - finding-12 in UserService.php: Edit conflict (lines changed since analysis)
    - finding-27 in billing.go: File not found
    - finding-45 in DataTable.tsx: Syntax error in proposed fix
```

### Suggest next steps

Read `profile.postFix` for configured commands. Display:

```
Next steps:
  - Review changes: git diff
```

If `profile.postFix.typecheck` is set:
```
  - Run type check: {profile.postFix.typecheck}
```

If `profile.postFix.lint` is set:
```
  - Run lint: {profile.postFix.lint}
```

If neither is set, suggest common commands for the detected language:
- JS/TS: `npx tsc --noEmit` and `npx eslint src --quiet`
- PHP: `php vendor/bin/phpstan analyse` and `php vendor/bin/php-cs-fixer fix --dry-run`
- Java/Kotlin (Maven): `mvn compile` and `mvn checkstyle:check`
- Java/Kotlin (Gradle): `./gradlew compileJava` and `./gradlew checkstyleMain`
- Python: `mypy .` and `ruff check .`
- Go: `go build ./...` and `go vet ./...`
- Rust: `cargo check` and `cargo clippy`
- Ruby: `bundle exec rubocop`
- C#: `dotnet build`

```
  - Commit: git commit -am "fix: apply reflect analysis fixes"
  - Re-analyze to verify: /reflect --session {sessionId}
```

### Suggest re-analysis

If there were failed fixes or if significant changes were applied, suggest running analysis again:

```
Some fixes were applied to files with inter-dependencies.
Consider re-analyzing affected files:
  /reflect --glob "{pattern for affected files}"
```
