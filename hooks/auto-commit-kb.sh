#!/usr/bin/env bash
# SessionEnd フック: ~/knowledge-base（Stopフックkb-log-session.shが書き込む蓄積）に
# 変更があれば自動コミットする。push はベストエフォート（オフライン時は静かにスキップ）。
# auto-commit-config.sh と同じ流儀。
set -u
REPO="$HOME/knowledge-base"

git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
[ -n "$(git -C "$REPO" status --porcelain 2>/dev/null)" ] || exit 0

git -C "$REPO" add -A

# 秘密情報らしきパターンが staged に含まれていたら中止し、手動確認に委ねる
if git -C "$REPO" diff --cached | grep -qE 'sk-(ant|proj)-[A-Za-z0-9]{8}|ghp_[A-Za-z0-9]{20}|gho_[A-Za-z0-9]{20}|AKIA[0-9A-Z]{16}|xox[bp]-|-----BEGIN [A-Z ]*PRIVATE KEY'; then
  git -C "$REPO" reset -q
  echo "[auto-commit-kb] 秘密情報らしき文字列を検出したためコミットを中止しました。~/knowledge-base で git diff を確認してください" >&2
  exit 0
fi

git -C "$REPO" commit -q -m "auto: knowledge-baseの自動バックアップ ($(hostname) $(date '+%Y-%m-%d %H:%M'))" || exit 0

# 他ホストが先にpushしていても分岐しないよう、push前にrebaseで追従する
# （rebase衝突時はabortしてpushを見送り、次回以降の手動解消に委ねる）
if ! GIT_SSH_COMMAND="ssh -o ConnectTimeout=5 -o BatchMode=yes" \
  git -C "$REPO" pull --rebase -q origin main >/dev/null 2>&1; then
  git -C "$REPO" rebase --abort >/dev/null 2>&1 || true
fi

GIT_SSH_COMMAND="ssh -o ConnectTimeout=5 -o BatchMode=yes" \
  git -C "$REPO" push -q origin main >/dev/null 2>&1 || true

exit 0
