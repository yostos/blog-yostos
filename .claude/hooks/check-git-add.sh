#!/bin/sh
# git add の引数を検査する PreToolUse フック。
#
# 引数が「.」だけの git add を通し、それ以外（個別ファイル、-A など）をブロックする。
# うっかりミスを防ぐためのもので、sh -c や変数を使った書き方までは追わない。
# ルールの出典: CLAUDE.md の Git Operations
# 変更したら .claude/hooks/test-check-git-add.sh で確かめる。
set -u

# start: コマンドの始まり（先頭、区切り文字、括弧、then などの後ろ）
#        バッククォートは含めない。文書のインラインコードを誤検知するため
# opts:  git と add の間のオプション（-C dir、-c key=value、--no-pager など）
# only_dot: 「.」の後ろが、コマンドの終わり、リダイレクト、コメントのどれか
jq -c '
  "(^|[;&|\\n({]|\\b(if|then|elif|else|while|until|do)[ \\t]|![ \\t])\\s*" as $start
  | "([ \\t]+(-[Cc][ \\t]+(\"[^\"]*\"|\u0027[^\u0027]*\u0027|[^ \\t\\n]+)|-[^ \\t\\n]+))*" as $opts
  | "[ \\t]+\\.[ \\t]*($|[;&|\\n)}`<>]|[ \\t]([0-9]*[<>]|#))" as $only_dot
  | select(.tool_input.command // ""
      | test($start + "git" + $opts + "[ \\t]+add(?=[ \\t])(?!" + $only_dot + ")"))
  | {hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: "git add は常に git add . を使ってください（個別ファイル指定は禁止）"
    }}
'
