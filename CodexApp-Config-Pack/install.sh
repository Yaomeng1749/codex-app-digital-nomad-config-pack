#!/usr/bin/env bash
set -euo pipefail

PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$PACKAGE_DIR/codex-home"
DST="${CODEX_HOME:-$HOME/.codex}"
STAMP="$(date +%Y%m%d-%H%M%S)"

if [ ! -d "$SRC" ]; then
  echo "ERROR: package payload not found: $SRC" >&2
  exit 1
fi

if ! command -v rsync >/dev/null 2>&1; then
  echo "ERROR: rsync is required. macOS has it by default; on Linux install rsync first." >&2
  exit 1
fi

mkdir -p "$DST"

BACKUP="$HOME/.codex-config-backup-$STAMP"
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

cat <<EOF
Codex App config installed.

Target: $DST
Backup: $BACKUP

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
