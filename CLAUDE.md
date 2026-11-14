# xl-lsp — notes for Claude

## What this repo is
- The Language Server Protocol implementation for **xlang**, written in xlang. It stands as the `xl-lsp/` git submodule of `hasirciogluhq/xlang`.
- **Skeleton state:** package manifest, library entry, binary entry and test harnesses exist; no protocol code. `src/main.xl` prints a hello-world line and exits.
- `src/` holds exactly two files: `index.xl` (library) and `main.xl` (binary).
- It is both a **library** (`src/index.xl`, re-exporting the areas) and a **binary** (`src/main.xl`, the only `@entry`).

## Layout
- `xlang.toml`: `[package] name = "github.com/hasirciogluhq/xl-lsp"`, `root = "src"`.
- `src/index.xl` is the library's public surface (empty in the skeleton); `src/main.xl` is the only `@entry`.
- `test/unit/*.test.xl` end in `suiteRun` (`std/testing`); `test/e2e/*.xl` are programs with a non-zero exit on failure. Both have a `run.sh`.

## The compiler contract (for later work)
- The compiler is **`xlc`**, one command: `xlc [options] main.xl [objects...] [-o out] [--emit=...]`. Type-check is `--check`; diagnostics for editors are `--diag-format json --context 0` (one JSON object per line on stderr).
- Libraries: `-M NAME=DIR` and `--import SPEC`; stdlib `-M std=<dir> --import std -DfeatureDefaultAllocator=true`.
- The server must call `xlc`/`xl` and never reimplement language semantics. Mirror `xl-vscode` (`environment.ts`, `project.ts`, `diagnostics.ts`) for toolchain resolution instead of inventing a second one.

## Style
- Follow `xlang`'s notes (`hasirciogluhq/xlang` CLAUDE.md): modern, compact xlang; `String`/`Vec<T>` over raw pointers; no `while` for counted loops; no module prefix in names.
- Documentation of the language lives in `xlang-docs/`; this server is documented only in this repo's `README.md`, which must match the tree.

## Tooling
- Build: `xlc src/main.xl -M std=<xl-std>/src --import std -DfeatureDefaultAllocator=true -o xl-lsp`.
- Test: `test/unit/run.sh [xlc]` and `test/e2e/run.sh [xlc]`; `XLANG_STD` overrides the standard library path.
- `/xl-lsp`, `*.o`, `.xlang/` and `xlang.local.toml` are not committed.

## Rules
- Repo content is English (code, comments, docs, commits). User chat is Turkish.
- File edits use the built-in Read/Edit/Write tools.
- **Never add `Co-Authored-By` trailers, "Authored by Claude" or any "Generated with Claude Code"** line to commits, PRs or files in this repo.
- Commits here are pushed first; the main repo then commits the updated submodule pointer.
