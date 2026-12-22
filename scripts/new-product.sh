#!/usr/bin/env bash
# new-product.sh - product コンポーネント用の商品データを作る
#
# 対話で ASIN、商品名、メーカー、画像の場所、楽天市場のリンクを聞き、
# content/products/<ASIN>/ に product.toml と、画像がファイルのときは cover.webp を作る。
# 設計: docs/book-component-spec.md
#
#   bash scripts/new-product.sh
#
# - 画像がファイル（自分で撮った写真など）なら、向きを直し、800px 四方に収まる WebP にして保存する。
#   撮影場所などのメタデータは取り除く
# - 画像が https の URL なら保存せず、その URL を product.toml に書く
# - 楽天市場は、商品ページが出品終了で消えやすいので、既定では商品名で検索するリンクにする
#
# 必要なコマンド: jq, perl, magick（画像がファイルのとき）
#
# 環境変数 PRODUCTS_DIR で出力先を変えられる（既定: content/products）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PRODUCTS_DIR="${PRODUCTS_DIR:-$ROOT/content/products}"

# 共通の関数（ask、ASIN の入力など）
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"
for cmd in jq perl; do
  command -v "$cmd" >/dev/null || die "$cmd が見つかりません"
done

# --- ASIN ---
ask_asin
dir="$PRODUCTS_DIR/$asin"
confirm_overwrite "$dir"

# --- 商品名・メーカー ---
title=$(ask_required "商品名（カードに表示する短い名前）")
maker=$(ask_required "メーカー")

# --- 画像 ---
while :; do
  ask_cover_src "商品画像"
  [[ $cover_src =~ ^http:// ]] || break
  echo "http ではなく https の URL を入力してください"
done

# --- 楽天市場 ---
while :; do
  ask rakuten_url "楽天市場の URL（空なら商品名で検索するリンク、リンクなしは -）: "
  case $rakuten_url in
    "")
      rakuten_url="https://search.rakuten.co.jp/search/mall/$(jq -rn --arg v "$title" '$v | @uri')/"
      break
      ;;
    -)
      rakuten_url=""
      break
      ;;
    https://item.rakuten.co.jp/* | https://search.rakuten.co.jp/* | https://books.rakuten.co.jp/*)
      break
      ;;
  esac
  echo "item.rakuten.co.jp、search.rakuten.co.jp、books.rakuten.co.jp の https の URL を入力してください"
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# --- 画像を用意する ---
cover_url=$cover_src
if [[ ! $cover_src =~ ^https:// ]]; then
  command -v magick >/dev/null || die "magick が見つかりません"
  magick "$cover_src" -auto-orient -resize '800x800>' -strip -quality 90 "$tmp/cover.webp" ||
    die "商品画像を変換できません: $cover_src"
  cover_url="cover.webp"
fi

# --- 書き出し ---
mkdir -p "$dir"
{
  echo "asin = $(toml_str "$asin")"
  echo "title = $(toml_str "$title")"
  echo "maker = $(toml_str "$maker")"
  echo "cover_url = $(toml_str "$cover_url")"
  if [[ -n $rakuten_url ]]; then
    echo "rakuten_url = $(toml_str "$rakuten_url")"
  fi
} >"$dir/product.toml"
if [[ -f $tmp/cover.webp ]]; then
  mv "$tmp/cover.webp" "$dir/cover.webp"
else
  # 上書きで URL に変えたとき、前の画像を残さない
  rm -f "$dir/cover.webp"
fi

echo
echo "作成しました: ${dir#"$ROOT"/}"
cat "$dir/product.toml"
echo
echo "記事に書く呼び出し:"
echo "{{< product asin=\"$asin\" />}}"
