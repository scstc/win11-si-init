# Node.js

> JavaScript 运行时，大量 AI CLI 工具的底座：Codex CLI 可经 `npm install -g @openai/codex` 安装（要求 Node 22+），各类 MCP 服务器与 Agent 脚本也常以 npm 包分发。没有它，一半的 AI 工具链装不起来。

## 安装

截至 2026-10 的渠道与包选择：

```powershell
# 推荐：winget 装 LTS
winget install --id OpenJS.NodeJS.LTS -e
```

- **winget LTS 包（推荐）**：`OpenJS.NodeJS.LTS`。当前 Active LTS 为 24.x（源里 24.20.0）。Node 26 将于 2026-10-28 转为新的 Active LTS，届时装同一个 ID 得到的就是 26.x——都属于官方 LTS 线，不必追着换。
- **winget Current 包**：`OpenJS.NodeJS`（26.x 线）。只在工具明确要求 Node 新特性时选它。
- **官网安装包**：<https://nodejs.org> 手动下载 .msi，与 winget 等价，但升级要自己管。

**LTS vs Current 怎么选**：单纯跑 AI CLI 工具（Codex、各类 npm 全局工具），LTS 直装足够，稳定且兼容性最好；Current 只在确需新特性时再上。

**从 LTS 换到 Current**：winget 里这是两个不同的包 ID，互不感知——直接装新的不卸旧的，会双版本并存、PATH 混乱。必须先卸后装：

```powershell
winget uninstall --id OpenJS.NodeJS.LTS -e
winget install --id OpenJS.NodeJS -e
```

安装完**重开终端**再验证。

## 验证

```powershell
node -v
npm -v
```

预期输出（截至 2026-10，以实际为准）：装 LTS 包得 `v24.20.0`；装 Current 包得 `v26.8.1`。npm 随 Node 附带（26.8.1 实测为 11.19.0）。

## 配置

直装场景基本零配置。需要多版本共存时，**不要**叠装第二个 Node 安装包，改用版本管理器 **fnm**（当前社区最活跃的选型）：

```powershell
winget install -e --id Schniz.fnm
```

然后在 `$PROFILE` 末尾追加一行：

```powershell
fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
```

之后进入带 `.nvmrc` / `.node-version` 的项目目录会自动切换 Node 版本。

## 常见坑

⚠️ **Windows PowerShell 5.1 里 `npm` 被执行策略拦截**：Node 自带的是 `npm.ps1` 脚本，老的 Windows PowerShell 5.1 默认 Restricted 策略禁止运行任何 .ps1，报"无法加载文件 npm.ps1 …… 在此系统上禁止运行脚本"。三种解法任选其一：

- 用 `npm.cmd` 代替 `npm`；
- 改用 PowerShell 7（`pwsh`），无此问题；
- 放开当前用户执行策略：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

⚠️ **fnm 与直装 Node 混装**：两者都靠 PATH 抢 `node` 命令，混装后版本忽高忽低、极难排查。要迁移到 fnm，先卸干净直装版（`winget uninstall --id OpenJS.NodeJS.LTS -e`，Current 包则卸 `OpenJS.NodeJS`），再装 fnm。

⚠️ **LTS 与 Current 是两个 winget ID**：`winget upgrade --all` 不会帮你完成"换线"，LTS → Current 必须手动卸旧装新（见上文安装节）。

**升级**：

```powershell
winget upgrade          # 看有哪些更新
winget upgrade --all    # 全部升级（含 Node）
```

**卸载**：

```powershell
winget uninstall --id OpenJS.NodeJS.LTS -e   # Current 包把 ID 换成 OpenJS.NodeJS
```
