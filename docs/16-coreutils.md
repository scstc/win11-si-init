# Coreutils for Windows（微软官方）

> 微软在 Build 2026 发布、官方维护的 Unix 核心工具集（[github.com/microsoft/coreutils](https://github.com/microsoft/coreutils)，MIT）。基于 **uutils**——GNU coreutils 的 Rust 重写（Ubuntu 25.10+ 已默认采用）。装完之后，你在 PowerShell / cmd 里就能原生使用 Linux/macOS/WSL 同款的命令与管道：`ls`、`cat`、`cp`、`grep`、`find`、`sort`、`tee`、`xargs`、`sha256sum` 等约 79 个。

## 安装

（截至 2026-10，最新 2026.9.3）

```powershell
# 方式 A（推荐）：winget
winget install --id Microsoft.Coreutils -e

# 方式 B：GitHub Releases 下载 Inno 安装器（coreutils-<版本>-x64.exe）双击安装
# https://github.com/microsoft/coreutils/releases
```

两种方式都是机器级安装（装到 `C:\Program Files\coreutils\`），需要管理员权限/UAC。

## 验证

```powershell
ls --version
```

预期输出（节选）：

```text
ls (uutils coreutils) 0.11.0
```

## 配置

**基本零配置**，两件事都是安装器自动做的：

1. `C:\Program Files\coreutils\bin\` 自动加入 PATH（cmd / 任意 shell 可用）
2. 自动在你的 PowerShell `$PROFILE` 追加一段 `DO NOT MODIFY -- coreutils` 集成块，作用：
   - 在 pwsh 里**裸敲 `ls` / `cat` / `grep` 等**即路由到 coreutils，并修正引号与通配符的传递（PowerShell 原生命令解析会弄丢裸 `*`，该块解决了这个）
   - 注入 `la` 别名 = `ls --color=auto -AFhl`

该集成块对"未安装 coreutils 的机器"自动失效（比如 $PROFILE 随 OneDrive 同步到别的电脑），可以放心保留。

## 三套命令体系如何分工（Git Bash / PowerShell / Coreutils）

装完 Coreutils 后，Windows 上并存三套命令体系。**不需要任何配置，天然分层、互不冲突**（前提：装了 Git for Windows，Claude Code 默认 shell 即 Git Bash）：

| 场景 | 实际使用的体系 | 原因 |
|---|---|---|
| Claude Code / 脚本跑 Unix 命令（ls/grep/cat…） | Git Bash 自带 GNU 工具 | MSYS 目录在 PATH 中永远优先，Coreutils 被遮蔽 |
| Windows 专属操作（winget/注册表/服务/提权/WSL） | 显式调用 pwsh / powershell.exe | 这些只有 PowerShell 能干 |
| 用户在 pwsh 里**交互**敲 `ls`、`la` | Microsoft Coreutils（$PROFILE 集成） | 安装器注入的 ReadLine 重写只对键盘输入生效 |
| pwsh `-Command` 脚本态里的 `ls` | Get-ChildItem 别名 | ReadLine 钩子对脚本态无效——脚本勿依赖 coreutils |
| 原生 cmd 里敲 `ls` | coreutils 的 ls.exe | `coreutils\bin` 在 PATH |

两条原则：

1. **避免在传统 cmd.exe 里执行命令**（`cmd /c`）——转义规则怪、UTF-8 编码坑、错误码不标准；Windows 侧一律用 PowerShell
2. **脚本不依赖交互层**——coreutils 的 $PROFILE 集成是给人用的；脚本/CI 里要么用 Git Bash，要么显式全路径调用

## 常见坑

- ⚠️ **目录显示约 700MB 并不是真占这么多**：每个命令都是同一二进制的硬链接，实际磁盘占用 ≈ 单个二进制。微软自己在安装目录放了个 `_why_is_this_700MB_.txt`，内容只有一句："Because they're all hardlinks."
- 与 Git Bash 自带的 GNU 工具、WSL 发行版**共存无冲突**（各走各的 PATH 层级；pwsh 里优先走 $PROFILE 集成）
- ⚠️ 它是 uutils（Rust）实现，不是 GNU C 版：极个别冷门参数行为可能与 GNU 有差异，日常用法无感
- 升级：`winget upgrade Microsoft.Coreutils`
- 卸载：`winget uninstall Microsoft.Coreutils`；$PROFILE 里的 coreutils 集成块需手动删除（留着也无害）
