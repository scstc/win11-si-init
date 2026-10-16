# PowerShell 7

> Windows 上的现代命令行运行时（pwsh）。Claude Code、Oh My Posh、各类 `irm` 一行安装脚本都以它为家；系统自带的 Windows PowerShell 5.1 已停止功能更新，别在它上面开工。

## 安装

截至 2026-10，PowerShell 7 的 LTS 线是 7.6.x（本篇以 7.6.7 为准）。

**方式 A（推荐）：GitHub Releases 的 MSI 安装包**

- 下载页：<https://github.com/PowerShell/PowerShell/releases>，取 `PowerShell-7.6.x-win-x64.msi` 双击安装
- 机器级安装到 `C:\Program Files\PowerShell\7\`，功能完整（PSRemoting、LocalMachine 执行策略都在），升级路径清晰

**方式 B：winget（必须加 `--installer-type wix`）**

```powershell
winget install --id Microsoft.PowerShell -e --installer-type wix
```

不带 `--installer-type wix` 会装成商店沙箱版（MSIX），见下方常见坑。

**方式 C：Microsoft Store** — 搜索 PowerShell 直接装，自动更新省心，但同为 MSIX 沙箱版，有限制同方式 B 未加参数的情形。

## 验证

```powershell
$PSVersionTable.PSVersion
```

预期输出（Major.Minor ≥ 7.6 即在 LTS 线上）：

```text
Major  Minor  Patch  PreReleaseLabel BuildLabel
-----  -----  -----  --------------- ----------
7      6      7
```

再顺手确认装的是 MSI 版而非商店版：`(Split-Path $PSHOME)` 以 `C:\Program Files\PowerShell\7` 开头即 MSI；以 `WindowsApps` 开头则是商店版。

## 配置

只做两件事。

1. 放开当前用户的脚本执行策略（`$PROFILE` 和 Oh My Posh 都依赖它）：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

2. 知道你的 `$PROFILE` 在哪（提示符美化的配置就写在这个文件里，见 [05-oh-my-posh.md](05-oh-my-posh.md)）：

```powershell
$PROFILE        # 打印路径；文件不存在会随首次编辑自动创建
notepad $PROFILE
```

注意：若系统把「文档」目录重定向到了云盘（如 OneDrive），`$PROFILE` 会跟着搬到云盘路径下。一切以 `$PROFILE` 变量打印的实际路径为准，不要手抄教程里的路径。

## 常见坑

⚠️ **winget 默认装的是商店沙箱版**。7.6.0 起 `winget install Microsoft.PowerShell` 不加参数装到的是 MSIX 沙箱版：不支持 PSRemoting、不能设置 LocalMachine 级执行策略。要 MSI 就必须带 `--installer-type wix`。

⚠️ **7.7.0 起官方不再提供 MSI**。想留在 MSI / LTS 线上，就锁定 7.6.x：升级时继续手动下 MSI，或 winget 指定 wix 安装类型。

⚠️ **别用 Windows PowerShell 5.1 干日常活**。在 5.1 里跑 npm 这类自带 `.ps1` 包装器的工具，会被旧执行策略拦截报错。把日常工作全部放进 PowerShell 7，5.1 留给系统维护场景。

**升级**：

```powershell
winget upgrade --id Microsoft.PowerShell --installer-type wix
```

或继续去 GitHub Releases 下载新版 MSI 覆盖安装（配置与 `$PROFILE` 均保留）。

**卸载**：「设置 → 应用 → 安装的应用」里搜 PowerShell 卸载。MSI 版与商店版各占一个条目，注意别卸到 Windows PowerShell 5.1——那是系统组件。
