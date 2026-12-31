# claude-cloud

Claude と Codex のクラウド環境で共通に使う準備。

| ファイル | 中身 |
| --- | --- |
| `setup.sh` | ルールとスキルを `~/.claude` に置き、クラウドの証明書を全コンテナに渡す。PHP や Node は入れず、各リポジトリの compose で動かす |
| `codex.sh` | Codex 用。管理者権限が無く Docker を使えないので、ルールを `~/.codex`、スキルを `~/.agents/skills` に置き、PHP 8.5 と `dev` コマンドを入れる |
| `home/` | 配るルールとスキル。直接は直さず、手元の `~/.claude` を直して `./sync` で作り直す |

## Claude の Setup script

```sh
#!/bin/bash
rm -rf /opt/claude-cloud
git clone --depth 1 https://github.com/ing-chiba/claude-cloud /opt/claude-cloud && bash /opt/claude-cloud/setup.sh
exit 0
```

環境の保存は約 2 日で切れ、そのとき push 済みの変更が入る。すぐ入れたいときは、Setup script を書き換えて保存する。

## Codex の Install script

```sh
rm -rf ~/claude-cloud
git clone --depth 1 https://github.com/ing-chiba/claude-cloud ~/claude-cloud && bash ~/claude-cloud/codex.sh
```

許可する通信先に `dl.static-php.dev` と、転送先の `files.static-php.dev` を足す。Git アクセスを選択したリポジトリに制限すると、このリポジトリも取れなくなる。

`codex exec --cloud` で起動すると、次の 2 つを依頼文に書く必要がある。

- `~/.codex/AGENTS.md` を最初に読むこと。自動では読まれない
- 失敗したコマンドは権限の承認を申請すること。読み取り専用で始まり、`dev` もそのままでは動かない

## 外から持ってきたスキル

どちらも MIT License。

- `stop-ai-slop-jp`：[iKora128/stop-ai-slop-jp](https://github.com/iKora128/stop-ai-slop-jp)
- `chakra-ui-builder`、`chakra-ui-refactor`：[chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui)
