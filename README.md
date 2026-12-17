# modular-prompt

A small, segment-based bash prompt assembled at shell start. The design goal
was to keep each piece of the prompt in its own function so a segment can be
removed or replaced without touching the rest of the render path.

## How it is put together

- `bashrc.d/prompt.sh` is the only file sourced from `.bashrc`; it resolves the
  repository root, loads the three libraries and installs the `PROMPT_COMMAND`
  hook.
- `lib/config.sh` reads a flat YAML file. The reader is deliberately narrow:
  `key: value` lines, `#` comments, unknown keys ignored.
- `lib/segments.sh` holds the user, path and exit-code segments plus the join
  helper that skips empty pieces.
- `lib/git.sh` resolves the branch name, falls back to a short commit id for a
  detached HEAD, and appends `*` when the work tree is dirty.

## Usage

Source the entry point from `.bashrc`:

```sh
. ~/src/modular-prompt/bashrc.d/prompt.sh
```

Settings live in `config/prompt.yaml`:

```yaml
separator: " | "
show_exit: true
show_git: true
max_branch_len: 24
```

## Behaviour notes

- The exit-code segment reads `$?` inside the `PROMPT_COMMAND` hook, before any
  other command can overwrite it.
- Branch names longer than `max_branch_len` are truncated from the right.
- Outside a git work tree the git segment renders nothing at all, so no empty
  separator is left behind.
- The YAML reader does not handle nesting, lists or multi-line strings.

## Tests

```sh
bash tests/test_prompt.sh
```

The suite checks segment output, the join helper, the config reader and the
silent behaviour outside a repository. It prints a summary and exits non-zero
when any check fails.
