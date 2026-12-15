#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"

REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"
failures=()

while IFS= read -r -d '' conf; do
  rel_dir="${conf#"${REPO_ROOT}/"}"
  rel_dir="${rel_dir%/document.conf}"
  log "building ${rel_dir}"
  if ! bash "${SCRIPT_DIR}/build.sh" --doc "${rel_dir}"; then
    failures+=("${rel_dir}")
  fi
done < <(find "${REPO_ROOT}/examples" -name document.conf -print0 | sort -z)

if (( ${#failures[@]} > 0 )); then
  die "failed examples: ${failures[*]}"
fi
log "all example templates built"
