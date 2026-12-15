#!/usr/bin/env bash
# Usage: build.sh [--engine ENGINE] [--main FILE] [--max-pages NUMBER] [--watch]
#
# Builds the single starter document under src/. Settings come from
# src/document.conf (MAIN, ENGINE, MAX_PAGES), overridden by command line above
# the manifest. MAIN is a path relative to the repository root.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"
source "${SCRIPT_DIR}/lib/manifest.sh"

REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"

cli_engine=""
cli_main=""
cli_max_pages=""
watch_mode=0

while (( $# > 0 )); do
  case "$1" in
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

manifest_load "${REPO_ROOT}/src/document.conf"

main_file="${cli_main:-${MAIN:-${MF_MAIN:-src/main.tex}}}"
engine="${cli_engine:-${ENGINE:-${MF_ENGINE:-lualatex}}}"
max_pages="${cli_max_pages:-${MAX_PAGES:-${MF_MAX_PAGES:-0}}}"

validate_main_value "${main_file}" "effective build options"
validate_engine_value "${engine}" "effective build options"
validate_max_pages_value "${max_pages}" "effective build options"

case "${engine}" in
  lualatex) engine_flag="-lualatex" ;;
  pdflatex) engine_flag="-pdf" ;;
esac

main_path="${REPO_ROOT}/${main_file}"
case "${main_path}" in
  "${REPO_ROOT}/"*) ;;
  *) die "main file is outside the repository: ${main_file}" ;;
esac
if [[ ! -e "${main_path}" ]]; then
  die "main file not found: ${main_file} (create it or pass --main path/to/file.tex)"
fi
[[ -f "${main_path}" ]] || die "main file is not a regular file: ${main_file}"

# Reusable local files live under src. The trailing colon keeps the default
# search paths after the project folders.
export TEXINPUTS="${REPO_ROOT}/src/tex//:${TEXINPUTS:-}"
export BIBINPUTS="${REPO_ROOT}/src/bib//:${BIBINPUTS:-}"
export BSTINPUTS="${REPO_ROOT}/src/tex//:${BSTINPUTS:-}"

readonly OUT_DIR="${REPO_ROOT}/build/src"
mkdir -p "${OUT_DIR}"

# The cd flag runs latexmk from the source folder, so relative paths inside the
# document resolve the same way here and in the editor. The output folder is
# absolute for that reason.
args=("${engine_flag}" -cd "-outdir=${OUT_DIR}" -interaction=nonstopmode -file-line-error -recorder -synctex=1)

if (( watch_mode )); then
  log "watching ${main_file}, press Ctrl C to stop"
  exec latexmk "${args[@]}" -pvc -view=none "${main_path}"
fi

latexmk "${args[@]}" -halt-on-error "${main_path}"

PDF_FILE="${OUT_DIR}/$(basename "${main_file%.tex}").pdf"
readonly PDF_FILE
log "PDF written to ${PDF_FILE}"

if (( 10#${max_pages} > 0 )); then
  bash "${SCRIPT_DIR}/check-pages.sh" "${PDF_FILE}" "${max_pages}"
fi
