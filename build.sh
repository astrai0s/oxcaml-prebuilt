#!/bin/bash
# Compile OxCaml from source into /root/.opam. Takes about 16 minutes on 4 cores.
# Run as root on Ubuntu 24.04 x86_64. Needs network access to github.com,
# raw.githubusercontent.com and opam.ocaml.org.
set -euo pipefail

SWITCH=5.4.0+ox
OPAM_VERSION=2.6.1
OPAM_SHA512=7adebf18584ac60251a54ecc438bb865f03be4bd96d77d403d8b1ebd0f9965393b79c59efbb1b39e1e6ce6c76e9a7efdedb91e3bb02ba9614f424d15802e9cff

apt-get install -y autoconf bubblewrap build-essential git m4 pkg-config rsync unzip

tmp=$(mktemp -d)
curl -fsSL -o "$tmp/opam" \
  "https://github.com/ocaml/opam/releases/download/$OPAM_VERSION/opam-$OPAM_VERSION-x86_64-linux"
echo "$OPAM_SHA512  $tmp/opam" | sha512sum -c
install -m755 "$tmp/opam" /usr/local/bin/opam
rm -r "$tmp"

export OPAMROOTISOK=1 OPAMYES=1
opam init --bare --no-setup default git+https://github.com/ocaml/opam-repository.git
opam repository add ox git+https://github.com/oxcaml/opam-repository.git --dont-select
# Fall back to opam's own source cache when an upstream site is down.
opam option --global 'archive-mirrors=["https://opam.ocaml.org/cache"]'
opam switch create "$SWITCH" --repos ox,default
