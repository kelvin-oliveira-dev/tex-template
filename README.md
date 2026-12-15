# tex-template

A small LaTeX repository for academic papers, technical reports, and resumes.
It builds with LuaLaTeX by default and with pdfLaTeX when needed. The
development container supplies TeX Live 2025, linters, and the required tools.

## Quick start

1. Open the repository in a Dev Container. In VS Code, run
   **Dev Containers: Reopen in Container**. With the Dev Container CLI, run
   `devcontainer up --workspace-folder .` and then connect to the container.
2. Edit `src/main.tex`.
3. Run `make build`.

The PDF appears at `build/main.pdf`.

Use `make help` to list all targets and their current variable values.

## Common commands

Run these commands inside the Dev Container:

| Command | Effect |
| --- | --- |
| `make build` | Compile `src/main.tex` to `build/main.pdf`. |
| `make build ENGINE=pdflatex` | Compile with pdfLaTeX instead of LuaLaTeX. |
| `make build MAIN=examples/ieee/bare_conf.tex` | Compile another file. |
| `make build MAX_PAGES=8` | Fail when the PDF has more than 8 pages. |
| `make watch` | Recompile when source files change. |
| `make lint` | Run chktex, Vale, `reuse lint`, and shellcheck. |
| `make clean` | Delete `build/` and `dist/`. |
| `make help` | Show the target list and variable defaults. |

`MAX_PAGES=0` disables the page check.

## Writing a document

`src/main.tex` is the default main file. It supports UTF-8 text and accented
characters in both engines. LuaLaTeX uses `fontspec`; pdfLaTeX uses T1 fonts
and `inputenc`.

Set `MAIN` to compile a different file. The path is relative to the repository
root and must end in `.tex`.

For a page limit, pass `MAX_PAGES`. The build checks the page count with
`pdfinfo` after compilation.

### Bibliography

Place the `.bib` file in the same folder as the main `.tex` file. `latexmk`
runs BibTeX and biber automatically.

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

### Resumes and reports

Replace the content of `src/main.tex` with your own document. The container
includes the full TeX Live 2025 distribution, so standard classes such as
`article`, `report`, and `moderncv` are available. Keep `MAIN=src/main.tex` or
choose another file.

## Example templates

The `examples/` folders hold unmodified official templates from TeX Live 2025.
Use them as a starting point. Each folder keeps its upstream copyright and
license (LPPL-1.3c); see `COPYRIGHT` and `REUSE.toml`.

| Folder | Template | Publisher | Build command |
| --- | --- | --- | --- |
| `examples/ieee/` | `bare_conf.tex` | IEEE | `make build ENGINE=pdflatex MAIN=examples/ieee/bare_conf.tex` |
| `examples/acm/` | `sample-sigconf.tex` plus `sample-base.bib` and figures | ACM | `make build MAIN=examples/acm/sample-sigconf.tex` |
| `examples/elsevier/` | `elsarticle-template-num.tex` | Elsevier | `make build MAIN=examples/elsevier/elsarticle-template-num.tex` |

Use pdfLaTeX for the IEEE example; its Times font setup expects it. The ACM
and Elsevier samples also build with LuaLaTeX and pdfLaTeX. They may print
upstream warnings about a `\balance` call and a repeated `fig1` label; the PDF
still builds. `make lint` skips `examples/` because the files keep their
original wording and formatting.

### Copy an example to src/

1. Pick a folder from the table.
2. Copy the files you need into `src/`. Rename the main file to `main.tex` when
   you want the default build command.
3. Edit the copied file and run `make build`. For the IEEE template, run
   `make build ENGINE=pdflatex`.

Commands for each template:

```bash
# IEEE
cp examples/ieee/bare_conf.tex src/main.tex

# ACM: keep the bibliography and images next to main.tex
cp examples/acm/sample-sigconf.tex src/main.tex
cp examples/acm/sample-base.bib src/
cp examples/acm/sampleteaser.pdf src/
cp examples/acm/sample-franklin.png src/

# Elsevier
cp examples/elsevier/elsarticle-template-num.tex src/main.tex
```

The ACM template uses `\bibliography{sample-base}` and two image files. Copy
all three files with the main `.tex` file so the build finds them.

## Project layout

- `src/`: your document and starter files.
- `examples/`: unmodified official templates from TeX Live.
- `scripts/`: build, check-page, lint, and clean scripts.
- `Makefile`: short aliases that call the scripts.
- `build/`: generated PDFs and LaTeX intermediate files.
- `.devcontainer/`: the toolchain image and container setup.
- `COPYRIGHT`, `LICENSES/`, `REUSE.toml`: copyright and license metadata.

## Checks

`make lint` runs four checks:

- `chktex` for LaTeX warnings in `src/`.
- `vale` for prose in `.tex` and `.md` files. Vale skips spelling for LaTeX
  to allow Portuguese text.
- `reuse lint` for license metadata.
- `shellcheck` for shell scripts.

## Troubleshooting

- `main file not found`: check the `MAIN` path or create `src/main.tex`.
- The build uses an old auxiliary file: run `make clean` and build again.
- The page check fails: raise `MAX_PAGES`, or set `MAX_PAGES=0` to disable it.
- The container does not start: confirm that Docker is running, then rebuild
  the container with **Dev Containers: Rebuild Container**.

## License

The template infrastructure uses Apache-2.0 or MIT. Starter documents use
CC0-1.0. Documentation uses CC-BY-4.0. Example templates keep LPPL-1.3c. Read
`COPYRIGHT` for the full breakdown. Documents you write belong to you.
