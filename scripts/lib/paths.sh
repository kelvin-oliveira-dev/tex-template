#!/usr/bin/env bash
# Resolves build and package paths from src/document.conf. Source this file
# after common.sh and manifest.sh, and after manifest_load has run.
#
# The functions here are the single source of truth for the effective main file,
# engine, profile, PDF path, and ZIP path. Build, package, and release workflows
# must use them instead of spelling out src/main.tex or build/src/main.pdf.

# Rejects values that cannot be written safely to a GitHub output file.
paths_validate_output() {
  local name="$1"
  local value="$2"

  [[ -n "${value}" ]] || die "resolved ${name} is empty"
  [[ "${value}" != *$'\n'* && "${value}" != *$'\r'* && "${value}" != *$'\t'* ]] \
    || die "resolved ${name} contains control characters"
  [[ "${value}" != *'='* ]] || die "resolved ${name} contains an equals sign"
  [[ "${value}" =~ ^[A-Za-z0-9_./-]+$ ]] \
    || die "resolved ${name} contains invalid characters"
}

# Sets PATHS_* globals. Arguments override the environment, which overrides the
# manifest. Pass an empty argument to keep the next source in the chain.
paths_resolve() {
  local main_override="${1:-}"
  local engine_override="${2:-}"
  local profile_override="${3:-}"
  local max_pages_override="${4:-}"

  PATHS_MAIN="${main_override:-${MAIN:-${MF_MAIN:-src/main.tex}}}"
  PATHS_ENGINE="${engine_override:-${ENGINE:-${MF_ENGINE:-lualatex}}}"
  PATHS_PROFILE="${profile_override:-${PROFILE:-${MF_PROFILE:-none}}}"
  PATHS_MAX_PAGES="${max_pages_override:-${MAX_PAGES:-${MF_MAX_PAGES:-0}}}"

  validate_main_value "${PATHS_MAIN}" "resolved paths"
  validate_engine_value "${PATHS_ENGINE}" "resolved paths"
  validate_profile_value "${PATHS_PROFILE}" "resolved paths"
  validate_max_pages_value "${PATHS_MAX_PAGES}" "resolved paths"

  PATHS_MAIN_STEM="$(basename "${PATHS_MAIN}" .tex)"
  PATHS_PDF="build/src/${PATHS_MAIN_STEM}.pdf"

  case "${PATHS_PROFILE}" in
    none) PATHS_ZIP="dist/${PATHS_MAIN_STEM}.zip" ;;
    arxiv) PATHS_ZIP="dist/${PATHS_MAIN_STEM}-arxiv.zip" ;;
  esac

  paths_validate_output MAIN "${PATHS_MAIN}"
  paths_validate_output ENGINE "${PATHS_ENGINE}"
  paths_validate_output PROFILE "${PATHS_PROFILE}"
  paths_validate_output MAX_PAGES "${PATHS_MAX_PAGES}"
  paths_validate_output PDF "${PATHS_PDF}"
  paths_validate_output ZIP "${PATHS_ZIP}"
}
