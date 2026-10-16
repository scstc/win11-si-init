# Oh My Posh

> 终端提示符（prompt）美化引擎：一块提示符里同时显示 Git 分支与状态、Node 版本、上一条命令退出码等。AI 开发整天泡在终端里跑各种 CLI，信息密度高的提示符是刚需，不是装饰。

## 安装

截至 2026-10 的渠道：

```powershell
# 推荐：winget
winget install --id JanDeDobbeleer.OhMyPosh -e
```

- **winget（推荐）**：源与官方发布跟得较紧（31.8.0），升级纳入 `winget upgrade` 统一管理。
- **GitHub Releases**：<https://github.com/JanDeDobbeleer/oh-my-posh/releases> 手动下载 Windows amd64 可执行文件，放进 PATH 里的某个目录。
- **官网**：<https://ohmyposh.dev/docs/installation/windows> 提供官方安装脚本与手动说明，winget 不好用时走这里。

装完重开终端再验证。

## 验证

```powershell
oh-my-posh --version
```

预期输出（截至 2026-10，随版本变化）：

```text
31.8.0
```

## 配置

### 1. 装 Nerd 字体（必做）

提示符里的图标（Git 分支符号、模块图标）来自 Nerd Font 补丁字体，系统默认字体渲染出来是方块。用自带命令安装 CaskaydiaCove Nerd Font（Cascadia Code 的 NF 版）：

```powershell
oh-my-posh font install CascadiaCode
```

### 2. Windows Terminal 启用该字体（必做）

装上字体不等于启用字体。Windows Terminal → 设置 → PowerShell 配置文件 → 外观 → 字体面 → 选 **CaskaydiaCove Nerd Font**。

对所有配置文件批量生效的做法：直接改 Terminal 的 settings.json，在 `profiles.defaults` 里设 `"font.face": "CaskaydiaCove Nerd Font"`。

想用 JetBrains Mono：`winget install -e --id DEVCOM.JetBrainsMonoNerdFont`，或去 <https://www.nerdfonts.com> 手动下载。

### 3. 初始化 $PROFILE

```powershell
notepad $PROFILE
```

加入一行（默认主题 jandedobbeleer）：

```powershell
oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\jandedobbeleer.omp.json" | Invoke-Expression
```

120+ 个内置主题都在 `$env:POSH_THEMES_PATH`，`Get-ChildItem $env:POSH_THEMES_PATH` 看清单随便换。

> 本手册维护了一份完整的 `$PROFILE` 模板：[scripts/profile.template.ps1](../scripts/profile.template.ps1)（相对本文件在 `../scripts/` 下）。除 Oh My Posh 初始化外，还包含 PSReadLine 历史预测 + InlineView + 去重等片段。新机器建议直接复制它为自己的 `$PROFILE`，再按需增删。

`$PROFILE` 的实际路径各机器不同：在终端里直接敲 `$PROFILE` 查看。注意 PowerShell 7 与老的 Windows PowerShell 5.1 用的是不同的 profile 文件；若「文档」文件夹被重定向到 OneDrive 之类的云端目录，profile 也会随之搬过去。

## 常见坑

⚠️ **图标显示为方块**：九成是字体问题，且字体要两步——`oh-my-posh font install` 装上 + Terminal 字体面里选中，缺一步都出方块。

⚠️ **$PROFILE 被执行策略拦截**：保存后重开终端报"无法加载文件 …… Microsoft.PowerShell_profile.ps1 …… 在此系统上禁止运行脚本"。放开当前用户策略即可：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

⚠️ **主题路径随版本失效**：`$env:POSH_THEMES_PATH` 指向安装目录下带版本号的路径，Oh My Posh 升级后写死的绝对路径可能失效。稳妥做法：把选中的主题 JSON 复制到 `~/.config/oh-my-posh/`，`--config` 指向自己的副本：

```powershell
oh-my-posh init pwsh --config "$HOME\.config\oh-my-posh\<主题名>.omp.json" | Invoke-Expression
```

**升级**：

```powershell
winget upgrade --id JanDeDobbeleer.OhMyPosh -e
```

**卸载**：

```powershell
winget uninstall --id JanDeDobbeleer.OhMyPosh -e
```

卸载后记得删掉 `$PROFILE` 里 `oh-my-posh init` 那一行，否则每次开终端都报找不到命令。
