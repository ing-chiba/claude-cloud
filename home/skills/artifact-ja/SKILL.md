---
name: artifact-ja
description: 日本語の artifact（HTML）を書くときの改行、フォント、表の CSS の決まりと、公開前の機械チェック。日本語のページを作る、直すときに読む。
metadata:
  trigger: 日本語の artifact や HTML ページを作る、直す
---

# 日本語 artifact の書き方

本文は stop-ai-slop-jp のルールで書く。公開後に Chrome で見た目を確かめる作業はしない（2026-10-10 にやめた）。崩れていればユーザーが言う。

## 改行

- `ch` を使わない。`60ch` は日本語では約 30 文字で折れる。`em` を使う
- `word-break: auto-phrase` は `lang="ja"` が無いと効かない。スケルトンに lang は無いので `.page` に付ける
- 確実なのは文節を `<span class="ph">`（`display: inline-block`）で包む方法。粒度は 6〜14 文字。文単位で包むと 1 行 1 文になり、改行が多すぎると言われる
- `.ph` 同士のタグの間に空白を入れない（`</span\n><span` とタグの中で改行する）。境目にあった半角スペース（「の 9/16」）は消えるので、境目を日本語の側にずらす
- `strong` などが `.ph` をまたがないようにする。各 `.ph` の中で閉じる
- 境界値は「〜10:35」ではなく「10:36 未満」と書く

## フォント

- ゴシックにする。Zen Kaku Gothic New、Noto Sans JP、Roboto Mono。明朝の見出しは「変」と言われた
- 等幅フォントは日本語のグリフを持たない。等幅の箇所に「10分前」のような日本語を入れない
- `letter-spacing` を日本語に効かせない

## 表

- テーブルは `overflow-wrap: normal`。body の `overflow-wrap: anywhere` は避ける。`nowrap` と組み合わさると 2,000px 超の空白になる
- 表が主役のページは `.page` を 64em にし、本文の p と ul だけ 42〜46em に絞る。48em は狭いと言われた
- 4 列の表は `table-layout: fixed` と colgroup で幅を配分する。`td code` だけ `overflow-wrap: anywhere`

## 公開前の機械チェック

Python で次を確かめてから公開する。

- タグの開閉
- 定義していないクラス
- `ch` の残り
- `.ph` の間の空白
- 日本語と英数字が密着している境目
