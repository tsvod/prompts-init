#!/usr/bin/env bash
# Shallow validation for a prompt directory; must run on a bare shell.

LINT_PROBLEMS=0

lint_note() {
  printf 'lint: %s\n' "$*" >&2
  LINT_PROBLEMS=$((LINT_PROBLEMS + 1))
}

lint_manifest() {
  manifest=$1
  if [ ! -f "$manifest" ]; then
    lint_note "missing manifest: $manifest"
    return 0
  fi
  [ "$(head -c 1 "$manifest")" = "{" ] || lint_note "manifest must start with an opening brace"
  [ "$(tail -c 1 "$manifest")" = "}" ] || lint_note "manifest must end with a closing brace"
  grep -q '"schema": 1' "$manifest" || lint_note "manifest is missing schema 1"
  grep -q '"prompts": \[' "$manifest" || lint_note "manifest is missing the prompts array"
  ids=$(manifest_ids "$manifest" | wc -l | tr -d ' ')
  [ "$ids" -gt 0 ] || lint_note "manifest lists no prompt ids"
}

lint_prompt_file() {
  file=$1
  if [ ! -s "$file" ]; then
    lint_note "empty prompt file: $file"
    return 0
  fi
  head -n 1 "$file" | grep -q '^# ' || lint_note "prompt file needs a level-one heading: $file"
  if grep -q "$(printf '\t')" "$file"; then
    lint_note "prompt file contains tab characters: $file"
  fi
  if grep -q ' $' "$file"; then
    lint_note "prompt file has trailing spaces: $file"
  fi
  if [ -n "$(tail -c 1 "$file")" ]; then
    lint_note "prompt file must end with a newline: $file"
  fi
}

lint_dir() {
  dir=$1
  LINT_PROBLEMS=0
  if [ ! -d "$dir" ]; then
    lint_note "missing directory: $dir"
    return 2
  fi
  lint_manifest "$(manifest_path "$dir")"
  found=0
  for file in "$dir"/*.md; do
    [ -f "$file" ] || continue
    found=$((found + 1))
    lint_prompt_file "$file"
  done
  [ "$found" -gt 0 ] || lint_note "no prompt files found in $dir"
  if [ "$LINT_PROBLEMS" -gt 0 ]; then
    printf 'lint: %s problem(s)\n' "$LINT_PROBLEMS" >&2
    return 1
  fi
  printf 'lint: ok (%s prompt files)\n' "$found"
  return 0
}
