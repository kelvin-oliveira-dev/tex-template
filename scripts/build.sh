#!/usr/bin/env bash
# Usage: build.sh [build|watch]
#   build  Compiles once and stops at the first error. This is the default.
#   watch  Recompiles on every change until interrupted.
#
# Variables, all optional:
#   ENGINE     lualatex (default) or pdflatex.
#   MAIN       Main file, relative to the repository root. Default: src/main.tex
#   MAX_PAGES  Page limit checked after a build. Zero disables it. Default: 0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"

ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}" || die "cannot enter the repository root"

readonly MODE="${1:-build}"
ENGINE="${ENGINE:-lualatex}"
MAIN="${MAIN:-src/main.tex}"
MAX_PAGES="${MAX_PAGES:-0}"

case "${MODE}" in
  build | watch) ;;
  *) die "unknown mode, use build or watch" ;;
esac

# Only two engines are supported. A fixed list also blocks option injection.
case "${ENGINE}" in
  lualatex) engine_flag="-lualatex" ;;
  pdflatex) engine_flag="-pdf" ;;
  *) die "unsupported ENGINE, use lualatex or pdflatex" ;;
esac

# MAIN must be a relative path that ends in .tex, with no leading dash or slash
# and no parent references. The file must exist.
require_match MAIN '^[A-Za-z0-9_][A-Za-z0-9_./-]*\.tex$'
[[ "${MAIN}" != *..* ]] || die "MAIN must not contain parent references"
[[ -f "${MAIN}" ]] || die "main file not found: ${MAIN} (create it or pass MAIN=path/to/file.tex)"
require_match MAX_PAGES '^[0-9]{1,5}$'

readonly OUT_DIR="${ROOT_DIR}/build"
mkdir -p "${OUT_DIR}"

# The cd flag runs latexmk from the source folder, so relative paths inside the
# document resolve the same way here and in the editor. The output folder is
# absolute for that reason.
args=("${engine_flag}" -cd "-outdir=${OUT_DIR}" -interaction=nonstopmode -file-line-error -synctex=1)

if [[ "${MODE}" == "watch" ]]; then
  log "watching ${MAIN}, press Ctrl C to stop"
  exec latexmk "${args[@]}" -pvc -view=none "${MAIN}"
fi

latexmk "${args[@]}" -halt-on-error "${MAIN}"

PDF_FILE="${OUT_DIR}/$(basename "${MAIN%.tex}").pdf"
readonly PDF_FILE
log "PDF written to ${PDF_FILE}"

if (( 10#${MAX_PAGES} > 0 )); then
  bash "${SCRIPT_DIR}/check-pages.sh" "${PDF_FILE}" "${MAX_PAGES}"
fi
