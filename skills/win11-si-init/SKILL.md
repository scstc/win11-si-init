---
name: win11-si-init
description: win11-si-init 仓库的随行技能：巡检手册工具链（Claude Code、Codex、cc-switch、GenOffice、PowerShell、Git、Node、Terminal、Oh My Posh、VS Code、WSL、gh、glab、Orca、DBX、Coreutils 等）的本机版本与最新版本，给出升级建议；用户同意则直接执行升级，不同意则提供手动升级命令，支持忽略规则。当用户说"检查更新 / 哪些有新版本 / check updates / 升级软件"时使用。
---

# 工具链更新巡检

## 执行流程

### 第 1 步：只读巡检

运行本技能目录下的巡检脚本（不改系统，只收集数据）：

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\win11-si-init\check.ps1"
```

（若该路径不存在，改用仓库内的 `skills/win11-si-init/check.ps1`。）

### 第 2 步：汇总呈现

把结果整理成一张表给用户：**工具 | 本机版本 | 最新版本 | 是否有更新**。
对照规则：本机 < 最新即有更新；版本号查询失败要如实标注"未查到"，不要猜。

### 第 3 步：征求决定

用 AskUserQuestion（multiSelect）列出**所有有更新且未被忽略**的工具让用户勾选要升级哪些；无更新的工具不列。
除勾选升级外，用户还可能给出忽略类决定，按下表落盘到 `$env:USERPROFILE\.claude\skills\win11-si-init\ignored.json`：

| 用户决定 | 含义 | 落盘动作 |
|---|---|---|
| 升级选中的 | 立即升级 | 无 |
| 本次忽略 | 只是这轮不升，下次照常提醒 | 无 |
| 忽略此版本 | 该版本不再提醒，**出了新版本会重新提醒** | `tools.<key> = "<当前最新版本号>"` |
| 永久忽略该工具 | 以后巡检不再提示 | `tools.<key> = "*"` |
| 取消忽略 | 恢复提醒 | 删除对应 `tools.<key>` 条目 |

`ignored.json` 结构（key 为工具标识：claude-code / codex / cc-switch / powershell / wsl / git / node / terminal / oh-my-posh / vscode / gh / glab / orca / dbx）：

```json
{ "tools": { "cc-switch": "4.0.12", "orca": "*" } }
```

一个都没有更新时直接告知"全部最新"并结束。

### 第 4 步：执行升级（用户勾选的部分）

按渠道分批执行，注意各工具的专属约束：

| 工具 | 升级命令 | 约束 |
|---|---|---|
| Claude Code | `claude update` | ⚠️ 绝不用 winget 装/升（不自动更新+双渠道冲突） |
| Codex CLI | `irm https://chatgpt.com/codex/install.ps1 \| iex` | ⚠️ 必须纯 PowerShell 环境；从 Git Bash 发起前先重置 `$env:Path`（Machine+User 注册表值） |
| cc-switch | `winget upgrade --id farion1231.CC-Switch -e` | 追最新可去 GitHub Releases 下 MSI |
| GenOffice | GitHub Releases `GenOfficeSetup-<版本>-x64.exe /S`（或应用内自更新） | ⚠️ winget 无此包 |
| PowerShell | `winget upgrade --id Microsoft.PowerShell -e --installer-type wix` | ⚠️ 不带 `--installer-type wix` 会装成商店沙箱版 |
| WSL | `wsl --update --web-download` | ⚠️ 不走 winget（源里是旧版） |
| winget 渠道其余 | `winget upgrade --id <ID> -e` | Git.Git / OpenJS.NodeJS(.LTS) / Microsoft.WindowsTerminal / JanDeDobbeleer.OhMyPosh / Microsoft.VisualStudioCode / GitHub.cli / GLab.GLab / StablyAI.Orca / t8y2.DBX / Microsoft.Coreutils |

- winget 的 MSI 类升级（Git/Node/gh/PowerShell 等）需要管理员权限：用 `Start-Process pwsh -Verb RunAs` 提权执行并告知用户会弹 UAC。
- 每项升级后验证版本（`--version` / `winget list`），如实汇报成功与失败。

### 第 5 步：用户拒绝/忽略时

不执行任何升级。若用户选了忽略类决定，按第 3 步表格更新 `ignored.json` 后确认一句即可；
若只是不升，把对应工具的升级命令（上表）原样给用户，注明各自约束，结束。

## 红线

- 升级属于改系统的操作：**没有用户明确同意，一条升级命令都不执行**
- PowerShell 升级不离开 MSI 线就不用 `--installer-type wix` 之外的参数组合
- 汇报只陈述事实：哪个成功、哪个失败、失败输出是什么

## 可选：进入会话自动巡检

把只读巡检挂到 Claude Code 的 `SessionStart` 钩子，每次启动自动检查——**有更新才注入一条简报，全部最新时零输出、完全静默**：

在 `%USERPROFILE%\.claude\settings.json` 的 `hooks.SessionStart` 数组追加（与已有钩子并存，不会覆盖）：

```json
{
  "matcher": "startup",
  "hooks": [
    {
      "type": "command",
      "command": "pwsh -NoProfile -ExecutionPolicy Bypass -File \"$HOME/.claude/skills/win11-si-init/check.ps1\" -Quiet 2>/dev/null || true",
      "timeout": 30
    }
  ]
}
```

已忽略的工具（ignored.json）不会触发提示；改完设置后新开会话生效，`/hooks` 可随时查看或停用。
