# xl-lsp — notes for Claude

## What this repo is
- The Language Server Protocol implementation for **xlang**, written in xlang. It stands as the `xl-lsp/` git submodule of `hasirciogluhq/xlang`.
- Implemented: lifecycle, full text sync, diagnostics on open/change/save (`xlc --check --overlay` as a subprocess beside the message loop, `Server.work`; flags from `xl env --json`), formatting (`xl fmt --stdin`), hover, definition and completion (`xlc --query` over the open text, xlc `docs/query.md`). References, rename, code actions and signature help are not implemented; what they need goes into `xlc --query`, not here.
- It is both a **library** (`src/index.xl`, re-exporting the modules) and a **binary** (`src/main.xl`, the only `@entry`).

## Layout
- `xlang.toml`: `[package] name = "github.com/hasirciogluhq/xl-lsp"`, `root = "src"`.
- JSON-RPC (framing, messages) comes from the package `github.com/hasirciogluhq/xl-jsonrpc` (`xlang.toml`, exact tag). A reusable library std lacks goes into its own `xl-<name>` repo the same way.
- `src/server.xl` the requests, `src/toolchain.xl` the xl/xlc subprocesses, `src/diagnostics.xl` and `src/semantic.xl` the conversions, `src/positions.xl` the byte and UTF-16 columns, `src/uri.xl` URIs. The README layout table lists them; keep it in step.
- `test/unit/*.test.xl` end in `suiteRun` (`std/testing`) and reach no OS call (the `Server` has a `capture` mode for this); `test/e2e/*.xl` run the real compiler. Both have a `run.sh`.

## Releases
- release-please on `main` (`release-please-config.json`, `.release-please-manifest.json`); commits are Conventional Commits. `VERSION` in `src/server.xl`, the manifest and `CHANGELOG.md` are set by release-please only.
- CI and releases use the toolchain pinned in `toolchain.env` (`scripts/toolchain.sh`); `scripts/dist.sh` cross-builds every target from Linux.

## The compiler contract
- The compiler is **`xlc`**, one command: `xlc [options] main.xl [objects...] [-o out] [--emit=...]`. Type-check is `--check`; diagnostics for editors are `--diag-format json --context 0` (one JSON object per line on stderr).
- Libraries: `-M NAME=DIR` and `--import SPEC`; stdlib `-M std=<dir> --import std -DfeatureDefaultAllocator=true`.
- The server must call `xlc`/`xl` and never reimplement language semantics. Mirror `xl-vscode` (`environment.ts`, `project.ts`, `diagnostics.ts`) for toolchain resolution instead of inventing a second one.

## Style
- Follow `xlang`'s notes (`hasirciogluhq/xlang` CLAUDE.md): modern, compact xlang; `String`/`Vec<T>` over raw pointers; no `while` for counted loops; no module prefix in names.
- Documentation of the language lives in `xlang-docs/`; this server is documented only in this repo's `README.md`, which must match the tree.

## Tooling
- Build: `xl pkg install`, then `xl build src/main.xl -o xl-lsp` (or `xlc src/main.xl $(scripts/flags.sh) -o xl-lsp`).
- Test: `test/unit/run.sh [xlc]` and `test/e2e/run.sh [xlc]`; both take their flags from `scripts/flags.sh` (`xl env --json`).
- `/xl-lsp`, `*.o`, `.xlang/` and `xlang.local.toml` are not committed.

## Rules
- Repo content is English (code, comments, docs, commits). User chat is Turkish.
- File edits use the built-in Read/Edit/Write tools.
- **Never add `Co-Authored-By` trailers, "Authored by Claude" or any "Generated with Claude Code"** line to commits, PRs or files in this repo.
- Commits here are pushed first; the main repo then commits the updated submodule pointer.
