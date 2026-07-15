#!/bin/bash
# Stop hook: セッションの応答ターン数をカウントし、8ターン目に /prompt-retro を提案する（1回のみ）
input=$(cat)
sid=$(printf '%s' "$input" | jq -r '.session_id // empty')
[ -z "$sid" ] && exit 0

dir="$HOME/.claude/prompt-retro/.counters"
mkdir -p "$dir"
f="$dir/$sid"
count=$(( $(cat "$f" 2>/dev/null || echo 0) + 1 ))
printf '%s' "$count" > "$f"

if [ "$count" -eq 8 ]; then
  echo '{"systemMessage":"💡 応答8ターン経過 — /prompt-retro で「本来の初手プロンプト」を振り返る頃合いです"}'
fi
exit 0
