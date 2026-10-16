# VS Code

> 微软的免费代码编辑器，Windows 上 AI 开发的底盘：Claude Code / Copilot 等扩展都以它为宿主，编辑器、终端、Git、扩展生态一站式。默认自动后台更新，装完基本不用管。

## 安装

渠道一（推荐）：winget。默认就是 **User 安装**——免管理员权限、自动后台更新，个人机首选：

```powershell
winget install --id Microsoft.VisualStudioCode -e
```

要给整机所有用户装，加 `--scope machine`（需要管理员）。

渠道二：官网 <https://code.visualstudio.com> 下载 User Installer（`.exe`）双击，效果同上，手动多一步。

装完**重开终端**再验证——当前会话的 PATH 里还没有 `code`。

## 验证

```powershell
code --version
```

预期输出三行：版本号、commit 哈希、架构（版本截至 2026-10，自动更新后以实际为准）：

```text
1.141.2
<commit-hash>
x64
```

## 配置

**默认终端设为 PowerShell 7**：VS Code 一般会自动识别 pwsh；没有的话编辑 `%APPDATA%\Code\User\settings.json`，加一行：

```jsonc
"terminal.integrated.defaultProfile.windows": "PowerShell"
```

**AI 扩展**（按需安装，三条命令直接复制）：

```powershell
code --install-extension anthropic.claude-code   # Claude Code 官方扩展（需订阅或 Console 账号）
code --install-extension GitHub.copilot          # GitHub Copilot（有免费档）
code --install-extension GitHub.copilot-chat
```

（可选）设置同步：左下角齿轮 → Backup and Sync Settings，用 GitHub / Microsoft 账号登录，多机配置保持一致。

## 常见坑

⚠️ **装完当前终端里 `code` 提示找不到命令**：PATH 刚写入，旧终端会话不感知，重开一个终端即好。

⚠️ **User 版与 System 版别混装**：`--scope machine` 装的是机器级，安装位置和更新行为都与 User 版不同；个人使用一路 User 版即可。

**升级**：默认自动后台更新，无需干预；也可手动 `winget upgrade Microsoft.VisualStudioCode`。

**卸载**：系统「设置 → 应用」里卸载，或 `winget uninstall Microsoft.VisualStudioCode`。扩展与用户配置分别在 `%USERPROFILE%\.vscode\extensions` 和 `%APPDATA%\Code`，重装想保留就别删。
