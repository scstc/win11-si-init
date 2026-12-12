# Orca（ADE · 智能体开发环境）

> Stably 出品的 **ADE（Agentic Development Environment，智能体开发环境）**，口号 "The AI Orchestrator for 100x builders"（GitHub: stablyai/orca，MIT 开源）。核心玩法：**并行运行一支编码智能体舰队**——Claude Code、Codex、Grok、Cursor、Copilot 等 20+ 终端智能体都能挂进 Orca，各自独立 git worktree 同时干活，你负责监督、比较、合并最优结果。装好本手册的 Claude Code 与 Codex 后，Orca 是把它们「多开」的编排台。

核心特性（截至 2026-10）：

- **Parallel Worktrees**：每个智能体一个独立 worktree，互不踩脚
- **Mobile Companion**：iOS / Android 上随时盯进度、发指令
- **Terminal Splits**：WebGL 渲染的高性能终端分屏
- **Design Mode**：点选 UI 元素直接把 HTML/CSS/截图发给智能体
- **GitHub / Linear 原生集成**、可脚本化的 `orca` CLI
- 桌面端（Win/macOS/Linux）+ 移动端；SSH worktree 支持远程运行

## 安装

Orca 是可选工具，单独安装。截至 2026-12-12，官方最新稳定版是 `1.4.306`，WinGet 提供 `1.4.305`。

从 [Orca 最新发布](https://github.com/stablyai/orca/releases/latest) 下载 `orca-windows-setup.exe`（x64）或 `orca-windows-setup-arm64.exe`（ARM64）。WinGet 同步同一版本后也可用以下命令安装。

```powershell
winget install --id StablyAI.Orca -e --source winget
```

## 验证

```powershell
winget list --id StablyAI.Orca -e
```

预期输出（节选，版本随源更新）：

```text
Orca  StablyAI.Orca  1.4.306  winget
```

（也可从开始菜单启动确认能打开。）

## 配置

无本地必配项。首次启动按应用内引导登录；已装好的 Claude Code / Codex 会被自动识别，可直接建 worktree 开跑。智能体与运行选项在应用内按需调整，默认值可直接用。

## 常见坑

- ⚠️ winget 源版本落后于 GitHub Releases：追新去 releases 页手动下载安装
- 升级可运行 [最新安装包](https://github.com/stablyai/orca/releases/latest)，WinGet 已同步时也可用 `winget upgrade --id StablyAI.Orca -e`。
- 卸载：`winget uninstall StablyAI.Orca`
