---
name: self-study
description: 夜間cronから起動される自己学習スキル。前日〜当日のツールエラー失敗パターンを再発判定し、教訓化する。CLAUDE_SELF_STUDY=1環境で自動実行される。手動起動は通常不要。
---

# Self Study — 夜間の失敗再勉強

`~/.claude/self-improve/nightly-study.sh`（cron 03:30）から `claude -p --model claude-sonnet-5` で起動される。決定論的スクリプト `mine-failures.py` が集めたツールエラーをクラスタリングし、**単発ではなく再発しているパターンだけ**を教訓化して `lessons.md` / プロジェクト側 `tasks/lessons.md` に還流する。ルール（`~/.claude/rules/`、CLAUDE.md）への昇格は提案するだけで、直接編集はしない。

## 事前に知っておくこと: lessons.md の実フォーマット

`~/.claude/lessons.md` は本スキル設計前から実運用されているファイル（`~/tasks/lessons.md` としてsymlink、git管理下）。**新規に「## アクティブ教訓」節を作るのではなく、既存の構成を踏襲する**:

- `## Active Lessons` 節に以下の形式でエントリを追記する:
  ```markdown
  ### [YYYY-MM-DD] 教訓のタイトル
  - 発生回数: N
  - 最終発生: YYYY-MM-DD
  - ステータス: observation | recurring | promoted → rules/xxx.md
  - コンテキスト: どういう状況で発生したか
  ```
- 既に同じ問題を指すエントリがあれば新規追加ではなく **発生回数をインクリメントし最終発生日を更新**する（タイトル・本文が完全一致でなくても、同じ根本原因を指していれば同一エントリとして扱う）
- 発生回数が3回以上になったら「.claude/rules/ への昇格を検討」の旨をコンテキスト欄かレポートに書き添える（実際の昇格・rules編集はしない。提案のみ）
- 卒業（再発しなくなった教訓の撤去）は `## Graduated (定着済み・削除)` 節に移す:
  ```markdown
  ### [初回日] 教訓のタイトル
  - 卒業日: YYYY-MM-DD
  - 理由: 1ヶ月以上違反なし / 14日間再発なしのため自動卒業 / 不要と判断
  ```

`Active Lessons` は **最大15項目・80行以内**（このファイルは `~/.claude/CLAUDE.md` から `@lessons.md` で全セッションに自動ロードされるため、肥大化はコンテキスト予算を直接圧迫する）。超えたら発生回数が少ない/最終発生が古いものから `Graduated` へ移す。

## 手順

### 1. 入力を読む

- 当日の `~/.claude/self-improve/failures/YYYY-MM-DD-summary.md`（パターン一覧）と同日の `failures/YYYY-MM-DD.jsonl`（生データ、project/tool/input_summary/errorの詳細確認用）
- `~/.claude/self-improve/ledger.md`（シグネチャ台帳。なければこの実行時に新規作成してよい。テーブル定義は手順4参照）
- 直近24時間の `~/.claude/prompt-retro/*.md`（ユーザー訂正・手戻りの記録。ツールエラーとは別軸の教訓源）
- 現行 `~/.claude/lessons.md`（Active Lessons の既存エントリと突き合わせる）
- failures の `project` フィールドから関連しそうなプロジェクトを特定し、該当プロジェクトの `tasks/lessons.md` があれば読む（プロジェクトごとに見出し・粒度の慣習が違うことがあるので、そのプロジェクトの既存フォーマットに合わせて追記する。例: `<project>/tasks/lessons.md` が独自の見出し構成を持つ場合はそれに従う）

### 2. クラスタリングと再発判定

- `failures/YYYY-MM-DD-summary.md` は既にエラーシグネチャ（先頭行を `<ID>`/`<PATH>`/`<N>` で正規化したもの）でグルーピング済み。これを起点に使う
- **再発の判定基準**: 同一シグネチャが
  - 2日以上にわたって出現（`ledger.md` の初出日と当日が異なる）、または
  - 累計3件以上（当日summaryの件数、または ledger.md の累計件数との合算）
  のいずれかを満たせば「再発」とする
- 単発（初出日=当日、累計2件以下）は `ledger.md` に `new`/`watching` として記録するだけで、lessons.mdやtasks/lessons.mdへの教訓化はしない

### 3. 教訓化（再発パターンのみ）

**意図的な失敗は教訓化しない。** 判断基準:
- テストや動作確認のための意図的な失敗コマンド（例: 存在しないパスを試して挙動確認、わざと不正な入力を投げて例外処理を確認）
- ユーザーによる意図的な却下・拒否（`The user doesn't want to proceed` 等、権限確認で人間が明示的にNoと言ったケース）
- 探索的な試行錯誤の一部として想定内に失敗し、直後に別アプローチへ切り替えている（`input_summary`/`error` の前後の流れから、同じ間違いを繰り返しているのか、意図的な探索の一環かを判断する。当日jsonlの前後行やprompt-retroレポートを参照してよい）

上記に該当しない、**同じ原因で繰り返し引っかかっている**パターンだけを教訓化する:
- プロジェクト固有の原因（特定のファイル・コマンド・設定に起因） → そのプロジェクトの `tasks/lessons.md` に追記
- プロジェクト横断の原因（複数プロジェクトで再現、またはワークフロー・ツール利用習慣に起因） → `~/.claude/lessons.md` の `Active Lessons` に追記（手順の「事前に知っておくこと」節のフォーマットに従う）

### 4. `ledger.md` を更新

`~/.claude/self-improve/ledger.md`（Markdownテーブル、なければヘッダごと新規作成）:

```markdown
# Self-Study Ledger

| シグネチャ | 初出日 | 最終出現日 | 累計件数 | 状態 | 備考 |
|---|---|---|---|---|---|
| `Exit code <N>` | 2026-07-01 | 2026-07-11 | 13 | watching | Bash中心、原因バラバラで単一教訓化は保留 |
```

- 状態は `new`(初出) / `watching`(再発だが教訓化見送り中) / `lessoned`(教訓化済み) / `resolved`(14日間再発なし) のいずれか
- 当日新規に見たシグネチャは `new` で追加、既存シグネチャは累計件数・最終出現日を更新
- 教訓化した（手順3実行済み）シグネチャは状態を `lessoned` に更新し、備考に還流先（`lessons.md` か `<project>/tasks/lessons.md`）を書く
- **14日間再発しないパターンは `resolved` にし、対応する教訓を lessons.md の `Graduated` 節（またはプロジェクト側 tasks/lessons.md の卒業相当の記述）へ移す**（教訓の肥大化を防ぐ自己剪定）

### 5. `reports/YYYY-MM-DD.md` を生成

見出し構成は固定でこの順（`session-tips.sh` が「## ルール変更提案」節をgrep判定に使うため見出し文言を厳守すること）:

```markdown
# 自己学習レポート YYYY-MM-DD

## 本日の失敗概況
<総件数・総セッション数・目立った傾向を2-3文>

## 再発パターン
<手順2で「再発」判定したシグネチャの一覧。単発は含めない>

## 教訓化した項目
<手順3で追記/更新したlessons.md・tasks/lessons.mdのエントリ一覧（差分の要約）>

## ルール変更提案
<`~/.claude/rules/` や CLAUDE.md（グローバル・各プロジェクト）を変えるべきと判断した場合はここに箇条書きで書く。直接編集は絶対に行わない。提案がなければ「特になし」の1行のみ>

## resolved にした項目
<手順4で resolved にしたシグネチャと、対応する教訓の卒業先>
```

### 6. 禁止事項（絶対厳守）

このスキルが**書き込んでよいファイルは以下のみ**:
- `~/.claude/lessons.md`
- `~/.claude/self-improve/ledger.md`
- `~/.claude/self-improve/reports/*.md`
- 各プロジェクトの `tasks/lessons.md`

**`~/.claude/rules/` 配下、`~/.claude/CLAUDE.md`、各プロジェクトの `CLAUDE.md` の編集は禁止**。改善の余地があると判断しても、手順5の「ルール変更提案」節に書くだけにとどめ、人間の承認を待つ。

### 7. lessons.md の容量管理（再掲）

`~/.claude/lessons.md` の `Active Lessons` 節は **最大15項目・80行以内**を維持する。追記の結果これを超える場合は、発生回数が少なく最終発生が古いエントリから `Graduated` 節へ移してから終える。
