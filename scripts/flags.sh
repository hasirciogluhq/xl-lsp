#!/bin/bash
# Prints the compiler arguments of this package, one per line: the stdlib and the packages of
# xlang.lock (installed with `xl pkg install`), as `xl env --json` gives them. The test runners
# and scripts/dist.sh build with these, so a dependency is listed in one place: xlang.toml.
#   scripts/flags.sh            (uses $XL, else `xl` on PATH; needs jq)
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
env=$("${XL:-xl}" env --json "$root/src/main.xl")
problem=$(jq -r '.problem // empty' <<<"$env")
if [ -n "$problem" ]; then
  echo "scripts/flags.sh: $problem" >&2
  exit 1
fi
jq -r '.arguments[]' <<<"$env" | tr -d '\r'   # jq writes CRLF on Windows
