# Contributing

This repository is `xl-lsp`, the Language Server Protocol implementation for
**xlang**, written in xlang. It stands as the `xl-lsp/` git submodule of
[hasirciogluhq/xlang](https://github.com/hasirciogluhq/xlang).

## Setup

- A compiler (`xlc`) and the standard library (`xl-std`). Install the toolchain
  with the [xlang installer](https://github.com/hasirciogluhq/xlang#install)
  and `xl lc install`.
- Install the packages and build the binary:

  ```bash
  xl pkg install
  xl build src/main.xl -o xl-lsp
  ```

- Run the tests: `test/unit/run.sh` and `test/e2e/run.sh` (they read the flags from
  `scripts/flags.sh`, which needs `jq`).

## Rules

- Repo content is English (code, comments, docs, commits).
- The package is a library (`src/index.xl`) and a binary (`src/main.xl`) at once:
  `src/index.xl` is the public surface for `import "github.com/hasirciogluhq/xl-lsp"`, and
  `src/main.xl` is the only `@entry`.
- Code style follows the [xlang notes](https://github.com/hasirciogluhq/xlang/blob/development/CLAUDE.md):
  modern, compact xlang; `String`/`Vec<T>` over raw pointers; no `while` for counted loops.
- The language documentation lives in [xlang-docs](https://github.com/hasirciogluhq/xlang-docs);
  this server is documented only in this repository's `README.md`.
- **Never add `Co-Authored-By` trailers, "Authored by Claude" or any "Generated with Claude Code"**
  line to commits, PRs or files in this repository.
- A change here is pushed first; the main repo then commits the updated submodule pointer.

## License

By contributing you agree that your contribution is licensed under the
Apache License, Version 2.0 ([LICENSE](LICENSE)).
