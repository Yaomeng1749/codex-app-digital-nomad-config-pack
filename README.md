<div align="center">

# Codex App 数字游民配置包

**面向 Codex App 的可迁移 AI 工作台配置文件夹**

把研究、开发、方案设计、代码审查、测试验证、文档处理和防御式安全审计整理成一套可跨设备复制的 Codex App 配置。

[English](README_EN.md) · [快速安装](#快速安装) · [阶段化自动化-skills](#阶段化自动化-skills) · [安全说明](#安全说明)

</div>

---

## 这是什么

这是一个 Codex App 配置分发包，定位是“数字游民 AI 工作台”：适合经常在多台电脑、临时开发机、云主机或新环境之间切换的人，把常用的 AI workflow、skills、agents、commands、plugins 和规则一次性带走。

仓库直接包含可安装文件夹 `CodexApp-Config-Pack/`，便于浏览、审计、fork、diff 和二次维护。

配置内容包括：

- Codex skills：研究、工程、测试、安全、文档、媒体和自动化流程
- Codex agent wrappers：由 Claude Code agents 适配生成的 `agents-codex/*.toml`
- Claude-compatible commands：迁移来的 slash-command workflow docs
- Claude-compatible plugins：插件 marketplace/cache 镜像与 `.codex-plugin/plugin.json`
- rules/hooks/scripts：规则、hook 参考实现和辅助脚本
- MCP servers：Codex 可读取的 MCP server 参考配置

公开仓库已清理本机状态，不包含登录态、token、session、history、sqlite、日志、`auth.json` 或 `installation_id`。

## 快速安装

### 全局安装

```bash
git clone https://github.com/Yaomeng1749/codex-app-digital-nomad-config-pack.git
cd codex-app-digital-nomad-config-pack/CodexApp-Config-Pack
bash install.sh
```

安装脚本会：

- 备份当前 `~/.codex` 到 `~/.codex-config-backup-<timestamp>`
- 合并安装 `skills/`、`agents/`、`agents-codex/`、`commands/`、`plugins/`、`rules/`、`hooks/`、`scripts/`
- 把公开包中的 `__HOME__` 占位符改写成当前机器的 `$HOME`
- 跳过 auth、installation id、session、history、sqlite、日志等本机状态文件

安装后重启 Codex App，然后让 Codex 读取配置：

```text
读取 ~/.codex/AGENTS.md，并列出可用 skills、agents-codex、commands、claude-compatible/plugins。
```

### 项目级安装

如果不想把配置写入全局 `~/.codex`，可以只安装到某个项目目录：

```bash
git clone https://github.com/Yaomeng1749/codex-app-digital-nomad-config-pack.git
cd codex-app-digital-nomad-config-pack/CodexApp-Config-Pack
bash install.sh --scope project --project-dir /path/to/your/project
```

项目级安装会：

- 把配置安装到 `/path/to/your/project/.codex/`
- 在项目根目录创建或追加 `AGENTS.md` 入口说明
- 如果项目已有 `AGENTS.md`，先生成 `AGENTS.md.backup-<timestamp>`
- 不修改全局 `~/.codex`
- 不复制 auth、installation id、session、history、sqlite、日志等本机状态

安装后用 Codex App 打开该项目，并让 Codex 读取项目说明：

```text
读取当前项目的 AGENTS.md，并列出 .codex/ 下的 project-local skills、agents-codex、commands、claude-compatible/plugins。
```

## 阶段化自动化 Skills

这组 skills 把自动化流程拆成独立阶段。每个阶段既可以单独调用，也可以由 `phase-auto` 串联。每个 `phase-*` skill 都包含 `agents/openai.yaml`，用于 Codex App 的技能列表和调用界面。

### 软件开发 6 阶段

| Skill | 目标 | 主要动作 |
|---|---|---|
| `phase-research` | 需求理解 | 搜索当前项目和外部实现，读取项目上下文，查文档，质疑需求，输出研究报告 |
| `phase-plan` | 规划设计 | 生成 PRD、实现计划、验收标准、测试策略、风险清单和必要架构图 |
| `phase-implement` | 编码实现 | 按计划 TDD，小步实现，运行针对性检查，修复构建/测试失败 |
| `phase-test` | 测试验证 | 运行单元、集成、E2E、覆盖率、回归和轻量安全检查 |
| `phase-review` | 代码审查 | 做通用质量、安全、语言专项和可选多模型交叉审查 |
| `phase-ship` | 交付发布 | 最终验证、提交整理、PR 描述、Test Plan、分支收尾 |

### 方案/非开发 4 阶段

| Skill | 目标 | 主要动作 |
|---|---|---|
| `phase-design` | 方案设计 | 从模糊方向生成候选方案，结合调研、第一性原理过滤、架构评估和 PRD |
| `phase-validate` | 方案校验 | 做安全、架构、质量门禁、假设审计和多模型对抗审查 |
| `phase-execute` | 方案执行 | 把通过校验的方案拆成可验证单元，按 TDD、构建修复、系统调试推进 |
| `phase-verify` | 执行后校验 | 做最终代码审查、安全审查、E2E、多模型复核和 PR 准备 |

### 编排入口

```text
软件开发: phase-research -> phase-plan -> phase-implement -> phase-test -> phase-review -> phase-ship
方案设计: phase-design -> phase-validate -> phase-execute -> phase-verify
```

## 能力地图

### 数字游民工作台

- 新机器快速恢复 Codex App 工作流
- 多设备共享相同 skills/agents/commands
- 本地项目、远程主机、临时云开发机都能使用同一套流程
- 不包含登录态和本机状态，适合公开审计后再安装

### 研究与论文自动化

- `research-lit`、`novelty-check`、`research-refine`
- `experiment-plan`、`result-to-claim`
- `paper-plan`、`paper-write`、`paper-compile`
- `auto-review-loop`、`auto-paper-improvement-loop`

### 工程与安全

- 代码审查：`code-reviewer`、`typescript-reviewer`、`python-reviewer`、`java-reviewer`
- 构建修复：`build-error-resolver`、`go-build-resolver`、`rust-build-resolver`
- 架构方案：`architect`、`planner`、`tech-lead-orchestrator`
- 测试验证：`qa-test-agent`、`e2e-runner`
- 安全审计：`security-reviewer`、`security-review`、`security-scan`、`full-security-pentest`
- 简化和循环：`simplify`、`loop`

### Claude Code 兼容层

Codex App 不原生执行 Claude Code hooks 或 slash commands。这个包把相关内容放在 Codex 可读路径：

- `commands/`：Claude slash-command workflow docs
- `agents/`：原始 Claude Code agent markdown
- `agents-codex/`：Codex TOML agent wrappers
- `claude-compatible/plugins/`：Claude plugin marketplace/cache 镜像
- `hooks/` 和 `scripts/`：hook 参考实现，需要时手动运行或改造成 Codex workflow

## 目录结构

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

## 依赖要求

基础依赖：

- Codex App
- macOS 或 Linux shell 环境
- `bash`
- `rsync`
- `perl`
- `git`
- Node.js 20+
- Python 3.10+
- `rg` / ripgrep

推荐依赖：

- `gh`：GitHub workflow
- Playwright：浏览器自动化和 UI 验证
- Docker
- `tmux` / `cmux`
- `pnpm` / `bun` / `uv`
- Poppler / LaTeX / Pandoc：PDF 和论文工作流

需要目标机自行登录或连接：

- Codex App / OpenAI 登录
- GitHub / Notion connectors
- `gh auth login`
- 任何需要 API key 的外部服务

## 安全说明

公开仓库已做基础清理：

- 不包含 Codex 登录态
- 不包含 `auth.json`
- 不包含 `installation_id`
- 不包含 session、history、telemetry、sqlite、日志
- 本机绝对路径已替换为 `__HOME__`，安装时会改写成目标机器的用户目录

安装前建议检查：

1. `CodexApp-Config-Pack/codex-home/AGENTS.md`
2. `CodexApp-Config-Pack/codex-home/config.toml`
3. `CodexApp-Config-Pack/codex-home/hooks/`
4. `CodexApp-Config-Pack/codex-home/scripts/`
5. `CodexApp-Config-Pack/codex-home/claude-compatible/plugins/`

安全和网安相关 skills 只应用于合法授权的防御性测试。

## 常见问题

### 会覆盖已有 Codex 配置吗？

默认全局安装会先备份当前 `~/.codex`，然后合并复制配置。项目级安装只写入目标项目的 `.codex/`，并备份项目根目录已有的 `AGENTS.md`。

### 为什么仓库里是文件夹而不是 zip？

文件夹更容易审计、diff、fork 和按需修改。需要压缩包时，可以自行在仓库根目录执行：

```bash
zip -qry CodexApp-Config-Pack.zip CodexApp-Config-Pack
```

### 这是官方插件吗？

不是。这是一个非官方配置集成包，包含来自或受启发于多个开源/公开工作流的配置内容。使用时请遵循相关上游项目的许可证和使用边界。
