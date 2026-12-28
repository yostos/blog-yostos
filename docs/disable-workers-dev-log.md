# workers.dev の URL の無効化 作業ログ

- 作業日: 2026-12-28
- ブランチ: `fix/disable-workers-dev`
- 対象: `wrangler.toml`

## きっかけ

v2.1.0 の公開後に、Cloudflare に不要なページが残っていないかを確認した。
`https://coded-chords.yostos.workers.dev/` でも、`codedchords.dev` と同じ内容が公開されていた。
Cloudflare が Worker に自動で割り当てる URL で、canonical は `codedchords.dev` を指している。

## 決めたこと

使っていない URL なので、`wrangler.toml` に `workers_dev = false` を書いて閉じる。
ダッシュボードだけで無効にすると、次に Wrangler でデプロイしたときに有効に戻る
（[公式ドキュメント](https://developers.cloudflare.com/workers/configuration/routing/workers-dev/)）。

## 影響の確認

- リポジトリの中に、この URL を使っている設定やスクリプトはない
- `codedchords.dev` はダッシュボードでカスタムドメインとして設定している。`wrangler.toml` に `routes` が
  ないため、Wrangler はデプロイ時にカスタムドメインを変更しない（Wrangler 4.151.0 のソースで確認）

## 手順

1. `wrangler.toml` に `workers_dev = false` を加えた
2. デプロイ後に、`coded-chords.yostos.workers.dev` が開けないことと、`codedchords.dev` が
   これまでどおり開くことを確認する
