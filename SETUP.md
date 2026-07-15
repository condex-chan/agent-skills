# AIエージェント向けセットアップ手順

この文書はAIコーディングエージェント（Cursor等）がそのまま実行するための手順書。

## 1. 前提チェック

以下のコマンドが利用できることを確認する。

```bash
command -v git
command -v curl
command -v bash
```

あわせて、`github.com` と `gist.github.com` に到達できることを確認する。会社の
ネットワークでプロキシが必要な場合は、先にGitとcurlのプロキシ設定を完了する。

```bash
curl -fsSL -o /dev/null https://github.com/
curl -fsSL -o /dev/null https://gist.github.com/
```

## 2. 自動セットアップ

このリポジトリのルートで次を実行する。

```bash
bash setup.sh
```

このスクリプトは、同梱された18スキルを `$HOME/.agents/skills` へsymlinkし、非同梱の
3スキルを出典元から `.vendor/` へ取得・構築して同じ場所へsymlinkする。非同梱3スキルは
出典側のライセンスが未確認で再配布できないため、私的利用の範囲でローカル構築する。

## 3. 検証と失敗時の対処

スクリプト末尾のサマリーで `21/21（成功）` と表示されることを確認する。失敗した場合は
次を確認してから `bash setup.sh` を再実行する。

- GitHubおよびGistへのネットワーク接続、社内プロキシ、Git・curlの設定
- `$HOME/.agents/skills` に同名の実ディレクトリがないか
- ファイルおよびディレクトリの書き込み権限

同名の実ディレクトリがある場合、内容を確認して安全な場所へ退避してから再実行する。
既存のsymlinkはスクリプトが更新するため、退避は不要。

## 4. プロジェクトごとの手順

このリポジトリの `AGENTS.md` を、作業対象リポジトリのルートへコピーする。対象に別の
`AGENTS.md` がすでにある場合は上書きせず、ユーザーに統合方針を確認する。

## 5. 任意の手動手順

必要に応じて、Cursor設定のUser Rulesへ `AGENTS.md` の内容を貼り付ける。この操作は
GUI操作を伴うため、自動化の対象外とする。

## 6. 運用ポリシー

このマシンからはpull onlyとし、pushしない。更新時はこのリポジトリのルートで次を
実行する。

```bash
git pull && bash setup.sh
```

## 7. Claude Codeを併用する場合

Claude Codeを併用する場合は、同じスキルディレクトリを `~/.claude/skills/` にも
symlinkできる。
