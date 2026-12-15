#!/usr/bin/env bash
# Runs once inside the container, after the dev container is created.
#
# It confirms that the toolchain works and downloads the Vale style packages
# when the repository has a Vale configuration.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

# Work from the repository root so relative paths in the configuration resolve.
cd "${SCRIPT_DIR}/../.." || die "cannot enter the repository root"

bash "${SCRIPT_DIR}/verify-tools.sh"

if [[ -f .vale.ini ]]; then
  # A failed download, for example without network access, must not block the
  # container. The linter still works with the styles that are already present.
  vale sync || log "warning: vale sync failed, continuing without new styles"
else
  log "no .vale.ini found, skipping vale sync"
fi
