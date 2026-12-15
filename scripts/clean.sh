#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"

ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd -P)"
[[ -n "${ROOT_DIR}" && "${ROOT_DIR}" != "/" ]] || die "refusing to clean an unsafe root path"
[[ -f "${ROOT_DIR}/scripts/clean.sh" ]] || die "cannot locate the repository root"

for name in build dist; do
  target="${ROOT_DIR}/${name}"
  [[ "${target}" == "${ROOT_DIR}/${name}" ]] || die "refusing to clean unexpected path: ${target}"
  rm -rf -- "${target}"
done
log "removed build and dist"
