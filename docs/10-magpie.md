# Magpie

> Magpie 是开源的本地模型网关。在 Magpie 添加供应商或订阅账号后，可以为 Claude Code、Codex 等工具分别选择模型。[官方项目](https://github.com/yetone/magpie)

## 安装

从 [Magpie 官网](https://usemagpie.ai/) 下载 Windows 版本，按系统架构选 x64 或 ARM。也可以从 [GitHub Releases](https://github.com/yetone/magpie/releases/latest) 下载 `magpie-windows-amd64.exe`（x64）或 `magpie-windows-arm64.exe`（ARM64）。下载后运行桌面版 EXE，按提示安装。

### 安装 BoCloud 插件

使用 BoCloud（BoCoder）时，装好 Magpie 后重开 PowerShell，安装插件并确认它已启用。

```powershell
magpie plugin add magpie-bocloud-auth
magpie plugin list
```

然后在 Magpie 的 **Providers → Add provider → From plugins → BoCloud** 中输入自己的 API Key。登录后即可在 **Agents** 页面选用 BoCloud 模型。[插件文档](https://github.com/scstc/magpie-bocloud-auth)

## 验证

打开 Magpie，确认 **Agents** 页显示已经安装的 Claude Code 或 Codex。安装后重开 PowerShell，检查命令行版本：

```powershell
magpie --version
```

## 配置

1. 打开 **Providers → Add provider**，选择供应商预设，输入 API Key 或登录支持的订阅。已有 CC Switch 配置时，可通过 **Import…** 导入需要的供应商。
2. 打开 **Agents**，为 Claude Code 和 Codex 选择供应商及模型。
3. 保持 Magpie 在系统托盘运行，再开启新的 Claude Code 或 Codex 会话，发送一条测试消息，检查 **Usage** 页是否出现对应记录。

## 常见坑

- **切换后还在用原模型**。当前会话会沿用启动时的配置。开启新会话，使用 Codex 桌面版时也重启应用。
- **切换后连不上**。确认 Magpie 仍在系统托盘运行，并检查代理是否让本机回环地址 `127.0.0.1` 直连。网关默认监听 `127.0.0.1:3425`。
- **恢复原来的模型配置**。在 **Agents** 中选回该工具的默认模型，或执行 `magpie claude default`、`magpie codex default`。

**升级**可在应用内检查更新，也可运行 `magpie update`。更多设置见 [官方入门文档](https://usemagpie.ai/docs/start)。
