# User-facing entry points. The work stays in scripts/.

.DEFAULT_GOAL := help

ENGINE ?=
MAX_PAGES ?=
PROFILE ?=

ifeq ($(TEX_IN_CONTAINER),1)
RUN :=
else
RUN := docker compose run --rm tex
endif

.PHONY: help build watch lint package clean

help:
	@printf '%s\n' \
	  'tex-template' \
	  '' \
	  'Commands:' \
	  '  make build                    Compile src/main.tex' \
	  '  make watch                    Recompile on changes' \
	  '  make lint                     Run all quality checks' \
	  '  make package PROFILE=...      Create a distribution zip' \
	  '  make clean                    Remove build and dist'

build:
	@$(RUN) bash scripts/build.sh --engine "$(ENGINE)" --max-pages "$(MAX_PAGES)"

watch:
	@$(RUN) bash scripts/build.sh --engine "$(ENGINE)" --max-pages "$(MAX_PAGES)" --watch

lint:
	@$(RUN) bash scripts/lint.sh

package:
	@$(RUN) bash scripts/package.sh --profile "$(PROFILE)"

clean:
	@$(RUN) bash scripts/clean.sh
