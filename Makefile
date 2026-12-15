# User-facing entry points. The work stays in scripts/.

.DEFAULT_GOAL := help

DOC ?=
ENGINE ?=
MAX_PAGES ?=
PROFILE ?=
FROM ?=

ifeq ($(TEX_IN_CONTAINER),1)
RUN :=
else
RUN := docker compose run --rm tex
endif

.PHONY: help list build watch lint new package check-examples clean

help:
	@printf '%s\n' \
	  'tex-template' \
	  '' \
	  'Commands:' \
	  '  make list                             List documents and examples' \
	  '  make build DOC=<slug>                 Compile a document' \
	  '  make watch DOC=<slug>                 Recompile on changes' \
	  '  make lint                             Run all quality checks' \
	  '  make new DOC=<slug> FROM=<template>   Create a document from a model' \
	  '  make package DOC=<slug> PROFILE=...   Create a distribution zip' \
	  '  make check-examples                   Compile every example model' \
	  '  make clean                            Remove build and dist'

list:
	@$(RUN) bash scripts/list.sh

build:
	@$(RUN) bash scripts/build.sh --doc "$(DOC)" --engine "$(ENGINE)" --max-pages "$(MAX_PAGES)"

watch:
	@$(RUN) bash scripts/build.sh --doc "$(DOC)" --engine "$(ENGINE)" --max-pages "$(MAX_PAGES)" --watch

lint:
	@$(RUN) bash scripts/lint.sh

new:
	@$(RUN) bash scripts/new-document.sh --doc "$(DOC)" --from "$(FROM)"

package:
	@$(RUN) bash scripts/package.sh --doc "$(DOC)" --profile "$(PROFILE)"

check-examples:
	@$(RUN) bash scripts/check-examples.sh

clean:
	@$(RUN) bash scripts/clean.sh
