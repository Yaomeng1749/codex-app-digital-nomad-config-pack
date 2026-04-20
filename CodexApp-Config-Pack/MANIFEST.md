# Manifest

Generated as a Codex App digital nomad configuration pack.

Included from `__HOME__/.codex`:

- `config.toml`
- `plugins/`
- `rules/`
- `mcp-servers/`

Included from `__HOME__/.claude`:

- `CLAUDE.md`
- `AGENTS.md`
- `skills/`
- `agents/`
- `commands/`
- `rules/`
- `hooks/`
- `scripts/`
- `.agents/`
- `.codex/`
- Claude plugin marketplaces and installed caches under `claude-compatible/plugins/`

Generated:

- `agents-codex/*.toml`
- `claude-compatible/plugins/**/.codex-plugin/plugin.json`
- `tools/build-codex-metadata.js`
- Superpowers automation skills copied into Codex-readable `skills/`
- Added automation command docs: `simplify`, `loop`, `brainstorm`, `write-plan`, `execute-plan`
- Added phase automation skills with Codex UI metadata: `phase-research`, `phase-plan`, `phase-implement`, `phase-test`, `phase-review`, `phase-ship`, `phase-design`, `phase-validate`, `phase-execute`, `phase-verify`, `phase-auto`

Installer support:

- Global install to `~/.codex`
- Project-level install to `<project>/.codex` via `bash install.sh --scope project --project-dir <project>`
- Project entry shim in `<project>/AGENTS.md`

Excluded:

- `auth.json`
- `installation_id`
- app sessions
- logs
- sqlite databases
- telemetry
- `.git/`
- `.DS_Store`
