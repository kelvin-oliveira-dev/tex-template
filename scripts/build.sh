#!/usr/bin/env bash
# Usage: build.sh [--doc NAME] [--engine ENGINE] [--main FILE]
#                 [--max-pages NUMBER] [--watch]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"
source "${SCRIPT_DIR}/lib/manifest.sh"
source "${SCRIPT_DIR}/lib/documents.sh"

cli_doc=""
cli_engine=""
cli_main=""
cli_max_pages=""
watch_mode=0

while (( $# > 0 )); do
  case "$1" in
    --doc)
      (( $# >= 2 )) || die "--doc requires a value"
      cli_doc="$2"
      shift 2
      ;;
    --engine)
      (( $# >= 2 )) || die "--engine requires a value"
      cli_engine="$2"
      shift 2
      ;;
    --main)
      (( $# >= 2 )) || die "--main requires a value"
      cli_main="$2"
      shift 2
      ;;
    --max-pages)
      (( $# >= 2 )) || die "--max-pages requires a value"
      cli_max_pages="$2"
      shift 2
      ;;
    --watch)
      watch_mode=1
      shift
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

resolve_document "${cli_doc:-${DOC:-}}"

main_file="${cli_main:-${MAIN:-${DOC_MANIFEST_MAIN:-main.tex}}}"
engine="${cli_engine:-${ENGINE:-${DOC_MANIFEST_ENGINE:-lualatex}}}"
max_pages="${cli_max_pages:-${MAX_PAGES:-${DOC_MANIFEST_MAX_PAGES:-0}}}"

validate_main_value "${main_file}" "effective build options"
validate_engine_value "${engine}" "effective build options"
validate_max_pages_value "${max_pages}" "effective build options"

case "${engine}" in
  lualatex) engine_flag="-lualatex" ;;
  pdflatex) engine_flag="-pdf" ;;
esac

main_path="${DOC_DIR}/${main_file}"
rel_main="${DOC_REL_DIR}/${main_file}"
if [[ ! -e "${main_path}" ]]; then
  die "main file not found: ${rel_main} (create it or pass --main path/to/file.tex)"
fi
[[ -f "${main_path}" ]] || die "main file is not a regular file: ${rel_main}"
require_within_repo "${main_path}" "main file"

set_document_environment
readonly OUT_DIR="${DOC_OUT_DIR}"
mkdir -p "${OUT_DIR}"
# Editor output paths use the folder relative to the workspace. A generated
# symlink maps those paths onto the canonical per-document output folder.
editor_link="${REPO_ROOT}/build/${DOC_REL_DIR}"
if [[ -L "${editor_link}" || ! -e "${editor_link}" ]]; then
  mkdir -p "$(dirname "${editor_link}")"
  rel_up=""
  parent="${DOC_REL_DIR%/*}"
  rest="${parent}"
  while :; do
    rel_up+="../"
    [[ "${rest}" == */* ]] || break
    rest="${rest#*/}"
  done
  ln -sfn "${rel_up}${DOC_SLUG}" "${editor_link}"
fi

# The cd flag runs latexmk from the source folder, so relative paths inside the
# document resolve the same way here and in the editor. The output folder is
# absolute for that reason.
args=("${engine_flag}" -cd "-outdir=${OUT_DIR}" -interaction=nonstopmode -file-line-error -recorder -synctex=1)

if (( watch_mode )); then
  log "watching ${rel_main}, press Ctrl C to stop"
  exec latexmk "${args[@]}" -pvc -view=none "${rel_main}"
fi

latexmk "${args[@]}" -halt-on-error "${rel_main}"

PDF_FILE="${OUT_DIR}/$(basename "${main_file%.tex}").pdf"
readonly PDF_FILE
log "PDF written to ${PDF_FILE}"

if (( 10#${max_pages} > 0 )); then
  bash "${SCRIPT_DIR}/check-pages.sh" "${PDF_FILE}" "${max_pages}"
fi
