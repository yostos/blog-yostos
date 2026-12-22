# tabi 更新ログ（2026-12）

ブログ記事化を前提に、更新の判断・手順・実行結果・問題を時系列で記録する。

- 作業開始: 2026-12-23
- 作業ブランチ: `feature/update-tabi-2026-12`

## 1. きっかけ

トップページの `og:type` が `article` になっており、`website` に変えるべきという指摘を受けた。

- 公開中のサイトを `curl` で確認すると、`/`、`/archive/`、`/tags/`、`/about/` のすべてが `article` だった
- 原因は tabi の `templates/partials/header.html` に `article` が固定値で書かれていること。設定項目での切り替えはできない
- [Open Graph](https://ogp.me/#types) では、`website` がサイト、`article` が記事を表す
- 上流は [PR #744](https://github.com/welpo/tabi/pull/744)（2026-12-19 マージ）で、トップページだけを `website` にしていた

個別に直す前に、tabi を最新版にすることにした。

## 2. 更新前後の版

| 項目 | 更新前 | 更新後 |
|---|---|---|
| tabi（submodule） | `fce1563`（2026-10-13, `v5.0.0-7-gfce1563`） | `042d443`（2026-12-21, `v5.0.0-32-g042d443`） |
| Zola | 0.23.6 | 変更なし（tabi の `min_version` も 0.23.6 のまま） |

最新リリースは `v5.0.0`（2026-09-13）で、更新前の版より古い。そのためリリースではなく upstream の `main` に合わせる。
差分は 25 コミット。

## 3. 作業計画

1. submodule を `042d443` に更新する
2. 上流でも変更された上書きファイルに、上流の変更を取り込む
3. 作者がビルドとプレビューで確認する

## 4. 上流の主な変更とこのサイトへの影響

| 変更 | このサイトへの影響 |
|---|---|
| トップページの `og:type` を `website` に（#744） | あり。`header.html` を上書きしているため、手作業での取り込みが必要 |
| 404 ページに `noindex` を出力（#746） | あり。変数 `is_404` が `base.html` で定義され、上書き側の `header.html` の条件が働く。上書き側の値は `noindex, nofollow`。ただし公開時点では、存在しない URL でこのページが使われていなかった（Step 10） |
| トップページの `h1` を 1 つにする（#743） | あり。バナーの見出しが `h1` のまま残り、「Latest Articles」は `h2` になる（バナーは Step 6 で変更）。文字の大きさなどは `.section-title` クラスで決まるため、CSS の変更は不要 |
| アーカイブやタグのページに `<main>` を追加 | あり。HTML の構造だけの変更 |
| フッターの `<small>` の位置を修正（#735） | あり。行の高さを保つ CSS も同時に追加されている |
| favicon の `type` 属性 | あり。`header.html` への取り込みが必要。上流は `image/png` の固定指定をやめた |
| コードブロック名のリンクが外部リンクの設定に従う | あり。`code_block_name_links = true` のため対象になる |
| KaTeX 0.19.1 | `katex = true` の記事が対象 |
| Mermaid 13.0.0 | なし。`serve_local_mermaid = false` で、CDN の最新版を読み込んでいる |
| CSP の重複の整理、表の配置の復元（#737） | CSP の変更はなし（`enable_csp = false`）。表の配置は CSS が増えるだけ |
| 検索ダイアログのラベル（#745） | なし。検索は Pagefind を使っている |

## 5. 作業手順と結果

### Step 1: submodule の更新

```bash
git -C themes/tabi fetch origin --tags
git -C themes/tabi checkout 042d443
```

### Step 2: 上書きファイルへの取り込み

サイト側の `templates/` はテーマの同名ファイルより優先される。submodule を更新しても、上書きしたファイルは古いまま残る。
上流で変更されたファイルと突き合わせ、次の 3 つに取り込んだ。

| ファイル | 取り込んだ変更 |
|---|---|
| `templates/partials/header.html` | `og:type` の出し分け、favicon の `type` 属性の削除 |
| `templates/partials/cards_pages.html` | `new_tab` 引数を必ず真偽値にする修正 |
| `templates/partials/home_banner.html` | バナー画像の URL に `cachebust=true` を付ける。サイト独自の `img_dark` にも同じ指定をした。現在はバナー画像を使っていないため、出力は変わらない |

サイト独自の変更はそのまま残した。

### Step 3: プレビューでの確認

作者が `zola serve` でプレビューし、問題がないことを確認した（2026-12-23）。
あわせて、プレビュー中のサーバー（`http://127.0.0.1:1111`）の出力を `curl` で確認した。

| ページ | `og:type` | `robots` |
|---|---|---|
| `/` | `website` | なし |
| `/archive/` | `article` | なし |
| `/about/` | `article` | なし |
| `/blog/2026/11/raspberry-pi/` | `article` | なし |
| `/404.html` | `article` | `noindex, nofollow` |

favicon の `<link>` から `type` 属性がなくなっていることも確認した。
本番と同じ `zola build` は、PR の必須チェック `zola-build` で確認する。

### Step 4: `og:locale` を `ja_JP` に変更

`og:locale` が `en_GB` になっており、`ja_JP` に変えるべきという指摘も受けた。UI を英語にしているため、先に影響を調べた。

原因は `i18n/ja.toml` にあった。`default_language = "ja"` のまま UI を英語にするため、このファイルには tabi の `en.toml` をコピーしてある。
その中の `date_locale = "en_GB"` が、`header.html` で `og:locale` としても出力されていた。

| 対象 | 影響 |
|---|---|
| `og:locale` | 全ページで `ja_JP` になる |
| メニューやボタンなどの文言 | なし。それぞれ別のキーで決まる |
| 日付の表示 | なし。`date_locale` は日付の書式にも使われるが、`config.toml` の 3 種類の書式はすべて数字だけの `y-MM-dd` |
| 読了時間、`<html lang>`、フィードの言語 | なし。`default_language` で決まる |

`header.html` に直接書くとテーマとの差分が増えるため、`i18n/ja.toml` の `date_locale` を `ja_JP` に変えた。
tabi の更新時に `en.toml` からコピーし直すと元に戻るため、ファイル冒頭のコメントに注意を書いた。
日付の書式を月名入り（`MMM` など）に変えると、月名は日本語で表示される。

プレビューの出力で、`og:locale` が `ja_JP` になり、日付と読了時間の表示が変わっていないことを確認した。

### Step 5: 構造化データ（JSON-LD）の追加

構造化データがないため `WebSite`、`Person`、`BlogPosting` を追加すべきという指摘も受けた。
tabi に JSON-LD の機能はなく、公開中のページにも出ていなかった。

Google の説明を確認した結果は次のとおり。

- [記事の構造化データ](https://developers.google.com/search/docs/appearance/structured-data/article)に必須の項目はない。検索結果のタイトル、画像、日付の表示を助けるが、表示は保証されない
- 日付にはタイムゾーンを付けることが勧められている
- [サイト名のための `WebSite`](https://developers.google.com/search/docs/appearance/site-names) はトップページに置く。`name` と `url` が必須

実装

- `templates/partials/structured_data.html` を新しく作り、tabi の拡張用ファイル `templates/tabi/extend_head.html` から読み込む。`header.html` は変更していない
- 値は `config.toml` と記事の frontmatter から取るため、記事を書くときの作業は増えない

| 種類 | 出すページ | 内容 |
|---|---|---|
| `WebSite` | トップページ | サイト名、URL、説明、言語 |
| `Person` | トップページと、記事の `author` | 名前、about ページの URL、`sameAs`（`socials` の各 URL とはてなのプロフィール） |
| `BlogPosting` | `/blog/` の記事 | タイトル、説明、公開日、更新日（`updated` がある場合だけ）、画像（`og:image` と同じ）、正規 URL、著者 |

- 時刻のない日付は、日本時間の 0 時（`T00:00:00+09:00`）として出す
- タイトルなどに `</script>` が含まれても要素が途中で閉じないよう、`<` を `\u003c` に置き換える
- about ページ用の `ProfilePage` は、指摘に含まれず、このブログでの効果もはっきりしないため見送った

確認結果（プレビューのサーバーの出力をスクリプトで検査）

- 記事 452 本すべてに `BlogPosting` が 1 つあり、JSON として読み取れる
- 全記事で、`image` が `og:image` と、`url` が `canonical` と一致する。公開日にはタイムゾーンが付いている
- トップページには `WebSite` と `Person` が出ている
- 一覧、タグ、アーカイブ、about、連載の目次には出ていない（意図どおり）
- 公開後に [Schema Markup Validator](https://validator.schema.org/) と [リッチリザルト テスト](https://search.google.com/test/rich-results) で確認する

### Step 6: トップページの見出し構造の整理

トップページに `h1` が 2 つあり、点字のロゴを `h1` 以外にすべきという指摘を受けた。
`h1` の重複は tabi の更新（#743）で解消していたが、次の 2 点が残っていた。

- 唯一の `h1` が点字のロゴ（`⠽⠕⠎⠞⠕⠎`）で、サイト名を表していない
- 記事タイトルが「Latest Articles」と同じ `h2` で、親子関係になっていない

| 要素 | 公開中 | 変更後 |
|---|---|---|
| サイト名（画面には表示しない） | なし | `h1` |
| 点字のロゴ | `h1` | `div` |
| Featured Articles | `h2` | `h2` |
| Latest Articles | `h1` | `h2` |
| 記事タイトル | `h2` | `h3` |

- サイト名の `h1` は、tabi がバナーのないトップページに出すもの（`visually-hidden` クラス）と同じ形にした
- 変更したのは `templates/partials/home_banner.html` と `templates/components/list_posts.html`
- 記事タイトルを `h3` にするのはトップページだけ。`/blog/` などの一覧は `h1` の下に並ぶため、`h2` のままにした
- ロゴと記事タイトルの文字の大きさや余白は ID とクラスで決まるため、CSS は変更していない

プレビューの出力で、トップページの `h1` が 1 つになり、`/blog/` の見出しが変わっていないことを確認した。

### 見送り: コメントボタンのリンク先

トップページのコメントボタンにリンク先がないという指摘も受けたが、対応を見送った（ファイルの変更なし）。

- トップ、一覧、about など 87 ページで、ボタンのリンク先 `#webmentions` がない。記事のボタンは正しく動く
- 原因は tabi の `extra_features.html`。Webmention がサイト全体で有効だと、欄を出さないページにもボタンを出す
- 直すにはテーマのファイルをもう 1 つ上書きする必要がある。実害に対して過剰な対応と判断した

### Step 7: Latest Articles の画像の遅延読み込み

トップページの記事画像 14 枚（Featured Articles 4 枚、Latest Articles 10 枚）に遅延読み込みの指定がないという指摘を受けた。

- Latest Articles の 10 枚に `loading="lazy"` を付けた（`templates/components/list_posts.html`）
- Featured Articles の 4 枚は最初の画面に入るため、遅延させない
- `/blog/` や連載の目次も同じコンポーネントを使うが、先頭の画像が最初の画面に入るため対象外にした
- 画像には `width` と `height` が出力されている。読み込み前に表示場所が確保され、レイアウトがずれにくい

プレビューの出力で、トップページの 10 枚すべてに指定が付き、`/blog/` には付いていないことを確認した。

### Step 8: 見出しの表記を Posts に統一

トップページの見出しは「Articles」、一覧末尾のリンクは「All posts」と、表記が分かれているという指摘を受けた。
tabi 標準の文言に合わせ、見出しを Posts にそろえた。

| 場所 | 変更前 | 変更後 |
|---|---|---|
| `content/_index.md` | Latest Articles | Latest Posts |
| `templates/partials/featured_articles.html` | Featured Articles | Featured Posts |

「All posts」は変更していない。画面に出ない `featured_articles` などの設定名、ファイル名、ID もそのままにした。
このログの Step 7 までは、作業時点の表記（Articles）で書いている。

### Step 9: 公開

[PR #56](https://github.com/yostos/blog-yostos/pull/56) をマージし、2026-12-23 に公開した。
本番の出力で、`og:type`、`og:locale`、構造化データ、見出し、画像の遅延読み込みが反映されていることを確認した。

### Step 10: 公開後の修正

**404 ページが表示されない問題**

存在しない URL を開くと、ステータスは 404 だが本文が空で、真っ白なページになっていた。
tabi が作る `404.html` は公開されていたが、Cloudflare Workers にそれを使う設定がなかった。

`wrangler.toml` の `[assets]` に次の行を足した（[Cloudflare の説明](https://developers.cloudflare.com/workers/static-assets/routing/static-site-generation/)）。

```toml
not_found_handling = "404-page"
```

`src/index.js`（フォントを R2 から返す Worker）は変更していない。
仮のページを置いた一時フォルダで `wrangler dev` を動かし、次の結果を確認した。

| リクエスト | 結果 |
|---|---|
| `/`、`/about/` | 200。通常のページ |
| 存在しないページ | 404。`404.html` の内容 |
| 存在しないフォント（`/fonts/` 以下） | 404。`404.html` の内容 |

**`loading="lazy"` の書き方**

PR #56 のレビューの提案に沿い、変数 `img_loading` をやめて `{% if is_home %} loading="lazy"{% endif %}` と直接書く形にした。出力は変わらない。
