# Step 2: File Discovery

Mark progress: `TaskUpdate(taskId: "1", status: "in_progress")`

## For `--all` mode

Discover files dynamically based on the detected ecosystem and framework:

**JS/TS routing-based (use the first matching framework):**
- TanStack Router: `Glob("{routesDir}/**/*.tsx")`
- Next.js App Router: `Glob("app/**/page.{tsx,jsx,ts,js}")` + `Glob("app/**/route.{ts,js}")`
- Next.js Pages: `Glob("pages/**/*.{tsx,jsx,ts,js}")`
- Vue/Nuxt: `Glob("pages/**/*.vue")` + `Glob("src/views/**/*.vue")`
- Angular: `Glob("src/app/**/*.component.ts")`
- SvelteKit: `Glob("src/routes/**/+page.svelte")`
- Generic JS/TS (no routing framework): Glob all files with detected extensions in sourceDirs

**PHP:**
- Symfony: `Glob("src/Controller/**/*.php")` + `Glob("src/Service/**/*.php")` + `Glob("src/Entity/**/*.php")`
- Laravel: `Glob("app/Http/Controllers/**/*.php")` + `Glob("app/Models/**/*.php")` + `Glob("app/Services/**/*.php")`
- Generic PHP: `Glob("src/**/*.php")`

**Java/Kotlin:**
- Spring Boot: `Glob("src/main/**/controller/**/*.{java,kt}")` + `Glob("src/main/**/service/**/*.{java,kt}")` + `Glob("src/main/**/repository/**/*.{java,kt}")`
- Generic: `Glob("src/main/**/*.{java,kt}")`

**Python:**
- Django: `Glob("**/views.py")` + `Glob("**/models.py")` + `Glob("**/serializers.py")` + `Glob("**/forms.py")`
- FastAPI: `Glob("**/routers/**/*.py")` + `Glob("**/routes/**/*.py")` + `Glob("**/models/**/*.py")`
- Generic: Glob all `.py` in sourceDirs

**Go:**
- `Glob("**/*.go")` in sourceDirs (filter out `*_test.go`)

**Rust:**
- `Glob("src/**/*.rs")`

**Ruby/Rails:**
- `Glob("app/controllers/**/*.rb")` + `Glob("app/models/**/*.rb")` + `Glob("app/services/**/*.rb")`
- Generic: `Glob("lib/**/*.rb")`

**C#:**
- `Glob("**/*.cs")` in project dirs (filter out `*.Tests` projects)

**Elixir:**
- `Glob("lib/**/*.ex")`

**Dart/Flutter:**
- `Glob("lib/**/*.dart")`

**Fallback (no framework detected):**
- Glob all files with detected extensions in sourceDirs

If `.reflect.json` has `entryPatterns`, use those instead of the framework-based patterns.

## For `--glob` mode

```
Glob($pattern)
```

## For `--file` mode

Verify the file exists with Read. If it does not exist, report error and stop.

## File filtering

Exclude files matching ANY of these universal patterns:
- `**/__tests__/**`, `**/test/**`, `**/tests/**`, `**/spec/**`
- `**/*.test.*`, `**/*.spec.*`, `**/*_test.*`, `**/*Test.*`
- `**/*.d.ts`
- `**/node_modules/**`, `**/vendor/**`, `**/.venv/**`, `**/venv/**`
- `**/target/**` (Java/Rust), `**/build/**` (Java/Gradle), `**/bin/**`, `**/obj/**` (C#)
- `**/dist/**`, `**/out/**`, `**/.next/**`
- `**/*.generated.*`, `**/*.g.cs`, `**/*.g.dart`
- `**/migrations/**` (DB migrations -- auto-generated)

Also apply any `exclude` patterns from the project profile or `.reflect.json`.

## Compute file hash

For each file, compute a short identifier for disk storage:
```
hash = MD5(filePath).substring(0, 12)
```

Use `Bash("echo -n '<filePath>' | md5 | cut -c1-12")` on macOS (or `md5sum` on Linux) to compute the hash.

Mark progress: `TaskUpdate(taskId: "1", status: "completed")`

## Dry run

If `--dry-run`, display the list of discovered files and stop:

```
Project: {name} ({language}/{framework}, {projectType})
Dimensions: {dimensions}

Files to analyze: 59
  src/Controller/UserController.php
  src/Service/OrderService.php
  ...
```

---

**Step 2 complete.** Read `steps/step-3-session.md` and execute it.
