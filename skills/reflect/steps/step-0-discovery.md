# Step 0: Project Discovery

Before parsing arguments, detect the project ecosystem and build a project profile.

## Detect ecosystem via config files

Try to read each of these config files (ignore missing ones):

| Config file | Ecosystem | What to extract |
|-------------|-----------|-----------------|
| `package.json` | JS/TS | name, dependencies, devDependencies, scripts, main, bin, exports |
| `tsconfig.json` / `jsconfig.json` | JS/TS | compilerOptions.paths (aliases), rootDir, baseUrl |
| `composer.json` | PHP | name, require, require-dev, autoload (PSR-4 namespaces -> dirs) |
| `pom.xml` | Java/Kotlin (Maven) | groupId, artifactId, dependencies, build plugins |
| `build.gradle` / `build.gradle.kts` | Java/Kotlin (Gradle) | plugins (spring-boot, android, kotlin), dependencies |
| `pyproject.toml` | Python | dependencies, build-system, tool.poetry, project.scripts |
| `setup.py` / `setup.cfg` | Python (legacy) | install_requires, packages |
| `requirements.txt` / `Pipfile` | Python | dependencies list |
| `go.mod` | Go | module name, require (dependencies) |
| `Cargo.toml` | Rust | dependencies, [lib], [[bin]] |
| `Gemfile` | Ruby | gems list |
| `*.csproj` / `*.sln` | C#/.NET | PackageReference, TargetFramework |
| `mix.exs` | Elixir | deps |
| `pubspec.yaml` | Dart/Flutter | dependencies |

Also read (if they exist):
- `.browserslistrc` or `browserslist` key in `package.json` -> browser support (frontend only)
- `.claude/CLAUDE.md` -> projectInstructions
- `.claude/agents/*.md` -> projectAgents (name + description from frontmatter)
- `.reflect.json` -> user overrides (merged last, wins over auto-detection)

## Determine language

| Indicator | Language |
|-----------|----------|
| `tsconfig.json` present or `*.ts`/`*.tsx` files in source dirs | TypeScript |
| `package.json` without tsconfig | JavaScript |
| `composer.json` or `*.php` files | PHP |
| `pom.xml` / `build.gradle` + `*.java` files | Java |
| `build.gradle.kts` + `*.kt` files | Kotlin |
| `pyproject.toml` / `requirements.txt` / `*.py` files | Python |
| `go.mod` / `*.go` files | Go |
| `Cargo.toml` / `*.rs` files | Rust |
| `Gemfile` / `*.rb` files | Ruby |
| `*.csproj` / `*.cs` files | C# |
| `mix.exs` / `*.ex` files | Elixir |
| `pubspec.yaml` / `*.dart` files | Dart |

## Determine framework

| Ecosystem | Dependency/indicator | Framework |
|-----------|---------------------|-----------|
| JS/TS | `react` in deps | React |
| JS/TS | `next` in deps | Next.js |
| JS/TS | `vue` in deps | Vue |
| JS/TS | `nuxt` in deps | Nuxt |
| JS/TS | `@angular/core` in deps | Angular |
| JS/TS | `svelte` in deps | Svelte / SvelteKit |
| JS/TS | `express` / `fastify` / `hono` in deps | Node.js server |
| JS/TS | `@nestjs/core` in deps | NestJS |
| PHP | `symfony/*` in require | Symfony |
| PHP | `laravel/framework` in require | Laravel |
| PHP | `slim/slim` in require | Slim |
| Java/Kotlin | `spring-boot` plugin/dep | Spring Boot |
| Java/Kotlin | `io.quarkus` in deps | Quarkus |
| Java/Kotlin | `io.micronaut` in deps | Micronaut |
| Java/Kotlin | `io.ktor` in deps | Ktor |
| Python | `django` in deps | Django |
| Python | `fastapi` in deps | FastAPI |
| Python | `flask` in deps | Flask |
| Go | `gin-gonic/gin` in go.mod | Gin |
| Go | `gofiber/fiber` in go.mod | Fiber |
| Go | `go-chi/chi` in go.mod | Chi |
| Rust | `actix-web` in Cargo.toml | Actix |
| Rust | `axum` in Cargo.toml | Axum |
| Rust | `rocket` in Cargo.toml | Rocket |
| Ruby | `rails` in Gemfile | Rails |
| C# | `Microsoft.AspNetCore` in csproj | ASP.NET Core |
| Elixir | `phoenix` in mix.exs | Phoenix |
| Dart | `flutter` in pubspec.yaml | Flutter |

## Determine projectType and dimensions

| projectType | How to detect | Default dimensions |
|-------------|---------------|--------------------|
| `frontend` | React/Vue/Angular/Svelte without SSR | TECHNICAL, UX, COMPLETENESS, A11Y, BUSINESS |
| `fullstack` | Next/Nuxt/SvelteKit/Phoenix LiveView | TECHNICAL, UX, COMPLETENESS, A11Y, SECURITY, BUSINESS |
| `mobile` | React Native / Flutter / Android | TECHNICAL, UX, COMPLETENESS, A11Y, PERFORMANCE, BUSINESS |
| `backend` | Express/NestJS/Spring/Django/FastAPI/Gin/Rails/Laravel/Symfony etc. | TECHNICAL, COMPLETENESS, SECURITY, PERFORMANCE, DATA_INTEGRITY, BUSINESS |
| `api` | Backend framework + OpenAPI/Swagger or REST/GraphQL focus | TECHNICAL, COMPLETENESS, SECURITY, API_DESIGN, PERFORMANCE, BUSINESS |
| `library` | `main`/`exports` in package.json, gem spec, or lib crate | TECHNICAL, COMPLETENESS, API_DESIGN, PERFORMANCE |
| `cli` | `bin` in package.json, `project.scripts` in pyproject, `[[bin]]` in Cargo.toml | TECHNICAL, COMPLETENESS, UX, BUSINESS |
| `unknown` | No framework detected | TECHNICAL, COMPLETENESS, SECURITY, PERFORMANCE, BUSINESS |

Override via `--dimensions` flag or `.reflect.json`.

## Determine source directories

| Ecosystem | Default source dirs |
|-----------|-------------------|
| JS/TS | `src/`, `app/`, `lib/`, `pages/` (check which exist) |
| PHP/Symfony | `src/` (PSR-4 autoload root from composer.json) |
| PHP/Laravel | `app/`, `routes/`, `database/` |
| Java/Kotlin (Maven) | `src/main/java/`, `src/main/kotlin/` |
| Java/Kotlin (Gradle) | `src/main/java/`, `src/main/kotlin/`, `app/src/main/` |
| Python | project name dir, `src/`, `app/` |
| Go | root (Go uses package-based, scan `*.go` + subdirs) |
| Rust | `src/` |
| Ruby/Rails | `app/`, `lib/` |
| C# | project dirs from .csproj |
| Elixir | `lib/` |
| Dart | `lib/` |

Check which directories actually exist and use only those.

## Determine file extensions

| Language | Extensions |
|----------|-----------|
| TypeScript | `.ts`, `.tsx` |
| JavaScript | `.js`, `.jsx`, `.mjs` |
| PHP | `.php` |
| Java | `.java` |
| Kotlin | `.kt`, `.kts` |
| Python | `.py` |
| Go | `.go` |
| Rust | `.rs` |
| Ruby | `.rb` |
| C# | `.cs` |
| Elixir | `.ex`, `.exs` |
| Dart | `.dart` |
| Vue | `.vue` |
| Svelte | `.svelte` |

## Build external dependencies skip list

Build from detected config files -- agents should NOT try to read source of these:
- **JS/TS**: all keys from `dependencies` + `devDependencies` in package.json
- **PHP**: all keys from `require` + `require-dev` in composer.json
- **Java/Kotlin**: all dependency groupId:artifactId from pom.xml/build.gradle
- **Python**: all package names from pyproject.toml/requirements.txt
- **Go**: all module paths from go.mod `require` section
- **Rust**: all crate names from Cargo.toml `[dependencies]`
- **Ruby**: all gem names from Gemfile
- **C#**: all PackageReference from .csproj

## Determine path aliases

| Ecosystem | Where aliases live |
|-----------|-------------------|
| JS/TS | `compilerOptions.paths` in tsconfig.json (e.g. `@/*` -> `src/*`) |
| PHP/Symfony | PSR-4 namespaces in composer.json autoload (e.g. `App\` -> `src/`) |
| Java/Kotlin | package roots (convention-based, no aliases) |
| Python | package structure (no aliases, uses dotted imports) |
| Go | module path in go.mod |
| Rust | crate name in Cargo.toml |
| Ruby | None (convention-based) |

## Detect i18n configuration

Look for common i18n patterns:
- JS/TS: `locales/`, `public/locales/`, `src/i18n/` directories; `i18next` or `react-intl` in deps
- PHP/Symfony: `translations/` directory
- PHP/Laravel: `resources/lang/` directory
- Java/Spring: `src/main/resources/messages*.properties`
- Python/Django: `locale/` directories
- Ruby/Rails: `config/locales/` directory

If found, record the locale directory and detect available locales by listing subdirs or files.

## Apply `.reflect.json` overrides

If `.reflect.json` exists in the project root, read it and merge its values on top of auto-detected values. Explicit config wins over auto-detection. All fields in `.reflect.json` are optional:

```json
{
  "language": "kotlin",
  "framework": "spring-boot",
  "projectType": "backend",
  "dimensions": ["technical", "completeness", "security", "performance", "data_integrity"],
  "sourceDirs": ["src/main/kotlin/"],
  "entryPatterns": ["src/main/kotlin/**/controller/**/*.kt"],
  "exclude": ["**/*.generated.kt"],
  "aliases": {},
  "externalDependencies": [],
  "i18n": { "localeDir": "src/main/resources/messages/", "locales": ["en", "de", "fr"] },
  "postFix": { "typecheck": "./gradlew compileKotlin", "lint": "./gradlew ktlintCheck" }
}
```

## Write project-profile.json

Write the assembled profile to `{sessionDir}/project-profile.json`:

```json
{
  "name": "my-project",
  "language": "php",
  "framework": "symfony",
  "frameworkVersion": "7.2",
  "projectType": "backend",
  "buildTool": "composer",
  "sourceDirs": ["src/"],
  "fileExtensions": [".php"],
  "entryPatterns": [],
  "exclude": ["**/vendor/**", "**/*.test.*"],
  "aliases": { "App\\": "src/" },
  "externalDependencies": ["symfony/framework-bundle", "doctrine/orm"],
  "dimensions": ["technical", "completeness", "security", "performance", "data_integrity", "business"],
  "i18n": { "localeDir": "translations/", "locales": ["en", "fr", "de"] },
  "browserSupport": null,
  "projectInstructions": "Contents of CLAUDE.md if found",
  "projectAgents": [{"name": "security-reviewer", "description": "..."}],
  "postFix": { "typecheck": null, "lint": "php vendor/bin/phpstan analyse" }
}
```

**Note**: The sessionDir won't exist yet during Step 0 on a fresh run. Hold the profile in memory and write it to disk in Step 3 after the session directory is created. For `--resume`, the sessionDir already exists -- write immediately.

## Display discovery results

```
Project Discovery
================================================================
  Name:       {name}
  Language:   {language}
  Framework:  {framework} {frameworkVersion}
  Type:       {projectType}
  Source:     {sourceDirs}
  Dimensions: {dimensions}
  Files:      {fileExtensions}
```

---

**Step 0 complete.** Read `steps/step-1-arguments.md` and execute it.
