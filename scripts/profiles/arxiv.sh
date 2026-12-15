#!/usr/bin/env bash
# Sourced by scripts/package.sh for the arxiv profile.

package_profile_arxiv() {
  local main_src="${PACKAGE_DOC_DIR}/${PACKAGE_MAIN_FILE}"

  package_add_file "${main_src}" "${PACKAGE_MAIN_FILE}"
  package_collect_fls_dependencies "${PACKAGE_FLS}"

  if [[ -f "${PACKAGE_BBL_SRC}" && ! -L "${PACKAGE_BBL_SRC}" ]]; then
    package_add_file "${PACKAGE_BBL_SRC}" "${PACKAGE_BBL_REL}"
    report_line "PASS" "included generated bibliography ${PACKAGE_BBL_REL}"
  else
    report_line "WARN" "no generated .bbl found; add one if the paper uses BibTeX"
  fi

  report_line "PASS" "dependencies collected from recorder output"
  report_line "PASS" "included ${#PACKAGE_ARCHIVE_PATHS[@]} source files"
}
