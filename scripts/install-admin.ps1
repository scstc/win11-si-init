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

function Get-GitHubStableTag([string]$Repo) {
    $response = Invoke-WebRequest "https://github.com/$Repo/releases/latest" -Method Head -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop
    $uri = $response.BaseResponse.RequestMessage.RequestUri
    if (-not $uri) { $uri = $response.BaseResponse.ResponseUri }
    $tag = $uri.Segments[-1]
    if ($tag -notmatch '^v\d+\.\d+\.\d+(?:\.windows\.\d+)?$') { throw "无法确认 $Repo 的最新稳定版。" }
    return $tag
}

function Get-InstalledVersion([string]$Executable) {
    $command = Get-Command $Executable -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) {
        $line = & $command.Source --version | Select-Object -First 1
        if ($line -match '^(?:git version|gh version|glab(?: version)?) (\d+\.\d+\.\d+(?:\.windows\.\d+)?)(?:\s|$)') {
            return [version]($Matches[1] -replace '\.windows\.1$', '' -replace '\.windows\.', '.')
        }
    }
}

function Install-WinGetRelease([string]$Id, [string]$Version, [string]$Executable, [string]$ReleasePage) {
    if ((Get-InstalledVersion $Executable) -ge [version]$Version) { return }
    winget install --id $Id -e --source winget --version $Version --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "$Id $Version 安装失败（退出码 $LASTEXITCODE）。官方安装包 $ReleasePage" }
}

$gitTag = Get-GitHubStableTag 'git-for-windows/git'
# WinGet 省略 .windows.1，其余 Windows 补丁号作为第四段。
$gitVersion = $gitTag.TrimStart('v') -replace '\.windows\.1$', '' -replace '\.windows\.', '.'
Install-WinGetRelease 'Git.Git' $gitVersion 'git.exe' 'https://github.com/git-for-windows/git/releases/latest'
Write-Host "Git 已达到 $gitVersion" -ForegroundColor Cyan

$nodePkg = if ($Node -eq 'Current') { 'OpenJS.NodeJS' } else { 'OpenJS.NodeJS.LTS' }
winget install --id $nodePkg -e --accept-package-agreements --accept-source-agreements
Write-Host 'Node.js 完成' -ForegroundColor Cyan

$ghTag = Get-GitHubStableTag 'cli/cli'
$ghVersion = $ghTag.TrimStart('v')
if ((Get-InstalledVersion 'gh.exe') -lt [version]$ghVersion) {
    $ghArch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64') { 'arm64' } else { 'amd64' }
    $ghAsset = "gh_${ghVersion}_windows_$ghArch.msi"
    $ghReleaseUrl = "https://github.com/cli/cli/releases/download/$ghTag"
    $checksums = (Invoke-WebRequest "$ghReleaseUrl/gh_${ghVersion}_checksums.txt" -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop).Content
    if ($checksums -is [byte[]]) { $checksums = [Text.Encoding]::UTF8.GetString($checksums) }
    if ($checksums -notmatch "(?m)^([0-9a-f]{64})[ \t]+$([regex]::Escape($ghAsset))\r?$") { throw "未找到 $ghAsset 的官方 SHA-256。" }
    $expectedHash = $Matches[1]
    $installer = Join-Path ([IO.Path]::GetTempPath()) "$([guid]::NewGuid()).msi"
    try {
        Invoke-WebRequest "$ghReleaseUrl/$ghAsset" -OutFile $installer -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
        if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256 -ErrorAction Stop).Hash -ne $expectedHash) { throw "$ghAsset 的 SHA-256 校验失败。" }
        $result = Start-Process msiexec.exe -ArgumentList "/i `"$installer`" /qn /norestart" -Wait -PassThru -ErrorAction Stop
        if ($result.ExitCode -notin 0, 3010) { throw "GitHub CLI 安装失败（退出码 $($result.ExitCode)）。" }
        if ($result.ExitCode -eq 3010) { Write-Warning 'GitHub CLI 安装需要重启电脑才能完成。' }
    } finally {
        Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue
    }
}
Write-Host "GitHub CLI 已达到 $ghVersion" -ForegroundColor Cyan

$glabTag = (Invoke-RestMethod 'https://gitlab.com/api/v4/projects/gitlab-org%2Fcli/releases/permalink/latest' -TimeoutSec 20 -ErrorAction Stop).tag_name
if ($glabTag -notmatch '^v\d+\.\d+\.\d+$') { throw '无法确认 GitLab CLI 的最新稳定版。' }
$glabVersion = $glabTag.TrimStart('v')
Install-WinGetRelease 'GLab.GLab' $glabVersion 'glab.exe' 'https://gitlab.com/gitlab-org/cli/-/releases/permalink/latest'
Write-Host "GitLab CLI 已达到 $glabVersion" -ForegroundColor Cyan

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
