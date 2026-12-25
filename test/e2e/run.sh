#!/bin/bash
# End-to-end tests of xl-lsp: build each program with `xlc` against the standard library and run it.
#   test/e2e/run.sh [path/to/xlc]        (default: $XLC, else `xlc` on PATH)
#
# Runs natively. A test is a program whose non-zero exit status fails it.
#   XLANG_E2E_FILTER=<regex>   run only the tests whose name matches.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../src" && pwd)    # this package's sources: src/ (xlang.toml `root`)
xlc=${1:-${XLC:-xlc}}
filter=${XLANG_E2E_FILTER:-}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# Git Bash: the compiler wants D:/... paths.
if command -v cygpath >/dev/null; then here=$(cygpath -m "$here") root=$(cygpath -m "$root") work=$(cygpath -m "$work"); fi
# The stdlib and the packages (scripts/flags.sh: `xl env --json`, after `xl pkg install`).
flags=()
list=$("$here/../../scripts/flags.sh") || exit 1
while IFS= read -r a; do flags+=("$a"); done <<<"$list"

pass=0; fail=0
for src in "$here"/*.xl; do
  name=$(basename "$src" .xl)
  [ "$name" = "lib" ] && continue
  if [ -n "$filter" ] && ! [[ $name =~ $filter ]]; then continue; fi
  if ! "$xlc" "$src" ${flags[@]+"${flags[@]}"} -M "lsp=$root" -o "$work/$name.exe" >"$work/$name.out" 2>&1; then
    echo "FAIL [e2e/$name] (build)"; sed 's/^/    /' "$work/$name.out" | tail -20; fail=$((fail + 1)); continue
  fi
  "$work/$name.exe" >>"$work/$name.out" 2>&1
  if [ $? = 0 ]; then
    echo "ok   [e2e/$name]"; pass=$((pass + 1))
  else
    echo "FAIL [e2e/$name]"; sed 's/^/    /' "$work/$name.out" | tail -20; fail=$((fail + 1))
  fi
done
echo "e2e: $pass passed, $fail failed"
[ "$fail" = 0 ]
