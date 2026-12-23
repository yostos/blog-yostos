# 書籍アフィリエイトリンク コンポーネント 設計

## 概要

記事で紹介する書籍の情報（書誌と書影）をリポジトリー内に1冊ずつ蓄え、
記事には ISBN を渡すだけで、書影・書誌と Amazon・Kindle・楽天ブックスの
アフィリエイトリンク、図書館の蔵書検索（カーリル）へのリンクを埋め込めるようにする。

現在はヨメレバで生成した HTML を記事ごとに貼り付けている。
同じ本を複数の記事で紹介すると、同じ HTML が記事の数だけ重複する。

```markdown
<!-- textlint-disable -->

{{< book isbn="978-4814400706" />}}

<!-- textlint-enable -->
```

## 書籍データの置き場所

1冊ごとに、ISBN-13（Amazon と同じ `978-4814400706` の形）をフォルダー名にしたフォルダーを
`content/books/` の下に作る。

```
content/books/
├── _index.md              # render = false
└── 978-4814400706/
    ├── book.toml          # 書誌情報
    └── cover.webp         # 書影
```

- `_index.md` には `render = false` を書く
- 本のフォルダーには `index.md` を置かない。置くと Zola のページとして扱われる
- 書誌情報は `index.md` の frontmatter ではなく `book.toml` に書く。
  記事本文から呼んだコンポーネントでは `get_page` / `get_section` が使えないため、
  `load_data` で読み込む

Zola 0.23.6 のテスト用サイトで、次のことを確かめた。

- `book.toml` と書影の元ファイルは `public/` に出力されない。サイトマップと Atom フィードにも載らない
- `public/` に出力されるのは、記事に展開された書誌情報と、
  `resize_image` で縮小した書影（`processed_images/` の下）だけである
- 本ごとに `index.md` を置いた場合、`_index.md` の `render = false` だけでは
  本のページ・書影の元ファイル・サイトマップへの登録がすべて出力された
- 記事本文から呼んだコンポーネントの中では、`render = false` の有無にかかわらず
  `get_page` / `get_section` が「not found」で失敗した

## book.toml の属性

| 属性 | 内容 | 用途 | 必須 |
|---|---|---|---|
| `isbn13` | ISBN-13。Amazon の表記に合わせ、先頭3桁の後にだけハイフンを入れる。フォルダー名と同じ | 識別 | Yes |
| `title` | 書名 | 表示 | Yes |
| `author` | 著者 | 表示 | Yes |
| `publisher` | 出版社 | 表示 | Yes |
| `cover_url` | 書影。同じフォルダーのファイル名か `https://` の URL。省略時は `cover.webp` | 表示 | No |
| `asin` | Amazon の ASIN。紙の本は ISBN-10 と同じ | Amazon リンク | Yes |
| `kindle_asin` | Kindle 版の ASIN。Kindle 版がない本では書かない | Kindle リンク | No |
| `rakuten_url` | 楽天ブックスの商品 URL。ないときは楽天のリンクを出さない | 楽天リンク | No |

```toml,name=content/books/978-4814400706/book.toml
isbn13 = "978-4814400706"
title = "プログラミング言語AWK（第2版）"
author = "Alfred V. Aho/Brian W. Kernighan/Peter J. Weinberger/千住 治郎"
publisher = "オライリー・ジャパン"
asin = "4814400705"
rakuten_url = "https://books.rakuten.co.jp/rb/17829911/"
```

`isbn13` のハイフンは常に先頭3桁の後の1か所なので、ハイフンなしの13桁が必要なとき
（楽天ブックス API への問い合わせなど）は、ハイフンを取り除くだけで得られる。

`asin` は文字列で書く。洋書の ISBN-10 は 0 で始まることがあり、末尾が X になることもある。

`asin` は ISBN-13 から計算できる（先頭の 978 と末尾のチェックディジットを外し、
ISBN-10 のチェックディジットを付け直す）。テンプレートで計算すると読みにくくなるため、
登録するときに求めて保存する。

`rakuten_url` の商品番号（`/rb/17829911/`）は楽天ブックスが独自に振った番号で、
ISBN からは求められない。楽天ブックスの書籍検索 API に ISBN を渡して調べる。

## アフィリエイトリンクの生成

アフィリエイト ID は本ごとに持たず、`config.toml` の `[extra.affiliate]` に1回だけ書く。

```toml,name=config.toml
[extra.affiliate]
amazon_tag = "yostosweb-22"
rakuten_id = "1300574f.7d238558.13005750.4bcd8088"
```

| 項目 | 内容 |
|---|---|
| `amazon_tag` | Amazon アソシエイトのトラッキング ID |
| `rakuten_id` | 楽天アフィリエイトの ID |

| リンク | URL |
|---|---|
| Amazon | `https://www.amazon.co.jp/dp/{asin}?tag={amazon_tag}` |
| 楽天ブックス | `https://hb.afl.rakuten.co.jp/hgc/{rakuten_id}/?pc={rakuten_url を URL エンコードしたもの}` |
| Kindle | `https://www.amazon.co.jp/dp/{kindle_asin}?tag={amazon_tag}` |

Amazon は、いま Amazon アソシエイトが案内している `/dp/{ASIN}?tag=` の形式にした。
楽天ブックスの形式は、既存記事に貼ったヨメレバのリンク（`content/blog/2024/11/awk/index.md` など）に合わせた。
ヨメレバの Kindle リンクは書名で Kindle ストアを検索する URL だが、書名の表記によっては目当ての版に当たらないため、
Kindle 版の ASIN による直接のリンクにした。`kindle_asin` がない本には Kindle のリンクを出さない。

## コンポーネント

`templates/components/book.html` と、`static/custom.css` の book コンポーネントの節で作る。
カードの HTML は雑誌（magazine コンポーネント）・物販（product コンポーネント）と共通で、`templates/partials/shop_card.html` にある。
`book.html` はデータを読み、著者・出版社の行、書影の代替テキスト、楽天のボタンの表記などを決めて、この部品を `include` する。

- 書影の左に、書名・著者・出版社と、ボタン（Amazon、Kindle、楽天ブックス、図書館）を並べる。
  書名のリンク先は Amazon
- 書影は `resize_image` で幅 192px（表示幅 96px の2倍）の WebP に縮小する。`render = false` の
  フォルダーの元ファイルは公開されないため、公開されるのはこの縮小版だけである
- `resize_image` は AVIF を読めない（Zola 0.23.6 で確認）。書影は WebP・PNG・JPEG で置く
- `cover_url` はファイル名だけを書き、コンポーネントが `books/<ISBN>/` を前に付ける。
  `https://` で始まる値は外部の画像として、縮小せずにそのまま使う
- アフィリエイトのリンクには `rel="sponsored noopener"` を付け、新しいタブで開く
- カードの右上に「広告」と表示し、アフィリエイトのリンクを含むことを示す
- 「図書館」のボタンは、全国の図書館の蔵書を横断検索するカーリルへのリンクにする。
  URL は `https://calil.jp/book/{isbn13 からハイフンを除いたもの}`。ISBN-13 で開くと ISBN-10 のページに転送される。
  アフィリエイトではないので `rel="sponsored"` は付けない
- コンポーネントの中では `config` を直接参照できないため、暗黙の引数 `@config` で受け取る。
  楽天のリンクの URL エンコードには `urlencode_strict` フィルターを使う
- 色は tabi の変数だけを使い、ライト／ダークの両方に追従する。ショップの色はボタンの小さな印にだけ使う

## 書籍データの登録

`bash scripts/new-book.sh` を実行すると、ISBN-13、Kindle 版の ASIN（なければ空）、書影の URL か
ファイルのパスを順に聞き、`content/books/<ISBN-13>/` に `book.toml` と `cover.webp` を作る。

| 属性 | 入れる値 |
|---|---|
| `isbn13` | 入力した ISBN-13。ハイフンの有無を問わず受け付け、`978-` の形にそろえる |
| `title`、`author`、`publisher` | openBD の `summary` の値をそのまま |
| `cover_url` | `cover.webp` |
| `asin` | ISBN-13 から計算した ISBN-10。979 で始まる ISBN では入力を求める |
| `kindle_asin` | 入力した値。空なら書かない |
| `rakuten_url` | ISBN で楽天ブックスを検索した最初の商品。書名を見せて確かめ、違えば入力を求める |

書影は WebP ならそのまま、ほかの形式（PNG、JPEG、AVIF、HEIC など）は可逆圧縮の WebP に変換する。
フォルダーがすでにあるときは、上書きするか確かめる。

`new-magazine.sh`・`new-product.sh` と共通の処理（入力の読み取り、楽天ブックスの検索、書影の変換など）は
`scripts/lib/common.sh` にあり、各スクリプトが `source` する。
確認のときに表示する商品名は、HTML の文字参照（`&amp;` など）を元の文字に戻してから出す。

## 雑誌（magazine コンポーネント）

雑誌には ISBN がなく、書誌を無料で取得できるサービスもない（JAN で引ける JPRO の Web API は有償）。
そのため、雑誌は別のコンポーネントとデータ置き場で扱い、書誌は手で入力する。

```markdown
<!-- textlint-disable -->

{{< magazine jan="4912088370172" />}}

<!-- textlint-enable -->
```

- データは `content/magazines/<JAN>/` に `magazine.toml` と `cover.webp` を置く。`_index.md` は `render = false`
- JAN は号ごとの13桁（491 で始まる）。価格を表す5桁のアドオンは含めない
- 表示は book と同じ部品（`templates/partials/shop_card.html`）と CSS（`.book`）を使う。
  著者の行はなく、ボタンは Amazon・Kindle・楽天ブックス。
  図書館（カーリル）は ISBN で引くため出さない
- 楽天ブックスは雑誌も扱い、書籍と同じ検索ページを JAN（13桁）で引ける。
  価格のアドオンを付けた18桁で検索すると別の号が出るため、13桁で検索する
- `bash scripts/new-magazine.sh` で、JAN、雑誌名（何月号まで含める）、ASIN、
  Kindle 版の ASIN（なければ空）、
  出版社、表紙の URL かファイルのパスを順に聞いて作る。表紙の変換は `new-book.sh` と同じ。
  `rakuten_url` は JAN で楽天ブックスを検索し、見つけた商品を誌名と一緒に見せて確かめる。
  違うときや見つからないときは入力を求める（空なら書かない）

| 属性 | 内容 | 必須 |
|---|---|---|
| `jan` | JAN コード（13桁）。フォルダー名と同じ | Yes |
| `title` | 雑誌名。何月号まで含める | Yes |
| `publisher` | 出版社 | Yes |
| `cover_url` | 表紙。book と同じ扱い（省略時は `cover.webp`） | No |
| `asin` | Amazon の ASIN | Yes |
| `kindle_asin` | Kindle 版の ASIN | No |
| `rakuten_url` | 楽天ブックスの商品 URL。ないときは楽天のリンクを出さない | No |

## 物販（product コンポーネント）

書籍と雑誌以外の商品は product コンポーネントで扱う。カエレバで生成した HTML の代わりに使う。
既存の記事のカエレバのリンクは置き換えず、新しい記事から使う。

```markdown
<!-- textlint-disable -->

{{< product asin="B0XXXXXXXX" />}}

<!-- textlint-enable -->
```

- データは `content/products/<ASIN>/` に `product.toml` と、必要なら `cover.webp` を置く。
  `_index.md` は `render = false`。リンクは Amazon が基本なので、フォルダー名は ASIN にする
- 表示は book と同じ部品（`templates/partials/shop_card.html`）と CSS（`.book`）を使う。
  クラス `.book-product` を足し、画像に本の背の陰影と落ち影を付けない
- 画像は縦横比がまちまちなので、すべて同じ大きさの正方形の枠に収める
  - 枠は 120×120px、幅 600px 以下の画面では 96×96px。内側に 6px の余白を取り、背景はダークモードでも白にする
  - 縦横比を保ったまま商品全体を枠の中央に収め、切り抜かない。枠より小さい画像は拡大する
  - 配信する画像は、`resize_image` で 240px 四方に収めた WebP（枠の2倍）。`https://` の画像は縮小しないが、枠は同じ
  - 登録するときには揃えず、元の比率で保存する。枠の大きさを変えても画像を作り直さずに済む
- ボタンは Amazon・楽天市場。Kindle と図書館は出さない
- 楽天市場の商品ページは売り切れや出品終了で消えやすいので、商品名で検索する URL を既定にする
- 商品名はショップの宣伝文句を含めず、自分で短く付ける
- 画像は自分で撮った写真を基本にし、ないときは `https://` の画像 URL を書く
- `bash scripts/new-product.sh` で、ASIN、商品名、メーカー、画像の URL かファイルのパス、
  楽天市場の URL を順に聞いて作る。画像のファイルは向きを直し、メタデータを除いて、
  800px 四方に収まる WebP（非可逆）にする。URL の画像は保存せず、URL のまま書く

| 属性 | 内容 | 必須 |
|---|---|---|
| `asin` | Amazon の ASIN。フォルダー名と同じ | Yes |
| `title` | 商品名 | Yes |
| `maker` | メーカー | Yes |
| `cover_url` | 商品画像。book と同じ扱い（省略時は `cover.webp`） | No |
| `rakuten_url` | 楽天市場の検索結果か商品の URL。ないときは楽天のリンクを出さない | No |

## 未決事項

- 書影の入手元
- 978 以外で始まる ISBN（ISBN-10 がない）や、電子書籍だけの本の扱い
