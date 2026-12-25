#!/bin/bash
# Unit suites of xl-lsp: every `*.test.xl` here is a program that ends in `suiteRun` (std/testing); a non-zero exit
# status fails the file. Each one is built with `xlc` against the standard library and run on the host. The files are
# independent, so they build and run in parallel; the report keeps the file order.
#   test/unit/run.sh [path/to/xlc] [name-regex]        (compiler default: $XLC, else `xlc` on PATH)
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../src" && pwd)    # this package's sources: src/ (xlang.toml `root`)
xlc=${1:-${XLC:-xlc}}
filter=${2:-}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# Git Bash: the compiler wants D:/... paths.
if command -v cygpath >/dev/null; then here=$(cygpath -m "$here") root=$(cygpath -m "$root") work=$(cygpath -m "$work"); fi
jobs=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)
# The stdlib and the packages (scripts/flags.sh: `xl env --json`, after `xl pkg install`).
flags=()
list=$("$here/../../scripts/flags.sh") || exit 1
while IFS= read -r a; do flags+=("$a"); done <<<"$list"

# One suite: `ok`, `build` or `exit N` into $work/<name>.status, its compiler or program output into $work/<name>.out.
one() {
  local name=$1
  if ! "$xlc" "$here/$name.test.xl" ${flags[@]+"${flags[@]}"} -M "lsp=$root" -o "$work/$name.exe" >"$work/$name.out" 2>&1; then
    echo build >"$work/$name.status"; return
  fi
  "$work/$name.exe" >"$work/$name.out" 2>&1
  local code=$?
  if [ "$code" = 0 ]; then echo ok; else echo "exit $code"; fi >"$work/$name.status"
}

names=()
for src in "$here"/*.test.xl; do
  name=$(basename "$src" .test.xl)
  if [ -n "$filter" ] && ! [[ $name =~ $filter ]]; then continue; fi
  names+=("$name")
  one "$name" &
  if [ $((${#names[@]} % jobs)) = 0 ]; then wait; fi
done
wait

pass=0; fail=0
for name in ${names[@]+"${names[@]}"}; do
  status=$(cat "$work/$name.status" 2>/dev/null || echo "no result")
  if [ "$status" = ok ]; then
    echo "ok   [unit/$name]"; pass=$((pass + 1))
  else
    echo "FAIL [unit/$name] ($status)"; sed 's/^/    /' "$work/$name.out" | tail -20; fail=$((fail + 1))
  fi
done
echo "unit: $pass passed, $fail failed"
[ "$fail" = 0 ]
