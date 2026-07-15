---
description: Rules for git operations and version control
---

# Git Workflow Rules

1. コミットメッセージは変更の「なぜ」を説明する
2. 大きな変更は論理的な単位でコミットを分割する
3. force pushやreset --hardの前に必ずユーザーに確認する
4. ブランチ名は目的がわかる命名にする（feature/, fix/, refactor/）
5. ブランチ掃除の前に必ず `git fetch origin` してからリモートの状態を基準にする（`git branch --merged origin/main`）
