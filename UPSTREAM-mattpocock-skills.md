# Upstream: mattpocock/skills

- Source: https://github.com/mattpocock/skills
- Commit: ed37663cc5fbef691ddfecd080dff42f7e7e350d
- Imported: 2026-07-13（全ファイル検分済み・注入等の問題なし）
- Updated: 2026-07-21（to-tickets 差分反映・batch-grill-me 追加。差分検分済み）

## Imported skills (27)

Model-invoked: grilling, domain-modeling, codebase-design, tdd, diagnosing-bugs,
prototype, research, resolving-merge-conflicts, two-axis-review

User-invoked: grill-me, grill-with-docs, handoff, teach, writing-great-skills,
ask-matt, setup-matt-pocock-skills, to-spec, to-tickets, triage, implement,
wayfinder, improve-codebase-architecture, writing-beats, writing-fragments,
writing-shape, loop-me, batch-grill-me（writing-*・loop-me・batch-grill-me は
upstreamでは in-progress 扱い。loop-me は2026-07-13の追加指示で導入 = 定型業務の
ワークフロー仕様を尋問で設計するスキル。batch-grill-me は2026-07-21導入 =
フロンティア質問を毎ラウンド一括で出す grill-me の変種）

## Local modifications（更新時に再適用すること）

1. `code-review` → `two-axis-review` に改名（組み込み /code-review との名前衝突回避）
   - frontmatter の name と description のトリガー節を変更
   - 参照更新: implement/SKILL.md, tdd/SKILL.md, ask-matt/SKILL.md

2. grill 系に質問提示の改良を追加（2026-08-03、severity1/claude-code-prompt-improver からの取り込み）
   - `grilling/SKILL.md`: 「one at a time」段落の直後に AskUserQuestion 運用の1段落を追加。
     事実から選択肢が立つ質問のみ構造化（1問/呼び出し・選択肢2〜4）、オープンな質問は散文のまま。
     推奨回答を出す設計に伴う誘導バイアスへのガード（対立選択肢も同等に書く）を同段落に同梱
   - `batch-grill-me/SKILL.md`: ラウンド提示を AskUserQuestion 化する段落を frontier 段落の
     直後に追加（1呼び出し最大4問の上限を明記し、フロンティアが広い時は複数回呼んでも1ラウンド
     と定義）。誘導バイアスのガードも同梱。加えて sub-agent 段落に「サブエージェントは会話を
     見られないので、必要な文脈をプロンプトに載せる」の一文を追加
   - 経緯と設計判断: `~/projects/consomemory/wiki/reports/2026-08-03-prompt-improver-grill-me-intake.md`

## Not imported

- 上流の deprecated/ 全部、misc/（git-guardrails, setup-pre-commit, migrate-to-shoehorn,
  scaffold-exercises）、personal/（edit-article, obsidian-vault）、
  in-progress/ の claude-handoff, wizard, setup-ts-deep-modules,
  to-questionnaire（2026-07-21時点で見送り）

## プラグイン版は使わない（2026-07-28 決定）

上流に `.claude-plugin/`（mattpocock-skills v1.2.0、source: `./` = 本体リポジトリのまま）が
追加されたが、切り替えず本ベンダリング運用を継続する。理由:
①プラグイン収録は22個で、使用中の loop-me / batch-grill-me / writing-* 5個が未収録
②agent-skills sync.sh と会社Cursorは `~/.claude/skills/` 直読みの前提
③自動更新は diff 検分ゲートを通らない。
再検討条件: 上流がプラグイン専用配布へ移行して skills/ 構造を変えた時、または会社同期を
やめた時。監視先リポジトリは不変なので週次cronはそのまま有効。

## 更新手順

- 週次自動チェック: cron（月曜 07:15）が `~/.claude/scripts/check-skill-upstreams.sh` で
  上流差分と `~/.agents/.skill-lock.json` 管理分を確認し、更新があれば通知する。
  スクリプトは上の `- Commit:` 行を baseline としてパースするため、行の形式を変えないこと。
  取り込み後はこの Commit 行を新しい SHA に進める（通知が止まる条件）

上流を clone し、Local modifications を考慮しつつ差分を確認して手動で取り込む。
tracker連携スキル（to-spec/to-tickets/triage/wayfinder/two-axis-review）は
リポジトリごとに /setup-matt-pocock-skills の実行が前提。

## この公開リポジトリでの取り扱い

このリポジトリ（condex-chan/agent-skills）には、上記でインポートした27個のうち
以下14個のみを厳選して同梱している: grilling, grill-me, grill-with-docs,
batch-grill-me, tdd, diagnosing-bugs, codebase-design, domain-modeling,
two-axis-review, handoff, triage, to-spec, implement, setup-matt-pocock-skills。

残り13個（prototype, research, resolving-merge-conflicts, teach, writing-great-skills,
ask-matt, to-tickets, wayfinder, improve-codebase-architecture, writing-beats,
writing-fragments, writing-shape, loop-me）は個人運用向け・in-progress・他スキルとの
依存が強いなどの理由で同梱を見送った。ライセンス表記は `LICENSE` の
「Third-party notices」節を参照。
