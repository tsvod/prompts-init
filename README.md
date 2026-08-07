# prompts-init

A small bootstrap for prompt directories used alongside rotated log archives.
The entry point is `bin/prompts-init`: it scaffolds one prompt file per task,
writes a JSON manifest, and validates the result before anything downstream
reads it. No network access and no package installs are involved.

## Quick start

```sh
git clone https://github.com/tsvod/prompts-init.git
cd prompts-init
./bin/prompts-init init ./prompts --name log-archive --tag logs
./bin/prompts-init lint ./prompts
```

Expected output:

```
scaffolded ./prompts
lint: ok (3 prompt files)
```

## Commands

| command | argument | behaviour |
| --- | --- | --- |
| `init` | `[dir]` | creates the tree and writes `manifest.json` |
| `lint` | `[dir]` | validates the manifest and every prompt file |
| `manifest` | `[dir]` | prints a freshly derived manifest to stdout |
| `list` | `[dir]` | prints one prompt id per line |

## Options

| flag | default | notes |
| --- | --- | --- |
| `--name <slug>` | `prompts` | recorded as `name` in the manifest |
| `--tag <tag>` | none | repeatable; collected into the `tags` array |
| `--force` | off | required to rewrite an existing manifest |
| `-h`, `--help` | | prints usage and exits zero |

## Exit codes

- `0` — the command completed without findings.
- `1` — lint reported problems, or `init` refused to overwrite.
- `2` — usage error: unknown command, unknown flag, or a flag without a value.

## Lint rules

The checks stay deliberately shallow so they run on a bare shell:

1. the manifest opens with `{`, closes with `}`, and declares `schema` 1;
2. the `prompts` array holds at least one entry with an id;
3. every `*.md` file is non-empty and opens with a level-one heading;
4. files carry no tab characters, no trailing spaces, and end in a newline.

## Tests

```sh
./tests/run_tests.sh
```

The suite works inside a `mktemp` directory and removes it on exit, so it can
run from a checkout without touching local prompt trees.

## Notes

Manifest entries are derived from file names. Renaming a prompt file and
re-running `init --force` is the supported way to change an id; editing the
manifest by hand will be overwritten on the next run.
