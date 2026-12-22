#!/usr/bin/env bash
# Stop: when Go files changed, the build and vet of changed packages must pass
# before Claude reports done.
command -v jq >/dev/null || { echo "claude hooks need jq: brew install jq" >&2; exit 1; }
input=$(cat)
[[ $(jq -r '.stop_hook_active' <<<"$input") == true ]] && exit 0
cd "$(git rev-parse --show-toplevel)" || exit 0
pkgs=$( { git diff --name-only --diff-filter=d HEAD; git ls-files --others --exclude-standard; } | grep '\.go$' | xargs -r -I{} dirname {} | sort -u | sed 's|^|./|')
[[ -n $pkgs ]] || exit 0
if ! out=$(go build ./... 2>&1 && go vet $pkgs 2>&1); then
  echo "Build or vet fails on your changes. Fix it before reporting done (missing internal/pb or easyjson: make generate_proto generate_easyjson):" >&2
  echo "$out" | tail -40 >&2
  exit 2
fi
