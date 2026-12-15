# Venue checklist

This guide maps each reference model to a venue family and lists what to verify
before submission. Conference and journal rules change, so the current call for
papers or author guide always wins over a model in this repository.

## Workflow

1. Find a model with `make list`.
2. Build it unchanged with `make build DOC=<example>`.
3. Create a writable copy with `make new DOC=<slug> FROM=<template>`.
4. Edit the new document and run `make build DOC=<slug>`.
5. Set `MAX_PAGES` for the current limit during drafting. The limit is not
   stored in the example manifests because each edition sets its own rule.
6. Run `make lint` before sharing or submitting the source.

When a template needs a different engine, pass `ENGINE=pdflatex` or set
`ENGINE=pdflatex` in the document manifest. The LuaLaTeX default fits UTF-8
documents and modern font packages. Use pdfLaTeX where the class or venue
requires it.

## Model correspondence

| Venue or family | Example | Engine | Source and license | Checks before submission |
| --- | --- | --- | --- | --- |
| Generic article | `examples/generic/article` | LuaLaTeX | Original project model, CC0-1.0 | Replace placeholders, add bibliography and figures, set `MAX_PAGES` if needed. |
| Generic report | `examples/generic/report` | LuaLaTeX | Original project model, CC0-1.0 | Choose report structure and cover details for your institution. |
| Generic CV | `examples/generic/cv` | LuaLaTeX | Original project model, CC0-1.0 | Replace contact details and confirm ATS requirements. |
| arXiv preprint | `examples/arxiv` | LuaLaTeX | Original project model, CC0-1.0 | Use `make package DOC=examples/arxiv PROFILE=arxiv`; check the current arXiv submission rules and include the generated `.bbl`. |
| IEEE conference | `examples/ieee` | pdfLaTeX | TeX Live 2025 `IEEEtran`, LPPL-1.3c | Use the current IEEE conference template and page limit, check author block and copyright notice. |
| ACM proceedings | `examples/acm` | LuaLaTeX | TeX Live 2025 `acmart`, LPPL-1.3c | Check the current ACM workflow, rights form, CCS concepts, and page limit. |
| Elsevier | `examples/elsevier` | LuaLaTeX | TeX Live 2025 `elsarticle`, LPPL-1.3c | Check the journal guide for reference style, highlights, and declarations. |
| SBC Reviews journal | `examples/sbc/2025` | LuaLaTeX | `sbc-reviews-template` commit `a460231`, MIT and CC-BY-4.0 | This is the SBC Reviews journal model, not the legacy conference package. Check journal instructions and keep license notices. |
| SBC conference, legacy | `examples/sbc/legacy` | pdfLaTeX | Official SBC package fetched on demand, no stated redistribution license | Run `fetch-template.sh sbc-legacy` first, then check the event call for the current package and page limit. Keep the downloaded files unmodified. |

## Venue notes

### Generic models

The generic models are original project files under CC0-1.0. They have no
third-party provenance or attribution duties. They are the safest base for a
new document that does not require a venue class.

### arXiv

The `examples/arxiv` model is an original CC0-1.0 article with a local
bibliography and figure. The manifest selects the `arxiv` packaging profile.
Run `make package DOC=examples/arxiv` to build the source archive; pass
`PROFILE=arxiv` when packaging a document whose manifest uses the default
profile.

The profile rebuilds from source, reads the `.fls` recorder output, includes
recorded local dependencies and the generated `.bbl`, rejects dependencies
outside the repository, and omits intermediate files. Review the printed PASS
and WARN lines before submission, then check the current arXiv rules for file
names, class files, and bibliography handling.

### IEEE

The example is the official `bare_conf.tex` from TeX Live 2025. Build it with
pdfLaTeX because its font setup expects that engine. IEEE venues may require a
different IEEEtran mode, such as conference, journal, or draft mode. Check the
current venue instructions before submission.

### ACM

The example contains `sample-sigconf.tex`, `sample-base.bib`,
`sample-franklin.png`, and `sampleteaser.pdf` from TeX Live 2025. Keep the
bibliography next to the main file. Replace the sample content and confirm the
current ACM template, CCS concepts, rights form, and page limit. The sample can
emit upstream warnings about `\balance` and a repeated `fig1` label while still
building.

### Elsevier

The example uses `elsarticle-template-num.tex` from TeX Live 2025. Check
the target journal guide for numbered or author-year references, highlights,
graphical abstracts, and declaration sections.

### SBC Reviews 2025

The `examples/sbc/2025` folder copies unmodified files from
<https://github.com/sbc-reviews/sbc-reviews-template> at commit
`a460231fea64cc166d4302338a7dc4b86bf99235`. Generated PDFs are not included;
the folder holds the class, bibliography style, bibliography, macros, logo, and
both sample source documents.

The class and sample files carry a CC-BY-4.0 notice, while the repository uses
MIT at the top level. `examples/SOURCES.md` records the per-file mapping used by
REUSE. The upstream README asks for XeLaTeX or LuaLaTeX; this repository uses
LuaLaTeX in the manifest. The class also contains a pdfLaTeX branch, but keep
LuaLaTeX unless the current journal instructions say otherwise.

SBC Reviews is a journal. Do not use this model for a conference that still
asks for the legacy SBC conference package.

### SBC conference legacy package

The official package at
<https://sbc.org.br/wp-content/uploads/2024/07/modelosparapublicaodeartigos.zip>
contains the legacy `sbc-template.sty` and `sbc-template.tex` files. It does not
state a redistribution license, so it stays outside Git.

Fetch and check it with:

```bash
scripts/fetch-template.sh sbc-legacy
```

Use `--force` to replace an existing download. The script verifies the ZIP
SHA-256, extracts selected source files under `examples/sbc/legacy/`, and writes
a manifest plus `main.tex`. The generated `main.tex` adds the preamble needed by
current pdfLaTeX while leaving the official files untouched. The upstream
`sbc-template.tex` sample contains duplicate input encoding declarations and
does not compile as-is.

The package is old, and some SBC events still link to it in their calls. Verify
the current event instructions, template version, and page limit. Copies made
with `make new` are local working copies; keep the third-party files unmodified
and keep attribution.

## License reminders

- Examples from TeX Live keep LPPL-1.3c and their upstream notices.
- SBC Reviews files keep MIT or CC-BY-4.0 terms as recorded in
  `examples/SOURCES.md` and `REUSE.toml`.
- The fetched legacy SBC package has no stated redistribution license. Do not
  commit it or redistribute the fetched folder.
- `make new` prints a warning when the selected model contains third-party
  files. Keep the notices when you adapt the document.
