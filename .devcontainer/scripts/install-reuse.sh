#!/usr/bin/env bash
# Installs the REUSE tool in its own pipx environment.
#
# The tool runs from an isolated virtual environment, so it never touches the
# system Python. The same command, reuse lint, works locally and in CI.
#
# Required variables:
#   REUSE_VERSION  Release number, for example 6.3.0. An exact pin is mandatory.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

require_root
require_env REUSE_VERSION
require_match REUSE_VERSION '^[0-9]+\.[0-9]+\.[0-9]+$'

export PIPX_HOME="/opt/pipx"
export PIPX_BIN_DIR="/usr/local/bin"
export PIP_NO_CACHE_DIR=1
export PIP_DISABLE_PIP_VERSION_CHECK=1

# The charset-normalizer extra provides the encoding detector that reuse needs
# at import time. Without it, reuse aborts because no supported module is found.
log "installing reuse ${REUSE_VERSION}"
pipx install "reuse[charset-normalizer]==${REUSE_VERSION}"

# The unprivileged user needs to read the environment, not change it.
chmod -R a+rX "${PIPX_HOME}"

reuse --version
