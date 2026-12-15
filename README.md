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

## How do releases work?

A maintainer publishes a GitHub Release for a version tag. The workflow then runs the lint checks, builds the PDF, and attaches `main.pdf` and `main.zip` to the release. Pushes to `main` also build a preview PDF under the run page's Artifacts. GitHub deletes preview files after 7 days.

## Something went wrong?

| Error | Fix |
| --- | --- |
| `main file not found` | Check that `src/main.tex` exists and `MAIN` in `src/document.conf` reads `src/main.tex`. |
| The build uses old files | Run `make clean`, then `make build` again. |
| Page check fails | Raise `MAX_PAGES`, or set `MAX_PAGES=0` to turn the check off. |
| Container does not start | Check that Docker is running, then rebuild with **Dev Containers: Rebuild Container**. |
| Files in `build/` have the wrong owner | Run `.devcontainer/scripts/initialize.sh` once and rebuild the container. |

Template tools use Apache-2.0 or MIT. The starter document in `src/` uses CC0-1.0. Documentation uses CC-BY-4.0. See `COPYRIGHT`. The document you write is yours. For contributing, changes by version, and community rules, see [CONTRIBUTING.md](CONTRIBUTING.md), [CHANGELOG.md](CHANGELOG.md), and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
