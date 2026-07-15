#!/bin/bash
# PreCompact hook: Guide context preservation during compaction
cat <<'JSON'
{"systemMessage":"【コンパクション保持ガイド】以下を必ず要約に含めること: (1) 現在のタスク目的と完了状態 (2) 未完了ステップ (3) 発見した問題・バグ (4) ユーザーの重要な指示・制約 (5) lessons.mdに記録すべき教訓"}
JSON
