# Git

> 版本控制系统是整个开发环境的底座；对 AI 开发者还有一层实际意义——Claude Code 装完 Git 后才能启用 Bash / Monitor 工具（不装也能用，但会退回内置 PowerShell 工具，能力少一截）。

## 安装

截至 2026-12-12，Git for Windows 最新稳定版是 `2.56.1.windows.2`，对应 WinGet 版本 `2.56.1.2`。系统层脚本会先查询官方版本，再让 WinGet 安装对应版本。手动安装时也可以先比较两个渠道。

```powershell
winget show --id Git.Git -e --source winget
winget install --id Git.Git -e --source winget
```

WinGet 若尚未同步最新版，从 [Git for Windows 最新发布](https://github.com/git-for-windows/git/releases/latest) 下载对应系统架构的安装包。

安装完**重开一个终端**，让 PATH 生效。

## 验证

```powershell
git --version
```

预期输出（版本随发布变化）：

```text
git version 2.56.1.windows.2
```

## 配置

最小必要配置：身份 + 默认分支名。不配身份，第一次 commit 就会报错。

```powershell
git config --global user.name  "<你的名字>"
git config --global user.email "<你的邮箱>"
git config --global init.defaultBranch main
```

在 GitHub 上不想暴露真实邮箱时，改用官方提供的 noreply 邮箱（`<ID>` 是数字用户 ID，装了 GitHub CLI 后用 `gh api user --jq .id` 查）：

```powershell
git config --global user.email "<ID>+<用户名>@users.noreply.github.com"
```

**多身份切换**：全局配置只放一个身份（例如 GitHub 的 noreply 邮箱）。在公司内部 GitLab 仓库提交需要公司身份时，进仓库单独设置，不要动全局：

```powershell
cd <公司仓库目录>
git config user.name  "<你的公司用户名>"
git config user.email "<你的公司邮箱>"
```

仓库多了以后，用 `includeIf` 按目录自动切换身份，比每个仓库手敲一次省事。

## 常见坑

⚠️ **装完命令找不到**：装完不重开终端，`git` 不在当前会话的 PATH 里。重开一个终端窗口即可。

⚠️ **AI 工具找不到 bash.exe**：装了 Git 但 Claude Code 报找不到 bash.exe 时，在 `~/.claude/settings.json` 里补一行环境变量，显式指向安装位置：

```json
{
  "env": {
    "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
  }
}
```

⚠️ **身份串台**：全局配了 GitHub noreply 邮箱，在公司内部仓库直接 commit，会把个人身份推进公司 GitLab。提交前用 `git config user.email`（不带 `--global`）确认当前仓库实际生效的值。

**升级**：

```powershell
winget upgrade --id Git.Git -e
```

要追最新版，去 <https://git-scm.com/download/win> 手动下载覆盖安装。

**卸载**：

```powershell
winget uninstall --id Git.Git -e
```

卸载只删程序本体和 PATH 项，不影响任何仓库数据（仓库都在各自目录里）。
