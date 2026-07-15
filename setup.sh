#!/usr/bin/env bash

set -u

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${AGENT_SKILLS_DIR:-$HOME/.agents/skills}"
VENDOR="$REPO_DIR/.vendor"
EXPECTED_BUNDLED=18
EXPECTED_TOTAL=21

warn() {
  printf '警告: %s\n' "$*" >&2
}

setup_kill_ai_slop() {
  local source_dir="$VENDOR/kill-ai-slop-src"
  local skill_dir="$source_dir/skill"

  if [ -d "$source_dir/.git" ]; then
    if ! git -C "$source_dir" pull --ff-only; then
      warn "kill-ai-slop の更新に失敗しました。既存の取得物で続行します。"
    fi
  else
    if [ -e "$source_dir" ]; then
      warn "$source_dir はGitリポジトリではありません。退避または削除して再実行してください。"
      return 1
    fi
    if ! git clone --depth 1 https://github.com/yetone/kill-ai-slop "$source_dir"; then
      warn "kill-ai-slop の取得に失敗しました。"
      return 1
    fi
  fi

  if [ ! -f "$skill_dir/SKILL.md" ]; then
    warn "kill-ai-slop の skill/SKILL.md が見つかりません。"
    return 1
  fi
  if [ -e "$TARGET/kill-ai-slop" ] && [ ! -L "$TARGET/kill-ai-slop" ]; then
    warn "$TARGET/kill-ai-slop はsymlinkではありません。退避して再実行してください。"
    return 1
  fi
  if ! ln -sfn "$skill_dir" "$TARGET/kill-ai-slop"; then
    warn "kill-ai-slop のsymlink作成に失敗しました。"
    return 1
  fi
}

setup_gist_skill() {
  local name="$1"
  local description="$2"
  local source_url="$3"
  local title="$4"
  local skill_dir="$VENDOR/generated/$name"
  local references_dir="$skill_dir/references"
  local source_file="$references_dir/source.md"
  local temporary_file="$source_file.tmp.$$"

  if ! mkdir -p "$references_dir"; then
    warn "$name の生成先を作成できませんでした。"
    return 1
  fi

  if ! curl -fsSL "$source_url/raw" -o "$temporary_file"; then
    rm -f "$temporary_file"
    warn "$name の出典Gistを取得できませんでした。"
    return 1
  fi
  if [ ! -s "$temporary_file" ]; then
    rm -f "$temporary_file"
    warn "$name の出典Gistが空でした。"
    return 1
  fi
  if ! mv "$temporary_file" "$source_file"; then
    rm -f "$temporary_file"
    warn "$name の出典本文を保存できませんでした。"
    return 1
  fi

  if ! cat > "$skill_dir/SKILL.md" <<EOF
---
name: $name
description: "$description"
---

# $title

## 適用方法

\`references/source.md\` を読み、その規範を適用する。

このスキルはオプトインで運用し、ユーザーが明示的に指示した場合にのみ適用する。

## 出典

[$source_url]($source_url) からセットアップ時に取得した本文を
\`references/source.md\` に保存している。
EOF
  then
    warn "$name のSKILL.mdを生成できませんでした。"
    return 1
  fi

  if [ -e "$TARGET/$name" ] && [ ! -L "$TARGET/$name" ]; then
    warn "$TARGET/$name はsymlinkではありません。退避して再実行してください。"
    return 1
  fi
  if ! ln -sfn "$skill_dir" "$TARGET/$name"; then
    warn "$name のsymlink作成に失敗しました。"
    return 1
  fi
}

if ! mkdir -p "$TARGET"; then
  printf 'エラー: ターゲットディレクトリを作成できません: %s\n' "$TARGET" >&2
  exit 1
fi

bundled_count=0
expected_names=()
for skill_dir in "$REPO_DIR"/skills/*/; do
  name="$(basename "$skill_dir")"
  expected_names+=("$name")
  if [ ! -f "${skill_dir}SKILL.md" ]; then
    printf 'エラー: 同梱スキル %s にSKILL.mdがありません。\n' "$name" >&2
    exit 1
  fi
  if [ -e "$TARGET/$name" ] && [ ! -L "$TARGET/$name" ]; then
    printf 'エラー: %s はsymlinkではありません。退避して再実行してください。\n' \
      "$TARGET/$name" >&2
    exit 1
  fi
  if ! ln -sfn "${skill_dir%/}" "$TARGET/$name"; then
    printf 'エラー: 同梱スキル %s のsymlink作成に失敗しました。\n' "$name" >&2
    exit 1
  fi
  bundled_count=$((bundled_count + 1))
done

if [ "$bundled_count" -ne "$EXPECTED_BUNDLED" ]; then
  printf 'エラー: 同梱スキル数が期待値と異なります（実際: %d、期待: %d）。\n' \
    "$bundled_count" "$EXPECTED_BUNDLED" >&2
  exit 1
fi

vendor_failures=0
kill_ai_slop_result="失敗"
japanese_tech_writing_result="失敗"
cognitive_rhythm_writing_result="失敗"

if mkdir -p "$VENDOR"; then
  if setup_kill_ai_slop; then
    kill_ai_slop_result="成功"
  else
    vendor_failures=$((vendor_failures + 1))
  fi

  if setup_gist_skill \
    "japanese-tech-writing" \
    "日本語の技術文書・書籍原稿の文章規範。整形（一文一行、引用ブロック、脚注、コラム記法）、段落と論証の構成、論証の厳密さ、読み手の負荷の管理、視点と語り、演出の抑制、LLMっぽい空句の禁止、冗長の排除を定める。※オプトイン運用: ユーザーが明示的に指示した時のみ適用する。" \
    "https://gist.github.com/k16shikano/fd287c3133457c4fd8f5601d34aa817d" \
    "日本語技術文書の文章規範"; then
    japanese_tech_writing_result="成功"
  else
    vendor_failures=$((vendor_failures + 1))
  fi

  if setup_gist_skill \
    "cognitive-rhythm-writing" \
    "説明的な文章に緩急を設計するための規範。緩急を認知モードの切替と未回収の緊張の管理として扱う。※オプトイン運用: ユーザーが明示的に指示した時のみ適用する。" \
    "https://gist.github.com/k16shikano/eb2929f13ed19c97188393d297be8432" \
    "認知リズムを生むための日本語ライティング規範"; then
    cognitive_rhythm_writing_result="成功"
  else
    vendor_failures=$((vendor_failures + 1))
  fi
else
  warn "ベンダー取得物の保存先を作成できません: $VENDOR"
  vendor_failures=3
fi

# 期待する21スキル名だけを数える（会社マシンに既存の別スキルがあっても影響しない）
resolved_count=0
for name in "${expected_names[@]}" kill-ai-slop japanese-tech-writing cognitive-rhythm-writing; do
  if [ -f "$TARGET/$name/SKILL.md" ]; then
    resolved_count=$((resolved_count + 1))
  fi
done

printf '\n=== セットアップ結果 ===\n'
printf '同梱スキル: %d/%d\n' "$bundled_count" "$EXPECTED_BUNDLED"
printf 'kill-ai-slop: %s\n' "$kill_ai_slop_result"
printf 'japanese-tech-writing: %s\n' "$japanese_tech_writing_result"
printf 'cognitive-rhythm-writing: %s\n' "$cognitive_rhythm_writing_result"
printf 'SKILL.md解決数: %d/%d\n' "$resolved_count" "$EXPECTED_TOTAL"

if [ "$resolved_count" -eq "$EXPECTED_TOTAL" ]; then
  printf '検証: %d/%d（成功）\n' "$resolved_count" "$EXPECTED_TOTAL"
else
  warn "SKILL.md解決数が期待値と一致しません。"
fi

printf '次: 作業対象のプロジェクトルートにAGENTS.mdをコピーしてください。\n'

if [ "$vendor_failures" -gt 0 ] || [ "$resolved_count" -ne "$EXPECTED_TOTAL" ]; then
  exit 1
fi
