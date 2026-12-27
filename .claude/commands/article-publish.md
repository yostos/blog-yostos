---
description: Publish an article. Run review, regenerate OGP, check links, commit on a branch, open a PR, wait for checks, and squash-merge it.
---

# Article Publish

Execute the full publish workflow automatically. The user running this command is the approval
to merge this article's PR; do not ask again before merging.
Prerequisite: the user has already confirmed the article via `zola serve` preview.

`main` is protected: publishing means squash-merging a pull request.
See `docs/repository-workflow.md` for the rules.

## Steps

Execute in order. Stop and report if any step fails.

### 0. Check the Branch

- Run `git branch --show-current`
- If on `main`: create a branch with `git switch -c content/<slug>`
  (`<slug>` is the article directory name)
- If already on a branch (e.g. a branch that `@claude` pushed): stay on it

### 1. Run /article-review

Execute the full article quality review.
If issues are found, report them the way that command describes. Fix only what the author
approves, then continue.

### 2. Regenerate OGP Image

- Move the existing OGP image to the Trash, only if it exists. A new article has no
  `ogp.webp` yet; that is expected and not an error. `trash` fails on a missing file,
  so check first. Write out the single target file in full (the file specified by
  social_media_card in frontmatter) in the check and in the `trash` argument. Never pass
  a wildcard or a directory, and never regenerate by deleting more than the one article's image:

```bash
if [ -f content/blog/YYYY/MM/slug/ogp.webp ]; then
  trash content/blog/YYYY/MM/slug/ogp.webp
fi
```

- Do NOT use `rm`. `trash` is reversible, so a mistaken target can be recovered
- Run `npm run ogp` to regenerate

### 3. Link Check

Check only the target article's links with `lychee`. Do not run site-wide `zola check`: it checks the external links of every article and is too slow.

```bash
lychee -s https -s http --exclude 'gnu\.org' -u "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36" content/blog/YYYY/MM/slug/index.md
```

- `-s https -s http` restricts checking to external URLs and skips Zola's internal `@/...` link syntax (lychee misinterprets these as local file paths and reports false-positive errors)
- `--exclude 'gnu\.org'` skips gnu.org, which times out under lychee. Do not recheck it with curl
- `-u` sends a browser User-Agent. The default (`lychee/x.y.z`) is rejected as a bot by several sites, producing 403 false positives
- Verify internal `@/...` references separately by confirming the target file exists, e.g. `test -f content/blog/YYYY/MM/other-slug/index.md`
- Fix any real errors before continuing

### 4. Stage & Commit

- `git add .` to stage all changes
- Use `/simple-commit:commit` skill to create the commit

### 5. Open a PR and Merge

- `git push -u origin <branch>`
- If the branch has no PR yet, create one with `gh pr create`
  - Title: follow the "PR のタイトル" section of `docs/repository-workflow.md`
    (article changes use `content:`, e.g. `content: add <topic> article`)
  - The title becomes the commit title on `main`
- Wait for the required checks: `gh pr checks --watch`
  - If `textlint`, `ogp-check`, `zola-build`, or `cover-check` fails, fix the errors, commit, push, and wait again
- Merge and clean up. Goal: once the merge succeeds, the local repo is on an up-to-date
  `main` and the merged branch is gone
  1. `gh pr merge --squash --delete-branch`. If the merge fails, stop here and report
     the cause; do not delete the branch. On success, gh switches to `main` and deletes
     the local branch (GitHub deletes the remote branch)
  2. `git switch main` (no-op if gh already switched)
  3. `git pull origin main`
  4. If the local branch still exists, confirm the PR state is `MERGED` with
     `gh pr view <number> --json state`, then delete it with `git branch -D <branch>`

Merging updates `main`, and the deploy workflow deploys to Cloudflare Workers.

### 6. IndexNow Notification

Notify search engines of the new article URL via IndexNow.

- Only new articles are notified. Skip this step for updates to existing articles,
  including articles updated in the same PR as a new one

- Determine the article URL by converting the content path directly:
  - `content/blog/YYYY/MM/slug/index.md` → `https://codedchords.dev/blog/YYYY/MM/slug/`
  - Example: `content/blog/2026/03/cloudflare-free-security/index.md` → `https://codedchords.dev/blog/2026/03/cloudflare-free-security/`
  - Keep the date path (YYYY/MM). Without it the URL does not exist, and `indexnow.sh`
    waits for a page that never returns 200
- Run `./scripts/indexnow.sh <article-url>`
- The script will wait for the URL to return HTTP 200 (deploy completion) before submitting
- Report the IndexNow result to the user
