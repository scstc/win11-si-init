# GitHub CLI（gh）

> GitHub 官方命令行工具：登录授权、建仓推送、PR / issue / API 全在终端完成。对 AI 开发者最实际的一点——SSH 公钥上传、scope 补授权这些账号操作不用再开网页设置页。

## 安装

截至 2026-12-12，官方最新稳定版是 `2.107.0`。从 [GitHub CLI 最新发布](https://github.com/cli/cli/releases/latest) 下载 `gh_<版本>_windows_amd64.msi`（x64）或 `gh_<版本>_windows_arm64.msi`（ARM64）。系统层脚本会按系统架构下载并校验 MSI 的 SHA-256。

WinGet 发布相同版本后，也可用 `winget install --id GitHub.cli -e --source winget`。装完重开终端使 PATH 生效。

## 验证

```powershell
gh --version
gh auth status
```

已登录且走 SSH 协议时的预期输出：

```text
github.com
  ✓ Logged in to github.com account <你的GitHub用户名> (keyring)
  - Active account: true
  - Git operations protocol: ssh
```

提示未登录就先执行 `gh auth login`（完整一条龙见 [06-ssh-github.md](06-ssh-github.md)）。

## 配置

没有必须改的项，登录时选对协议即可：

```powershell
gh auth login --hostname github.com --git-protocol ssh --web --skip-ssh-key
```

- 事后改协议：`gh config set git_protocol ssh --host github.com`
- 看当前配置：`gh config list`
- git 身份（user.name / noreply 邮箱）的配法在 [06-ssh-github.md](06-ssh-github.md)，此处不重复。

## 常用命令

```powershell
gh auth status                                             # 登录状态
gh repo create win11-si-init --private --source . --push   # 当前目录建成私有仓库并首次推送
gh repo clone <你的GitHub用户名>/<仓库名>                   # 克隆
gh pr create --web                                         # 发 PR（--web 直接开浏览器表单）
gh pr status                                               # 与我相关的 PR 总览
gh issue list                                              # 列 issue
gh api user --jq .id                                       # 查账号数字 ID（配 noreply 邮箱用）
gh ssh-key list                                            # 查已上传的公钥
```

### 扩展 scope：刷新 admin:public_key 的例子

`gh auth login` 的默认 scope 不含 `admin:public_key`，执行 `gh ssh-key add` 会报权限错误。不用退出重登，刷新即可（会再走一次设备码流程，新 scope 并入现有登录）：

```powershell
gh auth refresh -h github.com -s admin:public_key
```

## 常见坑

⚠️ **传公钥前缺 scope（实测踩过）**：症状同上，`gh auth refresh -s admin:public_key` 解决，刷新后无需重新登录。

⚠️ **机器级安装需要管理员权限**。在管理员 PowerShell 中运行系统层脚本，或按 MSI 的安装提示完成提权。

⚠️ **多账号**：多次 `gh auth login` 可添加多个账号，`gh auth switch` 切换当前账号，不必反复登出。

升级时可直接运行 [最新 MSI](https://github.com/cli/cli/releases/latest) 覆盖安装。若 WinGet 已同步最新版，可先用 `winget upgrade --id GitHub.cli -e`。

卸载命令如下。

```powershell
gh auth logout                        # 卸载前退出登录
winget uninstall --id GitHub.cli -e   # 卸载
```

卸载程序不会清登录凭据（存在系统凭据管理器里），重装后 `gh auth status` 可能仍是登录态；介意的话卸载前先 `gh auth logout`。
