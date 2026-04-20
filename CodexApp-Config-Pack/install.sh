#!/usr/bin/env bash
set -euo pipefail

PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$PACKAGE_DIR/codex-home"
STAMP="$(date +%Y%m%d-%H%M%S)"
SCOPE="global"
PROJECT_DIR=""
DST_OVERRIDE=""

usage() {
  cat <<'EOF'
Usage:
  bash install.sh
  bash install.sh --scope global
  bash install.sh --scope project --project-dir /path/to/project
  bash install.sh --target /custom/codex-home

Options:
  --scope global|project   Install globally to ~/.codex or locally to <project>/.codex.
  --project-dir PATH       Project root for --scope project. Defaults to current directory.
  --target PATH            Custom target directory. Overrides the default target path.
  -h, --help               Show this help.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --scope)
      if [ "$#" -lt 2 ]; then
        echo "ERROR: --scope requires a value." >&2
        exit 1
      fi
      SCOPE="${2:-}"
      shift 2
      ;;
    --project-dir)
      if [ "$#" -lt 2 ]; then
        echo "ERROR: --project-dir requires a path." >&2
        exit 1
      fi
      PROJECT_DIR="${2:-}"
      shift 2
      ;;
    --target)
      if [ "$#" -lt 2 ]; then
        echo "ERROR: --target requires a path." >&2
        exit 1
      fi
      DST_OVERRIDE="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

case "$SCOPE" in
  global|project) ;;
  *)
    echo "ERROR: --scope must be either 'global' or 'project'." >&2
    exit 1
    ;;
esac

if [ ! -d "$SRC" ]; then
  echo "ERROR: package payload not found: $SRC" >&2
  exit 1
fi

if ! command -v rsync >/dev/null 2>&1; then
  echo "ERROR: rsync is required. macOS has it by default; on Linux install rsync first." >&2
  exit 1
fi

if [ "$SCOPE" = "project" ]; then
  PROJECT_DIR="${PROJECT_DIR:-$PWD}"
  mkdir -p "$PROJECT_DIR"
  PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
  DST="${DST_OVERRIDE:-$PROJECT_DIR/.codex}"
  BACKUP="$PROJECT_DIR/.codex-config-backup-$STAMP"
else
  DST="${DST_OVERRIDE:-${CODEX_HOME:-$HOME/.codex}}"
  if [ -n "$DST_OVERRIDE" ]; then
    BACKUP="$DST-config-backup-$STAMP"
  else
    BACKUP="$HOME/.codex-config-backup-$STAMP"
  fi
fi

mkdir -p "$DST"
mkdir -p "$BACKUP"

rsync -a \
  --exclude='sessions/' \
  --exclude='archived_sessions/' \
  --exclude='logs_*.sqlite*' \
  --exclude='state_*.sqlite*' \
  --exclude='sqlite/' \
  --exclude='state/' \
  --exclude='auth.json' \
  --exclude='installation_id' \
  --exclude='*.log' \
  "$DST/" "$BACKUP/" >/dev/null 2>&1 || true

rsync -a \
  --exclude='.DS_Store' \
  --exclude='.git/' \
  --exclude='sessions/' \
  --exclude='archived_sessions/' \
  --exclude='logs_*.sqlite*' \
  --exclude='state_*.sqlite*' \
  --exclude='sqlite/' \
  --exclude='state/' \
  --exclude='auth.json' \
  --exclude='installation_id' \
  --exclude='*.log' \
  "$SRC/" "$DST/"

if command -v perl >/dev/null 2>&1; then
  find "$DST" -type f \( \
    -name '*.md' -o -name '*.json' -o -name '*.toml' -o -name '*.yaml' -o -name '*.yml' -o \
    -name '*.js' -o -name '*.mjs' -o -name '*.cjs' -o -name '*.sh' -o -name '*.py' -o \
    -name '*.txt' -o -name '*.rules' \
  \) -print0 | xargs -0 perl -pi -e 's#__HOME__#$ENV{HOME}#g'
else
  echo "WARN: perl not found; absolute __HOME__ paths were not rewritten." >&2
fi

find "$DST/skills" "$DST/mcp-servers" "$DST/scripts" "$DST/hooks" -type f \( -name '*.sh' -o -name '*.py' -o -name '*.js' \) -exec chmod +x {} + 2>/dev/null || true

if [ "$SCOPE" = "project" ]; then
  PROJECT_AGENTS="$PROJECT_DIR/AGENTS.md"
  MARKER_START="<!-- CodexApp-Config-Pack project install: start -->"

  if [ -f "$PROJECT_AGENTS" ] && grep -Fq "$MARKER_START" "$PROJECT_AGENTS"; then
    :
  else
    if [ -f "$PROJECT_AGENTS" ]; then
      cp "$PROJECT_AGENTS" "$PROJECT_AGENTS.backup-$STAMP"
      printf '\n' >> "$PROJECT_AGENTS"
    fi
    cat >> "$PROJECT_AGENTS" <<'EOF'
<!-- CodexApp-Config-Pack project install: start -->

## Codex App Digital Nomad Config Pack

This project has a local Codex App configuration pack installed under `.codex/`.
Before using pack-specific skills, agents, commands, rules, hooks, scripts, or Claude-compatible plugin references, read:

- `.codex/AGENTS.md`
- `.codex/CLAUDE.md`

Use project-local assets from `.codex/skills`, `.codex/agents`, `.codex/agents-codex`, `.codex/commands`, `.codex/plugins`, `.codex/claude-compatible/plugins`, `.codex/rules`, `.codex/hooks`, and `.codex/scripts` before falling back to global configuration.

<!-- CodexApp-Config-Pack project install: end -->
EOF
  fi
fi

cat <<EOF
Codex App config installed.

Scope: $SCOPE
Target: $DST
Backup: $BACKUP
EOF

if [ "$SCOPE" = "project" ]; then
  cat <<EOF
Project root: $PROJECT_DIR
Project entry: $PROJECT_AGENTS

Installed compatibility surfaces:
- .codex/skills/
- .codex/agents/
- .codex/agents-codex/
- .codex/commands/
- .codex/claude-compatible/plugins/
- .codex/hooks/ and .codex/scripts/ reference files

Next steps:
1. Open this folder in Codex App.
2. Ask Codex to read AGENTS.md, then list project-local skills, agents-codex, commands, and claude-compatible/plugins from .codex/.
3. If this project already had AGENTS.md, a timestamped backup was created next to it.
EOF
else
  cat <<'EOF'

Installed compatibility surfaces:
- skills/
- agents/
- agents-codex/
- commands/
- claude-compatible/plugins/
- hooks/ and scripts/ reference files

Next steps:
1. Restart Codex App.
2. If this is a fresh machine, complete Codex/OpenAI login in the app.
3. Reconnect GitHub/Notion connectors inside Codex App if needed.
4. Ask Codex: "读取 ~/.codex/AGENTS.md，并列出可用 skills、agents-codex、claude-compatible/plugins。"
EOF
fi
