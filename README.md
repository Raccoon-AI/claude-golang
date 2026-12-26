# claude-golang

Shared Claude Code skills and settings for Raccoon AI Go backends. Mounted as the `.claude/` submodule in consuming repos. Repo instructions live in each repo's own `AGENTS.md`.

## Contents

- `settings.json` — enables the `cc-skills-golang@samber` plugin (Go best-practice skills) and the hooks below
- `hooks/` — gofmt after each Go edit; build + vet of changed packages before Claude stops; locked tests (list paths in `<git dir>/locked-tests` for a fix task, delete the file after). Self-test: `bash hooks/test.sh`. Needs `jq`
- `skills/gitnexus/` — GitNexus code-intelligence skills (exploring, impact analysis, debugging, refactoring, PR review)
- `skills/modernize-go/` — apply idiomatic Go rewrites via `go fix`
- `skills/pr-description/` — rewrite PR descriptions into a short summary plus a file-by-file review order
- `skills/regenerate-easyjson/` — regenerate easyjson marshalers for DB models
- `skills/regenerate-proto/` — regenerate protobuf / Connect-Go code

`settings.local.json` and plugin-installed `skills/golang-*` symlinks are machine-local and gitignored.

## Usage in a repo

```bash
git submodule add git@github.com:Raccoon-AI/claude-golang.git .claude
```

After cloning a repo that uses this submodule:

```bash
git submodule update --init
```
