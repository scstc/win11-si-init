# win11-si-init · 工具链版本巡检（只读，不改动系统）
# 输出：本机版本 vs 最新版本对照 + 每个工具的升级方式
# 忽略规则：本目录 ignored.json 的 tools.<key> = "*"（永久忽略）或版本号（忽略该版本，出新版重新提醒）
$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Gh-Latest([string]$repo) {
    try { (Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -TimeoutSec 15).tag_name } catch { '查询失败' }
}

# --- 读取忽略清单 ---
$ignoreFile = Join-Path $PSScriptRoot 'ignored.json'
$ignored = if (Test-Path $ignoreFile) { (Get-Content $ignoreFile -Raw | ConvertFrom-Json).tools } else { $null }
function Ig-State([string]$key, [string]$latest) {
    if (-not $ignored) { return '' }
    $v = $ignored.$key
    if ($v -eq '*') { return '永久忽略' }
    if ($v -and $v -eq $latest) { return "已忽略 $v" }
    return ''
}

$rows = [System.Collections.Generic.List[object]]::new()

# --- 自更新类 ---
$claudeV = try { (& "$env:USERPROFILE\.local\bin\claude.exe" --version 2>$null) -replace ' \(.*\)', '' } catch { '未装' }
$rows.Add([pscustomobject]@{ 工具 = 'Claude Code'; 本机 = $claudeV; 最新 = '官方渠道自动更新'; 忽略 = (Ig-State 'claude-code' ''); 升级方式 = 'claude update' })

$codexExe = "$env:LOCALAPPDATA\Programs\OpenAI\Codex\bin\codex.exe"
$codexLatest = (Gh-Latest 'openai/codex') -replace 'rust-v', ''
$codexV = if (Test-Path $codexExe) { (& $codexExe --version 2>$null) -replace 'codex-cli\s*', '' } else { '未装' }
$rows.Add([pscustomobject]@{ 工具 = 'Codex CLI'; 本机 = $codexV; 最新 = $codexLatest; 忽略 = (Ig-State 'codex' $codexLatest); 升级方式 = 'irm https://chatgpt.com/codex/install.ps1 | iex（纯 PowerShell 窗口）' })

# --- GitHub Releases 渠道类 ---
$ccReg = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
    Where-Object { $_.DisplayName -eq 'CC Switch' }).DisplayVersion
$ccLatest = (Gh-Latest 'farion1231/cc-switch') -replace '^v', ''
$rows.Add([pscustomobject]@{ 工具 = 'cc-switch'; 本机 = $ccReg; 最新 = $ccLatest; 忽略 = (Ig-State 'cc-switch' $ccLatest); 升级方式 = 'winget upgrade farion1231.CC-Switch -e（追最新走 GitHub MSI）' })

$psLatest = (Gh-Latest 'PowerShell/PowerShell') -replace '^v', ''
$rows.Add([pscustomobject]@{ 工具 = 'PowerShell'; 本机 = $PSVersionTable.PSVersion.ToString(); 最新 = $psLatest; 忽略 = (Ig-State 'powershell' $psLatest); 升级方式 = 'winget upgrade Microsoft.PowerShell --installer-type wix（留在 MSI/LTS 线）' })

$wslLine = if (Get-Command wsl.exe -ErrorAction SilentlyContinue) { ((wsl --version 2>$null | Out-String) -replace "`0", '') } else { '' }
$wslV = if ($wslLine -match 'WSL[\s\S]*?([\d]+\.[\d]+\.[\d]+)') { $Matches[1] } else { '未装' }
$wslLatest = (Gh-Latest 'microsoft/WSL')
$rows.Add([pscustomobject]@{ 工具 = 'WSL'; 本机 = $wslV; 最新 = $wslLatest; 忽略 = (Ig-State 'wsl' $wslLatest); 升级方式 = 'wsl --update --web-download' })

""
"=== 自更新 / GitHub 渠道工具 ==="
$rows | Format-Table -AutoSize | Out-String -Width 200

"=== winget 渠道工具（Git / Node / Terminal / VS Code / Oh My Posh / gh / glab / Orca / DBX）==="
"以下为 winget 报告的有更新包（空 = 全部最新）："
winget upgrade --accept-source-agreements 2>$null | Out-String
