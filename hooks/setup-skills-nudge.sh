#!/usr/bin/env bash
# PreToolUse(Skill): tracker連携スキル（mattpocock/skills由来）が issue tracker 未設定の
# リポジトリで呼ばれたら /setup-matt-pocock-skills の実行を促す。
# ブロックはしない（スキル側はローカルmarkdownトラッカー既定でも動けるため）。
set -euo pipefail

input=$(cat)
skill=$(printf '%s' "$input" | jq -r '.tool_input.skill // empty')

case "$skill" in
  to-spec|to-tickets|triage|wayfinder|two-axis-review) ;;
  *) exit 0 ;;
esac

root="${CLAUDE_PROJECT_DIR:-}"
if [ -z "$root" ]; then
  root=$(printf '%s' "$input" | jq -r '.cwd // "."')
fi

if [ -f "$root/docs/agents/issue-tracker.md" ]; then
  exit 0
fi

jq -n --arg s "$skill" '{
  systemMessage: ("/" + $s + ": issue tracker 未設定のリポジトリです（docs/agents/issue-tracker.md なし）。先に /setup-matt-pocock-skills の実行を推奨します"),
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    additionalContext: ("This repo has no docs/agents/issue-tracker.md, so /" + $s + " has no configured issue tracker. Tell the user that running /setup-matt-pocock-skills first is recommended (it configures the issue tracker, triage labels, and domain-doc layout), and ask whether to run it now or continue with the local-markdown default under .scratch/.")
  }
}'
