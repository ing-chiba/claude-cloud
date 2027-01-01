# claude-cloud

Claude のクラウド環境の準備。言語や DB は入れず、各リポジトリの compose で動かす。

| ファイル | 中身 |
| --- | --- |
| `home/` | ルールとスキル。`CLAUDE.md` は手元の `~/.claude/CLAUDE.md` から `./sync` で作る |
| `setup.sh` | Claude 用。`home/` を `~/.claude` に置き、`runc` を入れる |
| `runc` | クラウドの証明書を全コンテナに渡す |

## Claude の Setup script

```sh
#!/bin/bash
rm -rf /opt/claude-cloud
git clone --depth 1 https://github.com/ing-chiba/claude-cloud /opt/claude-cloud && bash /opt/claude-cloud/setup.sh
exit 0
```

push した変更は、環境の保存が切れる約 2 日後に入る。すぐ入れるには、Setup script を書き換えて保存する。

## 外から持ってきたスキル

どちらも MIT License。

- `stop-ai-slop-jp`：[iKora128/stop-ai-slop-jp](https://github.com/iKora128/stop-ai-slop-jp)
- `chakra-ui-builder`、`chakra-ui-refactor`：[chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui)
