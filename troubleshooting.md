# 常见坑速查（Troubleshooting）

> 《win11-si-init》全书踩坑集中汇总，每条三行：症状 / 根因 / 解法。版本与路径截至 2026-10。先按症状定位，再顺根因理解，最后照解法执行；解法里的命令均可直接复制。

## 安装渠道与版本

### PowerShell 7 无法配置入站远程会话或机器级执行策略
- 症状：配置入站 WSMan 或执行 `Set-ExecutionPolicy -Scope LocalMachine` 时失败。
- 根因：MSIX 按当前用户安装，限制写入 `$PSHOME`。[微软安装说明](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows#limitations-of-a-msix-based-installation)
- 解法：需要这些功能时使用 [PowerShell 7.6 LTS 的 MSI](docs/01-powershell.md#安装)。

### winget 装到的版本偏旧
- 症状：winget 装出的版本低于官方最新（例如 2026-12-12 的 GitHub CLI 为 `2.106.1` 对 `2.107.0`，Orca 为 `1.4.305` 对 `1.4.306`）。
- 根因：winget 源索引比上游发布慢一拍，滞后一两个补丁版属正常
- 解法：可接受就继续用 winget；追新去 GitHub Releases 或官方安装脚本

### Claude Code 双渠道冲突
- 症状：winget 装的 Claude Code 不会自动更新，还可能与已有安装互相干扰
- 根因：官方 native 安装自带后台自动更新，winget 版没有该机制且源里版本更旧
- 解法：只用官方脚本 `irm https://claude.ai/install.ps1 | iex` 安装，不要再 `winget install Anthropic.ClaudeCode`

### WSL 装出来不是 3.x
- 症状：装完没有 3.x 特性（如 `wslc` 容器指令）
- 根因：winget 源里是旧版 2.x
- 解法：`wsl --install --web-download` 直装、`wsl --update --web-download` 升级，均从 GitHub 拉 3.x

### Windows Terminal 手动装的版本不更新
- 症状：从 GitHub 手动装 `.msixbundle` 的 Terminal 一直停在旧版
- 根因：该渠道没有自动更新机制
- 解法：改走 winget / 商店渠道，`winget upgrade --id Microsoft.WindowsTerminal -e`

## 终端与 Shell

### npm 在 Windows PowerShell 5.1 里被执行策略拦截
- 症状：老的 Windows PowerShell 5.1 里敲 `npm` 报「在此系统上禁止运行脚本」
- 根因：Node 26 自带 `npm.ps1`，5.1 默认 Restricted 执行策略拦截 .ps1 脚本
- 解法：改用 pwsh 7，或敲 `npm.cmd`

### $PROFILE 被执行策略拦截
- 症状：写在 `$PROFILE` 里的 Oh My Posh 初始化不生效、启动报错
- 根因：CurrentUser 执行策略为 Restricted
- 解法：`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

### Oh My Posh 图标显示成方块
- 症状：提示符上的图标全是方框
- 根因：终端字体不是 Nerd Font
- 解法：`oh-my-posh font install CascadiaCode` 装字体，再在 Windows Terminal 设置里把字体面选为 `CaskaydiaCove Nerd Font`（直接改 settings.json 的 `defaults.font.face` 亦可）

### Codex 安装器报包布局错误（MSYS tar 大坑）
- 症状：安装 Codex CLI 报 "Downloaded Codex package archive did not contain the expected package layout"
- 根因：从 Git Bash 启动的 PowerShell 里 PATH 含 MSYS 的 `/usr/bin/tar`，安装脚本调到它解压失败
- 解法：在纯 PowerShell 窗口里跑安装命令；或先重置 PATH 再执行：`$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')`，然后 `irm https://chatgpt.com/codex/install.ps1 | iex`

### Codex 安装器下载慢或失败
- 症状：官方一行安装命令卡在下载阶段
- 根因：默认下载源网络不佳
- 解法：先 `$env:CODEX_INSTALLER_USE_RELEASES_OPENAI_COM='false'` 强制走 GitHub 源，再执行安装命令

## Node.js

### fnm 与直装 Node 混装
- 症状：`node -v` 版本忽高忽低、路径混乱
- 根因：fnm 与系统直装的 Node 同时存在于 PATH
- 解法：二选一；单纯跑 AI CLI 工具，LTS 直装足够

## WSL

### 报 0x80370102（虚拟机无法启动）
- 症状：启动 WSL 发行版报错 `0x80370102`
- 根因：BIOS 未开启硬件虚拟化
- 解法：进 BIOS 开启 Intel VT-x / AMD-V；装前可用 `(Get-CimInstance Win32_ComputerSystem).HypervisorPresent` 预检（True 为可用）

### WSL 装完不生效
- 症状：`wsl --version` 异常或发行版起不来
- 根因：安装启用的 `VirtualMachinePlatform` 需要重启才能生效
- 解法：重启电脑

### .wslconfig 改了没变化
- 症状：内存 / CPU 限制不生效
- 根因：WSL 未完全停止，配置没有被重新读取
- 解法：`wsl --shutdown` 后等约 8 秒再启动 WSL

### WSL 里项目 IO 极慢
- 症状：编译、git 操作明显慢于原生 Linux
- 根因：项目放在 `/mnt/c`（Windows 盘挂载点），跨系统 IO 开销大
- 解法：项目移到 Linux 文件系统 `~/`，Windows 侧经 `\\wsl$\<发行版>\home\<用户>\` 访问

## Git 与凭据

### glab 对 http 实例报 HTTPS 错误
- 症状：`glab auth login` 成功，但后续命令报 "server gave HTTP response to HTTPS client"
- 根因：glab 对该主机默认走 https，而自建实例是 http
- 解法：编辑 `%LOCALAPPDATA%\glab-cli\config.yml`，在 hosts 条目里补 `api_protocol: http`、`api_host: <你的GitLab地址>`、`git_protocol: http`，需要的话把顶层 `host:` 也指向该实例

### gh ssh-key add 权限不足
- 症状：`gh ssh-key add` 报权限 / 403 类错误
- 根因：当前 OAuth 授权缺少 `admin:public_key` scope
- 解法：`gh auth refresh -h github.com --scopes admin:public_key` 补授权后再执行 add

### Claude Code 找不到 bash.exe
- 症状：装了 Git，但 Claude Code 的 Bash / Monitor 工具不可用
- 根因：bash.exe 不在 Claude Code 探测的路径里
- 解法：`~/.claude/settings.json` 加 `{"env": {"CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"}}`

### 提交暴露真实邮箱（GitHub）
- 症状：公开仓库提交记录里出现真实邮箱
- 根因：git 全局配置的是真实邮箱
- 解法：改用 noreply 邮箱 `git config --global user.email "<ID>+<用户名>@users.noreply.github.com"`（`<ID>` 用 `gh api user --jq .id` 查）；公司 / 自建仓库身份进仓库单独 `git config user.email`，或用 `includeIf` 按目录切换

### SSH 私钥泄漏风险
- 症状：——（预防项，无显性症状）
- 根因：私钥一旦提交进仓库或同步到云端即视为泄漏
- 解法：私钥永不进任何仓库 / 云端；`~/.ssh` 目录权限保持仅当前用户可读
