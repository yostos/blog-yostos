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
UA="Mozilla/5.0"

die() {
  echo "エラー: $*" >&2
  exit 1
}

for cmd in curl jq cwebp file perl; do
  command -v "$cmd" >/dev/null || die "$cmd が見つかりません"
done

# 入力を1行読み、制御文字を除去してから変数に入れる。
# Amazon の商品ページなどからコピーした値には、目に見えない方向制御文字（U+200E など）や
# ゼロ幅文字が混ざるため、すべての入力でまずこれらを取り除き、前後の空白も削ってから処理する。
# 端末のエスケープシーケンス（矢印キーの ESC [ D など）も取り除く
ask() {
  local __var=$1 __prompt=$2 __raw
  # 入力が尽きたら（Ctrl-D など）中止する
  # -e で行編集（矢印キーなど）を有効にする。無効だと矢印キーが「^[[D」のような文字列で入る
  read -e -r -p "$__prompt" __raw || [[ -n $__raw ]] || die "入力が中断されました"
  printf -v "$__var" '%s' "$(perl -CSA -e '$_ = shift; s/\e\[[0-9;]*[A-Za-z]//g; s/[\p{Cc}\p{Cf}]//g; s/^\s+|\s+$//g; print' -- "$__raw")"
}

# 文字列を TOML の基本文字列にする（JSON の文字列は TOML の基本文字列として有効）
toml_str() {
  jq -n --arg v "$1" '$v'
}

# JAN（数字13桁）のチェックディジットを確かめる
jan_valid() {
  local d=$1 sum=0 i
  for ((i = 0; i < 13; i++)); do
    if ((i % 2 == 0)); then
      sum=$((sum + ${d:i:1}))
    else
      sum=$((sum + ${d:i:1} * 3))
    fi
  done
  ((sum % 10 == 0))
}

# 必須の文字列を聞く
ask_required() {
  local prompt=$1 value
  while :; do
    ask value "$prompt: "
    value=$(echo "$value" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    [[ -n $value ]] && break
    echo "入力してください" >&2
  done
  echo "$value"
}

# --- JAN ---
while :; do
  ask input "JAN コード（491 で始まる13桁）: "
  jan=${input//[- ]/}
  if [[ ! $jan =~ ^491[0-9]{10}$ ]]; then
    echo "491 で始まる13桁で入力してください（価格の5桁は含めない）"
    continue
  fi
  if ! jan_valid "$jan"; then
    echo "チェックディジットが合いません。入力を確かめてください"
    continue
  fi
  break
done
dir="$MAGAZINES_DIR/$jan"

if [[ -e $dir ]]; then
  ask yn "$dir はすでにあります。上書きしますか [y/N]: "
  [[ $yn == [yY] ]] || die "中止しました"
fi

# --- 雑誌名 ---
title=$(ask_required "雑誌名（何月号まで含める）")

# --- ASIN ---
while :; do
  ask asin "Amazon の ASIN: "
  asin=$(printf '%s' "$asin" | tr -d ' ' | tr '[:lower:]' '[:upper:]')
  [[ $asin =~ ^[0-9A-Z]{10}$ ]] && break
  echo "ASIN は英数字10文字です"
done

# --- Kindle 版の ASIN ---
while :; do
  ask kindle_asin "Kindle 版の ASIN（なければ空のまま Enter）: "
  kindle_asin=$(printf '%s' "$kindle_asin" | tr -d ' ' | tr '[:lower:]' '[:upper:]')
  if [[ -z $kindle_asin || $kindle_asin =~ ^B[0-9A-Z]{9}$ ]]; then
    break
  fi
  echo "Kindle 版の ASIN は B で始まる10文字です"
done

# --- 出版社 ---
publisher=$(ask_required "出版社")

# --- 表紙 ---
while :; do
  ask cover_src "表紙の URL またはファイルのパス: "
  # ターミナルにドラッグしたパスの引用符とバックスラッシュを外す
  cover_src=${cover_src#\"}
  cover_src=${cover_src%\"}
  cover_src=${cover_src#\'}
  cover_src=${cover_src%\'}
  cover_src=${cover_src//\\ / }
  cover_src=${cover_src/#\~/$HOME}
  if [[ $cover_src =~ ^https?:// ]]; then
    break
  elif [[ -f $cover_src ]]; then
    break
  fi
  echo "https の URL か、存在するファイルのパスを入力してください"
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# --- 楽天ブックス ---
# 検索結果の最初の商品を、誌名と一緒に見せて確かめてもらう（別の版や号のことがある）
echo "楽天ブックスで商品を検索しています..."
rakuten_url=""
# 検索結果の商品画像のリンク <a href=".../rb/<番号>/..."><img ... alt="<書名>"> から、URL と書名を取る。
# 楽天がマークアップを変えて取れなくなったときは、見つからなかったときと同じく入力を求める
hit=$(curl -fsSL -A "$UA" "https://books.rakuten.co.jp/search?sitem=$jan" |
  perl -0ne 'print "https://$1\t$2" if m{(books\.rakuten\.co\.jp/rb/[0-9]+/)[^"]*"><img [^>]*?alt="([^"]*)"}' || true)
prompt="楽天ブックスで見つかりませんでした。商品の URL（なければ空のまま Enter）: "
if [[ -n $hit ]]; then
  echo "楽天ブックスで見つかりました: ${hit#*$'\t'}"
  echo "  ${hit%%$'\t'*}"
  ask ok "この商品でよいですか？ [Y/n]: "
  if [[ $ok =~ ^[Nn] ]]; then
    prompt="楽天ブックスの商品の URL（なければ空のまま Enter）: "
  else
    rakuten_url=${hit%%$'\t'*}
  fi
fi
if [[ -z $rakuten_url ]]; then
  while :; do
    ask rakuten_url "$prompt"
    [[ -z $rakuten_url || $rakuten_url =~ ^https://books\.rakuten\.co\.jp/rb/[0-9]+/?$ ]] && break
    echo "https://books.rakuten.co.jp/rb/<商品番号>/ の形で入力してください"
  done
fi

# --- 表紙を取得して WebP にする ---
echo "表紙を用意しています..."
src="$tmp/cover-src"
if [[ $cover_src =~ ^https?:// ]]; then
  curl -fsSL -A "$UA" "$cover_src" -o "$src" || die "表紙をダウンロードできません: $cover_src"
else
  cp "$cover_src" "$src"
fi

mime=$(file -b --mime-type "$src")
case $mime in
  image/webp)
    cp "$src" "$tmp/cover.webp"
    ;;
  image/png | image/jpeg | image/tiff)
    cwebp -quiet -lossless -z 9 -exact "$src" -o "$tmp/cover.webp"
    ;;
  image/avif)
    command -v avifdec >/dev/null || die "avifdec が見つかりません"
    avifdec "$src" "$tmp/cover.png" >/dev/null
    cwebp -quiet -lossless -z 9 -exact "$tmp/cover.png" -o "$tmp/cover.webp"
    ;;
  image/*)
    # HEIC・GIF など。いったん PNG にしてから変換する
    command -v sips >/dev/null || die "$mime を変換できません（sips が見つかりません）"
    sips -s format png "$src" --out "$tmp/cover.png" >/dev/null
    cwebp -quiet -lossless -z 9 -exact "$tmp/cover.png" -o "$tmp/cover.webp"
    ;;
  *)
    die "表紙が画像ではありません（$mime）"
    ;;
esac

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
