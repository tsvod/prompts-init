#!/usr/bin/env bash
# Exercises prompts-init against a scratch directory.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CLI="$ROOT/bin/prompts-init"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

PASS=0
FAIL=0

ok() { PASS=$((PASS + 1)); printf 'ok   %s\n' "$1"; }
no() { FAIL=$((FAIL + 1)); printf 'FAIL %s\n' "$1"; }

expect_status() {
  want=$1
  label=$2
  shift 2
  set +e
  "$@" >"$WORK/out.log" 2>"$WORK/err.log"
  got=$?
  set -e
  if [ "$got" -eq "$want" ]; then
    ok "$label"
  else
    no "$label (exit $got, wanted $want)"
  fi
}

expect_status 0 'help exits zero' "$CLI" --help
expect_status 2 'unknown command is a usage error' "$CLI" nope
expect_status 0 'init scaffolds the tree' "$CLI" init "$WORK/prompts" --name log-archive --tag logs
[ -f "$WORK/prompts/manifest.json" ] && ok 'manifest written' || no 'manifest missing'
[ -f "$WORK/prompts/log-archive-summary.md" ] && ok 'summary prompt written' || no 'summary prompt missing'
expect_status 1 'init refuses to overwrite' "$CLI" init "$WORK/prompts"
expect_status 0 'init rewrites with --force' "$CLI" init "$WORK/prompts" --name log-archive --force
expect_status 0 'lint accepts the scaffold' "$CLI" lint "$WORK/prompts"
ids=$("$CLI" list "$WORK/prompts")
count=$(printf '%s\n' "$ids" | wc -l | tr -d ' ')
[ "$count" -eq 3 ] && ok 'list prints three ids' || no 'unexpected id count'
manifest=$("$CLI" manifest "$WORK/prompts")
first=$(printf '%s\n' "$manifest" | head -n 1)
last=$(printf '%s\n' "$manifest" | tail -n 1)
[ "$first" = '{' ] && ok 'manifest opens with a brace' || no 'manifest does not open with a brace'
[ "$last" = '}' ] && ok 'manifest closes with a brace' || no 'manifest does not close with a brace'
printf 'no heading here\n' > "$WORK/prompts/broken.md"
expect_status 1 'lint rejects a headingless prompt' "$CLI" lint "$WORK/prompts"
printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
