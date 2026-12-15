# Collaboration

This guide covers daily work, contributions, and the checks that keep the
template reproducible.

## Setup

Open the repository in the Dev Container. Run
`.devcontainer/scripts/initialize.sh` once on the host before using Docker
Compose outside the editor. The script records the host user and group IDs so
generated files belong to you.

Inside the container, `TEX_IN_CONTAINER=1` makes `make` run local scripts.
Outside the container, the Makefile calls `docker compose run --rm tex`.
Always keep the working directory at the repository root.

Check the available documents and examples:

```bash
make list
```

## Document workflow

Create a document from an original model or a venue template:

```bash
make new DOC=paper FROM=generic/article
make build DOC=paper
make watch DOC=paper
```

`documents/<slug>/document.conf` is optional. It accepts `MAIN`, `ENGINE`,
`MAX_PAGES`, and `PROFILE`:

```ini
MAIN=main.tex
ENGINE=lualatex
MAX_PAGES=12
PROFILE=none
```

Command-line values override environment variables, which override the
manifest, which overrides the defaults. Keep the parser grammar strict and put
plain values in the file.

Place shared classes and packages in `shared/tex/`, shared bibliographies in
`shared/bib/`, and shared images in `shared/assets/`. Build output goes to
`build/<slug>/`; example folders map to names such as `build/examples-arxiv/`.

## Packaging

The default profile includes source files, the built PDF, and recorded local
dependencies. The `arxiv` profile rebuilds from source, collects recorded
dependencies, includes the generated `.bbl`, and omits intermediate files.

```bash
make package DOC=paper
make package DOC=paper PROFILE=arxiv
make package DOC=examples/arxiv
```

Read the report lines before uploading a package. `FAIL` stops the command.
`WARN` leaves the package in place for a decision, such as a paper that uses
BibTeX without a generated `.bbl`. The final stdout line is the archive path.
ZIP entries use fixed metadata and reject absolute paths, parent paths,
backslashes, control characters, collisions, and symlinks.

When you add a profile, place it in `scripts/profiles/` and load it from
`scripts/package.sh`. Map dependencies explicitly, reject unsafe paths, and
add tests for both successful archives and rejected inputs.

## Examples and provenance

Files under `examples/` stay unmodified unless a documented upstream update
requires a new capture. Keep generic and arXiv models original under CC0-1.0.

To add a third-party template:

1. Copy the files needed for a build.
2. Record each file in `examples/SOURCES.md` with the official origin, version
   or capture date, SPDX license, and SHA-256.
3. Update `COPYRIGHT` and `REUSE.toml` with matching copyright and license
   rules.
4. Run `make lint` and `make check-examples`.

The legacy SBC package has no clear redistribution license. Do not commit it.
Use the download script when you need to test it:

```bash
bash scripts/fetch-template.sh sbc-legacy
```

The script validates the archive checksum and writes `examples/sbc/legacy/`,
which Git ignores. Use `--force` to replace an existing copy.

## Checks and CI

Run the local checks before opening a pull request:

```bash
make lint
make check-examples
make package DOC=examples/arxiv
```

GitHub Actions runs two jobs. The `lint` job downloads Vale styles and runs
`make lint` through the Compose service. The `build` job compiles the starter
document, compiles every example, and packages the arXiv example. Both jobs
build the toolchain image with buildx and cache Docker layers in GitHub
Actions. Actions stay pinned by full SHA with version comments. Dependabot
proposes updates for the base image, dev container features, and actions;
update the Vale and REUSE pins by hand with their checksums.

Workflows grant `contents: read` permissions and cancel superseded runs in
the same workflow ref. Keep those settings when editing `.github/workflows/`.

## Review checklist

- Confirm the document manifest stays strict and has no shell expansion.
- Confirm scripts check input paths and write to `build/` or `dist/` for
  generated output.
- Confirm comments explain non-obvious reasons and use plain wording.
- Confirm new files have license metadata and third-party files have
  provenance rows.
- Confirm `make lint`, `make check-examples`, and package tests pass.
