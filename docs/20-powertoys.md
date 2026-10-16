# PowerToys（微软效率工具箱）

> 微软官方开源的 Windows 高级用户工具箱（github.com/microsoft/PowerToys，MIT）。一个托盘程序集齐：窗口分区管理、快速启动器、批量重命名、键位重映射、取色器、窗口置顶、屏幕 OCR……装完立刻提升日常操作效率，是「Windows 装机后第一件事」级别的工具。

## 安装

（截至 2026-10，winget 源 0.101.x）

```powershell
# 方式 A（推荐）：winget，机器级安装，需要管理员/UAC
winget install --id Microsoft.PowerToys -e

# 方式 B：GitHub Releases 下载 x64 安装器
# https://github.com/microsoft/PowerToys/releases
```

## 验证

```powershell
Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
  Where-Object DisplayName -like '*PowerToys*' | Select-Object DisplayName, DisplayVersion
```

预期输出（节选）：

```text
DisplayName     : PowerToys (Preview)
DisplayVersion  : 0.101.2362.0
```

开始菜单启动 PowerToys 后托盘常驻，默认开机自启。

## 配置

零配置即可用，最值得先记住的快捷方式：

| 快捷方式 | 功能 |
|---|---|
| **Alt+Space** | PowerToys Run：应用/文件/网页/计算器/单元换算一把抓 |
| 按住 **Shift 拖窗口** | FancyZones：把窗口吸进预定义分区 |
| **Win+Ctrl+T** | Always On Top：当前窗口置顶 |
| **Win+Shift+C** | Color Picker：屏幕取色（自动进剪贴板） |
| **Win+Shift+T** | Text Extractor：屏幕区域 OCR 提取文字 |

按需开关：设置界面里每个模块都可单独启用/禁用/改快捷键。

## 常见坑

- winget 源里部分版本显示为 "Preview" 渠道命名——属正常（PowerToys 迭代快，版本号带 .0 尾缀），功能完整
- 首次启动若没生效，重启一次资源管理器或注销重登（快捷键注册偶尔迟到）
- 与 Oh My Posh / coreutils 无冲突；Keyboard Manager 改键后注意别和终端快捷键撞车
- 升级：`winget upgrade Microsoft.PowerToys`；卸载：`winget uninstall Microsoft.PowerToys`
