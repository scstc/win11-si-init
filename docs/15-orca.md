# Orca（AI 浏览器）

> Stably 出品的 AI 浏览器 / 智能体（GitHub: stablyai/orca），把「浏览网页」变成可交给智能体执行的操作。AI 开发者用它让智能体实际操作网页（打开、抓取、填表单），比纯 API 调用更接近真实用户行为，适合调试 web 类工具与提示词。

## 安装

（截至 2026-10，最新 1.4.224）

```powershell
# 方式 A（推荐）：winget
winget install --id StablyAI.Orca -e

# 方式 B：GitHub Releases 手动下载
# https://github.com/stablyai/orca/releases
```

推荐方式 A：浏览器类应用迭代快，走 winget 渠道可与其他工具一起 `winget upgrade` 统一升级，不必定期盯官网。

## 验证

```powershell
winget list --id StablyAI.Orca -e
```

预期输出（节选，版本随源更新）：

```text
Orca  StablyAI.Orca  1.4.224  winget
```

（也可从开始菜单启动确认能打开。）

## 配置

无本地必配项。首次启动按应用内引导完成账号 / 服务设置即可；智能体与浏览器行为的选项在应用内按需调整，默认值可直接用。

## 常见坑

- ⚠️ winget 源版本落后于 GitHub Releases：追新去 releases 页手动下载安装
- 升级：`winget upgrade StablyAI.Orca`
- 卸载：`winget uninstall StablyAI.Orca`
