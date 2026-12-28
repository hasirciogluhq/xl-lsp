# xl-lsp — notes for Claude

## What this repo is
- The Language Server Protocol implementation for **xlang**, written in xlang. It stands as the `xl-lsp/` git submodule of `hasirciogluhq/xlang`.
- Implemented: lifecycle, full text sync, diagnostics, hover, definition, completion, inlay hints and progress from one `xlc --serve` per project (xlc `docs/serve.md`; options from `xl env --json`), formatting (`xl fmt --stdin`). References, rename, code actions and signature help are not implemented; what they need goes into `xlc --serve`, not here.
- It is both a **library** (`src/index.xl`, re-exporting the modules) and a **binary** (`src/main.xl`, the only `@entry`).

## Layout
- `xlang.toml`: `[package] name = "github.com/hasirciogluhq/xl-lsp"`, `root = "src"`.
- JSON-RPC (framing, messages) comes from the package `github.com/hasirciogluhq/xl-jsonrpc` (`xlang.toml`, exact tag). A reusable library std lacks goes into its own `xl-<name>` repo the same way.
- `src/server.xl` owns the loop and the projects, `src/project.xl` one project and the life of its compiler, `src/system.xl` the `System` interface between them and the OS, `src/children.xl` its real implementation. The README layout table lists every file; keep it in step.
- The message loop MUST NOT wait for a process: a program is started through `System`, and what it does arrives as an `Event`. Only `children.xl` calls the OS.
- A unit test is a `@test fn` directly below what it tests and uses `FakeSystem` and `Client(true)`; a test that needs names from `#if test` stands in `#if test` itself, because an ordinary build checks its body too.
- `test/unit/*.test.xl` end in `suiteRun` (`std/testing`), use the public entry only and reach no OS call. `test/e2e/*.test.xl` run the real compiler through `test/e2e/editor.xl`, which gives the server an `XLANG_HOME` of its own: a test MUST NOT reach the user's. Tests import this package by its full name.

## Releases
- release-please on `main` (`release-please-config.json`, `.release-please-manifest.json`); commits are Conventional Commits. `VERSION` in `src/server.xl`, the manifest and `CHANGELOG.md` are set by release-please only.
- CI and releases call the shared workflows of xlang (`xl-ci.yml`, `xl-release.yml` at `ci-v0`) with the newest released toolchain. `xl-vscode` downloads the archives by name (`xl-lsp_<version>_<os>_<arch>`) and `checksums.txt`: keep both.

## The compiler contract
- The compiler is **`xlc`**; the server speaks to `xlc [options] --serve` in JSON lines. An xlc without it (`xlc --help` tells) is refused with one message; there is no compatibility layer.
- Libraries: `-M NAME=DIR` and `--import SPEC`; stdlib `-M std=<dir> --import std -DfeatureDefaultAllocator=true`.
- The options MUST be those of `xl build` (xlang `src/build/cache.xl`), or the editor and a build do not share compiled packages: `arguments` of `xl env --json`, `--shared-cache-dir`, and `--own-root` for each module that is not from the package store.
- The server must call `xlc`/`xl` and never reimplement language semantics. Mirror `xl-vscode` (`environment.ts`, `project.ts`, `diagnostics.ts`) for toolchain resolution instead of inventing a second one.

## Style
- Follow `xlang`'s notes (`hasirciogluhq/xlang` CLAUDE.md): modern, compact xlang; `String`/`Vec<T>` over raw pointers; no `while` for counted loops; no module prefix in names.
- Documentation of the language lives in `xlang-docs/`; this server is documented only in this repo's `README.md`, which must match the tree.

## Tooling
- Build: `xl pkg install`, then `xl build src/main.xl -o xl-lsp`.
- Test: `xl test`, or `xl test --test src/main.xl` for the tests in the sources.
- `/xl-lsp`, `*.o`, `.xlang/` and `xlang.local.toml` are not committed.

## Rules
- Repo content is English (code, comments, docs, commits). User chat is Turkish.
- File edits use the built-in Read/Edit/Write tools.
- **Never add `Co-Authored-By` trailers, "Authored by Claude" or any "Generated with Claude Code"** line to commits, PRs or files in this repo.
- Commits here are pushed first; the main repo then commits the updated submodule pointer.
