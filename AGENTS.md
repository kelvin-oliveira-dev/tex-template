# Agent Guide

Read `README.md`, `docs/architecture.md`, `docs/collaboration.md`, `COPYRIGHT`,
and `examples/SOURCES.md` before changing the repository.

## Repository rules

- Keep build and packaging logic in `scripts/`. Dispatch through the `Makefile`.
- Keep `README.md` and `docs/` in English. Answer the user in the language of
  the request.
- Write comments for non-obvious decisions. Use short sentences without
  decoration.
- Do not edit third-party files under `examples/` unless the task changes their
  provenance. Update `examples/SOURCES.md`, `COPYRIGHT`, and `REUSE.toml`
  together when licenses or sources change.
- Never commit `build/`, `dist/`, `.env`, generated PDFs outside the tracked
  exceptions, or `examples/sbc/legacy/`.
- Restrict destructive cleanup to `build/` and `dist/`. Never use `rm -rf` on
  repository paths outside those folders.
- Keep `document.conf` parsing strict. Do not use `source`, `eval`, or indirect
  declarations for document data.
- Preserve the literal digest-pinned `FROM` line in `.devcontainer/Dockerfile`
  and the checksum pins for Vale and REUSE.
- Pin GitHub Actions by full commit SHA with a version comment.

## Commands

Run commands from the repository root inside the Dev Container or through
`docker compose run --rm tex`. The container sets `TEX_IN_CONTAINER=1`, so
`make` runs local scripts there.

- `make list`: show documents and examples.
- `make new DOC=<slug> FROM=<template>`: create a document from a model.
- `make build DOC=<slug>`: compile a document.
- `make watch DOC=<slug>`: recompile on changes.
- `make lint`: run chktex, Vale, `reuse lint`, and shellcheck.
- `make check-examples`: compile every example model.
- `make package DOC=<slug> PROFILE=<profile>`: build a distribution ZIP.
- `make clean`: remove `build/` and `dist/`.

## Validation

Before finishing a change, run `make lint`. For build or packaging changes,
also run `make check-examples` and the relevant package command. Test both
`none` and `arxiv` package profiles when touching `scripts/package.sh`, and
check rejection of symlinks, path traversal, and dependencies outside the
document or shared folders.

Package commands print `PASS`, `WARN`, and `FAIL` lines on stdout and the final
archive path on the last line. Keep logs on stderr and keep ZIP metadata
deterministic.

## Licensing

Original scripts and infrastructure use Apache-2.0 OR MIT. Starter documents
and original examples use CC0-1.0. Documentation uses CC-BY-4.0. Third-party
templates keep their upstream licenses. Add every new third-party file to
`examples/SOURCES.md` with origin, version or capture date, SPDX license, and
SHA-256.

## Git

Use Conventional Commits. Do not commit unless asked. Do not push or rewrite
history unless asked.
