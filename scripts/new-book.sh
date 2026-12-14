#!/usr/bin/env bash
# new-book.sh - book コンポーネント用の書籍データを作る
#
# 対話で ISBN-13、Kindle 版の ASIN、書影の場所を聞き、
# content/books/<ISBN-13>/ に book.toml と cover.webp を作る。
# 設計: docs/book-component-spec.md
#
#   bash scripts/new-book.sh
#
# - 書名・著者・出版社は openBD（https://openbd.jp/）の値をそのまま入れる
# - asin は ISBN-13 から ISBN-10 を計算する（979 で始まる ISBN は入力を求める）
# - rakuten_url は楽天ブックスを ISBN で検索し、最初の商品を書名と一緒に見せて確かめる。
#   違うときや見つからないときは入力を求める（空なら楽天のリンクは出さない）
# - 書影は https の URL かローカルファイル。WebP でなければ可逆圧縮の WebP に変換する
#
# 必要なコマンド: curl, jq, cwebp, file, perl, avifdec（AVIF のとき）, sips（その他の形式のとき）
#
# 環境変数 BOOKS_DIR で出力先を変えられる（既定: content/books）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BOOKS_DIR="${BOOKS_DIR:-$ROOT/content/books}"

# 共通の関数（ask、楽天ブックスの検索、表紙の変換など）
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"
require_commands

# 978 で始まる ISBN-13（数字13桁）から ISBN-10 を求める
isbn10_from_13() {
  local body=${1:3:9} sum=0 i c
  for ((i = 0; i < 9; i++)); do
    sum=$((sum + (10 - i) * ${body:i:1}))
  done
  c=$(((11 - sum % 11) % 11))
  if ((c == 10)); then
    echo "${body}X"
  else
    echo "${body}${c}"
  fi
}

# --- ISBN-13 ---
while :; do
  ask input "ISBN-13: "
  digits=${input//[- ]/}
  if [[ ! $digits =~ ^97[89][0-9]{10}$ ]]; then
    echo "978 か 979 で始まる13桁で入力してください（ハイフンはあってもなくてもよい）"
    continue
  fi
  if ! ean13_valid "$digits"; then
    echo "チェックディジットが合いません。入力を確かめてください"
    continue
  fi
  break
done
isbn13="${digits:0:3}-${digits:3}"
dir="$BOOKS_DIR/$isbn13"

confirm_overwrite "$dir"

# --- Kindle 版の ASIN ---
ask_kindle_asin

# --- 書影 ---
ask_cover_src "書影"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# --- openBD ---
echo "openBD から書誌を取得しています..."
curl -fsS "https://api.openbd.jp/v1/get?isbn=$digits" -o "$tmp/openbd.json" ||
  die "openBD に接続できません"
if [[ $(jq '.[0]' "$tmp/openbd.json") == null ]]; then
  die "openBD にこの ISBN（$isbn13）の書誌がありません"
fi
title=$(jq -r '.[0].summary.title' "$tmp/openbd.json")
author=$(jq -r '.[0].summary.author' "$tmp/openbd.json")
publisher=$(jq -r '.[0].summary.publisher' "$tmp/openbd.json")

# --- Amazon の ASIN ---
if [[ $digits == 978* ]]; then
  asin=$(isbn10_from_13 "$digits")
else
  while :; do
    ask asin "979 で始まる ISBN には ISBN-10 がありません。Amazon の ASIN: "
    asin=$(printf '%s' "$asin" | tr -d ' ' | tr '[:lower:]' '[:upper:]')
    [[ $asin =~ ^[0-9A-Z]{10}$ ]] && break
    echo "ASIN は英数字10文字です"
  done
fi

# --- 楽天ブックス ---
rakuten_lookup "$digits"

# --- 書影を取得して WebP にする ---
cover_to_webp "$cover_src" "$tmp" "$tmp/cover.webp" "書影"

# --- 書き出し ---
mkdir -p "$dir"
{
  echo "isbn13 = $(toml_str "$isbn13")"
  echo "title = $(toml_str "$title")"
  echo "author = $(toml_str "$author")"
  echo "publisher = $(toml_str "$publisher")"
  echo 'cover_url = "cover.webp"'
  echo "asin = $(toml_str "$asin")"
  if [[ -n $kindle_asin ]]; then
    echo "kindle_asin = $(toml_str "$kindle_asin")"
  fi
  if [[ -n $rakuten_url ]]; then
    echo "rakuten_url = $(toml_str "$rakuten_url")"
  fi
} >"$dir/book.toml"
mv "$tmp/cover.webp" "$dir/cover.webp"

echo
echo "作成しました: ${dir#"$ROOT"/}"
cat "$dir/book.toml"
echo
echo "記事に書く呼び出し:"
echo "{{< book isbn=\"$isbn13\" />}}"
