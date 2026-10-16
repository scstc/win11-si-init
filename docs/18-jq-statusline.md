# jq 与 Claude Code 状态栏（statusLine）

> 两个配套件：**jq**（命令行 JSON 处理器，statusLine 的依赖，日常处理 API 响应也 handy）+ **statusLine**（Claude Code 底部状态栏）。最终效果：

```text
✳  GLM-5.3 v2.1.301  📁 handbook (main ⚠️ 1 ⬆ 2)  ✏️ +420/-69
🧠 ●●●●●●···· 130k/200k·65%  💬 12  ⏳ 34m25s  🕐 21:36
```

上行 = 工作区（模型 · 版本 · 目录 · (分支+git信号) · 会话增删行）；下行 = 会话状态（上下文用量点式进度条 · 对话轮数 · 会话时长 · 时钟）。

## jq 安装

（截至 2026-10，最新 1.8.2）

```powershell
winget install --id jqlang.jq -e
```

## jq 验证

```powershell
jq --version
```

预期输出：

```text
jq-1.8.2
```

⚠️ winget 装的是便携版，落在 `%LOCALAPPDATA%\Microsoft\WinGet\Packages\jqlang.jq_*\`（命令别名 `jq` 自动入 PATH）。**在 jq 安装之前就启动的老进程**（比如一直没重启的 Claude Code）PATH 里没有它——下面的 statusline 脚本已内置兜底：找不到 jq 时自动补便携版路径。

## statusLine 配置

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
  used=$({ command -v tac >/dev/null 2>&1 && tac "$transcript" 2>/dev/null || tail -r "$transcript" 2>/dev/null; } | jq -r 'select(.message.usage != null) | .message.usage |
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
  meta="${meta} ${C5}⏳ ${dur_str}${R}"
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

## 常见坑

- ⚠️ **改了配置没生效**：statusLine 是会话启动时加载的，`/exit` 重开 Claude Code 才生效；上下文进度条要等会话发出第一条消息（transcript 里有 usage 记录）才出现
- ⚠️ **脚本静默无输出**：九成是 jq 找不到（老进程 PATH 问题）——脚本已内置便携版路径兜底；仍失败就重启终端
- 💡 上下文窗口自适应：模型 id 含 `1m` 按 1,000,000 算，否则 200,000；进度条颜色绿 → ≥60% 黄 → ≥85% 红
- 💡 各 emoji 在字体里占宽不同，间距不顺眼就微调脚本里的空格
- 升级 jq：`winget upgrade jqlang.jq`；卸载 statusLine：删掉 settings.json 里的 `statusLine` 段即可
