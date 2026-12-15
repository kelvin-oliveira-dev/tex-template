#!/usr/bin/env bash
# Checks that every tool the template depends on is installed and runs.
#
# It runs at the end of the image build and again after the container is created,
# so a broken toolchain fails early and with a clear message.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

# Runs a command with a version flag and reports the first line of its output.
# Usage: check_version COMMAND [ARGUMENT ...]
check_version() {
  local output
  output="$("$@" 2>&1)" || die "command failed: $1"
  log "ok: $(head -n 1 <<< "${output}")"
}

# Confirms that a command is on the path. Some tools return a nonzero status
# for their version flag, so a presence check is the safer test for them.
# Usage: check_present COMMAND
check_present() {
  command -v "$1" > /dev/null || die "command not found: $1"
  log "ok: $1 found at $(command -v "$1")"
}

check_version latexmk --version
check_version lualatex --version
check_version pdflatex --version

check_version chktex --version
check_version latexindent --version
check_present latexpand
check_present pdfinfo
check_present make
check_present git
check_present zip

check_version vale --version
check_version reuse --version

log "all tools are available"
