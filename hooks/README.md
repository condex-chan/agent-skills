# hooks/

Claude Code の hooks 機能用スクリプト集。単体では何もしない — `settings.json`
（`~/.claude/settings.json` またはプロジェクトの `.claude/settings.json`）に
配線して初めて動作する。各スクリプトはstdinでJSON入力を受け取り、stdout/stderrに
JSONを返すことでClaude Codeの挙動に介入する。

## 各スクリプトの役割

| スクリプト | フック種別 | 役割 |
|---|---|---|
| `guard-sensitive-files.sh` | `PreToolUse` | ファイル書き込み系ツールの `tool_input.file_path`/`path` を見て、`.env`/`credentials`/`secret`/`.pem`/`.key`/`id_rsa` 等の名前を含むファイルへの書き込みをブロックする |
| `setup-skills-nudge.sh` | `PreToolUse`（Skillツール） | issue tracker連携が前提のスキル（to-spec/to-tickets/triage/wayfinder/two-axis-review等）が呼ばれた際、リポジトリに issue tracker 設定ドキュメントが無ければセットアップスキルの実行を促す。ブロックはしない |
| `precompact-context.sh` | `PreCompact` | コンテキスト圧縮（compaction）の直前に、要約へ必ず含めるべき観点（現在のタスク・未完了ステップ・発見した問題・重要な制約・教訓化すべき事項）をsystemMessageとして注入する |
| `prompt-retro-nudge.sh` | `Stop` | セッション内の応答ターン数をカウントし、8ターン目に一度だけ「振り返りスキルを使う頃合い」を提案する |
| `prompt-retro-sessionend.sh` | `SessionEnd` | 一定以上の長さのセッション終了時、バックグラウンドで別セッションを起動し、transcriptからプロンプトの振り返りレポートを自動生成する（`prompt-retro` スキルに依存） |
| `auto-commit-config.sh` | `SessionEnd` | 設定ディレクトリ（`~/.claude` 相当）に追跡中の変更があれば自動コミットする。ステージ済み差分に秘密情報らしき文字列（APIキー・秘密鍵等）を検出した場合はコミットを中止する。pushはベストエフォート（失敗しても無視） |
| `auto-commit-kb.sh` | `SessionEnd` | ナレッジベース用リポジトリ（`~/knowledge-base`。パスはスクリプト冒頭の `REPO` で変更可）に変更があれば自動コミットする。秘密情報検出時の中止は `auto-commit-config.sh` と同じ。push前に `pull --rebase` で他ホストの先行pushへ追従し、rebase衝突時はabortしてpushを見送る |

## settings.json への配線例

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/guard-sensitive-files.sh" }
        ]
      },
      {
        "matcher": "Skill",
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/setup-skills-nudge.sh" }
        ]
      }
    ],
    "PreCompact": [
      {
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/precompact-context.sh" }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/prompt-retro-nudge.sh" }
        ]
      }
    ],
    "SessionEnd": [
      {
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/prompt-retro-sessionend.sh" },
          { "type": "command", "command": "bash ~/.claude/hooks/auto-commit-config.sh" }
        ]
      }
    ]
  }
}
```

パスは実際の配置に合わせて書き換えること。`auto-commit-config.sh` はconfigディレクトリ
自体がgit管理下にあることを前提とする。`prompt-retro-sessionend.sh` は `prompt-retro`
スキルおよび `claude` CLI が `PATH` 上にあることを前提とする。
