# Windows Terminal

> Windows 官方开源（MIT）的现代终端：多标签、分屏、GPU 渲染。跑 AI CLI 工具时，一个标签跑代理、一个标签看日志，这是基本工位。

## 安装

Win11 已预装且为系统默认终端（实测 1.24.x），通常只需升级到最新（截至 2026-10 为 1.25）。

**方式 A（推荐）：winget 升级** —— 跟随系统预装渠道，后续自动更新，不会出现双版本并存。

```powershell
winget upgrade --id Microsoft.WindowsTerminal -e
```

**方式 B：万一没预装**（精简系统镜像可能出现）：

```powershell
winget install --id Microsoft.WindowsTerminal -e
```

**方式 C（不推荐）：GitHub Releases 手动装 `.msixbundle`**（<https://github.com/microsoft/terminal/releases>）。能装，但这个渠道的版本不会自动更新，还可能与预装版本并存，没有特殊理由别走。

## 验证

```powershell
wt --version
```

预期输出（≥ 1.25 即最新线，小版本号随时间变化）：

```text
Windows Terminal : 1.25.2733.0
```

## 配置

只做两件事。都在设置界面点选；设置界面左下角「打开 JSON 文件」可直达 `settings.json`（位于 `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\`）。

1. **默认配置文件改为 PowerShell 7**：设置 → 启动 → 默认配置文件 → 选「PowerShell」（不是「Windows PowerShell」）。此后 Ctrl+T 新标签直接进 pwsh。

2. **默认字体设为 Nerd Font**（装过 Oh My Posh 字体后，见 [05-oh-my-posh.md](05-oh-my-posh.md)）：设置 → 默认值 → 外观 → 字体面 → 选 `CaskaydiaCove Nerd Font`。对应 `settings.json` 里 `profiles.defaults` 的片段，对全部配置文件一次生效：

```json
"defaults": {
  "font": { "face": "CaskaydiaCove Nerd Font" }
}
```

## 常见坑

⚠️ **装了 Nerd Font 图标还是方块**：字体装好只是第一步，必须在 Terminal 里手动选上（上面的配置 2）。在「默认值」里设一次，好过每个配置文件改一遍。

⚠️ **GitHub 手动装的 `.msixbundle` 不会自动更新**，还会和系统预装版本双开、抢文件关联。坚持 winget / 商店渠道就没这个问题；已经装出双份的，在「设置 → 应用 → 安装的应用」里把 GitHub 渠道那份卸掉。

**升级**（日常）：

```powershell
winget upgrade --id Microsoft.WindowsTerminal -e
```

或统一走 `winget upgrade --all`。升级时正在开着的终端窗口会被关闭，先把手头的长任务安顿好。

**卸载**：Win11 上它是系统预装组件，正常只升级、不卸载。行为异常时用「设置 → 应用 → 安装的应用 → Windows Terminal → 高级选项」里的「修复 / 重置」处理，不要用第三方卸载工具。
