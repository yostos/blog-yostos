#!/bin/sh
# check-git-add.sh の確認。入力ごとに、通す（pass）か拒否する（deny）かを確かめる。
# 使い方: sh .claude/hooks/test-check-git-add.sh
# 入力の \n は改行として渡す。
set -u

hook="$(dirname "$0")/check-git-add.sh"
total=0
failed=0

while IFS='|' read -r want input; do
  [ -n "$want" ] || continue
  # 区切りの | と区別するため、入力の中のパイプは <PIPE> と書く
  json=$(printf '%s' "$input" | jq -Rc '
    gsub("<PIPE>"; "|") | gsub("\\\\n"; "\n") | {tool_input: {command: .}}')
  if ! out=$(printf '%s' "$json" | sh "$hook"); then
    got=error
  elif [ -n "$out" ]; then
    got=deny
  else
    got=pass
  fi
  total=$((total + 1))
  if [ "$got" != "$want" ]; then
    failed=$((failed + 1))
    printf 'NG  want=%s got=%s  %s\n' "$want" "$got" "$input"
  fi
done <<'EOF'
pass|git add .
pass|git add  .
pass|git add . && git commit
pass|git add .; git status
pass|git add .\ngit commit
pass|cd x\n  git add .\ngit status
pass|(cd x && git add .)
pass|if true; then git add .; fi
pass|git -C dir add .
pass|git add . 2>&1 <PIPE> tail
pass|git add . >/dev/null
pass|git add . # all
pass|git status
pass|git log --grep add foo
pass|echo hi\ngit status
pass|cat <<X\n- `git add foo` を拒否する\nX
pass|grep "git add foo" CLAUDE.md
deny|git add -A
deny|git add foo
deny|git add  foo
deny|git add ./foo
deny|git add .github
deny|git add . foo
deny|git add . -f
deny|git add foo .
deny|  git add foo
deny|cd x && git add foo
deny|cd x; git add foo
deny|true <PIPE> git add foo
deny|cd x\ngit add foo
deny|cd x\n  git add foo
deny|git add .\ngit add foo
deny|(git add foo)
deny|x=$(git add foo)
deny|{ git add foo; }
deny|if true; then git add foo; fi
deny|if git add foo; then true; fi
deny|if true; then true; else git add foo; fi
deny|for f in a; do git add foo; done
deny|! git add foo
deny|git -C dir add foo
deny|git -C "my dir" add foo
deny|git -C 'my dir' add foo
deny|git -c core.x=1 --no-pager add foo
EOF

printf '%s cases, %s failed\n' "$total" "$failed"
[ "$failed" -eq 0 ]
