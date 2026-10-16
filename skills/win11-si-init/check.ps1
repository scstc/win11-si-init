# win11-si-init · 工具链版本巡检（只读，不改动系统）
# 用法：
#   check.ps1          完整对照表（人看）
#   check.ps1 -Quiet   仅当存在可升级项时输出简报（SessionStart 钩子用；全部最新则静默）
# 忽略规则：本目录 ignored.json 的 tools.<key> = "*"（永久忽略）或版本号（忽略该版本，出新版重新提醒）
param([switch]$Quiet)
$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Gh-Latest([string]$repo) {
    try { (Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -TimeoutSec 15).tag_name } catch { '查询失败' }
}
function Ver([string]$s) { try { [version]($s -replace '[^\d.]', '') } catch { $null } }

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
function Is-Ignored([string]$key, [string]$latest) {
    if (-not $ignored) { return $false }
    $v = $ignored.$key
    return ($v -eq '*') -or ($v -and $v -eq $latest)
}

# --- 收集：自更新 / GitHub 渠道 ---
$pending = [System.Collections.Generic.List[string]]::new()
$rows = [System.Collections.Generic.List[object]]::new()

$claudeV = try { (& "$env:USERPROFILE\.local\bin\claude.exe" --version 2>$null) -replace ' \(.*\)', '' } catch { '未装' }
$rows.Add([pscustomobject]@{ 工具 = 'Claude Code'; 本机 = $claudeV; 最新 = '官方渠道自动更新'; 忽略 = ''; 升级方式 = 'claude update' })

$codexExe = "$env:LOCALAPPDATA\Programs\OpenAI\Codex\bin\codex.exe"
$codexLatest = (Gh-Latest 'openai/codex') -replace 'rust-v', ''
$codexV = if (Test-Path $codexExe) { (& $codexExe --version 2>$null) -replace 'codex-cli\s*', '' } else { '未装' }
$rows.Add([pscustomobject]@{ 工具 = 'Codex CLI'; 本机 = $codexV; 最新 = $codexLatest; 忽略 = (Ig-State 'codex' $codexLatest); 升级方式 = 'irm https://chatgpt.com/codex/install.ps1 | iex（纯 PowerShell 窗口）' })
if ((Ver $codexV) -and (Ver $codexLatest) -and (Ver $codexV) -lt (Ver $codexLatest) -and -not (Is-Ignored 'codex' $codexLatest)) { $pending.Add("Codex CLI $($codexV) → $($codexLatest)") }

$ccReg = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
    Where-Object { $_.DisplayName -eq 'CC Switch' }).DisplayVersion
$ccLatest = (Gh-Latest 'farion1231/cc-switch') -replace '^v', ''
$rows.Add([pscustomobject]@{ 工具 = 'cc-switch'; 本机 = $ccReg; 最新 = $ccLatest; 忽略 = (Ig-State 'cc-switch' $ccLatest); 升级方式 = 'winget upgrade farion1231.CC-Switch -e（追最新走 GitHub MSI）' })
if ((Ver $ccReg) -and (Ver $ccLatest) -and (Ver $ccReg) -lt (Ver $ccLatest) -and -not (Is-Ignored 'cc-switch' $ccLatest)) { $pending.Add("cc-switch $($ccReg) → $($ccLatest)") }

$goReg = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
    Where-Object { $_.DisplayName -like 'GenOffice*' }).DisplayVersion
$goLatest = (Gh-Latest 'genspark-ai/genoffice') -replace '^v', ''
$rows.Add([pscustomobject]@{ 工具 = 'GenOffice'; 本机 = $goReg; 最新 = $goLatest; 忽略 = (Ig-State 'genoffice' $goLatest); 升级方式 = '应用内检查更新，或 GitHub Releases 重跑 Setup /S' })
if ((Ver $goReg) -and (Ver $goLatest) -and (Ver $goReg) -lt (Ver $goLatest) -and -not (Is-Ignored 'genoffice' $goLatest)) { $pending.Add("GenOffice $($goReg) → $($goLatest)") }

$psLatest = (Gh-Latest 'PowerShell/PowerShell') -replace '^v', ''
$psV = $PSVersionTable.PSVersion.ToString()
$rows.Add([pscustomobject]@{ 工具 = 'PowerShell'; 本机 = $psV; 最新 = $psLatest; 忽略 = (Ig-State 'powershell' $psLatest); 升级方式 = 'winget upgrade Microsoft.PowerShell --installer-type wix（留在 MSI/LTS 线）' })
if ((Ver $psV) -and (Ver $psLatest) -and (Ver $psV) -lt (Ver $psLatest) -and -not (Is-Ignored 'powershell' $psLatest)) { $pending.Add("PowerShell $($psV) → $($psLatest)") }

$wslLine = if (Get-Command wsl.exe -ErrorAction SilentlyContinue) { ((wsl --version 2>$null | Out-String) -replace "`0", '') } else { '' }
$wslV = if ($wslLine -match 'WSL[\s\S]*?([\d]+\.[\d]+\.[\d]+)') { $Matches[1] } else { '未装' }
$wslLatest = (Gh-Latest 'microsoft/WSL')
$rows.Add([pscustomobject]@{ 工具 = 'WSL'; 本机 = $wslV; 最新 = $wslLatest; 忽略 = (Ig-State 'wsl' $wslLatest); 升级方式 = 'wsl --update --web-download' })
if ((Ver $wslV) -and (Ver $wslLatest) -and (Ver $wslV) -lt (Ver $wslLatest) -and -not (Is-Ignored 'wsl' $wslLatest)) { $pending.Add("WSL $($wslV) → $($wslLatest)") }

# --- 收集：winget 渠道 ---
$wgOut = winget upgrade --accept-source-agreements 2>$null | Out-String
$wgPkgs = @($wgOut -split "`r?`n" | Where-Object { $_ -match '\bwinget\s*$' } | ForEach-Object { ($_ -replace '\s+', ' ').Trim() })
foreach ($p in $wgPkgs) {
    $parts = $p -split ' '
    $id = $parts[-4]; $from = $parts[-3]; $to = $parts[-2]
    if (-not (Is-Ignored ($id -replace '[^A-Za-z0-9.-]', '').ToLower() $to)) { $pending.Add("$id $($from) → $($to)") }
}

# --- 输出 ---
if ($Quiet) {
    if ($pending.Count -gt 0) {
        "[win11-si-init 巡检] 以下工具可升级（说「检查更新」处理，或「忽略」记入清单）："
        $pending | ForEach-Object { "  - $_" }
    }
    exit 0
}

""
"=== 自更新 / GitHub 渠道工具 ==="
$rows | Format-Table -AutoSize | Out-String -Width 200

"=== winget 渠道工具（Git / Node / Terminal / VS Code / Oh My Posh / gh / glab / Orca / DBX）==="
"以下为 winget 报告的有更新包（空 = 全部最新）："
$wgOut
