#!/bin/bash
# Pack the OxCaml install made by build.sh into a trimmed .tar.zst, split into
# parts small enough for git, in a folder named after the OxCaml release.
set -euo pipefail

SWITCH=5.4.0+ox
here=$(cd "$(dirname "$0")" && pwd)
export OPAMROOTISOK=1
release=$(opam list --switch="$SWITCH" --installed --short --columns=version oxcaml-compiler)
archive=oxcaml-$release-linux-x86_64.tar.zst
out=$here/$release
mkdir "$out"
sw=root/.opam/$SWITCH
exclude=$(mktemp)
trap 'rm -f "$exclude"' EXIT

cd /
{
  # Bytecode copies of tools that also exist as native code.
  for f in "$sw"/bin/*.byte; do
    if [ -e "${f%.byte}.opt" ]; then echo "$f"; fi
  done
  # Typing data for the compiler's own internals.
  find "$sw/lib/ocaml/compiler-libs" -type f \
    \( -name '*.cmt' -o -name '*.cmti' -o -name '*.cms' -o -name '*.cmsi' \)
  # opam working files.
  printf '%s\n' "$sw/.opam-switch/sources" "$sw/.opam-switch/build" \
    root/.opam/{download-cache,log,lock,config.lock}
} > "$exclude"

tar --anchored --no-wildcards -X "$exclude" -cf - root/.opam usr/local/bin/opam |
  zstd -T0 -19 --long=27 -q -o "$out/$archive"
cd "$out"
sha256sum "$archive" > SHA256SUMS
split -b 45M -d "$archive" "$archive."
rm "$archive"
cat SHA256SUMS
ls
