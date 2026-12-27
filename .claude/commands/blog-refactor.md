---
description: Guide for safely refactoring blog config and templates. Analyze, branch, apply changes, review (including build verification), and commit.
---

# Blog Config Refactoring

Safely refactor blog configuration, templates, or infrastructure step by step.

## Steps

### 1. Analyze Current State

- Read target files and understand current state
- Identify scope and impact of the refactoring

### 2. Create Branch

- If on main: create a branch with `git checkout -b refactor/<descriptive-name>`
- If already on a branch: skip this step

### 3. Apply Changes

- Show the whole plan once, then apply it on the branch. Edits there are reversible, so they
  need no confirmation one by one
- Ask before deleting content, changing published URLs, or changing deploy settings
  (`wrangler.toml`, `deploy.yml`), because these affect the public site

### 4. Run /blog-review

Execute the blog code review on the changes. It includes the build verification.

### 5. Commit

- `git add .`
- Use `/simple-commit:commit` skill

After commit, the branch is ready for `/blog-release`.
