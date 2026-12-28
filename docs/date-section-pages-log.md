# 年別・月別ページの一覧表示 作業ログ

- 作業日: 2026-12-28
- ブランチ: `fix/hide-date-section-pages`
- リリース: v2.0.1
- きっかけ: Google の検索結果に `https://codedchords.dev/blog/2025/11/` のようなページが出ていた

## 原因

- 記事を年月で分けるための `_index.md` を、Zola が独立したページとして出力していた。
  本番の `sitemap.xml` にも、年別・月別の URL が 35 件載っていた
- tabi の記事一覧は、`paginate_by` か `extra.section_path` のあるセクションにしか出ない
  （`main_page_posts_list.html`）。どちらもないため、記事一覧のない空のページになっていた

## 決めた形

`/archive/` で年と月を、月別ページで記事を選べるようにする。年別・月別ページは残す。

- `/archive/`: 全記事の一覧をやめ、年/月の一覧にする。`templates/archive-index.html` を新設し、
  年別・月別ページへのリンクを並べる。全記事を新着順に見る役割は `/blog/`、言葉で探す役割は検索ページが持つ
- 年別ページ: `templates/year.html` を新設し、月別ページへのリンクと記事数を新しい月から並べる。
  `_index.md` には `template = "year.html"` を書く。月を増やせばリンクも自動で増える
- 月別ページ: `templates/month.html` を新設し、その月の記事を新しい順に並べる。
  `_index.md` には `template = "month.html"` を書く
- 月の表記: `_index.md` の `title` を `December 2026` の形にそろえ、月別ページの見出しに使う。
  `/archive/` と年別ページの月のリンクは、URL の年月から `2026/12` の形で出す

## 手順

1. `main` から `fix/hide-date-section-pages` を作成した
2. 年別・月別の `_index.md` 35 件に `render = false` を追加し、ページの出力を止める案を作った
3. 古い URL を `/archive/` に送るため、`static/_redirects`、次に `aliases` を試した。
   どちらも取り消した。前者は `zola serve` で確認できず、後者も月別ページをなくす前提だった
4. `render = false` を取り消し、35 件で tabi の `archive.html` を使い、
   `extra.section_path` にそのディレクトリ自身を指定した
5. `templates/year.html` を作り、年別の `_index.md` 4 件をこのテンプレートに切り替えた。
   2026 年は月別ページのタイトルが `December` や `11` と不揃いなので、
   リンクの文字はタイトルではなく URL の年月から作った
6. `templates/archive-index.html` を作り、`content/archive/_index.md` をこのテンプレートに切り替えた。
   月の一覧は年別ページと共通なので、`templates/partials/month_list.html` に分けた
7. 月別ページは `archive.html` が出す年の見出し（「2026」）が不要なので、`templates/month.html` を作り、
   月別の `_index.md` 31 件を切り替えた。`extra.section_path` は不要になったので消した。
   ページの見出しは、年別ページのリンクと同じく URL の年月から作った
8. 月別の `_index.md` 31 件の `title` を `December 2026` の形にそろえた。
   見出しと月のリンクは、URL の年月ではなく `title` から出すように戻した
9. `/archive/` と年別ページの月のリンクは、URL の年月（`2026/12`）に戻した。
   英語表記は月ごとに長さが違い、件数の位置がそろわないため
10. 月を縦1列に並べると右側が大きく空くため、`static/custom.css` に `.month-list` を加え、格子状に並べた。
    対象は `/archive/` と年別ページだけで、月別ページの記事一覧には影響しない
11. トップページからたどれるページとサイトマップの 602 件を突き合わせ、次の不整合を直した
    - `/blog/page/N/` の 46 件: `config.toml` に `exclude_paginated_pages_in_sitemap = "all"` を加えて外した。
      `/blog/page/1/` は `/blog/` に転送するだけの空ページだった
    - `/music/`: どこからもリンクされていなかった。著者の判断でページを削除した
    - 記事内のリンク切れ 8 か所: Markdown のリンク 7 か所は `@/blog/.../index.md` の形に直した。
      この形なら `zola check` で誤りを検出できる。HTML で書いた引用元 1 か所は、URL の大文字を小文字に直した
12. 変更を `CHANGELOG.md` の v2.0.1 にまとめた。v2.0.0 以降の記載漏れ（カード、PR の検査など）も補った

## 今後の注意

年や月のディレクトリを増やすときは、`_index.md` を次の形で作る。月の `title` はページの見出しになる。

```toml
title = "January 2027"
sort_by = "date"
transparent = true
template = "month.html"
```

年の `_index.md` は `title = "2027"`、`template = "year.html"` とし、ほかは同じにする。
