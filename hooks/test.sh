#!/usr/bin/env bash
# Self-test for the hooks in a throwaway Go repo: bash hooks/test.sh
set -u
hooks=$(cd "$(dirname "$0")" && pwd)
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo" && git init -q && go mod init example.com/t >/dev/null 2>&1
mkdir -p pkg && printf 'package pkg\n\nfunc A() int { return 1 }\n' >pkg/a.go
printf 'package pkg\n' >pkg/a_test.go
git add . && git -c user.email=t@t -c user.name=t commit -qm init

fail=0
check() { # name, want exit code, got exit code
  if [[ $2 == "$3" ]]; then echo "ok   $1"; else echo "FAIL $1: want exit $2, got $3"; fail=1; fi
}
edit() { printf '{"tool_input":{"file_path":"%s"}}' "$1"; }

echo pkg/a_test.go >"$(git rev-parse --absolute-git-dir)/locked-tests"
edit "$repo/pkg/a_test.go" | bash "$hooks/locked-tests.sh" 2>/dev/null; check "locked test blocked" 2 $?
edit "pkg/a_test.go" | bash "$hooks/locked-tests.sh" 2>/dev/null; check "locked test blocked, relative path" 2 $?
edit "$repo/pkg/a.go" | bash "$hooks/locked-tests.sh" 2>/dev/null; check "other file allowed" 0 $?

printf 'package pkg\nfunc  B( ) int {return 2}\n' >pkg/b.go
edit "$repo/pkg/b.go" | bash "$hooks/gofmt-edited.sh"
gofmt -l pkg/b.go | grep -q . && got=1 || got=0
check "gofmt rewrote edited file" 0 $got

echo '{"stop_hook_active":false}' | bash "$hooks/build-on-stop.sh" 2>/dev/null; check "clean build passes" 0 $?
printf 'package pkg\n\nfunc C() int { return "x" }\n' >pkg/c.go
echo '{"stop_hook_active":false}' | bash "$hooks/build-on-stop.sh" 2>/dev/null; check "type error blocks stop" 2 $?
echo '{"stop_hook_active":true}' | bash "$hooks/build-on-stop.sh" 2>/dev/null; check "second stop lets through" 0 $?
rm pkg/c.go && mkdir gone && printf 'package gone\n' >gone/g.go && git add gone && git -c user.email=t@t -c user.name=t commit -qm gone && git rm -rq gone
echo '{"stop_hook_active":false}' | bash "$hooks/build-on-stop.sh" 2>/dev/null; check "deleted package ignored" 0 $?
exit $fail
