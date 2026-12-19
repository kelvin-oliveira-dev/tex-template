# Contributing to tex-template

Thanks for helping improve this template. This guide explains how to set up,
test, and propose changes.

## Development setup

1. Clone the repository.
2. Open it in the Dev Container. In VS Code, run
   **Dev Containers: Reopen in Container**. Outside the editor, run
   `.devcontainer/scripts/initialize.sh` once and then use
   `docker compose run --rm tex` for the `make` targets.
3. Make your change. Build and packaging logic belongs in `scripts/`. The
   `Makefile` dispatches to those scripts.
4. Run the checks before opening a pull request:

   ```bash
   make lint
   make build
   make build ENGINE=pdflatex
   make package PROFILE=none
   make package PROFILE=arxiv
   ```

Run both package profiles when you touch `scripts/package.sh`. Also check that
packaging rejects symlinks, path traversal, and dependencies outside `src/`.

## Repository rules

- The repository contains one document, `src/main.tex`, with settings in
  `src/document.conf`. Local bibliographies live in `src/bib/`, assets in
  `src/assets/`, and local packages in `src/tex/`.
- Keep `src/document.conf` parsing strict. Do not use `source`, `eval`, or
  indirect declarations for document data.
- Preserve the literal digest-pinned `FROM` line in
  `.devcontainer/Dockerfile` and the checksum pins for Vale and REUSE.
- Pin GitHub Actions by full commit SHA with a version comment.
- Never commit `build/`, `dist/`, `.env`, or generated PDFs.
- Write comments for non-obvious decisions. Use short sentences without
  decoration.
- Keep `README.md` in English.

## Licensing

Original scripts and infrastructure use Apache-2.0 OR MIT. The starter document
under `src/` uses CC0-1.0. Documentation uses CC-BY-4.0. When you change
licenses, update `COPYRIGHT`, `REUSE.toml`, and the `LICENSES/` texts together.
Third-party files added under `src/` keep the licenses of their authors; add an
override block for them in `REUSE.toml` and run `make lint` to confirm REUSE
compliance.

## Commits and changelog

Use Conventional Commits, for example `feat: add watch target` or
`fix: handle spaced paths in package script`. Do not commit unless a maintainer
asks you to.

Record user-visible changes in the `Unreleased` section of `CHANGELOG.md`
under `Added`, `Changed`, `Removed`, or `Fixed`. The release process turns
these sections into the version headings, so keep the format stable.

## Releases

This repository is a template. The release workflow serves repositories created
from it. In a derived repository, write the document and publish a semantic
version tag:

```bash
git tag v0.1.0
git push origin v0.1.0
```

Use tags such as `v0.1.0` or `v1.0.0`. A suffix with `-rc.N`, such as
`v0.1.0-rc.1`, publishes a pre-release.

The workflow runs lint, packages the `none` profile, validates the PDF and ZIP,
and uploads both assets. It reads paths from `scripts/print-paths.sh` and
`src/document.conf`, so renaming the main file does not require editing the
workflow. To rebuild and replace the assets for an existing tag, open
**Actions > Release > Run workflow** and enter that tag.

Before the first release in a derived repository, set
**Settings > Actions > General > Workflow permissions** to
**Read and write permissions**. Keep `contents: write` on the release job.

## Pull requests

Open a pull request against `main`. Describe the change, the reason for it,
and the commands you ran. CI must pass lint and the starter build before a
merge.
