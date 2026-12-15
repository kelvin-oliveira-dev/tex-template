# Architecture

Draft plan for the venue-agnostic refactor. Final decisions are updated after the
implementation phases.

## Goals

1. A new repository user can write and compile a document without reading the
   infrastructure code.
2. Each responsibility lives in one script. The Makefile only dispatches.
3. REUSE compliance and third-party provenance stay current.
4. The same image and tool versions produce the same output on a workstation and
   in CI.

## Directory layout

- `documents/<slug>/`: user documents. Each folder may contain a `document.conf`
  manifest, a main `.tex` file, sections, figures, and local bibliography files.
- `shared/tex/`: shared `.sty` and `.cls` files.
- `shared/bib/`: shared bibliographies.
- `shared/assets/`: shared images, logos, and fonts.
- `examples/`: read-only reference templates grouped by venue. `examples/generic/`
  holds original project models.
- `examples/SOURCES.md`: provenance table for all third-party files.
- `scripts/`: daily build, lint, package, template, and example scripts.
- `scripts/lib/`: parsers and document resolution helpers.
- `scripts/profiles/`: packaging rules by destination.
- `docs/`: architecture, venue checklist, and collaboration notes.
- `build/<slug>/`: generated output per document.
- `dist/`: generated packages.

### Decision D1

Rename `src/` to `documents/` and migrate the current starter to
`documents/my-document/`. A repository may hold several documents, and `src`
suggests program source code.

Discarded alternative: keep `src/` and allow multiple main files inside it. It
would preserve old commands but keep a misleading name and force per-file output
rules in every script.

## Document manifest

`documents/<slug>/document.conf` is optional and uses a strict line grammar:

- Blank lines and lines starting with `#` are ignored.
- Every other line must match `^[A-Z_]+=[A-Za-z0-9_./-]*$`.
- Allowed keys: `MAIN`, `ENGINE`, `MAX_PAGES`, `PROFILE`.
- Unknown keys, duplicate keys, quotes, expansion characters, whitespace, and
  parent references are rejected.
- Defaults: `MAIN=main.tex`, `ENGINE=lualatex`, `MAX_PAGES=0`, `PROFILE=none`.
- Precedence: command line, environment, manifest, default.

`scripts/lib/manifest.sh` parses the file without `source`, `eval`, or indirect
declarations. This prevents document data from becoming shell code.

### Decision D2

Use a small line parser with a fixed key table instead of shell sourcing or a
generic key-value parser.

Discarded alternatives: source the manifest like a shell fragment, which executes
untrusted input, and use `declare -n` plus `eval`, which permits variable-name
injection.

## Document resolution

`scripts/lib/documents.sh` resolves a document name to a path:

- `DOC` accepts a slug matching `^[a-z0-9][a-z0-9-]{0,62}$`, which maps to
  `documents/<slug>`.
- `DOC` may also be a repository-relative path inside `examples/`.
- With no `DOC`, exactly one document in `documents/` is selected. Multiple
  documents produce an error listing the valid names.
- Symlinks that resolve outside the repository are rejected.

Compilation receives one environment block:

- `TEXINPUTS` includes `shared/tex//` followed by the system default ending in
  `:`.
- `BIBINPUTS` includes `shared/bib//` followed by the system default ending in
  `:`.
- Output always goes to `build/<slug>/`, so documents cannot collide.

### Decision D3

Use `build/<slug>/` as the per-document output directory and pass environment
variables from `scripts/build.sh` instead of relying on a custom build wrapper.

Discarded alternative: write into `build/` and prefix every filename. It makes
LaTeX auxiliary names harder to predict and allows cross-document collisions.

## Command interface

The Makefile exposes:

- `make help`
- `make list`
- `make build DOC=<slug>`
- `make watch DOC=<slug>`
- `make lint`
- `make new DOC=<slug> FROM=<template>`
- `make package DOC=<slug> PROFILE=<profile>`
- `make check-examples`
- `make clean`

The Makefile has no build logic. `TEX_IN_CONTAINER` is defined by the image. When
set, targets run local scripts. When unset, they delegate to Docker Compose.

### Decision D4

Detect the container through an image-level `TEX_IN_CONTAINER` environment
variable. Host invocations use `docker compose run --rm tex ...`.

Discarded alternative: test for the `/.dockerenv` file. It misses Podman and
other OCI runtimes and does not prove the project image is active.

## Manifest scope and third-party files

Third-party files are listed in `examples/SOURCES.md` with official source,
version or capture date, SPDX license, and SHA-256. `scripts/lint.sh` builds its
exclusions from that table, so a single list controls editor and command-line
linting. Third-party files are not edited or reformatted.

### Decision D5

Use `examples/SOURCES.md` as the single provenance and lint-exclusion list.

Discarded alternative: hard-code globs in `scripts/lint.sh`. Globs hide
provenance and drift when a venue adds images or bibliography files.

## New documents and profiles

`scripts/new-document.sh` copies a chosen model into `documents/<slug>`, creates
a manifest with the model engine, refuses to overwrite an existing folder, and
prints license obligations for third-party models. Generic models in
`examples/generic/` are original project works under CC0-1.0.

`scripts/package.sh` dispatches by profile. The default profile packages source
and PDF. The `arxiv` profile rebuilds from source, discovers dependencies from
the `.fls` recorder output, includes the `.bbl`, rejects unsafe paths and names,
normalizes zip metadata, and writes a report with PASS, WARN, and FAIL lines.

### Decision D6

Keep packaging profiles in `scripts/profiles/` and use `latexmk -recorder` to
discover real dependencies.

Discarded alternative: copy every file in the document folder. It includes
unused figures and local junk and misses shared assets.

### Decision D7

Include a venue template only when the official source states a redistributable
license. If the SBC legacy template lacks clear permission, provide
`scripts/fetch-template.sh` and keep the fetched folder ignored by Git.

Discarded alternative: copy files from Overleaf galleries. They are not a
license source.

## Container and CI

- The image keeps the literal digest-pinned `FROM` line.
- Compose runs `scripts/build.sh` for the default document and sets
  `TEX_IN_CONTAINER=1`.
- LaTeX Workshop uses per-document output paths that match `build/<slug>`.
- GitHub Actions has lint and build jobs, pins actions by full SHA with version
  comments, uses read-only contents permission, cancels superseded runs, and
  caches Docker layers with buildx.

### Decision D8

Use Docker Compose from the host rather than a host TeX Live installation.

Discarded alternative: duplicate tool setup on developer machines. It weakens
reproducibility and diverges from CI.
