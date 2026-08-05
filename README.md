# agent-skills

自分（condex-chan）が Claude Code 上で育てているスキル・ルール・エージェント定義・
hooks のうち、公開しても差し支えない部分だけを選んでまとめた設定集。会社の Cursor
環境からも同じ知見を読み込めるようにするためのステージングリポジトリ。

同じような構成でAIコーディングエージェントを運用したい人の参考にもなるかもしれない
という副次的な目的もあるが、一次的な用途は自分用。

## 収録物一覧

### skills/（19個）

| スキル | 何をするか |
|---|---|
| `grilling` | 計画・決定・アイデアを容赦なく問い詰めて鍛える（モデル起動） |
| `grill-me` | 計画・設計を鍛えるための容赦ない面談（手動起動） |
| `grill-with-docs` | `grill-me` と同様の面談に加え、ADRと用語集を並行して作成する |
| `batch-grill-me` | 前提が解決済みの質問（フロンティア）を毎ラウンド一括で問う `grill-me` の変種 |
| `tdd` | テスト駆動開発（Red-Green-Refactor）で機能実装・バグ修正を進める |
| `diagnosing-bugs` | 難しいバグやパフォーマンス劣化を切り分ける診断ループ |
| `codebase-design` | 深いモジュール設計のための共通語彙（インターフェース設計・境界の置き方） |
| `domain-modeling` | プロジェクトのドメインモデル・用語・ADRを構築し研ぎ澄ます |
| `two-axis-review` | 差分を「規約準拠」と「仕様一致」の2軸で並列レビューする |
| `handoff` | 現在の会話を次のエージェント向けの引き継ぎ文書に圧縮する |
| `triage` | Issue/外部PRをカテゴライズ→検証→必要なら尋問→ブリーフ化するステートマシン |
| `to-spec` | 会話をそのままスペック化してissue trackerへ公開する（尋問なし） |
| `implement` | スペック/チケットに基づいて実装を進める |
| `setup-matt-pocock-skills` | 他のエンジニアリング系スキルの前提（issue tracker・triageラベル・ドメインdocレイアウト）を初回セットアップする |
| `autopilot` | ゴールを渡すと要件確認→PRD生成→検証ゲート→自動実装ループまで進める |
| `graph-explore` | code-review-graph MCPツールの使い分けリファレンス |
| `prompt-retro` | セッションの経過を証拠に「本来の初手プロンプト」を逆算する振り返り |
| `self-study` | 夜間cronでツールエラーの再発パターンを検出し教訓化する自己学習 |
| `takt` | TAKT ピースエンジン。ピースYAMLに従うマルチエージェントオーケストレーション |

### その他

- `rules/` — 汎用ルール5本: `general.md` / `git-workflow.md` / `anti-patterns.md` /
  `security.md` / `orchestration.md`
- `agents/` — サブエージェント定義2本: `implementer.md`（実装担当） /
  `deep-reasoner.md`（設計・原因究明担当）
- `commands/` — スラッシュコマンド1本: `lesson.md`（lessons.md の棚卸し）
- `output-styles/` — 出力スタイル1本: `sonnet-boost.md`
- `hooks/` — hooks用スクリプト7本。役割と配線方法は `hooks/README.md` 参照
- `CLAUDE.md` / `AGENTS.md` — ルート直下のルール束ね（後述）
- `RTK.md` — RTK (Rust Token Killer) というBashコマンド圧縮CLIの使い方リファレンス
- `UPSTREAM-mattpocock-skills.md` — 同梱スキルのうちmattpocock/skills由来のものの取り込み経緯

## Cursorでの導入手順

**全自動セットアップ**: エージェントに `SETUP.md` を読ませて実行させる（実体は
`bash setup.sh`）。以下は手動で導入する場合の手順。

1. `git clone` する
2. `skills/` を `~/.agents/skills/`（ユーザー全体に適用したい場合）または対象プロジェクトの
   `.agents/skills/`（プロジェクト限定にしたい場合）へ symlink する
   ```bash
   ln -s /path/to/agent-skills/skills/<skill名> ~/.agents/skills/<skill名>
   ```
3. `AGENTS.md` を対象プロジェクトのルートにコピーするか、Cursor設定の
   User Rules に貼り付ける

Cursorは `AGENTS.md` は読むが `CLAUDE.md` は読まないため、ツール横断のルールは
`AGENTS.md` 側にまとめてある。

## Claude Codeでの導入手順

1. `skills/` 配下の各スキルディレクトリを `~/.claude/skills/` へ symlink する
2. `rules/` 配下の各ファイルを `~/.claude/rules/` へ配置する
3. `hooks/` はコピーするだけでは動かない。`settings.json` への配線が必要。
   配線例は `hooks/README.md` を参照
4. `agents/`・`commands/`・`output-styles/` も同名のディレクトリへ配置すれば
   そのまま使える

## 運用ポリシー

- 更新は自宅環境（このリポジトリの原本である `~/.claude` が存在するマシン）からのみ行う
- 更新手順: `sync.sh` を実行 → 表示される `git diff` を人間が確認 → 問題なければ
  手動で commit・push
- **利用側マシン（会社のCursor環境など）からは pull only。push はしない**

## 出典・ライセンス

MITライセンス（`LICENSE` 参照）。同梱スキルのうち14個は
[mattpocock/skills](https://github.com/mattpocock/skills)（MIT）からの移入。
取り込み経緯・ローカル変更点・同梱しなかったものは `UPSTREAM-mattpocock-skills.md`
を参照。`takt` スキルの中身（pieces/personas/knowledge等）は
[takt](https://www.npmjs.com/package/takt) npmパッケージ同梱物（MIT）の再配布。
いずれも上流ライセンス全文は `LICENSE` の Third-party notices 節に含めてある。

なお、普段使っているスキルのうち以下は**出典側のライセンスが未指定・未確認のため
同梱していない**（ライセンス不明 = 再配布権なし、の基準で統一）:

- `kill-ai-slop` — [yetone/kill-ai-slop](https://github.com/yetone/kill-ai-slop) 由来。
  使う場合は `npx skills add yetone/kill-ai-slop` で本家から導入する
- `japanese-tech-writing` / `cognitive-rhythm-writing` — 鹿野桂一郎氏
  （k16shikano）の公開Gistを出典とする翻案のため、許諾が確認できるまで非同梱

これら3スキルは `setup.sh` が出典元から自動取得してローカル構築する（`SETUP.md` 参照）。

## 環境依存の注記

以下のスキル/ドキュメントは特定の外部ツールやインフラが前提になっており、
それが無い環境では機能しない（読み物として参考にする分には問題ない）。

- `autopilot` — `ralph-loop` プラグインの導入が前提
- `graph-explore` — `code-review-graph` MCPサーバーの導入が前提
- `self-study` — cron等での夜間バッチ実行が前提
- `takt` — `takt` CLI（マルチエージェントオーケストレーションツール）の導入が前提
- `RTK.md` — `rtk` CLI（Bashコマンド圧縮プロキシ）の導入が前提
