# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Release automation reads the sections below each version heading. Keep the
`Added`, `Changed`, `Removed`, and `Fixed` headings, and write one change per
bullet. Commit messages follow Conventional Commits, so a changelog can also
be generated from the commit history.

## [Unreleased]

### Added

- Starter document at `src/main.tex` with `src/document.conf`, `src/bib/`,
  `src/assets/`, and `src/tex/`.
- Dev Container features `common-utils:2.7.2` and `shell-history:0`.
- Governance files: `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, this changelog,
  `.gitattributes`, and `.all-contributorsrc`.
- Release workflow that builds the PDF and uploads it to a GitHub Release.
- Pull request template with a verification checklist.
- `.env.example` with `HOST_UID` and `HOST_GID` placeholders.

### Changed

- Simplified the repository to a single document. The `build`, `watch`,
  `lint`, `package`, and `clean` targets operate on `src/main.tex`.
- Extended `.vale.ini` so users can add or switch Vale styles and custom
  vocabularies.
- Updated the Code of Conduct to Contributor Covenant 3.0.
- Release workflow now runs the lint checks before uploading any asset, and
  no longer runs twice for a single version tag. CI uploads a preview PDF
  artifact for each build.

### Removed

- The multi-document scaffolding: the per-document and example folders, the
  architecture notes folder, and the root folder for shared files.
- The scaffolding scripts and their Makefile targets for listing, creating,
  fetching, and checking example documents.

### Fixed

- Aligned shell history with the `shell-history` feature volume at
  `/dc/shellhistory`. The feature now owns history persistence, and the image
  no longer keeps a separate `/commandhistory` folder.
