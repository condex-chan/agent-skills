# Upstream: mattpocock/skills

- Source: https://github.com/mattpocock/skills
- Commit: 04fee67571bc52ac58a0e59fc4924a13f61b50a6
- Imported: 2026-07-13（全ファイル検分済み・注入等の問題なし）

## Imported skills (26)

Model-invoked: grilling, domain-modeling, codebase-design, tdd, diagnosing-bugs,
prototype, research, resolving-merge-conflicts, two-axis-review

User-invoked: grill-me, grill-with-docs, handoff, teach, writing-great-skills,
ask-matt, setup-matt-pocock-skills, to-spec, to-tickets, triage, implement,
wayfinder, improve-codebase-architecture, writing-beats, writing-fragments,
writing-shape, loop-me（writing-* と loop-me はupstreamでは in-progress 扱い。
loop-me は2026-07-13の追加指示で導入 = 定型業務のワークフロー仕様を尋問で設計するスキル）

## Local modifications（更新時に再適用すること）

1. `code-review` → `two-axis-review` に改名（組み込み /code-review との名前衝突回避）
   - frontmatter の name と description のトリガー節を変更
   - 参照更新: implement/SKILL.md, tdd/SKILL.md, ask-matt/SKILL.md

## Not imported

- 上流の deprecated/ 全部、misc/（git-guardrails, setup-pre-commit, migrate-to-shoehorn,
  scaffold-exercises）、personal/（edit-article, obsidian-vault）、
  in-progress/ の claude-handoff, wizard, setup-ts-deep-modules

## 更新手順

上流を clone し、Local modifications を考慮しつつ差分を確認して手動で取り込む。
tracker連携スキル（to-spec/to-tickets/triage/wayfinder/two-axis-review）は
リポジトリごとに /setup-matt-pocock-skills の実行が前提。

## この公開リポジトリでの取り扱い

このリポジトリ（condex-chan/agent-skills）には、上記でインポートした26個のうち
以下13個のみを厳選して同梱している: grilling, grill-me, grill-with-docs, tdd,
diagnosing-bugs, codebase-design, domain-modeling, two-axis-review, handoff,
triage, to-spec, implement, setup-matt-pocock-skills。

残り13個（prototype, research, resolving-merge-conflicts, teach, writing-great-skills,
ask-matt, to-tickets, wayfinder, improve-codebase-architecture, writing-beats,
writing-fragments, writing-shape, loop-me）は個人運用向け・in-progress・他スキルとの
依存が強いなどの理由で今回は同梱を見送った。ライセンス表記は `LICENSE` の
「Third-party notices」節を参照。
