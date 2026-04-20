<div align="center">

# Codex App Digital Nomad Config Pack

**A portable AI workspace configuration folder for Codex App**

A cross-device Codex App setup for research, software delivery, solution design, code review, testing, documentation, and defensive security auditing.

[中文](README.md) · [Quick Install](#quick-install) · [Phase Automation Skills](#phase-automation-skills) · [Security Notes](#security-notes)

</div>

---

## What This Is

This is a Codex App configuration distribution. It is positioned as a “digital nomad AI workspace”: a portable setup for people who move between laptops, temporary dev machines, remote hosts, and cloud workstations.

The installable package is committed directly as the `CodexApp-Config-Pack/` folder, so it can be inspected, audited, forked, diffed, and maintained without unpacking an archive.

The configuration includes:

- Codex skills for research, engineering, testing, security, documents, media, and automation
- Codex agent wrappers generated from Claude Code agents in `agents-codex/*.toml`
- Claude-compatible command workflow documents
- Claude-compatible plugin marketplace/cache mirrors with `.codex-plugin/plugin.json`
- rules, hook references, and helper scripts
- MCP server reference configurations

The public repository excludes local runtime state: login credentials, tokens, sessions, history, sqlite databases, logs, `auth.json`, and `installation_id`.

## Quick Install

### Global Install

```bash
git clone https://github.com/Yaomeng1749/codex-app-digital-nomad-config-pack.git
cd codex-app-digital-nomad-config-pack/CodexApp-Config-Pack
bash install.sh
```

The installer will:

- back up the current `~/.codex` to `~/.codex-config-backup-<timestamp>`
- merge `skills/`, `agents/`, `agents-codex/`, `commands/`, `plugins/`, `rules/`, `hooks/`, and `scripts/`
- rewrite the public `__HOME__` placeholder to the target machine’s `$HOME`
- skip auth, installation id, sessions, history, sqlite databases, logs, and other local state files

After installation, restart Codex App and ask it to read the configuration:

```text
Read ~/.codex/AGENTS.md and list the available skills, agents-codex, commands, and claude-compatible/plugins.
```

### Project-Level Install

If you do not want to write into global `~/.codex`, install the pack into a single project:

```bash
git clone https://github.com/Yaomeng1749/codex-app-digital-nomad-config-pack.git
cd codex-app-digital-nomad-config-pack/CodexApp-Config-Pack
bash install.sh --scope project --project-dir /path/to/your/project
```

Project-level install will:

- install the pack into `/path/to/your/project/.codex/`
- create or append a project-root `AGENTS.md` entry
- back up an existing `AGENTS.md` as `AGENTS.md.backup-<timestamp>`
- leave global `~/.codex` untouched
- skip auth, installation id, sessions, history, sqlite databases, logs, and other local runtime state

After installation, open that project in Codex App and ask Codex to read the project entry:

```text
Read this project's AGENTS.md and list project-local skills, agents-codex, commands, and claude-compatible/plugins under .codex/.
```

## Phase Automation Skills

These skills split automation into explicit stages. Each stage can be called directly, or chained by `phase-auto`. Every `phase-*` skill includes `agents/openai.yaml` metadata for Codex App skill lists and invocation surfaces.

### Six Software Delivery Phases

| Skill | Goal | Main Actions |
|---|---|---|
| `phase-research` | Requirement understanding | Search current and external implementations, read project context, check docs, question requirements, produce a research report |
| `phase-plan` | Planning and design | Produce PRD, implementation plan, acceptance criteria, test strategy, risk list, and diagrams when useful |
| `phase-implement` | Implementation | Execute the plan with TDD, small changes, targeted checks, and build/test repair |
| `phase-test` | Test validation | Run unit, integration, E2E, coverage, regression, and lightweight security checks |
| `phase-review` | Code review | Review quality, security, language-specific risks, and optionally run multi-model review |
| `phase-ship` | Delivery | Run final verification, prepare commits, write PR summaries, test plans, and branch handoff notes |

### Four Solution / Non-Code Delivery Phases

| Skill | Goal | Main Actions |
|---|---|---|
| `phase-design` | Solution design | Turn a broad direction into candidate solutions using research, first-principles filtering, architecture review, and PRD drafting |
| `phase-validate` | Solution validation | Validate security, architecture, quality gates, assumptions, and optional multi-model adversarial review |
| `phase-execute` | Solution execution | Break a validated plan into verifiable units and execute with TDD, build repair, and systematic debugging |
| `phase-verify` | Post-execution verification | Run final code review, security review, E2E checks, multi-model review, and PR preparation |

### Orchestrator

```text
Software delivery: phase-research -> phase-plan -> phase-implement -> phase-test -> phase-review -> phase-ship
Solution design:   phase-design -> phase-validate -> phase-execute -> phase-verify
```

## Capability Map

### Digital Nomad Workspace

- restore a Codex App workflow quickly on a new machine
- share the same skills, agents, and commands across devices
- use one workflow surface on local projects, remote hosts, and temporary cloud workstations
- audit before installation because no login or runtime state is included

### Research And Paper Automation

- `research-lit`, `novelty-check`, `research-refine`
- `experiment-plan`, `result-to-claim`
- `paper-plan`, `paper-write`, `paper-compile`
- `auto-review-loop`, `auto-paper-improvement-loop`

### Engineering And Security

- Review: `code-reviewer`, `typescript-reviewer`, `python-reviewer`, `java-reviewer`
- Build repair: `build-error-resolver`, `go-build-resolver`, `rust-build-resolver`
- Architecture: `architect`, `planner`, `tech-lead-orchestrator`
- Testing: `qa-test-agent`, `e2e-runner`
- Security: `security-reviewer`, `security-review`, `security-scan`, `full-security-pentest`
- Simplification and loops: `simplify`, `loop`

### Claude Code Compatibility Layer

Codex App does not natively execute Claude Code hooks or slash commands. This pack stores those workflows in Codex-readable locations:

- `commands/`: Claude slash-command workflow documents
- `agents/`: original Claude Code agent markdown
- `agents-codex/`: Codex TOML agent wrappers
- `claude-compatible/plugins/`: Claude plugin marketplace/cache mirrors
- `hooks/` and `scripts/`: reference hook implementations for manual or adapted use

## Repository Layout

```text
CodexApp-Config-Pack/
  install.sh
  README.md
  MANIFEST.md
  codex-home/
    AGENTS.md
    config.toml
    skills/
    agents/
    agents-codex/
    commands/
    plugins/
    claude-compatible/plugins/
    rules/
    hooks/
    scripts/
    mcp-servers/
```

## Requirements

Base requirements:

- Codex App
- macOS or Linux shell environment
- `bash`
- `rsync`
- `perl`
- `git`
- Node.js 20+
- Python 3.10+
- `rg` / ripgrep

Recommended tools:

- `gh` for GitHub workflows
- Playwright for browser automation and UI checks
- Docker
- `tmux` / `cmux`
- `pnpm` / `bun` / `uv`
- Poppler / LaTeX / Pandoc for PDF and paper workflows

Login or connection required on each target machine:

- Codex App / OpenAI login
- GitHub / Notion connectors
- `gh auth login`
- any external API keys required by optional skills

## Security Notes

The public repository has been cleaned:

- no Codex login state
- no `auth.json`
- no `installation_id`
- no sessions, history, telemetry, sqlite databases, or logs
- local absolute paths are replaced with `__HOME__` and rewritten during installation

Before installing, inspect:

1. `CodexApp-Config-Pack/codex-home/AGENTS.md`
2. `CodexApp-Config-Pack/codex-home/config.toml`
3. `CodexApp-Config-Pack/codex-home/hooks/`
4. `CodexApp-Config-Pack/codex-home/scripts/`
5. `CodexApp-Config-Pack/codex-home/claude-compatible/plugins/`

Use security-related skills only for authorized defensive testing.

## FAQ

### Will this overwrite an existing Codex setup?

Global install backs up the current `~/.codex` before merging the new configuration. Project-level install writes only to the target project's `.codex/` directory and backs up an existing project-root `AGENTS.md`.

### Why is the package a folder instead of a zip?

A folder is easier to audit, diff, fork, and customize. If an archive is needed, run this from the repository root:

```bash
zip -qry CodexApp-Config-Pack.zip CodexApp-Config-Pack
```

### Is this an official plugin?

No. This is an unofficial configuration bundle that includes content from, or inspired by, multiple open and public workflow sources. Follow the relevant upstream licenses and usage boundaries.
