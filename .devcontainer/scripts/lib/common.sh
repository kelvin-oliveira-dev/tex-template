#!/usr/bin/env bash
# Shared helpers for the build and setup scripts. Source this file, never run it.
#
# Sourcing it turns on strict mode for the calling script:
#   errexit, nounset and pipefail catch silent failures.
#   The ERR trap reports the line that failed.
#   IFS without a space avoids accidental word splitting.
#   umask 022 keeps installed files readable and not group writable.

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  printf 'common.sh must be sourced, not executed.\n' >&2
  exit 2
fi

set -Eeuo pipefail
IFS=$'\n\t'
umask 022

log() {
  printf '[%s] %s\n' "$(basename "$0")" "$*" >&2
}

die() {
  log "ERROR: $*"
  exit 1
}

trap 'die "command failed at line ${LINENO}"' ERR

# Stops unless the current user is root. Build steps that install software need it.
require_root() {
  [[ "${EUID}" -eq 0 ]] || die "this script must run as root"
}

# Stops unless every named variable is set and not empty.
# Usage: require_env NAME [NAME ...]
require_env() {
  local name
  for name in "$@"; do
    [[ -n "${!name:-}" ]] || die "required variable is not set: ${name}"
  done
}

# Stops unless the named variable matches an extended regular expression.
# The value is never printed, because it may come from outside the repository.
# Usage: require_match NAME REGEX
require_match() {
  local name="$1"
  local pattern="$2"
  [[ "${!name}" =~ ${pattern} ]] || die "variable has an invalid format: ${name}"
}
