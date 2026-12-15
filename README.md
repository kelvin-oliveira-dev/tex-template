# tex-template

A starter template for writing a paper, a report, or a CV with LaTeX.
You write one document, `src/main.tex`. You build it with one command.
The PDF comes out ready to read, share, or submit.

You do not need to install TeX on your own computer. The project runs inside
a container that already has every tool installed.

## Start here

Pick the setup that fits your computer. Pick one.

### Option A: VS Code with the Dev Container (recommended)

1. Install [Docker](https://www.docker.com/) and
   [VS Code](https://code.visualstudio.com/).
2. Open this folder in VS Code.
3. Run **Dev Containers: Reopen in Container** from the command palette
   (Ctrl+Shift+P).
4. Wait for the container to finish starting. It installs TeX Live and the
   checking tools for you.
5. Open `src/main.tex`, write your document, and run `make build`.

### Option B: Docker, no editor setup

1. Install [Docker](https://www.docker.com/).
2. Run `.devcontainer/scripts/initialize.sh` once. It records your user IDs
   so built files get the right owner on your computer.
3. Run `docker compose run --rm tex make build`.

### Option C: TeX Live already installed

If `latexmk`, `git`, Python 3, and `unzip` are already on your computer,
skip the container steps and run `TEX_IN_CONTAINER=1 make build`.

## Commands you will use

Run these from the project folder, inside the container.

| Command | What it does |
| --- | --- |
| `make build` | Builds `src/main.tex` and saves the PDF as `build/src/main.pdf`. |
| `make watch` | Rebuilds every time you save a file. Press Ctrl+C to stop. |
| `make lint` | Checks your LaTeX, your spelling and style, and your license files. |
| `make package PROFILE=none` | Makes `dist/main.zip` with your sources and the PDF. |
| `make package PROFILE=arxiv` | Makes a smaller source zip for arXiv. |
| `make clean` | Deletes the `build/` and `dist/` folders. |
| `make help` | Shows the list of commands. |

`make build` and `make watch` rebuild the PDF on every run. After a failed
build, run `make clean` and build again. Old helper files are the usual cause
of strange errors.

## Write your document

The starter file `src/main.tex` is a short article. It has a title, an
abstract, sections, one figure placeholder, one table, and a references list.
Replace the text with your own. Keep the headings if they help you. Delete
them if they do not.

Put each kind of file in its own folder:

```text
src/
  main.tex          your document
  document.conf     build settings (see below)
  bib/              reference lists (.bib files)
  assets/           figures and images
  tex/              your own LaTeX packages, if you need any
```

To add a figure, save it in `src/assets/` and refer to it from your text.
To cite a source, add it to a `.bib` file in `src/bib/` and cite its key in
your text, like this:

```latex
\bibliography{bib/references}
```

Accented characters work in both engines. LuaLaTeX reads UTF-8 directly.
pdfLaTeX uses the T1 font encoding set in the starter file.

### Build settings

Most documents never need to change `src/document.conf`. It holds four
settings:

```ini
MAIN=src/main.tex
ENGINE=lualatex
MAX_PAGES=0
PROFILE=none
```

- `MAIN` is the file to build. Leave it as `src/main.tex`.
- `ENGINE` is `lualatex` (default) or `pdflatex`.
- `MAX_PAGES` limits the number of pages. `0` means no limit. For an
  8-page limit, run `make build MAX_PAGES=8` or set the value here.
- `PROFILE` is the default package type: `none` or `arxiv`.

A command-line value beats `document.conf` for that one run. For example,
`make package PROFILE=arxiv` builds an arXiv zip without changing the file.

## Check your document

Run `make lint` before you share or submit your work. It runs four checks:

- LaTeX mistakes that often break the layout, such as a missing space
  before a reference.
- Spelling and style in your Markdown and LaTeX files.
- License information for every file in the project.
- Errors in the shell scripts.

The check prints the file and line for each problem. Fix the problem, then
run `make lint` again. Warnings about word choice are suggestions. Errors
stop the check with a nonzero result, and the release workflow will
not publish a tree with errors.

## Package and share

To send your work to a journal, a conference, or a colleague, build a zip:

```bash
make package
```

The zip (`dist/main.zip`) contains your sources, your figures and reference
files, and the finished PDF. For arXiv, run `make package PROFILE=arxiv`
instead. That zip holds the source files arXiv needs to rebuild the
paper, including the generated bibliography file.

## Releases

Maintainers publish a GitHub Release for a version tag. The release workflow
then runs the lint checks, builds the PDF, and attaches `main.pdf` and
`main.zip` to the release. If the lint checks fail, the workflow
publishes nothing.

Everyday pushes to `main` also build a preview PDF. You can download it from
the run page under Artifacts. GitHub deletes preview files after 7 days.

## Project layout

```text
src/                        your document and its files
scripts/                    build, check, and package scripts
Makefile                    the make commands listed above
.env.example                example user IDs for Docker Compose
.github/workflows/         continuous integration and release workflows
.devcontainer/              the container image and its setup scripts
CODE_OF_CONDUCT.md          community rules
CONTRIBUTING.md             how to contribute
CHANGELOG.md                record of changes by version
COPYRIGHT, LICENSES/, REUSE.toml   license information for every file
build/, dist/               build output (deleted by make clean)
```

## If something goes wrong

- **`main file not found`** — check that `src/main.tex` exists and that
  `MAIN` in `src/document.conf` reads `src/main.tex`.
- **The build uses old files** — run `make clean`, then `make build` again.
- **The page check fails** — raise `MAX_PAGES`, or set it to `0` to turn
  the check off.
- **The container does not start** — check that Docker is running. Then
  rebuild the container from VS Code with
  **Dev Containers: Rebuild Container**.
- **Files in `build/` belong to the wrong user** — run
  `.devcontainer/scripts/initialize.sh` once and rebuild the container.

## License

The template tools and scripts use Apache-2.0 or MIT, at your choice. The
starter document in `src/` uses CC0-1.0, so you can adapt or replace it
without conditions. Documentation uses CC-BY-4.0. See `COPYRIGHT` for the
details. The document you write is yours.
