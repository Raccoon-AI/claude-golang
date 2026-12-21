#!/usr/bin/env bash
# PreToolUse: block edits to tests a fix task locked. List them, one path per
# line relative to the repo root, in <git dir>/locked-tests; delete it when done.
# shortcut: Bash edits (sed, heredoc) bypass this; add a Bash matcher if agents start doing that.
command -v jq >/dev/null || { echo "claude hooks need jq: brew install jq" >&2; exit 1; }
file=$(jq -r '.tool_input.file_path // empty')
[[ -n $file ]] || exit 0
lock="$(git rev-parse --absolute-git-dir 2>/dev/null)/locked-tests"
[[ -f $lock ]] || exit 0
[[ $file == /* ]] || file="$PWD/$file"
# Physical paths on both sides, so /tmp vs /private/tmp or a symlinked root still match.
dir=$(cd "$(dirname "$file")" 2>/dev/null && pwd -P) || dir=$(dirname "$file")
rel=${dir}/$(basename "$file")
rel=${rel#"$(cd "$(git rev-parse --show-toplevel)" && pwd -P)/"}
if grep -qxF "$rel" "$lock"; then
  echo "$rel is a locked test: it reproduces the bug. Fix the code, not the test. To change the test itself, ask the user to remove it from $lock." >&2
  exit 2
fi
