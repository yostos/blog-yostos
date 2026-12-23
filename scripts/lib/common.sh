# shellcheck shell=bash
# common.sh - new-book.sh、new-magazine.sh、new-product.sh、new-linkcard.sh が共通で使う関数
#
# 実行はせず、各スクリプトから source する。
# 設計: docs/book-component-spec.md、docs/linkcard-component-spec.md
#
# 呼び出し側で set -euo pipefail を有効にしておくこと。
# 使う外部コマンド: curl, jq, cwebp, file, perl, avifdec（AVIF のとき）, sips（その他の形式のとき）

# 楽天ブックスなどへのアクセスに使う User-Agent
UA="Mozilla/5.0"

die() {
  echo "エラー: $*" >&2
  exit 1
}

# 必要なコマンドがそろっているか確かめる
require_commands() {
  local cmd
  for cmd in curl jq cwebp file perl; do
    command -v "$cmd" >/dev/null || die "$cmd が見つかりません"
  done
}

# 入力を1行読み、制御文字を除去してから変数に入れる。
# Amazon の商品ページなどからコピーした値には、目に見えない方向制御文字（U+200E など）や
# ゼロ幅文字が混ざるため、すべての入力でまずこれらを取り除き、前後の空白も削ってから処理する。
# 端末のエスケープシーケンス（矢印キーの ESC [ D など）も取り除く
#   ask <変数名> <プロンプト>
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

# 数字13桁の EAN-13 のチェックディジットを確かめる。ISBN-13 も雑誌の JAN も同じ計算
ean13_valid() {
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

# 書き出し先のフォルダーがすでにあれば、上書きするか確かめる
#   confirm_overwrite <フォルダー>
confirm_overwrite() {
  local yn
  if [[ -e $1 ]]; then
    ask yn "$1 はすでにあります。上書きしますか [y/N]: "
    [[ $yn == [yY] ]] || die "中止しました"
  fi
}

# 必須の文字列を聞いて標準出力に返す
#   ask_required <プロンプト>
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

# ASIN を聞いて、呼び出し側の変数 asin に入れる
ask_asin() {
  while :; do
    ask asin "Amazon の ASIN: "
    asin=$(printf '%s' "$asin" | tr -d ' ' | tr '[:lower:]' '[:upper:]')
    [[ $asin =~ ^[0-9A-Z]{10}$ ]] && break
    echo "ASIN は英数字10文字です"
  done
}

# Kindle 版の ASIN を聞いて、呼び出し側の変数 kindle_asin に入れる（空なら空のまま）
ask_kindle_asin() {
  while :; do
    ask kindle_asin "Kindle 版の ASIN（なければ空のまま Enter）: "
    kindle_asin=$(printf '%s' "$kindle_asin" | tr -d ' ' | tr '[:lower:]' '[:upper:]')
    if [[ -z $kindle_asin || $kindle_asin =~ ^B[0-9A-Z]{9}$ ]]; then
      break
    fi
    echo "Kindle 版の ASIN は B で始まる10文字です"
  done
}

# 変数に入ったパスから、ターミナルにドラッグしたときの引用符とバックスラッシュを外し、~ を展開する
#   clean_path <変数名>
clean_path() {
  local __p=${!1}
  __p=${__p#\"}
  __p=${__p%\"}
  __p=${__p#\'}
  __p=${__p%\'}
  __p=${__p//\\ / }
  __p=${__p/#\~/$HOME}
  printf -v "$1" '%s' "$__p"
}

# 表紙の URL かファイルのパスを聞いて、呼び出し側の変数 cover_src に入れる
#   ask_cover_src <呼び名（書影・表紙）>
ask_cover_src() {
  local word=$1
  while :; do
    ask cover_src "${word}の URL またはファイルのパス: "
    clean_path cover_src
    if [[ $cover_src =~ ^https?:// ]]; then
      break
    elif [[ -f $cover_src ]]; then
      break
    fi
    echo "https の URL か、存在するファイルのパスを入力してください"
  done
}

# 表紙を取得して WebP にする。WebP ならそのまま、ほかの形式は可逆圧縮の WebP に変換する
#   cover_to_webp <URL かパス> <作業フォルダー> <出力ファイル> <呼び名（書影・表紙）>
cover_to_webp() {
  local from=$1 work=$2 out=$3 word=$4
  local src="$work/cover-src" mime
  echo "${word}を用意しています..."
  if [[ $from =~ ^https?:// ]]; then
    curl -fsSL -A "$UA" "$from" -o "$src" || die "${word}をダウンロードできません: $from"
  else
    cp "$from" "$src"
  fi

  mime=$(file -b --mime-type "$src")
  case $mime in
    image/webp)
      cp "$src" "$out"
      ;;
    image/png | image/jpeg | image/tiff)
      cwebp -quiet -lossless -z 9 -exact "$src" -o "$out"
      ;;
    image/avif)
      command -v avifdec >/dev/null || die "avifdec が見つかりません"
      avifdec "$src" "$work/cover.png" >/dev/null
      cwebp -quiet -lossless -z 9 -exact "$work/cover.png" -o "$out"
      ;;
    image/*)
      # HEIC・GIF など。いったん PNG にしてから変換する
      command -v sips >/dev/null || die "$mime を変換できません（sips が見つかりません）"
      sips -s format png "$src" --out "$work/cover.png" >/dev/null
      cwebp -quiet -lossless -z 9 -exact "$work/cover.png" -o "$out"
      ;;
    *)
      die "${word}が画像ではありません（$mime）"
      ;;
  esac
}

# HTML の文字参照（&amp; &#39; &#x27; など）を元の文字に戻す。
# 1回の置換で戻すので、&#38;lt; は &lt; になる（< までは戻さない）。
# Unicode の範囲外の数値はそのまま残し、戻した結果の制御文字は取り除く
html_unescape() {
  perl -CSA -e '
    $_ = shift;
    my %e = (amp => "&", lt => "<", gt => ">", quot => "\"", apos => "'\''", nbsp => " ");
    s{&(?:#([0-9]+)|#[xX]([0-9A-Fa-f]+)|(amp|lt|gt|quot|apos|nbsp));}{
      my $n = defined $1 ? $1 : defined $2 ? hex $2 : undef;
      defined $n ? ($n <= 0x10FFFF ? chr $n : $&) : $e{$3}
    }ge;
    s/[\p{Cc}\p{Cf}]//g;
    print' -- "$1"
}

# 楽天ブックスを ISBN か JAN で検索し、最初の商品を商品名と一緒に見せて確かめてから
# 呼び出し側の変数 rakuten_url に入れる（別の版や号のことがあるため）。違うときや見つからないときは
# 入力を求め、空なら rakuten_url は空のまま（楽天のリンクを出さない）
#   rakuten_lookup <ISBN-13 か JAN（数字13桁）>
rakuten_lookup() {
  local key=$1 hit url name ok prompt
  echo "楽天ブックスで商品を検索しています..."
  rakuten_url=""
  # 検索結果の商品画像のリンク <a href=".../rb/<番号>/..."><img ... alt="<名前>"> から、
  # URL と名前を取る。楽天がマークアップを変えて取れなくなったときは、
  # 見つからなかったときと同じく入力を求める
  hit=$(curl -fsSL -A "$UA" "https://books.rakuten.co.jp/search?sitem=$key" |
    perl -0ne 'print "https://$1\t$2" if m{(books\.rakuten\.co\.jp/rb/[0-9]+/)[^"]*"><img [^>]*?alt="([^"]*)"}' || true)
  prompt="楽天ブックスで見つかりませんでした。商品の URL（なければ空のまま Enter）: "
  if [[ -n $hit ]]; then
    url=${hit%%$'\t'*}
    name=$(html_unescape "${hit#*$'\t'}")
    echo "楽天ブックスで見つかりました: $name"
    echo "  $url"
    ask ok "この商品でよいですか？ [Y/n]: "
    if [[ $ok =~ ^[Nn] ]]; then
      prompt="楽天ブックスの商品の URL（なければ空のまま Enter）: "
    else
      rakuten_url=$url
      return
    fi
  fi
  while :; do
    ask rakuten_url "$prompt"
    [[ -z $rakuten_url || $rakuten_url =~ ^https://books\.rakuten\.co\.jp/rb/[0-9]+/?$ ]] && break
    echo "https://books.rakuten.co.jp/rb/<商品番号>/ の形で入力してください"
  done
}
