# win11-si-init · 免管理员一键安装（基础层）
# 适用：全新 Windows 11，已能使用 winget。在 PowerShell 7 中运行。
# 覆盖：Terminal 升级 / Oh My Posh / Nerd 字体 / VS Code + AI 扩展 / Claude Code / Codex
# 需要管理员的部分（Git / Node / WSL / gh）见 install-admin.ps1

$ErrorActionPreference = 'Continue'
Write-Host '== win11-si-init 基础层 ==' -ForegroundColor Cyan

# 1. Windows Terminal（Win11 预装，升级到最新）
winget upgrade --id Microsoft.WindowsTerminal -e --accept-package-agreements --accept-source-agreements

# 2. Oh My Posh（提示符美化）+ Nerd 字体
winget install --id JanDeDobbeleer.OhMyPosh -e --accept-package-agreements --accept-source-agreements
# 字体命令需要新终端 PATH 生效；找不到就直呼完整路径重试
$omp = (Get-Command oh-my-posh -ErrorAction SilentlyContinue).Source
if (-not $omp) {
    $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
    $omp = (Get-Command oh-my-posh -ErrorAction SilentlyContinue).Source
}
if ($omp) { & $omp font install CascadiaCode } else { Write-Warning 'oh-my-posh 未找到，重开终端后手动执行: oh-my-posh font install CascadiaCode' }

# 3. VS Code（用户级，免管理员）+ AI 扩展
winget install --id Microsoft.VisualStudioCode -e --accept-package-agreements --accept-source-agreements
$code = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd"
if (Test-Path $code) {
    & $code --install-extension anthropic.claude-code
    & $code --install-extension GitHub.copilot
}

# 4. Claude Code（官方脚本，自带自动更新；不要再走 winget）
irm https://claude.ai/install.ps1 | iex

# 5. Codex CLI（官方脚本）
#    ⚠️ 必须在纯 PowerShell 窗口运行本脚本——若从 Git Bash 发起会因 MSYS tar 污染 PATH 而失败
irm https://chatgpt.com/codex/install.ps1 | iex

Write-Host '== 基础层完成。重开终端后：配置 $PROFILE（见 scripts/profile.template.ps1）==' -ForegroundColor Green
