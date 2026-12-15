#!/usr/bin/env bash
# Usage: new-document.sh --doc SLUG --from TEMPLATE

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"
source "${SCRIPT_DIR}/lib/manifest.sh"
source "${SCRIPT_DIR}/lib/documents.sh"

slug=""
from=""

while (( $# > 0 )); do
  case "$1" in
    --doc)
      (( $# >= 2 )) || die "--doc requires a value"
      slug="$2"
      shift 2
      ;;
    --from)
      (( $# >= 2 )) || die "--from requires a value"
      from="$2"
      shift 2
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

[[ "${slug}" =~ ${SLUG_REGEX} ]] || die "invalid DOC slug: use lowercase letters, digits, and hyphens"
[[ "${from}" =~ ^[a-z0-9][a-z0-9_./-]*$ && "${from}" != *..* && "${from}" != /* ]] || die "invalid FROM template name"

source_rel=""
if [[ -d "${REPO_ROOT}/examples/${from}" ]]; then
  source_rel="examples/${from}"
elif [[ -d "${REPO_ROOT}/examples/generic/${from}" ]]; then
  source_rel="examples/generic/${from}"
else
  die "template not found: ${from}"
fi

source_dir="${REPO_ROOT}/${source_rel}"
require_within_repo "${source_dir}" "template folder"
[[ ! -L "${source_dir}" ]] || die "template folder must not be a symbolic link"
if [[ -n "$(find "${source_dir}" -type l -print -quit)" ]]; then
  die "template folder contains a symbolic link: ${source_rel}"
fi

manifest_file="${source_dir}/document.conf"
[[ -f "${manifest_file}" ]] || die "template manifest not found: ${source_rel}/document.conf"
require_within_repo "${manifest_file}" "template manifest"
manifest_load "${manifest_file}"

dest="${REPO_ROOT}/documents/${slug}"
[[ ! -e "${dest}" ]] || die "document already exists: documents/${slug}"

mkdir -p "${REPO_ROOT}/build"
stage="$(mktemp -d "${REPO_ROOT}/build/new-document.XXXXXX")"
cleanup_stage() {
  if [[ -n "${stage:-}" && "${stage}" == "${REPO_ROOT}/build/new-document."* ]]; then
    rm -rf -- "${stage}"
  fi
}
trap cleanup_stage EXIT

cp -a -- "${source_dir}/." "${stage}/"

main_file="${MF_MAIN:-main.tex}"
engine="${MF_ENGINE:-lualatex}"
validate_main_value "${main_file}" "template manifest"
validate_engine_value "${engine}" "template manifest"
[[ -f "${stage}/${main_file}" ]] || die "template main file is missing: ${source_rel}/${main_file}"

{
  printf 'MAIN=%s\n' "${main_file}"
  printf 'ENGINE=%s\n' "${engine}"
  if [[ -n "${MF_MAX_PAGES}" ]]; then
    printf 'MAX_PAGES=%s\n' "${MF_MAX_PAGES}"
  fi
  if [[ -n "${MF_PROFILE}" && "${MF_PROFILE}" != "none" ]]; then
    printf 'PROFILE=%s\n' "${MF_PROFILE}"
  fi
} > "${stage}/document.conf"

mv -- "${stage}" "${dest}"
stage=""
trap - EXIT

log "created documents/${slug} from ${source_rel}"

# Warn when the copied template includes files listed in the provenance table.
licenses=()
while IFS= read -r line; do
  [[ "${line}" =~ ^\|[[:space:]]*\`([A-Za-z0-9_./-]+)\` ]] || continue
  path="${BASH_REMATCH[1]}"
  [[ "${path}" == "${source_rel}/"* ]] || continue
  IFS='|' read -r _ _ _ _ license_field _ <<< "${line}"
  license_field="${license_field//[[:space:]]/}"
  if [[ "${license_field}" =~ ^[A-Za-z0-9.+-]+$ ]]; then
    duplicate=0
    for existing in "${licenses[@]}"; do
      if [[ "${existing}" == "${license_field}" ]]; then
        duplicate=1
        break
      fi
    done
    (( duplicate )) || licenses+=("${license_field}")
  fi
done < "${REPO_ROOT}/examples/SOURCES.md"

if (( ${#licenses[@]} > 0 )); then
  log "warning: this template includes third-party files under ${licenses[*]}; keep the license notices. Modified LPPL files must be renamed."
fi
