# GitLab CLI（glab）：自建 GitLab 实例

> GitLab 官方命令行工具（gitlab-org/cli）。自建 / 内网 GitLab 没有浏览器设备码登录流程，`glab` + Personal Access Token 是命令行操作内部仓库（clone、MR、issue）的标准姿势；AI 开发者用它让编码智能体直接在内网仓库上建 MR、查 issue，不必开网页。

> 本文以 `<你的GitLab地址>` 指代你的自建实例地址（主机名或 IP，可含端口，如 `gitlab.example.com`、`10.0.0.8:8888`），`<你的PAT>` 指代 Personal Access Token。文中按 http 实例写（自建实例常见）；https 实例无需第 3 步的协议修正。

## 安装

截至 2026-12-12，官方最新稳定版是 `1.138.0`。系统层脚本会先查询官方版本，再让 WinGet 安装对应版本。

```powershell
winget show --id GLab.GLab -e --source winget
winget install --id GLab.GLab -e --source winget
```

WinGet 若尚未同步最新版，从 [GitLab CLI 最新发布](https://gitlab.com/gitlab-org/cli/-/releases/permalink/latest) 下载对应架构的 Windows 安装包。装完重开终端。

## 验证

```powershell
glab version
```

预期版本输出（省略末尾提交号）：

```text
glab 1.138.0
```

## 配置

1. 创建 PAT：浏览器打开 `http://<你的GitLab地址>/-/profile/personal_access_tokens`（自建实例一般同此路径），新建 token，勾选 **api** scope；还要跑 git 拉推就加 `read_repository` / `write_repository`
2. 认证（自建实例没有设备码流程，用 token）：

```powershell
glab auth login --hostname http://<你的GitLab地址> --token <你的PAT>
glab auth status   # 验证登录状态
```

3. ⚠️ http 实例必做（大坑，见下）：编辑 `%LOCALAPPDATA%\glab-cli\config.yml`，在 `hosts:` 下你的实例条目里补协议三项，并把顶层 `host:` 指向该实例（设为 glab 默认）：

```yaml
host: <你的GitLab地址>
hosts:
  <你的GitLab地址>:
    api_protocol: http
    api_host: <你的GitLab地址>
    git_protocol: http
```

（token 由 glab 存进系统凭据管理器，这个文件里不用手填。）

提交身份：全局 git 通常配的是 GitHub noreply 邮箱；在自建 GitLab 仓库要用公司身份提交时，进仓库单独设置：

```powershell
git config user.name "<你的名字>"
git config user.email "<你的邮箱>"
```

仓库多时可用 `includeIf` 按目录自动切换身份，省得每个仓库手敲。

## 常见坑

- ⚠️ 登录成功但命令报 "server gave HTTP response to HTTPS client"：根因是 glab 对该主机默认走 https，而自建实例是 http。解法即上面配置第 3 步 —— 在 `%LOCALAPPDATA%\glab-cli\config.yml` 的 hosts 条目里显式写 `api_protocol: http`（连同 `api_host`、`git_protocol`），保存后即生效
- ⚠️ token scope 勾少了：只勾 api 时 glab 子命令正常，但 git over http 拉推会被拒；补 `read_repository` / `write_repository` 后重新生成 token 再认证
- 升级可用 `winget upgrade --id GLab.GLab -e`，或运行 [最新 Windows 安装包](https://gitlab.com/gitlab-org/cli/-/releases/permalink/latest)。
- 卸载：`winget uninstall GLab.GLab`；残留配置在 `%LOCALAPPDATA%\glab-cli\`，凭据在 Windows 凭据管理器（`cmdkey /list | findstr /i gitlab` 可查），需要彻底清除时手动删

常用命令速查：

```powershell
glab repo clone <namespace>/<repo>
glab mr create
glab issue list -R <namespace>/<repo>
```
