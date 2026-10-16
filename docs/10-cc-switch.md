# cc-switch

> 开源（MIT）的 AI 编程工具「供应商一键切换器」，Tauri 2 桌面应用。在多个 API 供应商/账号之间一键切换，并集中管理 MCP 服务器、Skills、Prompts，免得挨个手改各工具的 JSON/TOML/YAML。项目页：<https://github.com/farion1231/cc-switch>。

## 安装

渠道一（推荐）：GitHub Releases 的 MSI。winget 源通常比 GitHub 慢一两个补丁版，追新就走这里——到 <https://github.com/farion1231/cc-switch/releases> 下载 `CC-Switch-v<版本>-Windows.msi` 双击安装。

不想点鼠标，命令行一键装最新版（查最新 tag → 下载 → 静默安装）：

```powershell
$v = (Invoke-RestMethod 'https://api.github.com/repos/farion1231/cc-switch/releases/latest').tag_name
Invoke-WebRequest "https://github.com/farion1231/cc-switch/releases/download/$v/CC-Switch-$v-Windows.msi" -OutFile "$env:TEMP\CC-Switch-$v-Windows.msi"
msiexec.exe /i "$env:TEMP\CC-Switch-$v-Windows.msi" /qn /norestart
```

渠道二：winget，省事，版本略滞后：

```powershell
winget install --id farion1231.CC-Switch -e
```

安装位置：`%LOCALAPPDATA%\Programs\CC Switch\cc-switch.exe`。自身数据在 `~/.cc-switch/`（SQLite 库 `cc-switch.db`、设置、日志、备份）。

## 验证

```powershell
(Get-Item "$env:LOCALAPPDATA\Programs\CC Switch\cc-switch.exe").VersionInfo.ProductVersion
```

预期输出（截至 2026-10）：

```text
4.0.13
```

## 配置

启动应用即可用，没有必须手改的文件。两个值得知道的默认行为：

- **首次启动自动导入**：把各工具已有配置导入为名为 `default` 的供应商，原有配置原样保留。
- **首次改动前自动备份**：原配置会备份到 `~/.cc-switch/backups/live-first-write/`，改坏了从这里捞回来。

支持的 AI 工具（截至 2026-10 共 10 个）：Claude Code、Claude Desktop、Codex、Gemini CLI、Grok Build、OpenCode、OpenClaw、Hermes、Pi、MiniMax Code。管理的配置例如：Claude Code 的 `~/.claude/settings.json` 与 `CLAUDE.md`、Codex 的 `~/.codex/` 与 `AGENTS.md`、Gemini CLI 的 `~/.gemini/` 与 `GEMINI.md`（也支持 WSL 内路径）。

对 Claude Code 切换供应商**即时热生效**，不用重启会话。另有 90+ 供应商预设、用量统计仪表盘、WebDAV/S3 云同步，按需探索。

## 常见坑

⚠️ **对 Claude Desktop 切换不热生效**：Claude Code 即切即用，Claude Desktop 必须重启应用才能吃到新供应商。

⚠️ **本地路由端口冲突**：开启本地路由/故障转移功能时，cc-switch 默认监听 `http://127.0.0.1:15721`。切换后请求不通，先确认这个端口没被别的进程占用、没被安全软件拦截。

⚠️ **winget 版本滞后**：winget 源常比 GitHub 慢一两个补丁版，遇到「新版功能没有」先核对版本号。

**升级**：应用内检查更新，或 `winget upgrade farion1231.CC-Switch`；追最新就走 GitHub 重装 MSI。

**卸载**：系统「设置 → 应用 → 安装的应用」里卸载，或 `winget uninstall farion1231.CC-Switch`（能识别 MSI 安装条目）。`~/.cc-switch/` 下的数据库和备份不会随之删除，想清干净手动删。
