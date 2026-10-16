# win11-si-init · 管理员一键安装（系统层）
# 以管理员 PowerShell 7 运行：覆盖 Git / Node.js / GitHub CLI / GitLab CLI / WSL
param(
    [ValidateSet('LTS','Current')]
    [string]$Node = 'LTS',          # LTS=24.x（截至 2026-10）；Current=26.x（10-28 起转 LTS）

    [switch]$SkipWsl,               # 不需要 WSL 时跳过
    [switch]$WslNoDistribution      # 装 WSL 本体但不装默认发行版
)

$ErrorActionPreference = 'Continue'
Write-Host "== win11-si-init 系统层（Node=$Node）==" -ForegroundColor Cyan

winget install --id Git.Git -e --accept-package-agreements --accept-source-agreements
Write-Host 'Git 完成' -ForegroundColor Cyan

$nodePkg = if ($Node -eq 'Current') { 'OpenJS.NodeJS' } else { 'OpenJS.NodeJS.LTS' }
winget install --id $nodePkg -e --accept-package-agreements --accept-source-agreements
Write-Host 'Node.js 完成' -ForegroundColor Cyan

winget install --id GitHub.cli -e --accept-package-agreements --accept-source-agreements
Write-Host 'GitHub CLI 完成' -ForegroundColor Cyan

winget install --id GLab.GLab -e --accept-package-agreements --accept-source-agreements
Write-Host 'GitLab CLI 完成' -ForegroundColor Cyan

winget install --id Microsoft.Coreutils -e --accept-package-agreements --accept-source-agreements
Write-Host 'Coreutils for Windows 完成（会自动向 $PROFILE 注入集成块）' -ForegroundColor Cyan

if (-not $SkipWsl) {
    if ($WslNoDistribution) {
        wsl --install --web-download --no-distribution
    } else {
        wsl --install --web-download
    }
    Write-Host 'WSL 完成——需要重启电脑生效' -ForegroundColor Yellow
}

Write-Host '== 系统层完成。装完重启一次终端使 PATH 生效 ==' -ForegroundColor Green
