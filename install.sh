#!/bin/bash
# Download and unpack prebuilt OxCaml. Run as root on Ubuntu 24.04 x86_64.
set -euo pipefail

if [ -e /root/.opam ]; then echo "/root/.opam already exists" >&2; exit 1; fi
apt-get install -y gcc libc6-dev zstd

release=5.4.0-ox9
base=https://raw.githubusercontent.com/astrai0s/oxcaml-prebuilt/main/$release
archive=oxcaml-$release-linux-x86_64.tar.zst
sha256=fb3517629119aa7a0d012872417de90338a5497a1c6742a480a7a86328e39409
parts=(00 01 02 03 04 05 06 07 08 09 10)

tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
cd "$tmp"
printf '%s\n' "${parts[@]}" | xargs -P4 -I{} curl -fsS --retry 3 -o "$archive.{}" "$base/$archive.{}"
cat "$archive".* > "$archive"
echo "$sha256  $archive" | sha256sum -c
tar --zstd -xf "$archive" -C /
# Put the compiler on the default PATH.
ln -sf /root/.opam/5.4.0+ox/bin/* /usr/local/bin/
ocamlopt -version
