#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"
source "${SCRIPT_DIR}/lib/manifest.sh"
source "${SCRIPT_DIR}/lib/documents.sh"

print_row() {
  local kind="$1"
  local rel_dir="$2"
  local main engine max_pages profile
  manifest_load "${REPO_ROOT}/${rel_dir}/document.conf"
  main="${MF_MAIN:-main.tex}"
  engine="${MF_ENGINE:-lualatex}"
  max_pages="${MF_MAX_PAGES:-0}"
  profile="${MF_PROFILE:-none}"
  printf '%-10s %-28s %-9s %-8s %-8s %s\n' "${kind}" "${rel_dir}" "${engine}" "${profile}" "${max_pages}" "${main}"
}

printf '%-10s %-28s %-9s %-8s %-8s %s\n' "TYPE" "NAME" "ENGINE" "PROFILE" "PAGES" "MAIN"
list_document_slugs
if (( ${#DOCUMENTS_AVAILABLE[@]} > 0 )); then
  for slug in "${DOCUMENTS_AVAILABLE[@]}"; do
    print_row "document" "documents/${slug}"
  done
fi
while IFS= read -r -d '' conf; do
  rel_dir="${conf#"${REPO_ROOT}/"}"
  rel_dir="${rel_dir%/document.conf}"
  print_row "example" "${rel_dir}"
done < <(find "${REPO_ROOT}/examples" -name document.conf -print0 | sort -z)
