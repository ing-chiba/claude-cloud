# claude-cloud

Claude と Codex のクラウド環境の準備。言語や DB は入れず、各リポジトリの compose で動かす。

| ファイル | 中身 |
| --- | --- |
| `home/` | ルールとスキル。`CLAUDE.md` は手元の `~/.claude/CLAUDE.md` から `./sync` で作る |
| `setup.sh` | Claude 用。`home/` を `~/.claude` に置き、`runc` を入れる |
| `runc` | クラウドの証明書を全コンテナに渡す |
| `codex.sh` | Codex 用。管理者権限が無く Docker を使えないので、PHP 8.5 と `dev` コマンドを入れる |

## Claude の Setup script

```sh
#!/bin/bash
rm -rf /opt/claude-cloud
git clone --depth 1 https://github.com/ing-chiba/claude-cloud /opt/claude-cloud && bash /opt/claude-cloud/setup.sh
exit 0
```

push した変更は、環境の保存が切れる約 2 日後に入る。すぐ入れるには、Setup script を書き換えて保存する。

## Codex の Install script

```sh
rm -rf ~/claude-cloud
git clone --depth 1 https://github.com/ing-chiba/claude-cloud ~/claude-cloud && bash ~/claude-cloud/codex.sh
```

- 通信先に `dl.static-php.dev` と、転送先の `files.static-php.dev` を許可する
- Git アクセスを選択したリポジトリに制限すると、このリポジトリも取れなくなる
- `codex exec --cloud` の依頼文には次の 2 つを書く
  - `~/.codex/AGENTS.md` を最初に読む。自動では読まれない
  - 失敗したコマンドは権限の承認を申請する。読み取り専用で始まり、`dev` もそのままでは動かない

## 外から持ってきたスキル

どちらも MIT License。

- `stop-ai-slop-jp`：[iKora128/stop-ai-slop-jp](https://github.com/iKora128/stop-ai-slop-jp)
- `chakra-ui-builder`、`chakra-ui-refactor`：[chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui)
