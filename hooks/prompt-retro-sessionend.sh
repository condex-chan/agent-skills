#!/bin/bash
# SessionEnd hook: 十分な長さのセッション終了時に、バックグラウンドの claude -p で
# プロンプト振り返りレポートを ~/.claude/prompt-retro/ に自動生成する

# 再帰ガード: このフックが起動した claude -p 自身の SessionEnd では何もしない
[ "$CLAUDE_PROMPT_RETRO" = "1" ] && exit 0

input=$(cat)
sid=$(printf '%s' "$input" | jq -r '.session_id // empty')
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
[ -z "$sid" ] && exit 0

retro_dir="$HOME/.claude/prompt-retro"
counter="$retro_dir/.counters/$sid"
count=$(cat "$counter" 2>/dev/null || echo 0)
rm -f "$counter"

# 7日以上前の残骸カウンターを掃除
find "$retro_dir/.counters" -type f -mtime +7 -delete 2>/dev/null

# 短いセッション（応答5ターン未満）は振り返り対象外
[ "$count" -lt 5 ] && exit 0
[ -z "$transcript" ] || [ ! -f "$transcript" ] && exit 0

out="$retro_dir/$(date +%Y-%m-%d-%H%M)-${sid:0:8}.md"
prompt="~/.claude/skills/prompt-retro/SKILL.md を読み、その手順・出力フォーマットに従って transcript $transcript を解析し、プロンプト振り返りレポートを日本語で $out にWriteせよ。レポートファイルの作成以外の作業は不要。"

CLAUDE_PROMPT_RETRO=1 setsid nohup claude -p "$prompt" \
  --model claude-sonnet-5 \
  --allowedTools "Read,Grep,Write" \
  >/dev/null 2>&1 &

exit 0
