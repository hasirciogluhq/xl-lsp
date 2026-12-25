#!/bin/bash
# Fetches the toolchain pinned in toolchain.env from the GitHub releases: xlc, xl and the stdlib,
# then installs the packages of xlang.lock with that `xl`.
#   scripts/toolchain.sh <host> <dir>        host: linux_amd64, linux_arm64, darwin_amd64, darwin_arm64,
#                                            windows_amd64 (Git Bash)
# Needs `gh` (GH_TOKEN). Under GitHub Actions it also exports XLC, XL, XLANG_STD and PATH for the
# next steps; elsewhere it prints them.
set -euo pipefail
host=$1
dir=$(mkdir -p "$2" && cd "$2" && pwd)
root=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck source=/dev/null
source "$root/toolchain.env"
ext=tar.gz exe=
if [[ $host == windows_* ]]; then
  ext=zip exe=.exe
  dir=$(cygpath -m "$dir")   # D:/...: the programs do not know the /d/... paths of Git Bash
fi

fetch() {  # repo tag pattern dest
  mkdir -p "$4"
  gh release download "$2" -R "hasirciogluhq/$1" -p "$3" -O "$4/archive" --clobber
  # Git Bash has no unzip; the tar of Windows itself (bsdtar) reads zip files.
  if [[ $3 == *.zip ]]; then "$SYSTEMROOT/System32/tar.exe" -xf "$4/archive" -C "$4"; else tar xzf - -C "$4" <"$4/archive"; fi
  rm "$4/archive"
}
fetch xlc "$XLC_TAG" "xlc_*_${host}.$ext" "$dir/xlc"
fetch xlang "$XL_TAG" "xl_*_${host}.$ext" "$dir/xl"
fetch xl-std "$STD_TAG" "xl-std_*.tar.gz" "$dir/std"

xlc=$(find "$dir/xlc" -type f -name "xlc$exe" | head -1)
xl=$(find "$dir/xl" -type f -name "xl$exe" | head -1)
std=$(dirname "$(find "$dir/std" -maxdepth 2 -name index.xl | head -1)")
# The packages of xlang.lock into .xlang/cache (scripts/flags.sh reads them through `xl env`).
(cd "$root" && XLC=$xlc XLANG_STD=$std "$xl" pkg install)
if [ -n "${GITHUB_ENV:-}" ]; then
  { echo "XLC=$xlc"; echo "XL=$xl"; echo "XLANG_STD=$std"; } >>"$GITHUB_ENV"
  dirname "$xl" >>"$GITHUB_PATH"
else
  echo "export XLC=$xlc XL=$xl XLANG_STD=$std"
fi
