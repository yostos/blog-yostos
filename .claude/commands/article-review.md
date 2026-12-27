---
description: Run article quality review. Check frontmatter, component conventions, writing style, and assets.
---

# Article Quality Review

Ask the user which article to review, then execute the following checks in order.

## 1. Frontmatter Validation

Read the article frontmatter and verify:

- Required fields exist: title, description, date, tags, social_media_card
- description rules:
  - Ends with a complete sentence (no noun-ending or particle-ending)
  - Ends with Japanese period "。"
  - Within 200 characters
- date format is valid (YYYY-MM-DD)

## 2. Component Conventions

Check the article body:

- No Markdown image syntax `![alt](path)` is used
  - If found, propose replacement with the image component wrapped in textlint-disable/enable
- Block components (`{% <name> %} ... {% </name> %}`) are wrapped in
  `<!-- textlint-disable -->` / `<!-- textlint-enable -->`
- Inline components (`{{< name />}}`) are also wrapped
- No old shortcode syntax (`{{ name(...) }}`, `{% name(...) %}`, `{% end %}`) remains
- Literal `{{ }}` / `{% %}` / `{# #}` (e.g. `${{ secrets.X }}` in code blocks) are wrapped in `{% raw %}` ... `{% endraw %}`

## 3. Writing Style

Check the article body:

- Consistent use of desu/masu style (敬体)
- No sentences ending with "："
- No level-3 headings (`###`) used
- No bold text (`**text**`) as standalone lines (heading substitute)
- No excessive section splitting (headings on 1-2 paragraph content)

## 4. References

Check the `## References` section and the article body:

- No link to an individual news story from a news media outlet (newspapers, TV stations, wire
  services, news sites, news aggregators such as Yahoo!ニュース) anywhere in the article,
  including the body. No news media outlet is listed in References
- References must cite primary sources: government agencies, municipalities, companies,
  official statistics, and academic sources
- If a news media link is found, report it and propose removal or replacement with the
  primary source

## 5. Asset Verification

- OGP image file (social_media_card): a missing file is not an issue, because
  `/article-publish` generates it after this review
- Cover image: a new article must set local_image and the file must exist (`cover-check`
  fails the PR otherwise). For an existing article, check the file only if local_image is set

## Report

After all checks:

- No issues: report "Review complete, no issues found"
- Issues found: present them one at a time, most serious first. For each, describe the problem
  and the proposed fix, ask with AskUserQuestion whether to apply it, and settle it before
  presenting the next. Do not list all problems at once
