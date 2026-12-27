#!/usr/bin/env bash
# new-linkcard.sh - linkcard コンポーネント用のリンク先の情報を作る
#
# リンク先のページからタイトル、説明文、サイト名、画像を取得し、対話で確認してから
# content/linkcards/<URL の SHA-256>/ に linkcard.toml と cover.webp（画像があるとき）を作る。
# 設計: docs/linkcard-component-spec.md
#
#   bash scripts/new-linkcard.sh https://example.com/article
#   bash scripts/new-linkcard.sh @/blog/2026/03/gyrotriage/index.md
#
# - @/ で始まる自分の記事は、通信せずに手元のファイルから読み取る
# - 画像は 800px 四方に収まる WebP にして保存する
#
# 必要なコマンド: curl, jq, perl, file, shasum, magick, python3（3.11 以降）
#
# 環境変数 LINKCARDS_DIR で出力先を変えられる（既定: content/linkcards）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LINKCARDS_DIR="${LINKCARDS_DIR:-$ROOT/content/linkcards}"

# 共通の関数（ask、confirm_overwrite、toml_str など）
# shellcheck source=lib/common.sh
source "$ROOT/scripts/lib/common.sh"
for cmd in curl jq perl file shasum magick python3; do
  command -v "$cmd" >/dev/null || die "$cmd が見つかりません"
done

python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' ||
  die "Python 3.11 以降が必要です（$(command -v python3) は $(python3 --version 2>&1)）"

[[ $# -eq 1 ]] || die "使い方: bash scripts/new-linkcard.sh <URL か @/ で始まる記事のパス>"
url=$1
[[ $url =~ ^(https?://|@/)[^[:space:]\"\<\>]+$ ]] ||
  die "http://、https://、@/ のどれかで始まる URL を指定してください: $url"

# 取得先は転送先も含めて HTTP と HTTPS だけにする（file:// などを読ませない）
fetch() {
  curl -fsSL --compressed --max-time 30 --proto '=http,https' --proto-redir '=http,https' -A "$UA" "$@"
}

# 画像を取得し、保存用の WebP にする。失敗したら理由を表示して 1 を返す
#   prepare_image <URL かファイルのパス>
prepare_image() {
  local from=$1 src="$tmp/image-src" mime
  rm -f "$src" "$tmp/cover.webp"
  if [[ $from == /* || -f $from ]]; then
    cp "$from" "$src" || return 1
  elif ! fetch "$from" -o "$src"; then
    echo "画像をダウンロードできません: $from" >&2
    return 1
  fi
  # SVG などは変換時に外部の参照を読み込むことがあるので、決めた形式だけを受け付ける
  mime=$(file -b --mime-type "$src")
  case $mime in
    image/png | image/jpeg | image/webp | image/avif | image/gif) ;;
    *)
      echo "対応していない形式です（$mime）: $from" >&2
      return 1
      ;;
  esac
  # [0]: アニメーションは先頭の1コマだけを使う
  if ! magick "${mime#image/}:$src[0]" -auto-orient -resize '800x800>' -strip -quality 90 "$tmp/cover.webp"; then
    echo "画像を変換できません: $from" >&2
    return 1
  fi
}

id=$(printf '%s' "$url" | shasum -a 256 | cut -d ' ' -f 1)
dir="$LINKCARDS_DIR/$id"
old="$LINKCARDS_DIR/.old-$id" # 上書きの間だけ、元のカードを退避する場所
tmp=""
stage=""

# 退避した元のカードを片付ける。新しいカードを置く前に終わっていたら、元の場所に戻す
settle_old() {
  [[ -e $old ]] || return 0
  if [[ -e $dir ]]; then
    rm -rf "$old"
  elif mv "$old" "$dir"; then
    echo "上書きが途中で終わったので、元のカードに戻しました" >&2
  else
    echo "元のカードを戻せませんでした。$old に残しています" >&2
    return 1
  fi
}

# 終了時の処理。エラーや Ctrl-C、SIGTERM で終わるときにも動く
cleanup() {
  trap '' INT TERM HUP
  settle_old || true
  rm -rf ${tmp:+"$tmp"} ${stage:+"$stage"}
}
trap cleanup EXIT

# 前回、終了時の処理が動かないまま終わっていたら（kill -9 や停電）、先に片付ける
settle_old || exit 1

if [[ -f $dir/linkcard.toml ]]; then
  echo "登録済みです。上書きすると、手直しした内容も失われます:"
  cat "$dir/linkcard.toml"
fi
confirm_overwrite "$dir"

tmp=$(mktemp -d)

# --- 情報を取得する ---
if [[ $url == @/* ]]; then
  meta=$(python3 "$ROOT/scripts/lib/linkcard_meta.py" local "$url" "$ROOT") || exit 1
else
  echo "ページを取得しています..."
  info=$(fetch "$url" -o "$tmp/page.html" -w '%{url_effective}\n%{content_type}') ||
    die "ページを取得できません: $url"
  meta=$(python3 "$ROOT/scripts/lib/linkcard_meta.py" html "$tmp/page.html" "$url" \
    "${info%%$'\n'*}" "${info#*$'\n'}") || die "ページを読み取れません: $url"
fi
title=$(jq -r .title <<<"$meta")
description=$(jq -r .description <<<"$meta")
site_name=$(jq -r .site_name <<<"$meta")
image=$(jq -r .image <<<"$meta")

# --- タイトル・説明文 ---
echo
echo "タイトル: $title"
ask answer "Enter で採用、入力で置き換え: "
title=${answer:-$title}

echo
if [[ -n $description ]]; then
  echo "説明文: $description"
  ask answer "Enter で採用、入力で置き換え、- で省略: "
  description=${answer:-$description}
  [[ $description != - ]] || description=""
else
  ask description "説明文を取得できませんでした。入力してください（なければ空のまま Enter）: "
fi

# --- 画像 ---
echo
if [[ -n $image ]]; then
  echo "画像: $image"
  ask answer "Enter で採用、ファイルのパスで差し替え、- で画像なし: "
  if [[ $answer == - ]]; then
    image=""
  elif [[ -n $answer ]]; then
    image=$answer
    clean_path image
  fi
else
  ask image "画像がありません。ファイルのパス（なければ空のまま Enter）: "
  clean_path image
fi
while [[ -n $image ]] && ! prepare_image "$image"; do
  ask image "別の画像ファイルのパス（空なら画像なし）: "
  clean_path image
done

# --- 書き出し ---
# 途中で失敗しても元のカードが残るように、別のフォルダーにそろえてから入れ替える
mkdir -p "$LINKCARDS_DIR"
stage=$(mktemp -d "$LINKCARDS_DIR/.new-XXXXXX")
chmod 755 "$stage"
fetched_at=$(date '+%Y-%m-%dT%H:%M:%S%z')
{
  echo "id = $(toml_str "$id")"
  echo "url = $(toml_str "$url")"
  echo "title = $(toml_str "$title")"
  [[ -z $description ]] || echo "description = $(toml_str "$description")"
  echo "site_name = $(toml_str "$site_name")"
  [[ -z $image ]] || echo 'image = "cover.webp"'
  # +0900 を TOML の形式（+09:00）にする
  echo "fetched_at = ${fetched_at:0:22}:${fetched_at:22}"
} >"$stage/linkcard.toml"
if [[ -n $image ]]; then
  mv "$tmp/cover.webp" "$stage/cover.webp"
fi
# ここから先で終わったときは、cleanup が元のカードを戻す。
# シグナルを受けても、実行中の mv が終わるのを待ってから cleanup に入るように、ここで受け取る
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
if [[ -e $dir ]]; then
  mv "$dir" "$old"
fi
mv "$stage" "$dir" || die "書き出せませんでした: $dir"

echo
echo "作成しました: ${dir#"$ROOT"/}"
cat "$dir/linkcard.toml"
echo
echo "記事に書く呼び出し:"
echo "{{< linkcard url=\"$url\" />}}"
