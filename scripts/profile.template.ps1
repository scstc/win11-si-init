# win11-si-init · $PROFILE 模板
# 用法：复制内容到你的 $PROFILE（PowerShell 7 中运行 notepad $PROFILE，没有会提示创建）
# 前置：已安装 Oh My Posh（install-basic.ps1 第 2 步）和 Nerd 字体

# --- Oh My Posh 提示符 ---
# 默认主题即可用；想换主题：
#   内置主题预览: oh-my-posh config export --format json 之类命令见官方文档
#   常用主题: atomic, clean-detailed, jandedobbeleer, amro, paradox
oh-my-posh init pwsh | Invoke-Expression

# 带指定主题的写法（先把主题 json 复制到稳定目录，避免安装目录随版本变化）：
# oh-my-posh init pwsh --config "$HOME\.config\oh-my-posh\amro.omp.json" | Invoke-Expression

# --- PSReadLine：命令历史预测（输入时灰色提示，→ 采纳）---
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView
Set-PSReadLineOption -HistoryNoDuplicates
