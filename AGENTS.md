# Agent Guide

Read `README.md`, `COPYRIGHT`, and `REUSE.toml` before changing the repository.

## Repository rules

- Keep build and packaging logic in `scripts/`. Dispatch through the `Makefile`.
- Keep `README.md` in English. Answer the user in the language of the request.
- Write comments for non-obvious decisions. Use short sentences without
  decoration.
- The only document is `src/main.tex` with settings in `src/document.conf`.
  Local bibliographies live in `src/bib/`, assets in `src/assets/`, and local
  packages in `src/tex/`.
- Never commit `build/`, `dist/`, `.env`, or generated PDFs.
- Restrict destructive cleanup to `build/` and `dist/`. Never use `rm -rf` on
  repository paths outside those folders.
- Keep `src/document.conf` parsing strict. Do not use `source`, `eval`, or
  indirect declarations for document data.
- Preserve the literal digest-pinned `FROM` line in `.devcontainer/Dockerfile`
  and the checksum pins for Vale and REUSE.
- Pin GitHub Actions by full commit SHA with a version comment.

## Commands

Run commands from the repository root inside the Dev Container or through
`docker compose run --rm tex`. The container sets `TEX_IN_CONTAINER=1`, so
`make` runs local scripts there.

- `make build`: compile `src/main.tex`.
- `make watch`: recompile on changes.
- `make lint`: run chktex, Vale, `reuse lint`, and shellcheck.
- `make package PROFILE=<profile>`: build a distribution ZIP.
- `make clean`: remove `build/` and `dist/`.

## Releases

- Tag pushes matching `v[0-9]*` run `.github/workflows/release.yml`.
- Tag names use semantic versioning, such as `v1.2.3` or `v1.2.3-rc.1`.
  Hyphenated tags publish pre-releases.
- The release job builds, lints, packages the `none` profile, validates the
  assets, and then publishes with `softprops/action-gh-release`.
- Asset paths come from `scripts/print-paths.sh`. Do not hardcode PDF or ZIP
  names in workflows.
- Rebuild an existing tag from **Actions > Release > Run workflow**. Do not
  create releases by hand.

## Validation

Before finishing a change, run `make lint`. For build or packaging changes,
also run `make build` and the relevant package command. Build with both
`lualatex` and `pdflatex` when touching build logic or the release workflow.
Test both `none` and `arxiv` package profiles when touching
`scripts/package.sh`, and check rejection of symlinks, path traversal, and
dependencies outside `src/`.

Package commands print `PASS`, `WARN`, and `FAIL` lines on stdout and the final
archive path on the last line. Keep logs on stderr and keep ZIP metadata
deterministic.

## Licensing

Original scripts and infrastructure use Apache-2.0 OR MIT. The starter document
under `src/` uses CC0-1.0. Documentation uses CC-BY-4.0. Update `COPYRIGHT`,
`REUSE.toml`, and the `LICENSES/` texts together when licenses change. Third-party
files added under `src/` keep the licenses of their authors; add an override
block for them in `REUSE.toml`.

## Git

Use Conventional Commits. Do not commit unless asked. Do not push or rewrite
history unless asked.
