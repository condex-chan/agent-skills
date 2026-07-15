---
name: autopilot
description: ゴールを与えると完了まで自動実装する仕組み。要件確認→PRD/feature list生成→検証ゲート構築→ralph-loop起動の順で実行する。「オートパイロットで作って」「最後まで自動で実装して」「放置で完成させて」「/autopilot <ゴール>」でトリガー。長時間の自律実装、夜間実行、ゴール完遂型タスクに使用。
---

# Autopilot — ゴール完遂型自動実装

ゴールを受け取り、Anthropic 公式の長時間エージェントハーネス設計
（feature list + progress file + git + 検証ゲート）に従って
ralph-loop で完了まで自動実装する。

## Phase 1: 要件確認（ユーザーがいる間に済ませる）

AskUserQuestion で以下を確定させる（既に明確なら聞かない）:
1. **完了の定義** — 何が動けば「完成」か（検証可能な形で）
2. **スコープ除外** — やらないこと（feature invention 防止に最重要）
3. **検証方法** — テストコマンド / ブラウザ確認 / 手動手順のどれか
4. **上限** — max-iterations（デフォルト 30）とブランチ名。上限は事故時の遮断器なので初回実行前に必ず設定し、
   大きなゴールは小さめの上限（10前後）で試走してから広げる

ユーザーが「任せる」と言ったら合理的に仮定し、PRD の Assumptions に明記する。

## Phase 2: 足場の構築

1. git 確認: リポジトリでなければ `git init`、作業は `feature/<slug>` ブランチで
2. `docs/PRD.md` — ゴール・スコープ・除外・仮定・完了定義
3. `docs/features.json` — 機能リスト。形式:
   ```json
   [{
     "id": "F1",
     "priority": 1,
     "description": "新規チャットボタンで会話が作成される",
     "steps": ["UIを開く", "ボタンをクリック", "会話が作成されることを確認"],
     "passes": false
   }]
   ```
   **鉄則: ループ中は `passes` フィールド以外の編集禁止。** 機能の削除・書き換えで「完成」に見せかけることは不可。
4. `docs/progress.txt` — append-only セッションログ（イテレーションごとに追記）
5. **検証ゲート**: 1コマンドで合否が出る形にする。優先順:
   - 既存: `npm test` / `npx tsc --noEmit` / `npm run build`
   - なければ `scripts/verify.sh` を作成（ビルド+型+テスト+起動確認を束ねる）
   - UI 系は agent ブラウザ/Puppeteer での E2E 確認を steps に含める
6. ここまでを初回コミットする

## Phase 3: ループ起動

イテレーション手順は **`docs/LOOP_PROMPT.md` としてファイルに書き**、コマンド引数は短いポインタ文にする。
理由: プラグインは引数を bash eval に素通しするため、`1)` などの半角括弧・特殊文字で構文エラーになる。
引数は必ずダブルクォートで囲む。

**コマンド名は名前空間付き `/ralph-loop:ralph-loop`**（公式ドキュメントの `/ralph-loop` 表記では Unknown command になる）:

```
/ralph-loop:ralph-loop "docs/LOOP_PROMPT.md を読み、その手順に厳密に従って docs/PRD.md のゴールを自動実装する。完了宣言の条件も LOOP_PROMPT.md に従う。" --max-iterations 30 --completion-promise "AUTOPILOT COMPLETE"
```

### docs/LOOP_PROMPT.md テンプレート

```
# Autopilot イテレーション手順（毎イテレーション必ずこのファイルを読み従うこと）
1. ORIENT: git log --oneline -10 / docs/progress.txt 末尾 / docs/features.json を読み現状把握
2. PICK: passes:false の最小 priority の feature を1つだけ選ぶ
3. IMPLEMENT: 既存パターンに従い実装。features.json は passes 以外編集禁止。新機能の追加禁止
4. VERIFY: <検証コマンド> を実行。green になるまで次へ進まない
5. EVALUATE: Task ツールで独立レビュアー（fresh context のサブエージェント。別モデルなら尚可）に判定させる:
   「壊れている前提で検証せよ（ASSUME BROKEN）。feature <id> の steps を実際に実行し、
    観察した挙動のみで PASS / REJECT を判定。REJECT は修正可能な理由を列挙。コードを読んだ印象で判定しない」
   PASS → passes:true。REJECT → 理由に沿って修正し 4 に戻る。実装者自身の判断で passes:true にすることは禁止
6. COMMIT: feature 単位でコミット（なぜ、を書く）+ progress.txt に1-3行追記（REJECT された場合は理由も残す）
7. 同じ失敗（REJECT 含む）が3回続いたら、その feature は progress.txt に BLOCKED: <理由> を記録し revert して次へ
質問せず自分で判断し、根拠は progress.txt の Decisions に記録。
全 feature が passes:true（または BLOCKED 記録済み）になったら、最終監査として独立レビュアーに
features.json 全件を steps ベースで再検証させ、全件 PASS かつ検証ゲート green の時のみ
<promise>AUTOPILOT COMPLETE</promise> を出力。虚偽の宣言は禁止。
```

## ループ中の行動規約

- **質問しない**: ユーザー不在前提。判断は自分で下し、根拠を progress.txt の Decisions に記録
- **1イテレーション1feature**: まとめてやらない。クリーンな状態でイテレーションを終える
- **自己承認しない**: passes:true と完了宣言は独立レビュアーの PASS が前提。実装した本人の「良さそう」は判定に使わない（生成者と評価者の分離）
- **検証なしの passes:true は虚偽**: テスト出力・実行結果を確認してからフラグを変える
- **main に触れない**: merge / main への push はしない。成果は feature ブランチに積み、マージは人間の判断
- **環境を壊さない**: force push / reset --hard / 破壊的コマンドは禁止（rules 準拠）
- 完了後: 結果サマリー + BLOCKED 一覧 + REJECT 回数を報告し、PushNotification があれば通知
  （REJECT が一度も出ていないループは評価者が機能していない兆候として明記する）

## 中断・再開

- 中断: `/ralph-loop:cancel-ralph`
- 再開: features.json と progress.txt が状態を保持しているので、同じ `/ralph-loop` コマンドを再実行するだけ
- **レート制限で止まった場合**: 状態は全てファイルにあるので何も失われない
  - 同一セッションが残っている → リセット後に「LOOP_PROMPT.md の手順で続行」と送るだけ（Stop hook は生きている）
  - セッションを閉じた → 新セッションで起動コマンドを貼り直す（setup が状態ファイルを新 session_id で上書き）
  - 作業途中の未コミットファイルは消さない。次イテレーションの ORIENT が拾って続行する
- 完全放置で実行する場合は `ccd`（dangerous mode セッション）推奨。通常セッションでは permission prompt で止まる可能性がある

## 起動時の注意（2026-06-10 の教訓）

- **hook はセッション起動時にのみ登録される**。ralph-loop プラグインをインストールした直後の同一セッションでは Stop hook が無効 → ループは動かない。必ず新しいセッションで起動する
- **状態ファイルは CWD スコープ**（`.claude/ralph-loop.local.md`）。Stop hook はセッションの作業ディレクトリ基準で探すため、**対象プロジェクトのルートで Claude Code を起動**してから `/ralph-loop` を実行する
- 状態ファイルには session_id が記録され、他セッションの Stop には反応しない。再開時は同コマンドを再実行（古い状態ファイルは削除してよい）
