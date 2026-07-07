#!/usr/bin/env bash
# Manifest helpers shared by the prompts-init commands.

json_escape() {
  printf '%s' "$1" | tr -d '\\' | tr '"' "'"
}

manifest_path() {
  printf '%s/manifest.json' "$1"
}

prompt_scaffold() {
  dir=$1
  id=$2
  title=$3
  target="$dir/$id.md"
  [ -e "$target" ] && return 0
  {
    printf '# %s\n\n' "$title"
    printf '## Context\n\n'
    printf 'The reader is given a rotated log archive. The bundle is named after\n'
    printf 'the rotation window and holds one file per service.\n\n'
    printf '## Task\n\n'
    printf '1. Name the services present in the bundle.\n'
    printf '2. Report the time span covered by the files.\n'
    printf '3. Flag gaps longer than a single rotation window.\n\n'
    printf '## Output\n\n'
    printf 'A short markdown report followed by a bullet list of gaps.\n'
  } > "$target"
}

manifest_emit() {
  dir=$1
  name=$2
  tags=$3
  printf '{\n'
  printf '  "schema": 1,\n'
  printf '  "name": "%s",\n' "$(json_escape "$name")"
  printf '  "generated_by": "prompts-init",\n'
  printf '  "tags": ['
  sep=
  for tag in $tags; do
    printf '%s"%s"' "$sep" "$(json_escape "$tag")"
    sep=', '
  done
  printf '],\n'
  printf '  "prompts": [\n'
  first=1
  for file in "$dir"/*.md; do
    [ -f "$file" ] || continue
    base=$(basename "$file")
    id=${base%.md}
    title=$(grep -m1 '^# ' "$file" | sed 's/^# //')
    if [ "$first" -eq 1 ]; then
      first=0
    else
      printf ',\n'
    fi
    printf '    {"id": "%s", "file": "%s", "title": "%s"}' \
      "$(json_escape "$id")" "$(json_escape "$base")" "$(json_escape "$title")"
  done
  printf '\n  ]\n'
  printf '}\n'
}

manifest_ids() {
  manifest=$1
  sed -n 's/.*"id": "\([^"]*\)".*/\1/p' "$manifest"
}
