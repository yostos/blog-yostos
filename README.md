# Coded Chords

[![Deploy to Cloudflare Workers](https://github.com/yostos/blog-yostos/actions/workflows/deploy.yml/badge.svg)](https://github.com/yostos/blog-yostos/actions/workflows/deploy.yml)
[![Textlint](https://github.com/yostos/blog-yostos/actions/workflows/textlint.yml/badge.svg)](https://github.com/yostos/blog-yostos/actions/workflows/textlint.yml)
[![Zola](https://img.shields.io/badge/Zola-0.23.6-blue?logo=zola)](https://www.getzola.org/)
[![Theme: tabi](https://img.shields.io/badge/Theme-tabi-orange)](https://github.com/welpo/tabi)
[![Articles](https://img.shields.io/badge/Articles-430+-green)](https://codedchords.dev)

**Live Site**: [https://codedchords.dev](https://codedchords.dev)

## About This Blog

**Coded Chords** is a personal blog by Toshiyuki Yoshida — the name reflects the intersection of two passions: **code** (technology) and **chords** (music, especially guitar).

This blog covers a diverse range of topics:

- **Technology** — Generative AI (Claude, LLMs), software development, security, cloud (AWS), CLI tools
- **Music & Guitar** — Guitar gear reviews, playing techniques, effects pedals, music production
- **Current Affairs** — Commentary on news and events, particularly in Japan and Korea
- **Drone** — FPV flying, aerial photography
- **Gaming** — Splatoon series
- **Travel & Photography** — Trip reports, scenic photography
- **Books & Manga** — Reviews and recommendations
- **Life & Career** — Personal reflections

The blog has been running since 2024, with **430+ articles** covering these topics.

## Tech Stack

| Component | Technology |
|-----------|------------|
| Static Site Generator | [Zola](https://www.getzola.org/) |
| Theme | [tabi](https://github.com/welpo/tabi) |
| Hosting | [Cloudflare Workers](https://workers.cloudflare.com/) |
| Comments | [giscus](https://giscus.app/) |
| CI/CD | GitHub Actions |
| Linting | [textlint](https://textlint.github.io/) |

## CI/CD Pipeline

All changes, including typo fixes, go through a branch and a pull request.
`main` is protected, and publishing means squash-merging a pull request.
See `docs/repository-workflow.md` for the full rules.

```
[Branch]
     │
     └─ commit / push (no local hooks)
            │
            ▼
[Pull Request] ── required checks
     │
     ├─ textlint.yml ──────────── Text quality check
     │
     ├─ ogp-check.yml ─────────── ogp.webp exists for all articles
     │
     ├─ zola-build.yml ────────── The site builds
     │
     └─ cover-check.yml ───────── Added articles have a cover image
            │
            ▼ squash merge
[main]
     │
     ├─ textlint.yml, ogp-check.yml ── re-check the merged state
     │
     ├─ deploy.yml ────────────── zola build and deploy
     │
     └─ bluesky-post.yml ──────── Post new articles to Bluesky
```

### Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| **Textlint** | Push/PR to main | Lint all Markdown files (required check) |
| **OGP Check** | Push/PR to main | Check `ogp.webp` and `social_media_card` for all articles (required check) |
| **Zola Build** | PR to main | Build the site with `zola build` (required check) |
| **Cover Check** | PR to main | Check `local_image` and its file for added articles (required check) |
| **Deploy** | Push to main | Build and deploy |
| **Bluesky Post** | Push to main (`content/**`) | Post new articles to Bluesky |
| **Zola Check** | Monthly (15th) / Manual | Validate external links, including link cards |

## Development

### Prerequisites

- [Zola](https://www.getzola.org/) 0.23.6+
- [Node.js](https://nodejs.org/) 20+

```bash
# Fetch the theme (required after clone)
git submodule update --init --recursive

# Install dependencies
npm install

# Start dev server with live reload
zola serve

# Build for production (outputs to public/)
zola build

# Check for errors
zola check

# Run textlint
npm run lint

# Fix textlint errors automatically
npm run lint:fix
```

## Link Card

Display a URL as a rich preview card using the `linkcard` component
(`templates/components/linkcard.html`).
The title, description and image of the page are saved beforehand in
`content/linkcards/<SHA-256 of the URL>/` (`linkcard.toml` and the image),
which is not published on its own. Create it with
`bash scripts/new-linkcard.sh <url>`, which fetches the page and asks you to
confirm each value. The build fails if the URL is not registered.
For an article on this site, an `@/` path such as
`@/blog/2026/03/gyrotriage/index.md` also works.
See `docs/linkcard-component-spec.md`.

```markdown
<!-- textlint-disable -->

{{< linkcard url="https://example.com/article" />}}

<!-- textlint-enable -->
```

## Book Card

Display a book with its cover, affiliate links to Amazon, Kindle and
Rakuten Books, and a library search link (Calil) using the `book` component
(`templates/components/book.html`).
Book data lives in `content/books/<ISBN-13>/` (`book.toml` and the cover image),
which is not published on its own. Create it with `bash scripts/new-book.sh`,
which asks for the ISBN-13, the Kindle ASIN and the cover image.
See `docs/book-component-spec.md`.

```markdown
<!-- textlint-disable -->

{{< book isbn="978-4822247577" />}}

<!-- textlint-enable -->
```

Magazines have no ISBN. Use the `magazine` component with the issue's 13-digit
JAN code instead; it shows Amazon, Kindle and Rakuten Books links (no library
link). Create the data in
`content/magazines/<JAN>/` with `bash scripts/new-magazine.sh`, which asks for
the JAN, the title (with the issue), the ASIN, the Kindle ASIN, the publisher
and the cover image.

```markdown
<!-- textlint-disable -->

{{< magazine jan="4912088370172" />}}

<!-- textlint-enable -->
```

For anything else, use the `product` component with the Amazon ASIN; it shows
Amazon and Rakuten Ichiba links. Create the data in `content/products/<ASIN>/`
with `bash scripts/new-product.sh`, which asks for the ASIN, the product name,
the maker, the image (a file or an https URL) and the Rakuten URL.

```markdown
<!-- textlint-disable -->

{{< product asin="B0XXXXXXXX" />}}

<!-- textlint-enable -->
```

## OGP Image Generation

Each article has an auto-generated OGP image (`ogp.webp`) for social media sharing.

**How it works**:
- If an article has an image ≥1200×630px, it's used as the background
- Otherwise, the default background (`static/images/coded-chords.webp`) is used
- Title, blog name, and author are overlaid on all images

**Usage**:

```bash
# Generate OGP images for new articles (skips existing)
npm run ogp

# Preview what would be generated (dry-run)
npm run ogp:dry-run

# Regenerate all OGP images (force overwrite)
npm run ogp -- --force
```

**Font Setup** (required for first run):

`scripts/fonts/` is **gitignored** — it holds a commercially licensed
font, so the files are not distributed with this repository. A fresh clone
will therefore fail OGP generation until you obtain the fonts yourself and
place them there under these exact filenames:

| File | Purpose | License | Source |
|------|---------|---------|--------|
| `BerkeleyMono-Medium.otf` | Latin text and tags | Commercial | [Berkeley Graphics](https://usgraphics.com/products/berkeley-mono) (desktop OTF package) |
| `IBMPlexSansJP-Medium.otf` | Japanese titles | OFL 1.1 | [IBM/plex](https://github.com/IBM/plex) (`fonts/complete/otf/hinted/`) |

Satori only reads **static** TrueType/CFF outlines. Two things that will *not* work:

- `.woff2` files — including the Berkeley Mono already in `static/fonts/`,
  which is the web build. Decompress with `woff2_decompress` if that is all
  you have.
- Variable fonts (`CFF2` + `fvar`), such as `Berkeley Mono Variable.otf`.

Also note that some Berkeley Mono desktop packages ship only four weights and
omit Medium; pick the one that contains `BerkeleyMono-Medium.otf`.

Verify with `npm run ogp:dry-run` — font loading errors surface there.

See `docs/ogp-generation.md` for details.

## Project Structure

```
content/
  blog/
    YYYY/MM/slug/     # Blog articles (year/month/slug format)
      index.md        # Article content (TOML frontmatter)
      ogp.webp        # OGP image (auto-generated)
      *.webp          # Article images
templates/            # Custom templates and components
static/               # Static assets (CSS, images, favicon)
themes/tabi/          # tabi theme (git submodule)
scripts/
  generate-ogp.mjs      # OGP image generator
  new-book.sh           # Create book data for the book component
  new-magazine.sh       # Create magazine data for the magazine component
  new-product.sh        # Create product data for the product component
  new-linkcard.sh       # Create link data for the linkcard component
  lib/common.sh         # Functions shared by the new-*.sh scripts
  fonts/                # OGP fonts (gitignored - obtain separately, see Font Setup)
config.toml           # Zola configuration
CLAUDE.md             # Claude Code AI assistant configuration
.claude/              # Claude Code commands, skills and hooks
```

## Author

**Toshiyuki Yoshida** ([@yostos](https://github.com/yostos))

- Based in Japan
- IT professional with interests in cloud, security, and generative AI
- Amateur guitarist who enjoys fusion and instrumental music

## License

- **Blog content** (`content/`) — [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/)
  - Third-party images and text, such as those in link cards and product
    cards, are not covered. They belong to their respective owners
- **Everything else** — [MIT](./LICENSE)
