# xl-lsp

The **Language Server Protocol** implementation for
[**xlang**](https://github.com/hasirciogluhq/xlang) — a low-level systems
programming language with a self-hosted native compiler — written *in xlang
itself*.

The server speaks LSP 3.17 over stdio (`Content-Length` framed JSON-RPC 2.0).
The compiler (`xlc`) is the authority for language semantics: the server asks
one that stays in memory, `xlc --serve`
([docs/serve.md](https://github.com/hasirciogluhq/xlc/blob/main/docs/serve.md)),
and never reimplements the type system.

## Features

| Feature | How |
| --- | --- |
| Diagnostics while typing | On open, change and save (`check`). Errors in imported files are published for those files, and taken back when they are gone. The `detail`, `reason` and `fix` text of a diagnostic is part of its message. |
| Hover | The declaration, its type and its doc comment (`symbol`). The value of a constant or an enum member, and size, alignment, padding and offset of a type or a field. |
| Inlay hints | Inferred types, constant values, parameter names and layouts (`hints`). Settings below. |
| Go to definition | Names, members, methods, overloads, imports and modules, in the program, its packages and the stdlib (`symbol`). |
| Completion | Members after `.`, names in scope, types, fields of a struct literal, enum members, macros, attributes and their parameters, names of an import; also in unfinished code (`complete`). |
| Progress | While the compiler prepares the stdlib and the packages, for a client with `window.workDoneProgress`. |
| Formatting | `xl fmt --stdin` over the open text, in the file's directory (so `[fmt]` of `xlang.toml` applies). |
| Cancelling | `$/cancelRequest` reaches the compiler. |
| Text sync | Full document sync (`openClose`, `change: 1`, `save`). |
| Position encoding | `utf-8` when the client offers it (LSP 3.17 `general.positionEncodings`), else UTF-16 (VS Code). The compiler counts bytes; the server converts both ways. |

Everything but formatting needs an `xlc` with `--serve`, which is **newer than
v1.0.0-rc.22**. With an older one the server says so once, and only formatting
works. Computed values, layouts and inlay hints need a newer `xlc` still; one
without them gives no hints and hovers without those lines.

## Settings

`initializationOptions.inlayHints`, read once at `initialize`. A value the
server does not know means the default.

| Setting | Values | Default | Meaning |
| --- | --- | --- | --- |
| `types` | `true`, `false` | `true` | Inferred types |
| `values` | `true`, `false` | `true` | Constant values |
| `parameters` | `true`, `false` | `true` | Parameter names at a call |
| `layout` | `"c"`, `"all"`, `"off"` | `"c"` | Size, alignment, padding and offset: of `@repr(c)` types, of all types, or of none |

## The compiler process

- Each project, the directory of the nearest `xlang.toml`, has one
  `xlc --serve`. It starts with the first open file of the project and ends
  with the last one, or with the server. The files outside a project share one.
- Every request reads the open text of all files, also in a package with a
  `path` that the project uses, and the other files from disk.
- The options are those of `xl build` (`xl env --json <file>`), so a build and
  the editor share the compiled packages. When `xlang.toml`, `xlang.lock`,
  `xlang.local.toml`, the `toolchain.toml` of `$XLANG_HOME` or the compiler
  changes, they are looked up again, and the process starts anew if they differ.
- A changed file is checked once the client is quiet for 100 ms, the other open
  files of its project after a second. An answer about an older text is dropped.
- A process that ends by itself is started again with the open texts, after a
  pause that doubles from 250 ms. After five ends in a row the user is told, and
  the next change of a file tries again.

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
| `src/server.xl` | The lifecycle, the text document requests and the message loop |
| `src/client.xl` | What the server writes to the client |
| `src/documents.xl` | The open files and their texts |
| `src/project.xl` | One project: its `xlc --serve`, checks, questions and restarts |
| `src/system.xl` | `System`: processes, files, environment and clock as the server sees them, with a fake for tests |
| `src/children.xl` | The real `System`: processes beside the message loop |
| `src/serve.xl` | The lines of `xlc --serve` |
| `src/toolchain.xl` | The options of a project (`xl env --json`) and the command lines |
| `src/findings.xl` | Which diagnostics are shown for which file |
| `src/diagnostics.xl` | xlc JSON diagnostics to LSP diagnostics |
| `src/progress.xl` | Progress events to work done progress |
| `src/semantic.xl` | Rows of the compiler to hovers, locations and completion items |
| `src/hints.xl` | Hints of the compiler to inlay hints, and their settings |
| `src/positions.xl` | Byte columns to UTF-16 columns and back |
| `src/uri.xl` | `file:` URIs to paths and back |
| `src/take.xl` | Moves a value out of a field |
| `test/unit/` | The package over its public entry (`*.test.xl`, `std/testing`); the tests of a function stand below it in `src/` |
| `test/e2e/` | End-to-end programs (`*.test.xl`) that run the real compiler; `editor.xl` is their LSP client |

## Dependencies

- [xl-jsonrpc](https://github.com/hasirciogluhq/xl-jsonrpc): JSON-RPC 2.0
  messages and `Content-Length` framing. Pinned in `xlang.toml`, locked in
  `xlang.lock`; `xl pkg install` puts it in `.xlang/cache/`.

## Build

```bash
xl pkg install
xl build src/main.xl -o xl-lsp
```

`xl` resolves the compiler, the standard library and the packages, and builds
every target from one host
(`--target x86_64-linux|aarch64-linux|x86_64-apple-darwin|aarch64-apple-darwin|x86_64-pc-windows-msvc`).

## Test

```bash
xl pkg install
xl test                       # everything
xl test --test src/main.xl    # the tests in the sources only
```

The end-to-end tests run the `xl` on `PATH` (or `$XL`) and its compiler (or
`$XLC` with `$XLANG_STD`), with an `XLANG_HOME` of their own. With a compiler
that has no `--serve` they say so and check only what is left.

## Releases

Releases are made by [release-please](https://github.com/googleapis/release-please)
from Conventional Commits on `main` (`feat: ...`, `fix: ...`). It keeps a
release pull request open; merging it tags the release, and CI attaches the
archives of every target and `checksums.txt`. The release is a draft until they
are in place. CI and releases use the
[shared workflows of xlang](https://hasirciogluhq.github.io/xlang-docs/compiler/ci/)
with the newest released toolchain.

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
