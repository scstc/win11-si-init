# win11-si-init

> 全新 Windows 11 → 30 分钟，搭好一台能跑 Claude Code / Codex 的 AI 开发工作站。SI = Super Intelligence。

本手册由一份**真实的全新 Win11 装机记录**改写而来。安装命令和版本随工具更新，每篇按**安装 → 验证 → 配置 → 常见坑**编排。

适用对象：拿到一台全新 Win11（或刚重装系统）、需要跑 AI 编程工具链的开发者。不需要提前装任何东西——Win11 自带 winget 和 Windows PowerShell，从零开始即可。

文中 `<你的GitHub用户名>`、`<你的邮箱>`、`<你的GitLab地址>` 等尖括号内容是占位符，替换成你自己的值再执行。

## 读完你能得到什么

一台具备以下完整工具链的工作站。版本以 2026-10 的装机记录和各行复核日期为参考，安装时以各渠道实际发布为准。

| 层 | 组件 | 版本 | 渠道 | 文档 |
|---|---|---|---|---|
| 终端底座 | PowerShell 7 | 7.6.7（7.6 LTS） | GitHub MSI | [01-powershell.md](docs/01-powershell.md) |
| 终端底座 | Windows Terminal | 1.25 | winget（预装升级） | [02-windows-terminal.md](docs/02-windows-terminal.md) |
| 终端底座 | Oh My Posh + Nerd Font | 31.8.0 / CaskaydiaCove NF | winget | [05-oh-my-posh.md](docs/05-oh-my-posh.md) |
| 终端底座 | Coreutils for Windows（微软官方） | 2026.9.3（uutils 0.11.0） | winget | [16-coreutils.md](docs/16-coreutils.md) |
| 语言与工具链 | Git for Windows | 2.56.1.windows.2（2026-12-12） | 官方版本 + WinGet | [03-git.md](docs/03-git.md) |
| 语言与工具链 | Node.js | 24.20.0 LTS（脚本默认）/ 26.8.1 Current（自选） | winget | [04-nodejs.md](docs/04-nodejs.md) |
| 语言与工具链 | VS Code | 1.141.2 | winget | [11-vscode.md](docs/11-vscode.md) |
| 语言与工具链 | jq（statusLine 依赖） | 1.8.2 | winget | [18-jq-statusline.md](docs/18-jq-statusline.md) |
| 语言与工具链 | WSL 3.x | 3.0.3 | `wsl --install --web-download` | [12-wsl.md](docs/12-wsl.md) |
| AI 工具 | Claude Code | 2.1.301 | 官方 `irm` 脚本 | [08-claude-code.md](docs/08-claude-code.md) |
| AI 工具 | Codex CLI | 0.163.0 | 官方 `irm` 脚本 | [09-codex.md](docs/09-codex.md) |
| AI 工具 | Magpie | 0.1.6274（2026-12-12） | 官方 Windows 下载 | [10-magpie.md](docs/10-magpie.md) |
| 账号与协作 | SSH 密钥（ed25519） | — | `ssh-keygen` | [06-ssh-github.md](docs/06-ssh-github.md) |
| 账号与协作 | GitHub CLI | 2.107.0（2026-12-12） | GitHub Releases MSI | [07-github-cli.md](docs/07-github-cli.md) |
| 账号与协作 | GitLab CLI（glab） | 1.138.0（2026-12-12） | 官方版本 + WinGet | [13-gitlab-cli.md](docs/13-gitlab-cli.md) |
| 可选 | Orca（ADE 智能体开发环境） | 1.4.306（2026-12-12） | GitHub Releases | [15-orca.md](docs/15-orca.md) |
| 可选 | DBX（数据库客户端） | 0.6.45 | winget | [14-dbx.md](docs/14-dbx.md) |
| 可选 | GenOffice（AI Office 套件） | 0.11.829 | GitHub Releases | [17-genoffice.md](docs/17-genoffice.md) |
| 可选 | Obsidian（Markdown 知识库） | 1.14.4 | winget | [19-obsidian.md](docs/19-obsidian.md) |
| 可选 | PowerToys（微软效率工具箱） | 0.101.2362.0 | winget | [20-powertoys.md](docs/20-powertoys.md) |

## 快速开始

前置一步（仅全新机器需要）：先装 PowerShell 7 本体，装完重开终端，以下命令都在 PowerShell 7 里执行——

```powershell
winget install --id Microsoft.PowerShell -e --installer-type wix   # 必须带 wix，原因见 docs/01
```

然后在仓库根目录依次跑三条命令：

```powershell
# ① 基础层（免管理员）：Terminal 升级 / Oh My Posh + 字体 / VS Code + AI 扩展 / Claude Code / Codex
pwsh -ExecutionPolicy Bypass -File .\scripts\install-basic.ps1

# ② 系统层（管理员窗口）：Git / Node.js / gh / glab / WSL 3.x（含 WSL，装完需重启电脑一次）
pwsh -ExecutionPolicy Bypass -File .\scripts\install-admin.ps1

# ③ 重启并重开终端后：装提示符模板（Oh My Posh + 历史预测；-Force 覆盖仅适合全新机器，已有 $PROFILE 的手动合并）
pwsh -Command "Copy-Item .\scripts\profile.template.ps1 $PROFILE -Force"
```

注意事项：

- ① 必须在**纯 PowerShell 窗口**里跑，别从 Git Bash 发起——Codex 官方安装器会被 MSYS 的 tar 污染 PATH 而失败（详见 [09-codex.md](docs/09-codex.md)）。
- ② 安装 Git、`gh` 和 `glab` 时会查询官方最新稳定版。Git 和 `glab` 使用 WinGet 安装对应版本，`gh` 直接使用官方 MSI。WinGet 尚未同步时，脚本会给出官方安装包入口。
- 已有 Node 环境的机器，也可以跑 `node .\cli.mjs`（或发布后 `npx win11-si-init`）进入交互菜单，效果等同上面三条命令。

不想克隆仓库？**零依赖一行命令**（从本仓库直拉脚本，连 Node 都不需要）：

```powershell
irm https://raw.githubusercontent.com/scstc/win11-si-init/main/scripts/install-basic.ps1 | iex
```

## 配套技能：更新巡检（Claude Code 用户）

装好工具链后，版本会持续更新。配套的 Claude Code 技能 `win11-si-init`（与仓库同名）可以**随时一句话巡检全书 16 个工具**的本机/最新版本，征求你的决定后：同意→直接升级；拒绝→给手动命令；还支持**本次忽略 / 忽略此版本 / 永久忽略**（落盘 `ignored.json`，出新版自动重新提醒）。

```powershell
# 安装技能（克隆后复制一个目录的事）
git clone https://github.com/scstc/win11-si-init $env:TEMP\win11-si-init
Copy-Item -Recurse $env:TEMP\win11-si-init\skills\win11-si-init "$env:USERPROFILE\.claude\skills\"
```

装完在任意目录对 Claude Code 说「**检查更新**」即可触发。还可以更进一步：把 `-Quiet` 巡检挂到 `SessionStart` 钩子，**每次进入 Claude Code 自动检查**——有更新才提示一条、全部最新时完全静默（配置片段见 [skills/win11-si-init/SKILL.md](skills/win11-si-init/SKILL.md)）。

脚本与各篇文档的「安装」小节一一对应：只想装好，跑脚本即可；想知其所以然（以及坑在哪），按 `docs/` 顺序读。全书踩坑另有速查表：[troubleshooting.md](troubleshooting.md)（症状 / 根因 / 解法各一行）。

## docs/ 目录导航

| 文档 | 一句话简介 |
|---|---|
| [01-powershell.md](docs/01-powershell.md) | PowerShell 7：一切命令的家，先装它，且必须避开 winget 默认装商店沙箱版的陷阱 |
| [02-windows-terminal.md](docs/02-windows-terminal.md) | Windows Terminal：多标签终端，AI 代理一个标签、日志一个标签的基本工位 |
| [03-git.md](docs/03-git.md) | Git：版本控制本体，装上它 Claude Code 的 Bash 工具才可用 |
| [04-nodejs.md](docs/04-nodejs.md) | Node.js：多数 AI CLI 的运行时，LTS 直装足够，多版本共存才考虑 fnm |
| [05-oh-my-posh.md](docs/05-oh-my-posh.md) | Oh My Posh + Nerd Font：提示符显示 git 分支与状态，图标不再是方块 |
| [06-ssh-github.md](docs/06-ssh-github.md) | SSH 密钥：ed25519 生成、ssh-agent 服务自启、私钥永不进仓库 |
| [07-github-cli.md](docs/07-github-cli.md) | GitHub CLI：设备码登录、noreply 邮箱防隐私泄露、公钥免网页上传 |
| [08-claude-code.md](docs/08-claude-code.md) | Claude Code：官方一行命令装 native 版，自动更新，别混装 winget 版 |
| [09-codex.md](docs/09-codex.md) | Codex CLI：OpenAI 的编程代理，官方安装器有 Git Bash 环境大坑 |
| [10-magpie.md](docs/10-magpie.md) | Magpie：给 Claude Code 和 Codex 切换模型，附 BoCloud 插件安装步骤 |
| [11-vscode.md](docs/11-vscode.md) | VS Code：默认终端指向 pwsh，挂 Claude Code / Copilot 扩展与设置同步 |
| [12-wsl.md](docs/12-wsl.md) | WSL 3.x：不要用 winget 装（源里是 2.x 旧版），直装 3.x 自带 wslc 容器指令 |
| [13-gitlab-cli.md](docs/13-gitlab-cli.md) | GitLab CLI：对接自建 GitLab 实例，PAT 登录与 http 协议坑的修法 |
| [14-dbx.md](docs/14-dbx.md) | DBX：15MB 轻量数据库客户端，MySQL 到 ClickHouse 一个不落 |
| [15-orca.md](docs/15-orca.md) | Orca：ADE 智能体开发环境，把 Claude Code / Codex 等多智能体并行编排的「舰队指挥台」 |
| [16-coreutils.md](docs/16-coreutils.md) | Coreutils for Windows：微软官方 79 个 Unix 命令，pwsh 里裸敲 ls/cat + la 别名 |
| [17-genoffice.md](docs/17-genoffice.md) | GenOffice：Genspark 开源 AI Office，Word/Excel/PPT/PDF + Super Agent，排版不翻车 |
| [18-jq-statusline.md](docs/18-jq-statusline.md) | jq + Claude Code 两行状态栏：✳模型·版本·目录·(分支)·增删行 / 🧠上下文进度条·轮数·时长·时钟 |
| [19-obsidian.md](docs/19-obsidian.md) | Obsidian：本地优先 Markdown 双链知识库，笔记是纯 .md 零锁定 |
| [20-powertoys.md](docs/20-powertoys.md) | PowerToys：微软效率全家桶——Alt+Space 启动器、FancyZones 分区、批量重命名、OCR |

## License 与贡献

- 本仓库以 **MIT** 授权（见 [LICENSE](LICENSE)），可自由使用与修改，保留版权声明即可。
- 欢迎提 Issue / PR：版本号过期、命令失效、新踩的坑都是有效贡献。更新版本号时请注明查询日期（如「截至 2026-10」），方便后来者判断时效；新坑先查 [troubleshooting.md](troubleshooting.md) 避免重复收录。
- 贡献红线：**不要**在 Issue、PR 或文档中提交任何真实 IP、内网地址、账号名、邮箱或 token 样值，一律用 `<占位符>` 代替。
