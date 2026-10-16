# GenOffice（AI Office 套件）

> Genspark 出品的开源 AI Office 套件（[github.com/genspark-ai/genoffice](https://github.com/genspark-ai/genoffice)，2026-08 发布，号称"全球首个全功能开源 AI Office"）。**Word / Excel / PowerPoint / PDF** 四种格式直接编辑，AI（Genspark Super Agent）原生集成——它解决的核心痛点：AI 生成内容的**排版格式正确**，能直接存回 `.docx` / `.xlsx` / `.pptx`，而不是粘贴后一团糟。免费、开源、无广告。

## 安装

（截至 2026-10，最新 v0.11.829）

⚠️ **winget 没有收录此包**，安装渠道只有 GitHub Releases（Electron + NSIS 安装器，**用户级、免管理员**）：

```powershell
# 一键：查最新版 → 下载 → 静默安装
$v = (Invoke-RestMethod 'https://api.github.com/repos/genspark-ai/genoffice/releases/latest').tag_name
Invoke-WebRequest "https://github.com/genspark-ai/genoffice/releases/download/$v/GenOfficeSetup-$v-x64.exe" -OutFile "$env:TEMP\GenOfficeSetup.exe"
Start-Process "$env:TEMP\GenOfficeSetup.exe" -ArgumentList '/S' -Wait

# 或手动：https://github.com/genspark-ai/genoffice/releases 下载 GenOfficeSetup-<版本>-x64.exe 双击安装
```

仅支持 Windows x64 与 macOS（arm64 版同页下载）。

## 验证

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
  Where-Object DisplayName -like '*GenOffice*' | Select-Object DisplayName, DisplayVersion
```

预期输出（节选）：

```text
DisplayName     : GenOffice 0.11.829
DisplayVersion  : 0.11.829
```

安装目录：`%LOCALAPPDATA%\Programs\GenOffice`（开始菜单搜 GenOffice 启动）。

## 配置

首次启动登录 Genspark 账号即可；四种文档类型各是一个独立界面，AI 能力（Super Agent）在工具栏唤出。无本地必配项。

## 常见坑

- ⚠️ winget 查无此包（`winget search genoffice` 为空），别浪费时间找渠道——直接走 GitHub Releases
- 升级：应用内检查更新（Electron 自带更新）优先；或重跑上面的安装命令覆盖安装
- 卸载：Windows 设置 → 应用 → GenOffice；或用注册表条目里的 UninstallString
- 与 Microsoft 365 / WPS 共存无冲突，文件格式互认（就是普通 .docx/.xlsx/.pptx）
