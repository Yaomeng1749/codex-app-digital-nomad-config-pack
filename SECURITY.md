# Security Notes

This repository is meant to be inspectable before installation.

The public folder should not contain:

- `auth.json`
- `installation_id`
- sessions or archived sessions
- sqlite state databases
- logs
- API keys, tokens, or passwords

Before installing, inspect:

- `CodexApp-Config-Pack/codex-home/config.toml`
- `CodexApp-Config-Pack/codex-home/AGENTS.md`
- `CodexApp-Config-Pack/codex-home/hooks/`
- `CodexApp-Config-Pack/codex-home/scripts/`
- `CodexApp-Config-Pack/codex-home/claude-compatible/plugins/`

Security and pentest-related skills are intended only for authorized defensive testing.
