# Claude Code

> Anthropic 的终端 AI 编程代理：读懂整个仓库、改代码、跑命令、提交 git。Windows 上是官方脚本安装的原生单文件程序（native 安装），不依赖 Node、不需要管理员权限——AI 开发者的主力工具之一。

## 安装

```powershell
# 方式 A（推荐）：官方脚本，在 PowerShell 7 中执行 —— 免管理员、自带后台自动更新
irm https://claude.ai/install.ps1 | iex

# 方式 B：npm（需 Node 18+，和全局 npm 包一起管理）
npm install -g @anthropic-ai/claude-code
```

⚠️ **别用 winget（`Anthropic.ClaudeCode`）**：官方 native 安装自带后台自动更新，winget 装的版本**不会自动更新**，两个渠道并存还会互相冲突；且 winget 源更新滞后（截至 2026-10 官方渠道 2.1.301，winget 源还停在 2.1.296）。官方脚本装的是最新版。

安装位置：`~\.local\bin\claude.exe`（版本文件在 `~\.local\share\claude`）。装完重开终端使 PATH 生效。

## 验证

```powershell
claude --version
```

预期输出：

```text
2.1.301 (Claude Code)
```

深度体检用 `claude doctor`：检查安装完整性、自动更新状态、PATH 配置等，发现问题会给修复建议。

## 配置

**登录**：cd 到项目目录运行 `claude`，按提示在浏览器完成认证（需 Pro / Max / Team / Enterprise 订阅或 Console 账号）；会话内 `/login` 可切换账号。

**配置路径**（都在用户主目录下）：

- `~/.claude/settings.json` — 全局设置
- `~/.claude/CLAUDE.md` — 全局记忆；项目根目录的 `CLAUDE.md` 是项目级记忆
- `~/.claude.json` — 状态文件（登录会话、MCP、项目信任），程序自维护，勿手改

**Git 可选，装了解锁 Bash 工具**：Git for Windows 对 Claude Code 是"可选非必需"——没装时它用内置 PowerShell 工具执行命令；装了之后 Bash / Monitor 工具可用：

```powershell
winget install --id Git.Git -e    # 截至 2026-10 源里 2.55.0
```

若装了 Git 但 Claude Code 找不到 bash.exe，在 `~/.claude/settings.json` 里显式指定路径：

```json
{
  "env": {
    "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
  }
}
```

**状态栏（statusLine）**：默认没有状态栏。配一个显示「模型 | 上下文用量（自适应 200k/1M 窗口，颜色随占用变警示）| 当前目录 | ⎇分支 !改动 +未跟踪 ↑ahead ↓behind | +增行/-删行 | 累计费用 | Claude Code 版本」，需要 jq 解析 Claude Code 注入的 JSON（上下文用量从 transcript 实时计算）：

```powershell
winget install --id jqlang.jq -e    # 截至 2026-10 为 1.8.2
```

把下面内容存为 `~/.claude/statusline.sh`：

```bash
#!/usr/bin/env bash
input=$(cat)
# jq 兜底：Claude Code 进程的 PATH 若早于 jq 安装，自动补上 winget 便携版路径
if ! command -v jq >/dev/null 2>&1; then
  for _d in "$LOCALAPPDATA/Microsoft/WinGet/Packages"/jqlang.jq_*/; do
    [ -x "${_d}jq.exe" ] && export PATH="${_d}:$PATH" && break
  done
fi
model=$(jq -r '.model.display_name // "?"' <<<"$input")
model_id=$(jq -r '.model.id // ""' <<<"$input")
dir=$(jq -r '.workspace.current_dir // .cwd // ""' <<<"$input")
added=$(jq -r '.cost.total_lines_added // 0' <<<"$input")
removed=$(jq -r '.cost.total_lines_removed // 0' <<<"$input")
ccver=$(jq -r '.version // ""' <<<"$input")
transcript=$(jq -r '.transcript_path // ""' <<<"$input")

C1=$'\e[36m' C2=$'\e[35m' C3=$'\e[32m' C4=$'\e[33m' C5=$'\e[90m'
CR=$'\e[31m' R=$'\e[0m'

# 上下文用量：transcript 最近一条 usage（input + cache_read + cache_creation）
ctx_str=""
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  used=$(tac "$transcript" 2>/dev/null | jq -r 'select(.message.usage != null) | .message.usage |
      ((.input_tokens // 0) + (.cache_read_input_tokens // 0) + (.cache_creation_input_tokens // 0))' 2>/dev/null | head -1)
  if [ -n "$used" ] && [ "$used" -gt 0 ] 2>/dev/null; then
    limit=200000
    if grep -qiE '\[?1m\]?' <<<"$model_id"; then limit=1000000; fi
    pct=$(( used * 100 / limit ))
    if [ "$used" -ge 1000 ]; then uk="$(( used / 1000 ))k"; else uk="$used"; fi
    [ "$limit" -ge 1000000 ] && lk="1M" || lk="200k"
    if   [ "$pct" -ge 85 ]; then CC=$CR
    elif [ "$pct" -ge 60 ]; then CC=$C4
    else                        CC=$C3; fi
    # 10 格点式进度条
    filled=$(( pct / 10 )); [ "$filled" -gt 10 ] && filled=10
    bar=""
    for (( i=0; i<10; i++ )); do
      if [ "$i" -lt "$filled" ]; then bar+="●"; else bar+="·"; fi
    done
    ctx_str="${CC}${bar} ${uk}/${lk}·${pct}%${R}"
  fi
fi

base=$(basename "$dir")

# git 信号：⎇分支 · !改动 · +未跟踪 · ↑ahead ↓behind（相对 upstream）
git_str=""
branch=$(cd "$dir" 2>/dev/null && git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [ -n "$branch" ]; then
  git_str="(${C3}${branch}${R}"
  gd=$(cd "$dir" 2>/dev/null && git status --porcelain 2>/dev/null)
  if [ -n "$gd" ]; then
    changed=$(grep -cvE '^\?\?' <<<"$gd" || true)
    untracked=$(grep -c '^??' <<<"$gd" || true)
    [ "${changed:-0}" -gt 0 ] 2>/dev/null && git_str="${git_str} ⚠️ ${CR}${changed}${R}"
    [ "${untracked:-0}" -gt 0 ] 2>/dev/null && git_str="${git_str} ✨ ${C4}${untracked}${R}"
  fi
  ab=$(cd "$dir" 2>/dev/null && git rev-list --left-right --count 'HEAD...@{upstream}' 2>/dev/null)
  if [ -n "$ab" ]; then
    ahead=$(awk '{print $1}' <<<"$ab"); behind=$(awk '{print $2}' <<<"$ab")
    [ "${ahead:-0}" -gt 0 ] 2>/dev/null && git_str="${git_str} ⬆ ${C3}${ahead}${R}"
    [ "${behind:-0}" -gt 0 ] 2>/dev/null && git_str="${git_str} ⬇ ${C4}${behind}${R}"
  fi
  git_str="${git_str}${R})"
fi

# 第二行元数据：对话轮数 / 会话时长 / 当前时间
meta=""
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  msgs=$(grep -c '"type":"assistant"' "$transcript" 2>/dev/null || true)
  [ "${msgs:-0}" -gt 0 ] 2>/dev/null && meta="${meta} ${C5}💬 ${msgs}${R}"
fi
dur_ms=$(jq -r '.cost.total_duration_ms // 0' <<<"$input")
if [ "${dur_ms:-0}" -gt 0 ] 2>/dev/null; then
  mins=$(( dur_ms / 60000 )); secs=$(( (dur_ms % 60000) / 1000 ))
  if [ "$mins" -ge 60 ]; then dur_str="$((mins/60))h$((mins%60))m"; else dur_str="${mins}m${secs}s"; fi
  meta="${meta} ${C5}⏱  ${dur_str}${R}"
fi
meta="${meta} ${C5}🕐 $(date +%H:%M)${R}"

CORANGE=$'\e[38;5;208m'
line1="${CORANGE}✳${R}  ${C1}${model}${R}"
[ -n "$ccver" ] && line1="${line1} ${C5}v${ccver}${R}"
line1="${line1} 📁 ${C2}${base}${R}"
[ -n "$git_str" ] && line1="${line1} ${git_str}"
line1="${line1} ✏️ ${C4}+${added}/-${removed}${R}"
line2="🧠 ${ctx_str:-${C3}··········${R}}${meta}"
printf '%s\n%s' "$line1" "$line2"
```

然后在 `~/.claude/settings.json` 里配置（已有其他 statusline——比如 ADE 工具注入的——就在脚本开头加一段"检测到它的环境变量就委托给它"的判断，避免互相覆盖）：

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash \"$HOME/.claude/statusline.sh\""
  }
}
```

重启 Claude Code 生效。

## 常见坑

⚠️ **误装了 winget 版**：先 `winget uninstall Anthropic.ClaudeCode` 清掉，再跑官方脚本装 native 版，避免双渠道冲突、更新失灵。

⚠️ **`~/.claude.json` 勿手改**：登录态、MCP、项目信任都在里面，改坏会导致登录丢失；要改设置去 `settings.json`。

⚠️ **装了 Git 仍提示找不到 bash**：说明 PATH 没带上 Git，或安装位置非默认——按上文配 `CLAUDE_CODE_GIT_BASH_PATH` 即可。

⚠️ **登录被拒**：个人免费 GitHub 式账号不行，需要 Pro / Max / Team / Enterprise 订阅或 Console（API 计费）账号。

**升级与卸载**：

```powershell
claude update    # 手动立即更新（默认后台自动更新）
claude doctor    # 更新异常 / 行为不对时先跑体检
```

卸载（native 安装）：删除 `~\.local\bin\claude.exe` 与 `~\.local\share\claude\`；要彻底清配置再删 `~\.claude\` 与 `~\.claude.json`（会丢失全局记忆与设置，慎动）。
