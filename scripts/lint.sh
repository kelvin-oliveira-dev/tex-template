#!/usr/bin/env bash
# Runs every quality check and prints a summary. The exit status is nonzero when
# any check fails. All checks run even after a failure.
#
# Checks: chktex on LaTeX files, Vale on LaTeX and Markdown, reuse lint for
# licensing, and shellcheck on shell scripts.
#
# Usage: lint.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"

cd "${SCRIPT_DIR}/.." || die "cannot enter the repository root"

failures=()

# Runs one named check and records a failure without stopping the script.
# Usage: run_step NAME COMMAND [ARGUMENT ...]
run_step() {
  local name="$1"
  shift
  log "running: ${name}"
  if "$@"; then
    log "passed: ${name}"
  else
    log "FAILED: ${name}"
    failures+=("${name}")
  fi
}

# Lists tracked and new files that match the patterns, and skips ignored files.
# Output is separated by NUL bytes, so names with spaces are safe.
# Usage: list_files PATTERN [PATTERN ...]
list_files() {
  git ls-files -z --cached --others --exclude-standard -- "$@"
}

# Third-party files are excluded based on the provenance table.
SOURCE_EXCLUDES=()
load_source_excludes() {
  # Single quotes keep the backticks literal; expansion would run a command.
  # shellcheck disable=SC2016
  local row_re='^\|[[:space:]]*`([A-Za-z0-9_./-]+)`[[:space:]]*\|'
  local line path
  [[ -f examples/SOURCES.md ]] || return 0
  while IFS= read -r line; do
    [[ "${line}" =~ ${row_re} ]] || continue
    path="${BASH_REMATCH[1]}"
    [[ "${path}" == examples/* && "${path}" != *..* ]] || die "invalid path in examples/SOURCES.md: ${path}"
    SOURCE_EXCLUDES+=(":(exclude,literal)${path}")
  done < examples/SOURCES.md
}

load_source_excludes

check_chktex() {
  local files=()
  mapfile -d '' files < <(list_files '*.tex' ':(exclude)examples/**' "${SOURCE_EXCLUDES[@]}")
  if (( ${#files[@]} == 0 )); then
    log "no LaTeX files found"
    return 0
  fi
  chktex -q "${files[@]}"
}

check_vale() {
  if [[ ! -f .vale.ini ]]; then
    log "no .vale.ini found"
    return 0
  fi
  local files=()
  mapfile -d '' files < <(list_files '*.tex' '*.md' ':(exclude)examples/**' "${SOURCE_EXCLUDES[@]}")
  if (( ${#files[@]} == 0 )); then
    log "no prose files found"
    return 0
  fi
  vale "${files[@]}"
}

check_shellcheck() {
  local files=()
  mapfile -d '' files < <(list_files '*.sh')
  if (( ${#files[@]} == 0 )); then
    return 0
  fi
  shellcheck "${files[@]}"
}

run_step "chktex" check_chktex
run_step "vale" check_vale
run_step "reuse lint" reuse lint
run_step "shellcheck" check_shellcheck

if (( ${#failures[@]} > 0 )); then
  die "failed checks: $(IFS=" "; echo "${failures[*]}")"
fi
log "all checks passed"
