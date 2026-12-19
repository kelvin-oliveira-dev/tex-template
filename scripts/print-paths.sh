#!/usr/bin/env bash
# Usage: print-paths.sh [--main FILE] [--engine ENGINE] [--profile PROFILE] [--max-pages NUMBER]
#
# Prints the effective main file, engine, profile, PDF path, and ZIP path as
# key=value lines. Release workflows use this output to upload derived paths
# instead of hardcoded names. Paths are repository relative.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"
source "${SCRIPT_DIR}/lib/manifest.sh"
source "${SCRIPT_DIR}/lib/paths.sh"

REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"

cli_main=""
cli_engine=""
cli_profile=""
cli_max_pages=""

while (( $# > 0 )); do
  case "$1" in
    --main)
      (( $# >= 2 )) || die "--main requires a value"
      cli_main="$2"
      shift 2
      ;;
    --engine)
      (( $# >= 2 )) || die "--engine requires a value"
      cli_engine="$2"
      shift 2
      ;;
    --profile)
      (( $# >= 2 )) || die "--profile requires a value"
      cli_profile="$2"
      shift 2
      ;;
    --max-pages)
      (( $# >= 2 )) || die "--max-pages requires a value"
      cli_max_pages="$2"
      shift 2
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

manifest_load "${REPO_ROOT}/src/document.conf"
paths_resolve "${cli_main}" "${cli_engine}" "${cli_profile}" "${cli_max_pages}"

printf 'main=%s\n' "${PATHS_MAIN}"
printf 'engine=%s\n' "${PATHS_ENGINE}"
printf 'profile=%s\n' "${PATHS_PROFILE}"
printf 'pdf=%s\n' "${PATHS_PDF}"
printf 'zip=%s\n' "${PATHS_ZIP}"
