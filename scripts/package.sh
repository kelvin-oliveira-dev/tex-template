#!/usr/bin/env bash
# Usage: package.sh [--doc NAME] [--profile PROFILE]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"
source "${SCRIPT_DIR}/lib/manifest.sh"
source "${SCRIPT_DIR}/lib/documents.sh"

cli_doc=""
cli_profile=""

while (( $# > 0 )); do
  case "$1" in
    --doc)
      (( $# >= 2 )) || die "--doc requires a value"
      cli_doc="$2"
      shift 2
      ;;
    --profile)
      (( $# >= 2 )) || die "--profile requires a value"
      cli_profile="$2"
      shift 2
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

resolve_document "${cli_doc:-${DOC:-}}"

profile="${cli_profile:-${PROFILE:-${DOC_MANIFEST_PROFILE:-none}}}"
validate_profile_value "${profile}" "effective package options"

PACKAGE_DOC_DIR="${DOC_DIR}"
PACKAGE_DOC_SLUG="${DOC_SLUG}"
PACKAGE_DOC_REL_DIR="${DOC_REL_DIR}"
PACKAGE_OUT_DIR="${DOC_OUT_DIR}"
PACKAGE_MAIN_FILE="${DOC_MANIFEST_MAIN:-main.tex}"
validate_main_value "${PACKAGE_MAIN_FILE}" "package options"

main_stem="$(basename "${PACKAGE_MAIN_FILE}" .tex)"
main_parent="${PACKAGE_MAIN_FILE%/*}"
if [[ "${main_parent}" == "${PACKAGE_MAIN_FILE}" ]]; then
  main_parent=""
fi
main_prefix=""
if [[ -n "${main_parent}" ]]; then
  main_prefix="${main_parent}/"
fi

PACKAGE_PDF_SRC="${PACKAGE_OUT_DIR}/${main_stem}.pdf"
PACKAGE_PDF_REL="${main_prefix}${main_stem}.pdf"
PACKAGE_FLS="${PACKAGE_OUT_DIR}/${main_stem}.fls"
PACKAGE_BBL_SRC="${PACKAGE_OUT_DIR}/${main_stem}.bbl"
PACKAGE_BBL_REL="${main_prefix}${main_stem}.bbl"

DIST_DIR="${REPO_ROOT}/dist"
case "${profile}" in
  none) PACKAGE_ZIP="${DIST_DIR}/${PACKAGE_DOC_SLUG}.zip" ;;
  arxiv) PACKAGE_ZIP="${DIST_DIR}/${PACKAGE_DOC_SLUG}-arxiv.zip" ;;
esac

mkdir -p "${REPO_ROOT}/build" "${DIST_DIR}"
stage="$(mktemp -d "${DIST_DIR}/.package.XXXXXX")"
PACKAGE_ROOT="${stage}/root"
mkdir -p "${PACKAGE_ROOT}"
PACKAGE_ARCHIVE_PATHS=()
PACKAGE_SOURCE_PATHS=()

cleanup() {
  if [[ -n "${stage:-}" && "${stage}" == "${DIST_DIR}/.package."* ]]; then
    rm -rf -- "${stage}"
  fi
}
trap cleanup EXIT

report_line() {
  printf '%s: %s\n' "$1" "$2"
}

package_fail() {
  report_line "FAIL" "$*"
  die "$*"
}

package_validate_path() {
  local path="$1"
  [[ -n "${path}" ]] || package_fail "empty path in package"
  [[ "${path}" != /* ]] || package_fail "absolute path in package: ${path}"
  [[ "${path}" != *\\* ]] || package_fail "backslash in package path: ${path}"
  [[ "${path}" != *$'\n'* && "${path}" != *$'\r'* && "${path}" != *$'\t'* ]] || package_fail "control character in package path"
  [[ "${path}" != *. && "${path}" != *.. ]] || package_fail "parent path in package: ${path}"
  [[ "${path}" != ./* && "${path}" != ../* && "${path}" != */./* && "${path}" != */../* ]] || package_fail "relative path in package: ${path}"
  [[ "${path}" != */. && "${path}" != */.. ]] || package_fail "relative path in package: ${path}"
  [[ "${path}" != */ && "${path}" != *//* ]] || package_fail "malformed package path: ${path}"
  [[ "${path}" != . && "${path}" != .. ]] || package_fail "relative path in package: ${path}"
}

package_add_file() {
  local src="$1"
  local archive_path="$2"
  local index

  package_validate_path "${archive_path}"
  [[ -f "${src}" && ! -L "${src}" ]] || package_fail "not a regular file: ${src}"

  for index in "${!PACKAGE_ARCHIVE_PATHS[@]}"; do
    if [[ "${PACKAGE_ARCHIVE_PATHS[$index]}" == "${archive_path}" ]]; then
      if [[ "${PACKAGE_SOURCE_PATHS[$index]}" == "${src}" ]]; then
        return 0
      fi
      package_fail "archive path collision: ${archive_path}"
    fi
  done

  PACKAGE_ARCHIVE_PATHS+=("${archive_path}")
  PACKAGE_SOURCE_PATHS+=("${src}")
  local dest="${PACKAGE_ROOT}/${archive_path}"
  mkdir -p "${dest%/*}"
  cp -- "${src}" "${dest}"
}

package_skip_doc_file() {
  local rel="$1"
  local base="${rel##*/}"
  case "${base}" in
    .* | *~ | '#'*'#' | *.swp | *.swo)
      return 0
      ;;
    *.aux | *.log | *.out | *.toc | *.lof | *.lot | *.blg | *.fls)
      return 0
      ;;
    *.fdb_latexmk | *.synctex.gz | *.synctex | *.bcf | *.run.xml)
      return 0
      ;;
    *.nav | *.snm | *.vrb | *.xdv | *.idx | *.ilg | *.ind)
      return 0
      ;;
    *.gls | *.glo | *.acn | *.acr | *.alg | *.ist | *.listing)
      return 0
      ;;
    *.pyg | *.auxlock | *.zip | _minted*)
      return 0
      ;;
  esac
  return 1
}

package_skip_arxiv_file() {
  local name="$1"
  local base="${name##*/}"
  case "${base}" in
    *.aux | *.log | *.out | *.toc | *.lof | *.lot | *.blg | *.fls)
      return 0
      ;;
    *.fdb_latexmk | *.synctex.gz | *.synctex | *.bcf | *.run.xml)
      return 0
      ;;
    *.nav | *.snm | *.vrb | *.xdv | *.idx | *.ilg | *.ind)
      return 0
      ;;
    *.gls | *.glo | *.acn | *.acr | *.alg | *.ist | *.listing)
      return 0
      ;;
    *.pyg | *.auxlock | _minted*)
      return 0
      ;;
  esac
  return 1
}

package_is_system_path() {
  case "$1" in
    /usr/local/texlive/* | /usr/share/texlive/* | /usr/share/texmf/* | /usr/share/texmf-dist/*)
      return 0
      ;;
    /usr/share/fonts/* | /usr/local/share/fonts/* | /var/lib/texmf/* | /etc/texmf/* | /etc/fonts/*)
      return 0
      ;;
    /opt/texlive/* | /home/tex/.cache/* | /home/tex/.local/share/fonts/* | /home/tex/texmf*)
      return 0
      ;;
  esac
  return 1
}

package_map_dependency() {
  local abs="$1"
  local rel="${abs#"${REPO_ROOT}/"}"

  PACKAGE_MAPPED_PATH=""
  if [[ "${abs}" == "${PACKAGE_DOC_DIR}/"* ]]; then
    PACKAGE_MAPPED_PATH="${abs#"${PACKAGE_DOC_DIR}/"}"
  elif [[ "${rel}" == shared/tex/* ]]; then
    PACKAGE_MAPPED_PATH="${rel##*/}"
  elif [[ "${rel}" == shared/bib/* ]]; then
    PACKAGE_MAPPED_PATH="${rel##*/}"
  elif [[ "${rel}" == shared/assets/* ]]; then
    PACKAGE_MAPPED_PATH="shared/assets/${rel#shared/assets/}"
  else
    package_fail "dependency outside the document or shared folders: ${rel}"
  fi
}

package_collect_fls_dependencies() {
  local fls="$1"
  local fls_pwd="${PACKAGE_DOC_DIR}"
  local line input_path abs archive_path

  [[ -f "${fls}" && ! -L "${fls}" ]] || package_fail "recorder file not found: ${fls#"${REPO_ROOT}/"}"
  while IFS= read -r line || [[ -n "${line}" ]]; do
    case "${line}" in
      "PWD "*)
        fls_pwd="${line#PWD }"
        ;;
      "INPUT "*)
        input_path="${line#INPUT }"
        [[ -n "${input_path}" ]] || continue
        if [[ "${input_path}" == /* ]]; then
          abs="${input_path}"
        else
          abs="${fls_pwd}/${input_path}"
        fi
        abs="$(realpath -m -- "${abs}")"
        case "${abs}" in
          "${PACKAGE_OUT_DIR}/"*)
            continue
            ;;
          "${REPO_ROOT}/build/"*)
            package_fail "dependency outside the document build folder: ${input_path}"
            ;;
          "${REPO_ROOT}/"*)
            ;;
          *)
            if package_is_system_path "${abs}"; then
              continue
            fi
            package_fail "dependency outside the repository: ${input_path}"
            ;;
        esac
        if package_skip_arxiv_file "${abs}"; then
          continue
        fi
        package_map_dependency "${abs}"
        archive_path="${PACKAGE_MAPPED_PATH}"
        package_add_file "${abs}" "${archive_path}"
        ;;
    esac
  done < "${fls}"
}

package_profile_none() {
  local src rel count=0

  while IFS= read -r -d '' src; do
    rel="${src#"${PACKAGE_DOC_DIR}/"}"
    [[ "${rel}" != "${src}" ]] || package_fail "cannot relativize source path"
    if package_skip_doc_file "${rel}"; then
      continue
    fi
    if [[ "${rel}" == "${PACKAGE_PDF_REL}" ]]; then
      continue
    fi
    package_add_file "${src}" "${rel}"
    (( count += 1 ))
  done < <(find "${PACKAGE_DOC_DIR}" -type f -print0 | LC_ALL=C sort -z)

  package_collect_fls_dependencies "${PACKAGE_FLS}"

  [[ -f "${PACKAGE_PDF_SRC}" && ! -L "${PACKAGE_PDF_SRC}" ]] || package_fail "built PDF not found: ${PACKAGE_PDF_REL}"
  package_add_file "${PACKAGE_PDF_SRC}" "${PACKAGE_PDF_REL}"

  report_line "PASS" "built PDF ${PACKAGE_PDF_REL}"
  report_line "PASS" "included ${count} document files and recorded dependencies"
}

package_write_zip() {
  local tmp_zip
  local name entry entries=()
  tmp_zip="${stage}/$(basename "${PACKAGE_ZIP}")"

  if (( ${#PACKAGE_ARCHIVE_PATHS[@]} == 0 )); then
    package_fail "package has no files"
  fi

  find "${PACKAGE_ROOT}" -exec env TZ=UTC touch -t 200001010000 {} +
  mapfile -d '' entries < <(find "${PACKAGE_ROOT}" -type f -printf '%P\0' | LC_ALL=C sort -z)

  for name in "${entries[@]}"; do
    package_validate_path "${name}"
  done

  if ! python3 - "${tmp_zip}" "${PACKAGE_ROOT}" "${entries[@]}" <<'PY'
import sys
import zipfile

archive, root = sys.argv[1], sys.argv[2]
names = sys.argv[3:]
fixed_time = (2000, 1, 1, 0, 0, 0)
with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    for name in names:
        info = zipfile.ZipInfo(filename=name, date_time=fixed_time)
        info.compress_type = zipfile.ZIP_DEFLATED
        info.create_system = 3
        info.external_attr = 0o100644 << 16
        with open(f"{root}/{name}", "rb") as src, zf.open(info, "w") as dst:
            while chunk := src.read(131072):
                dst.write(chunk)
PY
  then
    package_fail "failed to create archive"
  fi

  if ! unzip -tq "${tmp_zip}" >/dev/null; then
    package_fail "archive integrity check failed"
  fi

  while IFS= read -r entry; do
    package_validate_path "${entry}"
  done < <(unzip -Z1 "${tmp_zip}")

  mv -f -- "${tmp_zip}" "${PACKAGE_ZIP}"
  report_line "PASS" "archive metadata normalized"
}

log "packaging ${PACKAGE_DOC_REL_DIR} with profile ${profile}"

if [[ -n "$(find "${PACKAGE_DOC_DIR}" -type l -print -quit)" ]]; then
  package_fail "document contains symbolic links"
fi

case "${PACKAGE_OUT_DIR}" in
  "${REPO_ROOT}/build/"*) ;;
  *) die "refusing to clean unexpected build path: ${PACKAGE_OUT_DIR}" ;;
esac
rm -rf -- "${PACKAGE_OUT_DIR}"
if ! bash "${SCRIPT_DIR}/build.sh" --doc "${PACKAGE_DOC_REL_DIR}" >&2; then
  package_fail "build failed"
fi

case "${profile}" in
  none)
    package_profile_none
    ;;
  arxiv)
    # shellcheck source=scripts/profiles/arxiv.sh
    source "${SCRIPT_DIR}/profiles/arxiv.sh"
    package_profile_arxiv
    ;;
esac

package_write_zip

report_line "PASS" "package written"
printf '%s\n' "${PACKAGE_ZIP}"
