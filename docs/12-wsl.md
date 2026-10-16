# WSL 3.x（Windows Subsystem for Linux）

> 在 Windows 上原生运行 Linux 的官方子系统。很多 AI / 推理工具链只对 Linux 有一等支持；WSL 3.x（截至 2026-10 最新稳定版 3.0.3）还自带 `wslc` 容器指令（3.0.1 起 GA），不装 Docker Desktop 也能在 Windows 上直接跑 Linux 容器。

## 安装

先在管理员 PowerShell 里确认虚拟化可用：

```powershell
(Get-CimInstance Win32_ComputerSystem).HypervisorPresent   # 返回 True 即可
```

再选一种方式（均在管理员 PowerShell 中执行）：

```powershell
# 方式 A（推荐）：wsl 自带的直装命令，从 GitHub 拉 3.x 本体 + 默认发行版（Ubuntu）
wsl --install --web-download

# 方式 A'：只装本体、不装发行版（想自己挑发行版时用）
wsl --install --web-download --no-distribution

# 方式 B：手动 msixbundle（方式 A 失败时的兜底）
# https://github.com/microsoft/WSL/releases 下载 Microsoft.WSL_3.0.3.0_x64_ARM64.msixbundle 后：
Add-AppxPackage .\Microsoft.WSL_3.0.3.0_x64_ARM64.msixbundle
```

推荐方式 A：`--web-download` 直接从 GitHub 拉 3.x 最新版，绕开 winget（winget 源里还是 2.x 旧版，装不出 3.x）。

- ⚠️ 装完**必须重启电脑**，不重启不生效
- 重启后补装发行版：`wsl --list --online` 查列表 → `wsl --install -d <发行版名>`
- 首次进入 Ubuntu 会要求设置 UNIX 用户名/密码（与 Windows 账户无关，该用户自动有 sudo 权限），进去先更新：

```bash
sudo apt update && sudo apt upgrade
```

## 验证

```powershell
wsl --version
```

预期输出第一行（3.x 即成功；英文系统显示 `WSL version: 3.0.3.0`）：

```text
WSL 版本: 3.0.3.0
```

`wsl -l -v` 可查看已装发行版及其运行状态。

## 配置

资源上限（建议）：WSL 默认最多可吃掉宿主 50% 内存；本机还要跑 IDE、模型服务时，编辑（或新建）`~/.wslconfig` 限一下：

```ini
[wsl2]
memory=8GB
processors=4
```

改完执行 `wsl --shutdown`，等约 8 秒再启动 WSL 才生效（用开始菜单的 "WSL Settings" 图形界面改，等价）。

文件位置：项目放 Linux 文件系统（`~/`；Windows 侧经 `\\wsl$\<发行版>\home\<用户>\` 访问），不要放 `/mnt/c` —— 跨系统 IO 慢很多。

容器：WSL 3.x 自带 `wslc` 指令（3.0.1 起 GA），可在 Windows 直接跑 Linux 容器、无需 Docker Desktop；从 Docker Desktop 迁移过来之前，先在官方文档确认两者的行为差异。

## 常见坑

- ⚠️ 报 `0x80370102`（虚拟机无法启动）：根因是 BIOS 没开硬件虚拟化。进 BIOS 打开 Intel VT-x / AMD-V 后重试
- ⚠️ 装完不重启：WSL 不生效（`wsl --version` 异常或发行版起不来），重启电脑即可
- ⚠️ 版本停在 2.x：补 `wsl --update --web-download` 从 GitHub 拉 3.x，仍不行用手动 msixbundle（安装方式 B）；不要用 winget 装/升 WSL —— 源里是旧版 2.x
- ⚠️ `.wslconfig` 改了没生效：配置只在 WSL 完全停止后重读，`wsl --shutdown` 后等约 8 秒再启动
- 升级：`wsl --update --web-download`
- 卸载：发行版用 `wsl --unregister <名称>`（⚠️ 不可逆，删光该发行版全部数据，先备份 `~/` 里要留的东西）；WSL 本体在「设置 → 应用 → 已安装的应用」里卸载 "Windows Subsystem for Linux"
