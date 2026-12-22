#!/usr/bin/env bash
# PostToolUse: gofmt the Go file Claude just edited.
command -v jq >/dev/null || { echo "claude hooks need jq: brew install jq" >&2; exit 1; }
file=$(jq -r '.tool_input.file_path // empty')
[[ $file == *.go && -f $file ]] || exit 0
gofmt -w "$file"
