# User-facing entry points. The work stays in scripts/.

.DEFAULT_GOAL := help

MAIN ?= src/main.tex
ENGINE ?= lualatex
MAX_PAGES ?= 0

.PHONY: help build watch lint clean

help:
	@printf '%s\n' \
	  'tex-template' \
	  '' \
	  'Targets:' \
	  '  make build     Compile MAIN to build/<name>.pdf' \
	  '  make watch     Recompile MAIN on every file change' \
	  '  make lint      Run chktex, Vale, reuse lint and shellcheck' \
	  '  make clean     Remove build/ and dist/' \
	  '  make help      Show this message' \
	  '' \
	  'Variables (current values):' \
	  '  MAIN       Main .tex file, relative to the repository root ($(MAIN))' \
	  '  ENGINE     lualatex or pdflatex ($(ENGINE))' \
	  '  MAX_PAGES  Maximum page count, 0 disables the check ($(MAX_PAGES))' \
	  '' \
	  'Examples:' \
	  '  make build' \
	  '  make build ENGINE=pdflatex' \
	  '  make build MAIN=examples/ieee/bare_conf.tex' \
	  '  make build MAX_PAGES=8'

build:
	@MAIN="$(MAIN)" ENGINE="$(ENGINE)" MAX_PAGES="$(MAX_PAGES)" bash scripts/build.sh

watch:
	@MAIN="$(MAIN)" ENGINE="$(ENGINE)" MAX_PAGES="$(MAX_PAGES)" bash scripts/build.sh watch

lint:
	@bash scripts/lint.sh

clean:
	@bash scripts/clean.sh
