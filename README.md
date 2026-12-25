# xl-lsp

The **Language Server Protocol** implementation for
[**xlang**](https://github.com/hasirciogluhq/xlang) — a low-level systems
programming language with a self-hosted native compiler — written *in xlang
itself*.

The server speaks LSP 3.17 over stdio (`Content-Length` framed JSON-RPC 2.0).
The compiler (`xlc`) is the authority for language semantics: the server runs
it and never reimplements the type system.

## Features

| Feature | How |
| --- | --- |
| Diagnostics while typing | On open, change and save: `xlc <file> --check --diag-format json --context 0` over the open text (`--overlay`), with the flags `xl env --json <file>` gives for that file (stdlib, packages, features). Errors in imported files are published for those files. The `detail`, `reason` and `fix` text of a diagnostic is part of its message. |
| Hover | The declaration, its type and its doc comment (`xlc --query symbol`). |
| Go to definition | Names, members, methods, overloads, imports and modules, in the program, its packages and the stdlib (`xlc --query symbol`). |
| Completion | Members after `.`, names in scope, types, fields of a struct literal, enum members, names of an import; also in unfinished code (`xlc --query complete`). |
| Formatting | `xl fmt --stdin` over the open text, in the file's directory (so `[fmt]` of `xlang.toml` applies). |
| Text sync | Full document sync (`openClose`, `change: 1`, `save`). |
| Position encoding | `utf-8` when the client offers it (LSP 3.17 `general.positionEncodings`), else UTF-16 (VS Code). The compiler counts bytes; the server converts both ways. |

Every feature reads the **open text** of the file it is about and the other
files from disk. Hover, definition and completion need an `xlc` with `--query`
([docs/query.md](https://github.com/hasirciogluhq/xlc/blob/main/docs/query.md),
v1.0.0-rc.19); with an older one they answer nothing, and diagnostics come from
the file on disk when it is opened or saved.

A changed file is checked once the client is quiet for 200 ms. The check runs
beside the requests, and the next change stops it, so typing does not wait for
the compiler. An error in another file that is open is left to the check of
that file; it is refreshed when that file changes or is saved.

Not implemented yet: references, rename, code actions, signature help.

## Install

Download the archive for your OS from the
[releases](https://github.com/hasirciogluhq/xl-lsp/releases) and put
`xl-lsp` on `PATH`. `xl-lsp --version` prints the version.

The server needs the xlang toolchain at run time:

- `xl` on `PATH` (or `$XL`), with a compiler and stdlib installed
  (`xl lc install`, `xl std install`). The server asks `xl env --json` which
  compiler and flags a file uses.
- Without `xl`: `$XLC` (else `xlc` on `PATH`) and `$XLANG_STD` (the stdlib
  directory) are used directly. Formatting needs `xl`.

## Editors

Any LSP client starts the server as the command `xl-lsp` with no arguments,
for files of the language `xlang` (`*.xl`). Example for Neovim:

```lua
vim.lsp.config('xl_lsp', { cmd = { 'xl-lsp' }, filetypes = { 'xlang' }, root_markers = { 'xlang.toml', '.git' } })
vim.lsp.enable('xl_lsp')
```

## Layout

| Path | Content |
| --- | --- |
| `xlang.toml` | Package manifest: `[package] root = "src"` |
| `src/index.xl` | Library entry: re-exports the modules below |
| `src/main.xl` | Binary entry (`@entry`): the `xl-lsp` executable |
| `src/server.xl` | The lifecycle and the text document requests |
| `src/toolchain.xl` | `xl env --json`, `xlc --check`, `xlc --query`, `xl fmt --stdin` |
| `src/diagnostics.xl` | xlc JSON diagnostics to LSP diagnostics |
| `src/semantic.xl` | `xlc --query` rows to hovers, locations and completion items |
| `src/positions.xl` | Byte columns to UTF-16 columns and back |
| `src/uri.xl` | `file:` URIs to paths and back |
| `test/unit/` | Unit suites (`*.test.xl`, `std/testing`, run with `run.sh`) |
| `test/e2e/` | End-to-end programs (`*.xl`, run with `run.sh`) |
| `scripts/toolchain.sh` | Fetches the toolchain pinned in `toolchain.env` and installs the packages |
| `scripts/flags.sh` | The compiler arguments of the package (`xl env --json`) |
| `scripts/dist.sh` | Builds the release archives of every target |

## Dependencies

- [xl-jsonrpc](https://github.com/hasirciogluhq/xl-jsonrpc): JSON-RPC 2.0
  messages and `Content-Length` framing. Pinned in `xlang.toml`, locked in
  `xlang.lock`; `xl pkg install` puts it in `.xlang/cache/`.

## Build

```bash
xl pkg install
xl build src/main.xl -o xl-lsp
```

`xl` resolves the compiler, the standard library and the packages; the plain
compiler line is `xlc src/main.xl $(scripts/flags.sh) -o xl-lsp`. xlc
cross-builds every target from one host
(`--target x86_64-linux|aarch64-linux|x86_64-apple-darwin|aarch64-apple-darwin|x86_64-pc-windows-msvc`).

## Test

```bash
xl pkg install
test/unit/run.sh [path/to/xlc]
test/e2e/run.sh  [path/to/xlc]
```

Both scripts take the stdlib and the packages from `xl env --json`
(`scripts/flags.sh`, needs `jq`), so `$XLANG_STD` and `xlang.local.toml` apply.
The e2e test runs the real compiler.

## Releases

Releases are made by [release-please](https://github.com/googleapis/release-please)
from Conventional Commits on `main` (`feat: ...`, `fix: ...`). It keeps a
release pull request open; merging it tags the release, and CI attaches the
archives of every target and `checksums.txt`. The release is a draft until they
are in place. CI uses the toolchain pinned in `toolchain.env`.

## Repositories

| Repository | Content |
| --- | --- |
| [xlang](https://github.com/hasirciogluhq/xlang) | the `xl` tool, written in xlang |
| [xlc](https://github.com/hasirciogluhq/xlc) | the compiler |
| [xl-std](https://github.com/hasirciogluhq/xl-std) | the standard library |
| [xlang-docs](https://github.com/hasirciogluhq/xlang-docs) | the documentation site |
| [xl-vscode](https://github.com/hasirciogluhq/xl-vscode) | the VS Code extension |
| [xl-zed](https://github.com/hasirciogluhq/xl-zed) | the Zed extension |
| **xl-lsp** | **this repository — the language server** |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Report vulnerabilities as described in
[SECURITY.md](SECURITY.md). This project follows the
[Code of Conduct](CODE_OF_CONDUCT.md).

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
