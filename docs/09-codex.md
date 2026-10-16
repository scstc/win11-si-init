# Codex CLI

> OpenAI 官方的终端 AI 编程代理：在项目目录里跑 `codex`，对话式改代码、执行命令。与 Claude Code 定位相近、可以并存，两者都用 cc-switch 统一管理供应商配置。

## 安装

渠道一（推荐）：官方 PowerShell 一行安装器。装的是独立 native 二进制——不依赖 Node、无需管理员，装完自动配置 PATH：

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 | iex"
```

⚠️ 必须在**纯 PowerShell 窗口**里执行，不要从 Git Bash 启动 PowerShell 来跑——原因见「常见坑」第 1 条。

网络不好、默认下载源拉不动时，先设环境变量强制安装器走 GitHub Releases 源：

```powershell
$env:CODEX_INSTALLER_USE_RELEASES_OPENAI_COM = 'false'
irm https://chatgpt.com/codex/install.ps1 | iex
```

渠道二：npm 安装，适合已经在用 npm 全局管理工具链的人（要求 Node 22+）：

```powershell
npm install -g @openai/codex
```

安装位置（官方安装器版，截至 2026-10）：`%LOCALAPPDATA%\Programs\OpenAI\Codex\bin\codex.exe`。

## 验证

重开一个终端窗口（让 PATH 生效），执行：

```powershell
codex --version
```

预期输出（版本号截至 2026-10，以实际为准）：

```text
codex-cli 0.163.0
```

## 配置

最小配置就是登录一次：cd 到项目目录运行 `codex`，按提示完成认证（ChatGPT 账号登录，或配 API key）。

- 配置与凭据都在 `~/.codex/`，正常使用不需要手改。
- 项目级指令（作用相当于 CLAUDE.md）写在项目根目录的 `AGENTS.md`。
- 同时在用 Claude Code 的话，建议装 cc-switch 统一管理 `~/.codex/` 的供应商切换，见下一篇。

## 常见坑

⚠️ **从 Git Bash 里启动的 PowerShell 跑安装器必失败（实测踩坑）**。Git Bash 传给子进程的 PATH 把 MSYS 的 `/usr/bin` 排在前面，安装脚本调 `tar` 解包时拿到的是 MSYS 版 tar，解出来的目录结构对不上，报错：

```text
Downloaded Codex package archive did not contain the expected package layout
```

两种修法，任选其一：

1. 从开始菜单开一个纯 PowerShell 窗口，再执行安装命令；
2. 一定要在当前窗口跑，就先重置 PATH 再安装：

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
irm https://chatgpt.com/codex/install.ps1 | iex
```

⚠️ 装完在旧终端里敲 `codex` 没反应属正常——PATH 刚写入，旧会话不感知，重开终端即可。

**升级**：官方安装器版重新执行一遍安装命令，覆盖升级到最新；npm 版执行 `npm install -g @openai/codex@latest`。

**卸载**：删除 `%LOCALAPPDATA%\Programs\OpenAI\Codex\` 目录，并从用户 PATH 移除对应条目；npm 版用 `npm uninstall -g @openai/codex`。登录凭据在 `~/.codex/`，想清干净就一并删掉。
