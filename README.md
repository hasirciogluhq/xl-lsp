# xl-lsp

The **Language Server Protocol** implementation for
[**xlang**](https://github.com/hasirciogluhq/xlang) — a low-level systems
programming language with a self-hosted native compiler — written *in xlang
itself*.

> **Status: initial development (skeleton).** The project layout, package
> manifest, build entry point and test harness exist. The protocol is **not
> implemented** yet: there is no JSON-RPC loop, no diagnostics and no
> completion. See [Status](#status).

## What this is

`xl-lsp` is a single source tree that builds two things:

- **A library**, so other xlang code can embed the server:
  `import "github.com/hasirciogluhq/xl-lsp"` reads `src/index.xl`.
- **A binary**, `xl-lsp`: `src/main.xl`, the only `@entry`, which will run the
  server over stdio (`Content-Length` framed JSON-RPC).

Eventually an editor extension (Zed, VS Code) launches this binary and talks to
it, instead of each extension re-implementing parsing. Today both editors parse
source locally; this server is the common path that replaces that.

## Status

Initial development. What exists:

- [x] Package manifest (`xlang.toml`, `root = "src"`)
- [x] Library entry (`src/index.xl`) re-exporting the areas
- [x] Binary entry (`src/main.xl`) — prints `hello world` and exits
- [x] Test harnesses (`test/unit/run.sh`, `test/e2e/run.sh`) with placeholder suites

Not implemented yet:

- [ ] JSON-RPC 2.0 message reader/writer and `Content-Length` framing
- [ ] LSP lifecycle (`initialize`, `initialized`, `shutdown`, `exit`)
- [ ] `textDocument/publishDiagnostics` from `xlc --check --diag-format json`
- [ ] Completion, hover and go-to-definition
- [ ] Formatting and run/build/test code actions

The compiler (`xlc`) is the authority for language semantics; the server calls
it and never reimplements the type system.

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

Documentation: <https://hasirciogluhq.github.io/xlang-docs/>.

## Layout

| Path | Content |
| --- | --- |
| `xlang.toml` | Package manifest: `[package] root = "src"` |
| `src/index.xl` | Library entry: the package's public API |
| `src/main.xl` | Binary entry (`@entry`): the `xl-lsp` executable |
| `test/unit/` | Unit suites (`*.test.xl`, `std/testing`, run with `run.sh`) |
| `test/e2e/` | End-to-end programs (`*.xl`, run with `run.sh`) |

## Build

```bash
xlc src/main.xl -M std=<xl-std>/src --import std -DfeatureDefaultAllocator=true -o xl-lsp
./xl-lsp
```

With the toolchain installed, `xl build src/main.xl` resolves the standard
library itself.

## Test

```bash
test/unit/run.sh [path/to/xlc]
test/e2e/run.sh  [path/to/xlc]
```

`XLANG_STD` points either script at another standard library (default: `std`,
resolved by the compiler/toolchain).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Report vulnerabilities as described in
[SECURITY.md](SECURITY.md). This project follows the
[Code of Conduct](CODE_OF_CONDUCT.md).

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
