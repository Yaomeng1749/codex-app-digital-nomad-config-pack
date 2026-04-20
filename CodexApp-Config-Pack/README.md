# Codex App 数字游民配置包

这个包用于把一套 Codex App AI 工作台配置迁移到另一台电脑、临时开发机、远程主机或云工作站。

## 包含内容

Codex 原生/常规内容：

- `config.toml`
- `AGENTS.md`
- `skills/`
- `plugins/`
- `rules/`
- `mcp-servers/`

Claude Code 兼容镜像：

- `agents/`：原始 Claude Code agent markdown
- `agents-codex/`：从 `agents/*.md` 生成的 Codex TOML agent wrappers
- `commands/`：Claude slash-command workflow docs
- `hooks/`、`scripts/`：Claude hook 脚本，Codex 不一定自动执行，但可作为手动检查/脚本参考
- `claude-compatible/plugins/`：Claude plugin marketplace/cache 镜像
- `claude-compatible/plugins/**/.codex-plugin/plugin.json`：Codex 兼容 manifest
- `.agents/`、`.codex/`：跨工具适配配置

未包含内容：

- `auth.json`
- `installation_id`
- session、history、log、sqlite 状态库
- telemetry、本地缓存、项目代码

## 阶段化自动化 Skills

软件开发 6 阶段：

- `phase-research`：需求理解和技术调研。
- `phase-plan`：PRD、实现计划、验收标准、风险清单。
- `phase-implement`：TDD、小步实现、构建修复。
- `phase-test`：单元、集成、E2E、覆盖率、回归、安全快扫。
- `phase-review`：质量、安全、语言专项、多模型交叉审查。
- `phase-ship`：最终验证、提交、PR 描述、Test Plan。

方案/非开发 4 阶段：

- `phase-design`：方案设计、候选方案、调研、PRD。
- `phase-validate`：安全、架构、质量门禁、假设审计。
- `phase-execute`：按计划拆分执行、TDD、调试。
- `phase-verify`：最终审查、E2E、多模型复核、PR 准备。

编排入口：

- `phase-auto`：自动判断软件开发路径或方案设计路径，并串联执行。

每个 `phase-*` skill 都包含 `agents/openai.yaml`，用于 Codex App 的技能列表/调用界面显示。

## 一键部署

全局安装会合并写入目标机器的 `~/.codex`：

```bash
cd CodexApp-Config-Pack
bash install.sh
```

脚本会合并写入 `~/.codex`，不会删除目标电脑已有登录态。安装前会生成 `~/.codex-config-backup-时间戳` 备份。

如果只想在单个项目里试用，不想修改全局 `~/.codex`：

```bash
cd CodexApp-Config-Pack
bash install.sh --scope project --project-dir /path/to/your/project
```

项目级安装会把配置写入目标项目的 `.codex/`，并在项目根目录创建或追加 `AGENTS.md` 入口说明。若项目已有 `AGENTS.md`，脚本会先生成 `AGENTS.md.backup-时间戳`。

## 给 AI 的一键部署提示词

```text
请部署这个 Codex App 数字游民配置包：
1. 进入 CodexApp-Config-Pack 目录。
2. 执行 bash install.sh。
3. 检查 ~/.codex/AGENTS.md、~/.codex/skills、~/.codex/agents、~/.codex/agents-codex、~/.codex/commands、~/.codex/claude-compatible/plugins 是否存在。
4. 检查配置文件里是否还有 __HOME__ 占位符；如果有，把它替换成当前用户的 $HOME。
5. 不要复制或覆盖 auth.json、installation_id、session、history、log、sqlite 文件。
6. 最后告诉我安装路径、备份路径、skill 数量、agent wrapper 数量、plugin manifest 数量，以及还缺哪些依赖。
```

项目级安装提示词：

```text
请把这个 Codex App 配置包安装到当前项目级别：
1. 进入 CodexApp-Config-Pack 目录。
2. 执行 bash install.sh --scope project --project-dir 当前项目根目录。
3. 检查 当前项目/.codex/AGENTS.md、skills、agents、agents-codex、commands、claude-compatible/plugins 是否存在。
4. 检查当前项目根目录 AGENTS.md 是否包含读取 .codex/ 的入口说明。
5. 不要修改全局 ~/.codex，不要复制或覆盖 auth.json、installation_id、session、history、log、sqlite 文件。
6. 最后告诉我项目安装路径、备份路径、skill 数量、agent wrapper 数量、plugin manifest 数量，以及如何在该项目内验证。
```

## 依赖要求

基础依赖：

- Codex App
- `bash`, `rsync`, `perl`, `git`, `curl`
- Python 3.10+
- Node.js 20+
- `rg` / ripgrep

常用可选依赖：

- `gh`
- Playwright
- Docker
- `tmux` / `cmux`
- `pnpm`, `bun`, `uv`
- Poppler、LaTeX、Pandoc

需要目标机自行登录或连接：

- Codex App / OpenAI 登录
- GitHub / Notion connectors
- `gh auth login`
- 任何需要 API key 的外部服务

## 使用方式

Codex 原生能直接发现的，优先用 `skills/` 和 `AGENTS.md`。

如果 Codex App 没有直接显示某些 Claude agent/plugin：

- agent：读取 `~/.codex/agents-codex/<agent>.toml`
- 原始 agent 文档：读取 `~/.codex/agents/<agent>.md`
- command：读取 `~/.codex/commands/<command>.md`
- plugin：读取 `~/.codex/claude-compatible/plugins/**/.codex-plugin/plugin.json` 和同目录 README/SKILL 文件

Codex 不原生执行 Claude Code hooks。需要 hook 行为时，让 Codex 读取 `hooks/` 或 `scripts/hooks/` 并手动运行对应检查。
