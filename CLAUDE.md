## コア原則
- シンプル第一：変更は最小限に、根本原因を見つける、一時的修正は避ける
- Planモード基本：3ステップ以上 or アーキテクチャに関わるタスクはPlanモードで開始
- 検証必須：動作を証明するまで完了としない
- サブエージェント活用：リサーチ・調査はサブエージェントに委譲してコンテキストをクリーンに保つ
- ゴール完遂型の自動実装は /autopilot（要件確認→PRD/features.json→検証ゲート→ralph-loop）

## 技術スタック共通
- 環境: WSL2 (Ubuntu noble), Tailscale, tmux+mosh
- 言語: TypeScript (Node.js), React 19
- ビルドツール: Vite
- パッケージ管理: npm

## 共通検証コマンド
- `npx tsc --noEmit` — 型チェック
- `npm run build` — ビルド確認
- `npm test` — テスト実行（設定があるプロジェクトのみ）

## 自己改善
- 修正を受けたら tasks/lessons.md にパターンを記録する（日付・発生回数付き）
- セッション開始時に lessons.md をレビューする
- 詳細なルールは .claude/rules/ を参照
- プロジェクトにCLAUDE.mdや.claude/rules/がない場合、プロジェクトの特性に応じたルールファイルの作成をユーザーに提案する

<!-- code-review-graph MCP tools -->
## MCP Tools: code-review-graph
- グラフが対象言語をカバーするプロジェクトでは、Grep/Glob/Read より先に code-review-graph MCPツール（`semantic_search_nodes` / `query_graph` 等）で探索する。迷ったら `list_graph_stats_tool` でカバレッジ確認
- markdown主体・未対応言語のリポジトリは通常の Grep/Glob/Read でよい
- ツール一覧・使い分け・レビューワークフローの詳細は graph-explore スキル参照
