# Obsidian（Markdown 知识库）

> 本地优先的 Markdown 双链笔记与知识库。核心理念：**笔记就是文件夹里的纯 `.md` 文件**——没有格式锁定、随时可用任何编辑器打开；Obsidian 在其上提供双链 `[[ ]]`、反向链接、关系图谱和上千插件。适合个人知识管理（PKM）、项目文档、日志。

## 安装

（截至 2026-10，最新 1.14.4）

```powershell
# 方式 A（推荐）：winget，用户级安装，免管理员
winget install --id Obsidian.Obsidian -e

# 方式 B：官网下载安装器
# https://obsidian.md/download
```

## 验证

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
  Where-Object DisplayName -like '*Obsidian*' | Select-Object DisplayName, DisplayVersion
```

预期输出（节选）：

```text
DisplayName     : Obsidian
DisplayVersion  : 1.14.4
```

## 配置

- **首次启动**：创建或打开一个 vault——vault 就是一个普通文件夹。建议放在**同步盘之外**的本地目录（同步盘 + Obsidian 索引库同改容易冲突）
- 界面自带简体中文（Settings → General → Language）
- 必装基础插件（核心插件里开启即可）：Daily Notes、Templates、Backlinks；进阶看社区插件市场

**同步方案**（三选一）：

| 方案 | 费用 | 适合 |
|---|---|---|
| 官方 Obsidian Sync | 付费 | 省心，端到端加密 |
| **git 仓库当 vault** | 免费 | 技术流首选：版本历史白送，和 GitHub 打通 |
| Syncthing 点对点 | 免费 | 多设备不进云 |

## 常见坑

- ⚠️ **不要把 vault 直接放 OneDrive 根目录再开实时同步**：Obsidian 的索引文件（`.obsidian/`）频繁写入，和同步盘容易互相触发冲突；要放同步盘就关掉对该目录的 Always keep on this device
- 笔记本体是纯 Markdown，就算卸载 Obsidian，笔记一个字不丢
- 升级：应用内自动更新，或 `winget upgrade Obsidian.Obsidian`
- 卸载：`winget uninstall Obsidian.Obsidian`（vault 数据不会被动）
