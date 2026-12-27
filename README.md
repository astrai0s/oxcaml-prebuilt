# oxcaml-prebuilt

Prebuilt [OxCaml](https://github.com/oxcaml/oxcaml) compiler for Ubuntu 24.04 x86_64, so that short-lived
containers can download it instead of compiling it. This is an unofficial build, not affiliated with
Jane Street or the OxCaml project.

## Install

Run as root. The archive unpacks to `/root/.opam` and `/usr/local/bin/opam`. It must stay at that path,
because the compiler has it built in. The script stops if `/root/.opam`
already exists.

```sh
curl -fsSLO https://raw.githubusercontent.com/astrai0s/oxcaml-prebuilt/main/install.sh
bash install.sh
ocamlopt -version
```

The script downloads the parts, checks the SHA-256 of the joined archive, unpacks it and links the
compiler into `/usr/local/bin`. For packages installed later with opam, run this in each shell:

```sh
export OPAMROOTISOK=1
eval $(opam env --switch=5.4.0+ox)
```

To install packages, `opam install` needs network access to `github.com` and `opam.ocaml.org`.

## Contents

- OxCaml 5.4.0-ox9, as packaged in [oxcaml/opam-repository](https://github.com/oxcaml/opam-repository), unmodified
- opam 2.6.1 and its package lists

Left out to save space: bytecode copies of tools that also exist as native code, and the `.cmt`, `.cmti`,
`.cms` and `.cmsi` files of `compiler-libs`.

## Rebuild

`build.sh` compiles the current OxCaml release from source, and `pack.sh` creates the archive parts and checksum.
Then update the release, checksum and part list in `install.sh`.

## Licences and source

- OxCaml: see [LICENSE](LICENSE). The matching source is next to the archive, in
  `5.4.0-ox9/oxcaml-5.4.0-ox9-source.tar.gz`, and is also at https://github.com/oxcaml/oxcaml/tree/5.4.0-ox9.
- opam: LGPL 2.1 with a linking exception. Source: https://github.com/ocaml/opam/tree/2.6.1.
