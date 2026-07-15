#!/usr/bin/env bash
# ~/.claude (と ~/CLAUDE.md) → このリポジトリへの一方向同期スクリプト。
#
# 選別リストに載っているファイル/ディレクトリだけをコピーし、公開用の
# サニタイズ置換を再適用する。commit / push はしない — 差分は人間が
# `git diff` で確認してから手動でコミットすること。
#
# 使い方: bash sync.sh   (このリポジトリのルートから、または任意の場所から実行可)
set -euo pipefail

SRC="$HOME/.claude"
DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ! -d "$SRC" ]; then
  echo "エラー: $SRC が見つかりません" >&2
  exit 1
fi

SKILLS=(
  grilling grill-me grill-with-docs tdd diagnosing-bugs codebase-design
  domain-modeling two-axis-review handoff triage to-spec implement
  setup-matt-pocock-skills autopilot graph-explore
  prompt-retro self-study takt
)
RULES=(general.md git-workflow.md anti-patterns.md security.md orchestration.md)
AGENT_FILES=(implementer.md deep-reasoner.md)
COMMAND_FILES=(lesson.md)
OUTPUT_STYLE_FILES=(sonnet-boost.md)

echo "== skills を同期 =="
mkdir -p "$DEST/skills"
for s in "${SKILLS[@]}"; do
  rm -rf "$DEST/skills/$s"
  cp -r "$SRC/skills/$s" "$DEST/skills/$s"
done

echo "== rules を同期 =="
mkdir -p "$DEST/rules"
for f in "${RULES[@]}"; do
  cp "$SRC/rules/$f" "$DEST/rules/$f"
done

echo "== agents を同期 =="
mkdir -p "$DEST/agents"
for f in "${AGENT_FILES[@]}"; do
  cp "$SRC/agents/$f" "$DEST/agents/$f"
done

echo "== commands を同期 =="
mkdir -p "$DEST/commands"
for f in "${COMMAND_FILES[@]}"; do
  cp "$SRC/commands/$f" "$DEST/commands/$f"
done

echo "== output-styles を同期 =="
mkdir -p "$DEST/output-styles"
for f in "${OUTPUT_STYLE_FILES[@]}"; do
  cp "$SRC/output-styles/$f" "$DEST/output-styles/$f"
done

echo "== hooks を同期 (*.sh すべて) =="
mkdir -p "$DEST/hooks"
for f in "$SRC"/hooks/*.sh; do
  cp "$f" "$DEST/hooks/$(basename "$f")"
done

echo "== ルートファイルを同期 =="
cp "$HOME/CLAUDE.md" "$DEST/CLAUDE.md"
cp "$SRC/RTK.md" "$DEST/RTK.md"
cp "$SRC/skills/UPSTREAM-mattpocock-skills.md" "$DEST/UPSTREAM-mattpocock-skills.md"

echo "== サニタイズ置換を再適用 =="

# auto-commit-config.sh: コメント内の内部事情に触れる文言を汎用化
sed -i -E 's/（オフライン・[^）]+スキップ）/（オフライン等で失敗しても静かにスキップ）/' \
  "$DEST/hooks/auto-commit-config.sh"

# self-study: 個人プロジェクトへの具体パスを汎用例に置換
sed -i -E 's#例: `/[a-zA-Z0-9_./-]+/tasks/lessons\.md` は `## \[YYYY-MM-DD\] <一言>` \+ 発生回数/原因/対策 の構成#例: `<project>/tasks/lessons.md` が独自の見出し構成を持つ場合はそれに従う#' \
  "$DEST/skills/self-study/SKILL.md"

# orchestration.md: 期間限定のCodex優遇セクションを丸ごと削除（見出しから次の見出しの直前まで）
sed -i '/^## 期間限定: Codex無料期間はガンガン使う/,/^## 運用ルール/{/^## 運用ルール/!d}' \
  "$DEST/rules/orchestration.md"

if ! grep -q '## この公開リポジトリでの取り扱い' "$DEST/UPSTREAM-mattpocock-skills.md"; then
  echo "警告: UPSTREAM-mattpocock-skills.md に「この公開リポジトリでの取り扱い」節がありません。上流ファイルで上書きされた可能性があるので手動で確認してください" >&2
fi

echo
echo "== git status --short =="
git -C "$DEST" status --short

echo
echo "== git diff --stat =="
git -C "$DEST" diff --stat

echo
echo "同期完了。commit / push は行っていません。上のdiffを確認してから手動でcommitしてください。"
