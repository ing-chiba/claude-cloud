---
name: npm-update
description: npm プロジェクトの依存パッケージを更新するときの手順。ncu で package.json を最新に上げ、node_modules と package-lock.json を作り直す。「パッケージ更新」「依存を上げる」「ncu」と言われたときに使う。
metadata:
  trigger: パッケージ更新、依存の更新、ライブラリを最新にする、ncu
---

# npm パッケージ更新

package.json があるディレクトリで、次の順に実行する。

```sh
ncu -u
rm -rf node_modules/ package-lock.json && npm i && npm update && npm dedupe && npm prune
```

| 手順 | やること |
| --- | --- |
| `ncu -u` | package.json の依存を最新バージョンに書き換える |
| `rm -rf node_modules/ package-lock.json` | 古い解決結果を捨てる |
| `npm i && npm update && npm dedupe && npm prune` | lock を作り直し、範囲内で最新化し、重複と不要物を除く |

- `npm update` だけで済ませない。必ず `ncu -u` から始める
- lock を残したまま `npm i` しない。上の 1 行をそのまま流す
