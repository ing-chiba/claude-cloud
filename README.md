# claude-cloud

Claude のクラウド環境で共通に使う準備。

| ファイル | 中身 |
| --- | --- |
| `setup.sh` | ルールとスキルを `~/.claude` に置き、PHP 8.5 と Node 24 で動かす `dev` コマンドを作る |
| `home/` | 配るルールとスキル。直接は直さず、手元の `~/.claude` を直して `./sync` で作り直す |

## 環境の Setup script

```sh
#!/bin/bash
rm -rf /opt/claude-cloud
git clone --depth 1 https://github.com/ing-chiba/claude-cloud /opt/claude-cloud && bash /opt/claude-cloud/setup.sh
exit 0
```

環境の保存は約 2 日で切れ、そのとき push 済みの変更が入る。すぐ入れたいときは、Setup script を書き換えて保存する。

## 外から持ってきたスキル

どちらも MIT License。

- `stop-ai-slop-jp`：[iKora128/stop-ai-slop-jp](https://github.com/iKora128/stop-ai-slop-jp)
- `chakra-ui-builder`、`chakra-ui-refactor`：[chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui)
