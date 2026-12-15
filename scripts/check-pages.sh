#!/usr/bin/env bash
# Fails when a PDF has more pages than the limit.
#
# Usage: check-pages.sh PDF_FILE MAX_PAGES

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"

[[ $# -eq 2 ]] || die "usage: check-pages.sh PDF_FILE MAX_PAGES"

pdf="$1"
limit="$2"

# A leading dash would be read as an option by pdfinfo.
[[ "${pdf}" != -* ]] || die "the PDF path must not start with a dash"
require_match limit '^[0-9]{1,5}$'
[[ -f "${pdf}" ]] || die "PDF not found: ${pdf}"

pages="$(pdfinfo "${pdf}" | awk '/^Pages:/ {print $2}')"
require_match pages '^[0-9]+$'

log "pages: ${pages}, limit: ${limit}"
(( 10#${pages} <= 10#${limit} )) || die "page limit exceeded"
