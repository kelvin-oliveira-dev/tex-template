# tex-template

A small LaTeX repository for academic papers, technical reports, and resumes.
It builds with LuaLaTeX by default and with pdfLaTeX when needed. The
development container supplies TeX Live 2025, linters, and the required tools.

## Quick start

1. Open the repository in a Dev Container. In VS Code, run
   **Dev Containers: Reopen in Container**. With the Dev Container CLI, run
   `devcontainer up --workspace-folder .` and then connect to the container.
2. List the available documents and examples with `make list`.
3. Edit `documents/my-document/main.tex` or create a new document.
4. Run `make build DOC=my-document`.

The PDF appears at `build/my-document/main.pdf`. When the repository has one
document, `DOC` is optional.

Outside the Dev Container, run `.devcontainer/scripts/initialize.sh` once, then
use `docker compose run --rm tex make build`.

## Common commands

Run these commands inside the Dev Container. The container sets
`TEX_IN_CONTAINER=1`, so the Makefile runs local scripts.

| Command | Effect |
| --- | --- |
| `make list` | List documents and example models with their settings. |
| `make new DOC=<slug> FROM=<template>` | Copy a model into `documents/<slug>/`. |
| `make build DOC=<slug>` | Compile a document to `build/<slug>/`. |
| `make watch DOC=<slug>` | Recompile when source files change. |
| `make lint` | Run chktex, Vale, `reuse lint`, and shellcheck. |
| `make check-examples` | Compile every example model. |
| `make package DOC=<slug> PROFILE=<profile>` | Build a distribution ZIP in `dist/`. |
| `make clean` | Remove `build/` and `dist/`. |
| `make help` | Show targets and variable names. |

Variables such as `ENGINE`, `MAX_PAGES`, `MAIN`, and `PROFILE` override the
document manifest for one command.

## Documents

Each document lives in its own folder under `documents/`:

```text
documents/paper/
  document.conf
  main.tex
  refs.bib
  figures/
```

Create a document from an original or venue model:

```bash
make new DOC=paper FROM=generic/article
make build DOC=paper
```

`document.conf` is optional and uses a strict line grammar:

```ini
MAIN=main.tex
ENGINE=lualatex
MAX_PAGES=12
PROFILE=none
```

- `MAIN` is relative to the document folder and ends in `.tex`.
- `ENGINE` is `lualatex` or `pdflatex`.
- `MAX_PAGES=0` disables the page check.
- `PROFILE` is `none` or `arxiv`.

Command-line values override environment variables, which override the
manifest, which overrides defaults. The parser rejects unknown keys, duplicate
keys, quotes, expansion characters, whitespace, and parent references.

Put shared classes and packages in `shared/tex/`, shared bibliographies in
`shared/bib/`, and shared images in `shared/assets/`. The build adds those
folders to `TEXINPUTS` and `BIBINPUTS`.

### Writing text and bibliographies

The starter files support UTF-8 and accented characters in both engines.
LuaLaTeX uses `fontspec`; pdfLaTeX uses T1 fonts and `inputenc`.

Place a local `.bib` file next to the main file. `latexmk` runs BibTeX and
biber automatically.

BibTeX example:

```latex
\bibliographystyle{plain}
\bibliography{references}
```

biber example:

```latex
\usepackage[backend=biber]{biblatex}
\addbibresource{references.bib}
```

### Page limits

Pass `MAX_PAGES` or set it in `document.conf`. The build checks the PDF page
count with `pdfinfo` after compilation. A limit of `0` disables the check:

```bash
make build DOC=paper MAX_PAGES=8
```

## Examples

`examples/` holds reference models. Generic and arXiv models use original
project files under CC0-1.0. Venue templates keep their upstream licenses; see
`COPYRIGHT`, `REUSE.toml`, and `examples/SOURCES.md`.

| Folder | Model | Engine | Notes |
| --- | --- | --- | --- |
| `examples/generic/article` | Article | LuaLaTeX | Original starter model. |
| `examples/generic/report` | Report | LuaLaTeX | Original report structure. |
| `examples/generic/cv` | CV | LuaLaTeX | Original resume layout. |
| `examples/arxiv` | arXiv preprint | LuaLaTeX | Local figure, bibliography, and `arxiv` package profile. |
| `examples/ieee` | IEEE conference | pdfLaTeX | TeX Live 2025 `IEEEtran`. |
| `examples/acm` | ACM proceedings | LuaLaTeX | TeX Live 2025 `acmart`. |
| `examples/elsevier` | Elsevier article | LuaLaTeX | TeX Live 2025 `elsarticle`. |
| `examples/sbc/2025` | SBC Reviews 2025 | LuaLaTeX | Original SBC Reviews template files under MIT and CC-BY-4.0. |
| `examples/sbc/legacy` | Legacy SBC conference | pdfLaTeX | Downloaded on demand by `scripts/fetch-template.sh`; ignored by Git. |

Use these commands to inspect or compile the examples:

```bash
make list
make build DOC=examples/arxiv
make check-examples
bash scripts/fetch-template.sh sbc-legacy
make build DOC=examples/sbc/legacy
```

The IEEE example expects pdfLaTeX; its manifest sets the engine. The ACM and
Elsevier samples may print upstream warnings about a `\balance` call and a
repeated `fig1` label; the PDF still builds. `make lint` skips third-party
files listed in `examples/SOURCES.md` because they keep their original wording
and formatting.

To start a document from an example, use `make new DOC=paper FROM=arxiv` or
pass a path such as `FROM=sbc/2025`. The command copies the model and prints a
license warning when the source contains third-party files.

## Packaging

Packaging builds a source archive for submission or sharing:

```bash
make package DOC=paper
make package DOC=paper PROFILE=arxiv
make package DOC=examples/arxiv
```

The `none` profile includes source files, the built PDF, and local
dependencies recorded by `latexmk`. The `arxiv` profile rebuilds from source,
includes the main file, recorded dependencies, and the generated `.bbl`, and
omits intermediate files.

The script prints `PASS`, `WARN`, and `FAIL` lines on stdout and the final
archive path on the last line. Logs go to stderr. `dist/<slug>.zip` holds a
`none` package; `dist/<slug>-arxiv.zip` holds an `arxiv` package. The script
rejects symlinks, path traversal, archive path collisions, and dependencies
outside the document or shared folders. ZIP entries use fixed timestamps and
UTF-8 names.

## Project layout

- `documents/`: your documents, one folder per slug.
- `shared/`: shared LaTeX packages, bibliographies, and assets.
- `examples/`: original models and third-party venue templates.
- `examples/SOURCES.md`: origin, version, license, and SHA-256 for third-party files.
- `scripts/`: build, list, lint, package, fetch, and scaffold scripts.
- `Makefile`: short entry points that dispatch to scripts.
- `docs/`: architecture, venue notes, and collaboration guide.
- `build/`: generated PDFs and LaTeX intermediate files.
- `dist/`: generated packages.
- `.devcontainer/`: the toolchain image and container setup.
- `.github/workflows/ci.yml`: lint and build jobs.
- `COPYRIGHT`, `LICENSES/`, `REUSE.toml`: copyright and license metadata.

## Checks

`make lint` runs four checks:

- `chktex` for LaTeX warnings in project source files.
- `vale` for Markdown prose and LaTeX checks that do not depend on language.
- `reuse lint` for license metadata.
- `shellcheck` for shell scripts.

`make check-examples` compiles every example that has a `document.conf`.
GitHub Actions runs lint, starter build, example builds, and arXiv packaging in
the same toolchain image.

## Troubleshooting

- `document not found`: check `make list`, or pass `DOC=<slug>` for the
  intended document.
- `main file not found`: check `MAIN` in `document.conf` and the document path.
- The build uses an old auxiliary file: run `make clean` and build again.
- The page check fails: raise `MAX_PAGES`, or set `MAX_PAGES=0` to disable it.
- The container does not start: confirm that Docker is running, then rebuild
  the container with **Dev Containers: Rebuild Container**.
- `sbc-legacy` conflicts: pass `--force` to `scripts/fetch-template.sh` when
  you want a fresh copy.

## License

Template infrastructure uses Apache-2.0 or MIT. Starter documents and original
examples use CC0-1.0. Documentation uses CC-BY-4.0. Venue templates keep their
upstream licenses, including LPPL-1.3c, MIT, and CC-BY-4.0. Read `COPYRIGHT` for
the full breakdown. Documents you write belong to you.
