#!/bin/bash
# Builds the release archives of every target from one host and their checksums.
#   scripts/dist.sh <out dir> <version>
# Uses $XLC and the flags of scripts/flags.sh (`xl pkg install` first). Writes
# xl-lsp_<version>_<os>_<arch>.tar.gz (.zip for Windows), each holding the `xl-lsp` executable,
# LICENSE and README.md, and checksums.txt (SHA-256).
set -euo pipefail
out=$(mkdir -p "$1" && cd "$1" && pwd)
version=$2
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
flags=()
list=$("$root/scripts/flags.sh")
while IFS= read -r a; do flags+=("$a"); done <<<"$list"

targets="x86_64-linux:linux_amd64 aarch64-linux:linux_arm64 x86_64-apple-darwin:darwin_amd64 aarch64-apple-darwin:darwin_arm64 x86_64-pc-windows-msvc:windows_amd64"
for pair in $targets; do
  triple=${pair%%:*}
  name=${pair##*:}
  stage="$work/$name"
  mkdir -p "$stage"
  exe=xl-lsp
  [[ $name == windows_* ]] && exe=xl-lsp.exe
  "$XLC" "$root/src/main.xl" --target "$triple" "${flags[@]}" -o "$stage/$exe"
  cp "$root/LICENSE" "$root/README.md" "$stage/"
  base="xl-lsp_${version}_${name}"
  if [[ $name == windows_* ]]; then
    (cd "$stage" && zip -q "$out/$base.zip" ./*)
  else
    tar czf "$out/$base.tar.gz" -C "$stage" .
  fi
  echo "built $base"
done
(cd "$out" && sha256sum xl-lsp_* >checksums.txt)
