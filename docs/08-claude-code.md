# Claude Code

> Anthropic 的终端 AI 编程代理：读懂整个仓库、改代码、跑命令、提交 git。Windows 上是官方脚本安装的原生单文件程序（native 安装），不依赖 Node、不需要管理员权限——AI 开发者的主力工具之一。

## 安装

```powershell
# 方式 A（推荐）：官方脚本，在 PowerShell 7 中执行 —— 免管理员、自带后台自动更新
irm https://claude.ai/install.ps1 | iex

# 方式 B：npm（需 Node 18+，和全局 npm 包一起管理）
npm install -g @anthropic-ai/claude-code
```

⚠️ **别用 winget（`Anthropic.ClaudeCode`）**：官方 native 安装自带后台自动更新，winget 装的版本**不会自动更新**，两个渠道并存还会互相冲突；且 winget 源更新滞后（截至 2026-10 官方渠道 2.1.301，winget 源还停在 2.1.296）。官方脚本装的是最新版。

安装位置：`~\.local\bin\claude.exe`（版本文件在 `~\.local\share\claude`）。装完重开终端使 PATH 生效。

## 验证

```powershell
claude --version
```

预期输出：

```text
2.1.301 (Claude Code)
```

深度体检用 `claude doctor`：检查安装完整性、自动更新状态、PATH 配置等，发现问题会给修复建议。

## 配置

**登录**：cd 到项目目录运行 `claude`，按提示在浏览器完成认证（需 Pro / Max / Team / Enterprise 订阅或 Console 账号）；会话内 `/login` 可切换账号。

**配置路径**（都在用户主目录下）：

- `~/.claude/settings.json` — 全局设置
- `~/.claude/CLAUDE.md` — 全局记忆；项目根目录的 `CLAUDE.md` 是项目级记忆
- `~/.claude.json` — 状态文件（登录会话、MCP、项目信任），程序自维护，勿手改

**Git 可选，装了解锁 Bash 工具**：Git for Windows 对 Claude Code 是"可选非必需"——没装时它用内置 PowerShell 工具执行命令；装了之后 Bash / Monitor 工具可用：

```powershell
winget install --id Git.Git -e --source winget
```

需要核对最新稳定版时，见 [Git for Windows 安装](03-git.md#安装)。

若装了 Git 但 Claude Code 找不到 bash.exe，在 `~/.claude/settings.json` 里显式指定路径：

```json
{
  "env": {
    "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
  }
}
```

**状态栏与 jq**：见独立篇 [18-jq-statusline.md](18-jq-statusline.md)——两行状态栏（上行：模型·版本·目录·(分支+git 信号)·增删行；下行：上下文点式进度条·轮数·时长·时钟），基于 jq 解析 Claude Code 注入的 JSON。

## 常见坑

⚠️ **误装了 winget 版**：先 `winget uninstall Anthropic.ClaudeCode` 清掉，再跑官方脚本装 native 版，避免双渠道冲突、更新失灵。

⚠️ **`~/.claude.json` 勿手改**：登录态、MCP、项目信任都在里面，改坏会导致登录丢失；要改设置去 `settings.json`。

⚠️ **装了 Git 仍提示找不到 bash**：说明 PATH 没带上 Git，或安装位置非默认——按上文配 `CLAUDE_CODE_GIT_BASH_PATH` 即可。

⚠️ **登录被拒**：个人免费 GitHub 式账号不行，需要 Pro / Max / Team / Enterprise 订阅或 Console（API 计费）账号。

**升级与卸载**：

```powershell
claude update    # 手动立即更新（默认后台自动更新）
claude doctor    # 更新异常 / 行为不对时先跑体检
```

卸载（native 安装）：删除 `~\.local\bin\claude.exe` 与 `~\.local\share\claude\`；要彻底清配置再删 `~\.claude\` 与 `~\.claude.json`（会丢失全局记忆与设置，慎动）。
