# PowerShell 7

> Windows 上的现代命令行运行时（pwsh）。Claude Code、Oh My Posh、各类 `irm` 一行安装脚本都以它为家；系统自带的 Windows PowerShell 5.1 已停止功能更新，别在它上面开工。

## 安装

截至 2026-12-12，PowerShell 最新稳定版是 `7.7.1`。全新 Windows 11 工作站用 WinGet 安装 MSIX，装完重开终端并运行 `pwsh`。[官方发布](https://github.com/PowerShell/PowerShell/releases/latest)

```powershell
winget install --id Microsoft.PowerShell -e --source winget --installer-type msix
```

需要机器级 MSI 部署、配置入站 WSMan 远程会话或设置 `LocalMachine` 执行策略时，可用 `7.6` LTS 的 MSI。截至同日，LTS 最新版是 `7.6.11`，发布页有 x64 和 ARM64 安装包。[PowerShell 7.6.11 LTS](https://github.com/PowerShell/PowerShell/releases/tag/v7.6.11)

## 验证

```powershell
$PSVersionTable.PSVersion.ToString()
$PSHOME
```

预期版本为 `7.7.1` 或后续稳定版。MSIX 安装的 `$PSHOME` 位于 `WindowsApps` 下，MSI 默认装在 `C:\Program Files\PowerShell\7\`。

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

**MSIX 按当前用户安装**。可以使用当前用户的 `$PROFILE` 和执行策略。入站 WSMan、`LocalMachine` 执行策略和所有用户的 `$PROFILE` 受 MSIX 限制。[微软安装说明](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows#limitations-of-a-msix-based-installation)

⚠️ **别用 Windows PowerShell 5.1 干日常活**。在 5.1 里跑 npm 这类自带 `.ps1` 包装器的工具，会被旧执行策略拦截报错。把日常工作全部放进 PowerShell 7，5.1 留给系统维护场景。

已安装 MSIX 时，用以下命令升级稳定版。

```powershell
winget upgrade --id Microsoft.PowerShell -e --source winget --installer-type msix
```

需要继续使用 `7.6` LTS MSI 时，从 [官方发布页](https://github.com/PowerShell/PowerShell/releases) 下载最新 `7.6.x` MSI 覆盖安装。MSI 与 MSIX 并存时，用 `Get-Command pwsh -All` 和 `$PSHOME` 确认当前终端选中了哪个版本。

**卸载**：「设置 → 应用 → 安装的应用」里搜 PowerShell 卸载。MSI 版与商店版各占一个条目，注意别卸到 Windows PowerShell 5.1——那是系统组件。
