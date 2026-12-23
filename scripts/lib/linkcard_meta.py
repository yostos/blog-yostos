"""linkcard_meta.py - リンクカードの属性を取り出し、JSON で標準出力に書く

new-linkcard.sh から呼び出す。設計: docs/linkcard-component-spec.md

  python3 linkcard_meta.py html <HTML ファイル> <入力した URL> <転送後の URL> <Content-Type>
  python3 linkcard_meta.py local <@/ で始まるパス> <リポジトリーのルート>

出力: title, description, site_name, image（取得できない値は空文字列）
"""

import json
import re
import sys
import tomllib
import unicodedata
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urljoin, urlsplit


def clean(value):
    """制御文字を除き、改行や連続する空白を1つの空白にする"""
    value = " ".join((value or "").split())
    return "".join(c for c in value if unicodedata.category(c) not in ("Cc", "Cf"))


class MetaParser(HTMLParser):
    """文字参照（&amp; など）は HTMLParser が元の文字に戻す"""

    def __init__(self):
        super().__init__()
        self.meta = {}
        self.title = ""
        self.base = ""
        self._in_title = False
        self._title_done = False

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "meta":
            key = (attrs.get("property") or attrs.get("name") or "").lower()
            value = clean(attrs.get("content"))
            if key and value:
                self.meta.setdefault(key, value)
        elif tag == "base" and not self.base:
            self.base = (attrs.get("href") or "").strip()
        elif tag == "title" and not self._title_done:
            self._in_title = True

    def handle_endtag(self, tag):
        if tag == "title" and self._in_title:
            self._in_title = False
            self._title_done = True  # SVG の <title> などを混ぜない

    def handle_data(self, data):
        if self._in_title:
            self.title += data


def decode(raw, content_type):
    """文字コードは Content-Type、<meta> の順に調べ、なければ UTF-8 とみなす"""
    pattern = r"charset\s*=\s*[\"']?\s*([\w.:-]+)"
    found = re.search(pattern, content_type, re.I) or re.search(
        pattern, raw[:4096].decode("ascii", "ignore"), re.I
    )
    try:
        return raw.decode(found.group(1) if found else "utf-8", "replace")
    except LookupError:
        return raw.decode("utf-8", "replace")


def from_html(path, url, final_url, content_type):
    parser = MetaParser()
    parser.feed(decode(Path(path).read_bytes(), content_type))
    parser.close()

    def first(*keys):
        return next((parser.meta[k] for k in keys if k in parser.meta), "")

    parts = urlsplit(url)
    title = first("og:title", "twitter:title") or clean(parser.title)
    # GitHub のリポジトリーは「GitHub - 所有者/名前: 説明文」と長いので縮める
    repo = re.fullmatch(r"/([\w.-]+/[\w.-]+?)(?:\.git)?/?", parts.path)
    if parts.hostname == "github.com" and repo and title.startswith("GitHub - "):
        title = repo.group(1)

    image = first("og:image", "og:image:url", "twitter:image", "twitter:image:src")
    if image:
        try:
            image = urljoin(urljoin(final_url, parser.base), image)
        except ValueError:
            # URL として解釈できない値は、画像がない場合と同じに扱う
            print(f"画像の URL を解釈できません: {image}", file=sys.stderr)
            image = ""
    return {
        "title": title or parts.hostname,
        "description": first("og:description", "twitter:description", "description"),
        "site_name": first("og:site_name") or parts.hostname,
        "image": image,
    }


def from_local(link, root):
    root = Path(root)
    content = (root / "content").resolve()
    page = (content / link.removeprefix("@/")).resolve()
    if not page.is_relative_to(content) or page.suffix != ".md" or not page.is_file():
        sys.exit(f"エラー: 記事が見つかりません: {link}")
    front = re.match(r"\+\+\+\r?\n(.*?)\r?\n\+\+\+", page.read_text("utf-8"), re.S)
    if not front:
        sys.exit(f"エラー: frontmatter を読めません: {link}")
    data = tomllib.loads(front.group(1))
    config = tomllib.loads((root / "config.toml").read_text("utf-8"))
    extra = data.get("extra", {})
    image = ""
    for name in (extra.get("local_image"), extra.get("social_media_card")):
        if not name:
            continue
        # 記事のフォルダー、content/、static/ の順に探す
        for base in (page.parent, content, root / "static"):
            if (base / name.lstrip("/")).is_file():
                image = str(base / name.lstrip("/"))
                break
        if image:
            break
    return {
        "title": clean(data.get("title")) or clean(config["title"]),
        "description": clean(data.get("description")),
        "site_name": clean(config["title"]),
        "image": image,
    }


if __name__ == "__main__":
    mode, *args = sys.argv[1:]
    result = from_html(*args) if mode == "html" else from_local(*args)
    print(json.dumps(result, ensure_ascii=False))
