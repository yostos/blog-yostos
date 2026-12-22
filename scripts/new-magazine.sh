#!/usr/bin/env bash
# new-magazine.sh - magazine コンポーネント用の雑誌データを作る
#
# 対話で JAN コード、雑誌名、ASIN、Kindle 版の ASIN、出版社、表紙の場所を聞き、
# content/magazines/<JAN>/ に magazine.toml と cover.webp を作る。
# 設計: docs/book-component-spec.md
#
#   bash scripts/new-magazine.sh
#
# - 雑誌には ISBN がなく、書誌を無料で取得できるサービスもないので、書誌はすべて入力する
# - rakuten_url は楽天ブックスを JAN（13桁）で検索し、最初の商品を誌名と一緒に見せて確かめる。
#   違うときや見つからないときは入力を求める（空なら楽天のリンクは出さない）
# - JAN は雑誌の13桁（491 で始まる）。価格を表す5桁のアドオンは含めない
# - 表紙は https の URL かローカルファイル。WebP でなければ可逆圧縮の WebP に変換する
#
# 必要なコマンド: curl, jq, cwebp, file, perl, avifdec（AVIF のとき）, sips（その他の形式のとき）
#
# 環境変数 MAGAZINES_DIR で出力先を変えられる（既定: content/magazines）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MAGAZINES_DIR="${MAGAZINES_DIR:-$ROOT/content/magazines}"

# 共通の関数（ask、楽天ブックスの検索、表紙の変換など）
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"
require_commands

# --- JAN ---
while :; do
  ask input "JAN コード（491 で始まる13桁）: "
  jan=${input//[- ]/}
  if [[ ! $jan =~ ^491[0-9]{10}$ ]]; then
    echo "491 で始まる13桁で入力してください（価格の5桁は含めない）"
    continue
  fi
  if ! ean13_valid "$jan"; then
    echo "チェックディジットが合いません。入力を確かめてください"
    continue
  fi
  break
done
dir="$MAGAZINES_DIR/$jan"

confirm_overwrite "$dir"

# --- 雑誌名 ---
title=$(ask_required "雑誌名（何月号まで含める）")

# --- ASIN ---
ask_asin

# --- Kindle 版の ASIN ---
ask_kindle_asin

# --- 出版社 ---
publisher=$(ask_required "出版社")

# --- 表紙 ---
ask_cover_src "表紙"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# --- 楽天ブックス ---
rakuten_lookup "$jan"

# --- 表紙を取得して WebP にする ---
cover_to_webp "$cover_src" "$tmp" "$tmp/cover.webp" "表紙"

# --- 書き出し ---
mkdir -p "$dir"
{
  echo "jan = $(toml_str "$jan")"
  echo "title = $(toml_str "$title")"
  echo "publisher = $(toml_str "$publisher")"
  echo 'cover_url = "cover.webp"'
  echo "asin = $(toml_str "$asin")"
  if [[ -n $kindle_asin ]]; then
    echo "kindle_asin = $(toml_str "$kindle_asin")"
  fi
  if [[ -n $rakuten_url ]]; then
    echo "rakuten_url = $(toml_str "$rakuten_url")"
  fi
} >"$dir/magazine.toml"
mv "$tmp/cover.webp" "$dir/cover.webp"

echo
echo "作成しました: ${dir#"$ROOT"/}"
cat "$dir/magazine.toml"
echo
echo "記事に書く呼び出し:"
echo "{{< magazine jan=\"$jan\" />}}"
