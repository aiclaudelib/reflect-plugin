# reflect

Deep AI-powered code analysis plugin for [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Auto-detects language, framework, and project type. Generates targeted questions, screens them with Sonnet, then deep-analyzes each finding with Opus in isolated context.

## Installation

```
/plugin marketplace add aiclaudelib/marketplace
/plugin install reflect@aiclaudelib
```

Or run with `--plugin-dir`:

```
claude --plugin-dir /path/to/reflect
```

## Commands

| Command | Description |
|---------|-------------|
| `/reflect` | Run deep code analysis on files, directories, or entire projects |
| `/reflect-fix` | Fix findings from a completed analysis session |
| `/reflect-status` | List sessions, show progress, clean old sessions |

## How It Works

The analysis runs in 8 steps:

1. **Discovery** - Detects language, framework, project type, aliases, and external dependencies from config files (`package.json`, `composer.json`, `go.mod`, `Cargo.toml`, etc.)
2. **Arguments** - Parses target files/globs and options
3. **File Discovery** - Collects files to analyze
4. **Session** - Creates a session directory with manifest and project profile
5. **Screening** - Dispatches Sonnet agents (10 parallel) to generate and screen questions per file
6. **Collection** - Gathers screening results, selects questions worth investigating
7. **Analysis** - Dispatches Opus agents (5 parallel) with fresh context per question for deep analysis
8. **Reports** - Generates per-file and summary reports with severity-ranked findings

### Multi-Model Architecture

- **Sonnet** screens files and generates questions (fast, cost-effective)
- **Opus** performs deep analysis on each selected question (thorough, high quality)
- Each analysis runs in isolated context to avoid cross-contamination

### Supported Ecosystems

Auto-detected from project config files:

| Language | Frameworks | Config Files |
|----------|-----------|-------------|
| TypeScript/JavaScript | React, Next.js, Vue, Angular, Svelte, Express, NestJS | `package.json`, `tsconfig.json` |
| PHP | Laravel, Symfony | `composer.json` |
| Python | Django, Flask, FastAPI | `pyproject.toml`, `setup.py`, `requirements.txt` |
| Go | Gin, Echo, Fiber | `go.mod` |
| Rust | Actix, Axum, Rocket | `Cargo.toml` |
| Java/Kotlin | Spring Boot | `pom.xml`, `build.gradle` |
| Ruby | Rails | `Gemfile` |
| C# | ASP.NET | `*.csproj` |
| Elixir | Phoenix | `mix.exs` |
| Dart | Flutter | `pubspec.yaml` |

### Analysis Dimensions

Dimensions adapt based on project type:

| Dimension | Frontend | Backend | Fullstack |
|-----------|----------|---------|-----------|
| Logic & Correctness | Y | Y | Y |
| Error Handling | Y | Y | Y |
| Performance | Y | Y | Y |
| Security | - | Y | Y |
| Data Integrity | - | Y | Y |
| UX & Usability | Y | - | Y |
| Accessibility (a11y) | Y | - | Y |
| State Management | Y | - | Y |

## Usage

### Analyze specific files

```
/reflect --file src/components/UserForm.tsx
```

### Analyze by glob pattern

```
/reflect --glob "src/services/**/*.ts"
```

### Analyze entire project

```
/reflect --all
```

### Fix findings

```
/reflect-fix --session <id>
/reflect-fix --session <id> --severity critical,high
/reflect-fix --session <id> --auto
```

### Manage sessions

```
/reflect-status
/reflect-status --session <id>
/reflect-status --clean
```

## Output

Analysis results are saved to `.reflect/sessions/{sessionId}/`:

```
.reflect/sessions/{sessionId}/
  manifest.json           # Session metadata and progress
  project-profile.json    # Detected project configuration
  questions/              # Screening results per file
  analyses/               # Deep analysis results per question
  reports/
    summary.md            # Overall summary with ranked findings
    {file-hash}.md        # Per-file detailed reports
```

## Structure

```
reflect/
  .claude-plugin/
    plugin.json
  skills/
    reflect/              # Main analysis orchestrator
      SKILL.md
      steps/              # 9 progressive disclosure steps
    reflect-fix/          # Fix pipeline
      SKILL.md
    reflect-status/       # Session management
      SKILL.md
  agents/
    screener.md           # Question generation & screening (sonnet)
    file-analyzer.md      # Deep analysis per question (opus)
  hooks/
    hooks.json            # Status tracking hook
    scripts/
      write-status.sh
  scripts/
    reflect-ci.sh         # CI integration script
```

## Configuration

Create `.reflect.json` in your project root to override auto-detection:

```json
{
  "language": "typescript",
  "framework": "next",
  "projectType": "fullstack",
  "aliases": { "@/": "src/" },
  "dimensions": ["SECURITY", "PERFORMANCE", "ERROR_HANDLING"]
}
```

## License

[MIT](LICENSE)
