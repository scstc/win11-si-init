# SSH 密钥与 GitHub 免密一条龙

> 在本机生成一对 ed25519 SSH 密钥，用 GitHub CLI 的设备码流程登录并上传公钥，最后 `ssh -T` 验证连通。打通之后，对 `git@github.com` 的克隆与推送全程免密——这是每天和 GitHub 仓库打交道的 AI 开发者的第一块基础设施。

## 安装

本篇不单独安装新软件，依赖两样东西：

- **OpenSSH 客户端**：Win11 自带（`ssh-keygen` / `ssh` 开箱即用），无需安装。
- **GitHub CLI（gh）**：设备码登录和上传公钥都靠它。

```powershell
# 推荐渠道：winget（机器级安装，需管理员；截至 2026-10 源里 2.102.0）
winget install --id GitHub.cli -e
```

备选：GitHub Releases 手动下 MSI（`https://github.com/cli/cli/releases`），详见 [07-github-cli.md](07-github-cli.md)。

### 第 1 步：生成密钥

```powershell
ssh-keygen -t ed25519 -C "<你的邮箱>" -f $HOME\.ssh\id_ed25519
```

- 交互询问口令（passphrase）时直接回车 = 无口令。个人开发机常见取舍；更稳妥的做法是设口令，配合 ssh-agent 免去反复输入。
- 生成两个文件：
  - 私钥 `~/.ssh/id_ed25519` —— 永远不离开本机
  - 公钥 `~/.ssh/id_ed25519.pub` —— 待会上传给 GitHub

### 第 2 步（建议）：启用 ssh-agent 服务

管理员 PowerShell：

```powershell
Set-Service ssh-agent -StartupType Automatic
Start-Service ssh-agent
```

无口令密钥暂时用不到它；以后添加带口令的密钥时，`ssh-add` 一次即可全程免输。

### 第 3 步：gh 设备码登录

```powershell
gh auth login --hostname github.com --git-protocol ssh --web --skip-ssh-key
```

- 终端显示一次性代码 → 浏览器打开 `https://github.com/login/device` → 输入代码 → 点 Authorize。
- `--git-protocol ssh`：让 gh 后续的 clone / push 都走 SSH 而不是 https。
- `--skip-ssh-key`：跳过交互式传钥提示，下一步用命令行传，更可控。

### 第 4 步：上传公钥

```powershell
gh ssh-key add ~/.ssh/id_ed25519.pub --title "win11-si-init"
```

标题随意，写清机器/用途即可。若报缺少 `admin:public_key` 权限，见常见坑第 1 条。

## 验证

```powershell
ssh -T git@github.com
```

首次连接会询问是否信任 GitHub 的 host key，输 `yes`。预期输出：

```text
Hi <你的GitHub用户名>! You've successfully authenticated, but GitHub does not provide shell access.
```

看到 `Hi <你的GitHub用户名>!` 即打通。"does not provide shell access" 是正常提示，不是失败。

## 配置

最小配置就是 git 身份三行。用 GitHub 的 noreply 邮箱，避免在公开提交里暴露真实邮箱；`<ID>` 是账号数字 ID，用 `gh api user --jq .id` 查：

```powershell
gh api user --jq .id
git config --global user.name  "<你的GitHub用户名>"
git config --global user.email "<ID>+<你的GitHub用户名>@users.noreply.github.com"
git config --global init.defaultBranch main
```

## 常见坑

⚠️ **`gh ssh-key add` 报权限错（实测踩过）**：`gh auth login` 默认授权的 scope 不含 `admin:public_key`，传钥会被拒。补一次授权（会再走一遍设备码流程），然后重新上传：

```powershell
gh auth refresh -h github.com -s admin:public_key
gh ssh-key add ~/.ssh/id_ed25519.pub --title "win11-si-init"
```

⚠️ **私钥安全**：私钥不要提交到任何仓库 / 云端 / 聊天记录；`~/.ssh` 目录保持仅当前用户可读。怀疑泄露或换机器时：GitHub 网页 Settings → SSH keys 删除旧钥（或用 `gh ssh-key delete`），再生成新密钥对并重新上传。

⚠️ **`ssh -T` 的退出码是 1**：认证成功时 GitHub 也不提供 shell，命令退出码非 0。脚本里别用退出码判断成败，认输出里的 `successfully authenticated`。

⚠️ **密钥没有"升级"一说**：ed25519 就是当前推荐算法，生成后不用动。日常管理：`gh ssh-key list` 查看、`gh ssh-key add` 新增、`gh ssh-key delete` 撤销。
