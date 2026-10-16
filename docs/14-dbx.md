# DBX（数据库客户端）

> 约 15MB 的轻量跨平台数据库客户端（t8y2/dbx），一个窗口直连 MySQL / PostgreSQL / SQLite / Redis / MongoDB / DuckDB / ClickHouse / SQL Server 等。AI 开发常在本地落库（SQLite / DuckDB 存智能体记忆、Redis 做缓存），装一个不占资源的 GUI 客户端随查随看，比每次写脚本省事。

## 安装

（截至 2026-10，最新 0.6.45）

```powershell
# 方式 A（推荐）：winget
winget install --id t8y2.DBX -e

# 方式 B：GitHub Releases 手动下载
# https://github.com/t8y2/dbx/releases
```

推荐方式 A：包体小、更新勤，`winget upgrade` 一条命令跟进，且与其他工具统一用 winget 维护，不必单独记官网。

## 验证

```powershell
winget list --id t8y2.DBX -e
```

预期输出（节选，版本随源更新）：

```text
DBX  t8y2.DBX  0.6.45  winget
```

（GUI 程序无命令行入口，以 winget 登记信息为准；也可直接从开始菜单启动确认能打开。）

## 配置

无全局必配项。首次启动后新建一个连接（选数据库类型 → 填 host / port / 账号密码）即可用；连接列表由应用保存在本机，按需增删。

## 常见坑

- ⚠️ winget 源版本落后于 GitHub Releases：追新直接去 releases 页下载覆盖安装即可，不影响已有连接配置
- 升级：`winget upgrade t8y2.DBX`
- 卸载：`winget uninstall t8y2.DBX`
