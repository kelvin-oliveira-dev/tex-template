# tex-template

> A starter template for a paper, a report, or a CV in LaTeX. You edit one file, `src/main.tex`, and build the PDF with one command. The container provides every tool, so you do not need to install TeX yourself.

Your document lives in `src/`: figures go in `src/assets/`, reference lists in `src/bib/`, and your own LaTeX packages in `src/tex/`.

## Quick start

1. Install [Docker](https://www.docker.com/) and [VS Code](https://code.visualstudio.com/).
2. Open this folder in VS Code.
3. Run **Dev Containers: Reopen in Container** from the command palette (Ctrl+Shift+P).
4. Wait for the container to start. It installs TeX Live and the checking tools.
5. Open `src/main.tex`, replace the starter text with your own, and build:

```bash
make build
# PDF saved as build/src/main.pdf
```

> [!NOTE]
> No VS Code? Run `.devcontainer/scripts/initialize.sh` once, then `docker compose run --rm tex make build`. Already have TeX on your computer? Run `TEX_IN_CONTAINER=1 make build` instead.

## How do I rebuild automatically while I write?

```bash
make watch
```

Every save rebuilds the PDF. Press Ctrl+C to stop. After a failed build, run `make clean` and build again. Old helper files cause most strange errors.

## How do I add a figure?

Save the image in `src/assets/`, then refer to it from your text:

```latex
\begin{figure}
  \centering
  \includegraphics[width=0.8\linewidth]{assets/my-figure.pdf}
  \caption{What the reader should notice in this figure.}\label{fig:my-figure}
\end{figure}
```

## How do I cite sources?

Add each source to a `.bib` file in `src/bib/`, cite its key in the text, and keep the bibliography commands at the end of your document:

```latex
As shown in previous work~\cite{knuth1984a}, ...

\bibliographystyle{plain}
\bibliography{bib/references}
```

Accented characters work in both engines. LuaLaTeX reads UTF-8 directly. pdfLaTeX uses the T1 encoding set in the starter file.

## How do I change the engine or limit the pages?

Settings live in `src/document.conf`. Most documents never change them:

```ini
MAIN=src/main.tex
ENGINE=lualatex
MAX_PAGES=0
PROFILE=none
```

- `ENGINE` is `lualatex` (default) or `pdflatex`.
- `MAX_PAGES=0` means no page limit. Set a number, or pass it once:
  `make build MAX_PAGES=8`
- `PROFILE` sets the default package type, `none` or `arxiv`.

A value on the command line wins over `document.conf` for that run.

## How do I check my document before I submit it?

```bash
make lint
```

The check covers LaTeX layout mistakes, spelling and style, license information for every file, and errors in the shell scripts. Each problem prints its file and line. Fix it and run `make lint` again. Word-choice warnings are suggestions. Errors fail the check, and the release workflow will not publish a tree with errors.

## How do I package my document?

```bash
make package
make package PROFILE=arxiv
```

`dist/main.zip` holds your sources, figures, reference files, and the finished PDF. The arXiv zip holds the source files arXiv needs to rebuild the paper, including the generated bibliography file.

## How releases work

Create a repository from this template, write your document in `src/main.tex`, and push a version tag:

```bash
git tag v0.1.0
git push origin v0.1.0
```

The tag starts `.github/workflows/release.yml`. The workflow runs lint, packages the `none` profile, checks that the PDF and ZIP exist, and publishes a GitHub Release with both assets. The package step rebuilds the document from a clean output folder, so the release workflow does not run a separate build.

The release reads its paths from `src/document.conf`:

- `MAIN` selects the main `.tex` file. Changing `src/main.tex` to another name does not require editing the workflow.
- `ENGINE` selects `lualatex` or `pdflatex` for the build.
- `PROFILE` sets the default package profile. The release uploads the `none` profile explicitly.

Use semantic version tags such as `v0.1.0` or `v1.0.0`. A tag with a `-rc.N` suffix, such as `v0.1.0-rc.1`, publishes a pre-release.

To rebuild and replace the assets for an existing tag, open **Actions > Release > Run workflow** and enter that tag. The workflow checks out the tag, rebuilds both assets, and replaces the files on the existing release.

Before the first release, allow the workflow token to write releases in **Settings > Actions > General > Workflow permissions**. Select **Read and write permissions**.

### Two or more PDFs from one repository

The template builds one document at a time. For a derived repository with more than one document, such as a Portuguese CV and an English CV, keep each source file under `src/` and give each one its own build command. For example, build the two documents and collect their PDF paths:

```bash
bash scripts/build.sh --main src/cv-pt.tex
bash scripts/build.sh --main src/cv-en.tex
bash scripts/print-paths.sh --main src/cv-pt.tex
bash scripts/print-paths.sh --main src/cv-en.tex
```

Pass the resulting `pdf` values to the `files` input of `softprops/action-gh-release` in your release workflow. If you also want one ZIP per document, run `scripts/package.sh` with `MAIN` set to that document and add the resulting `zip` paths.

Pushes to `main` also build preview PDFs under the run page's Artifacts, one per engine. GitHub deletes preview files after 7 days.

## Something went wrong?

| Error | Fix |
| --- | --- |
| `main file not found` | Check that `src/main.tex` exists and `MAIN` in `src/document.conf` reads `src/main.tex`. |
| The build uses old files | Run `make clean`, then `make build` again. |
| Page check fails | Raise `MAX_PAGES`, or set `MAX_PAGES=0` to turn the check off. |
| Container does not start | Check that Docker is running, then rebuild with **Dev Containers: Rebuild Container**. |
| Files in `build/` have the wrong owner | Run `.devcontainer/scripts/initialize.sh` once and rebuild the container. |

Template tools use Apache-2.0 or MIT. The starter document in `src/` uses CC0-1.0. Documentation uses CC-BY-4.0. See `COPYRIGHT`. The document you write is yours. For contributing, changes by version, and community rules, see [CONTRIBUTING.md](CONTRIBUTING.md), [CHANGELOG.md](CHANGELOG.md), and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
