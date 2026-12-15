#!/usr/bin/env bash
# Installs the operating system packages that the TeX Live image does not provide.
#
# latexmk, chktex, latexindent and latexpand already ship with TeX Live, so they
# are not listed here.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

require_root

readonly PACKAGES=(
  # Download and archive tools used by the other install scripts and by packaging.
  ca-certificates
  curl
  git
  make
  zip
  unzip

  # pdfinfo, used for page count checks.
  poppler-utils

  # Static analysis for the shell scripts, used by scripts/lint.sh.
  shellcheck

  # System fonts for LuaLaTeX through fontspec.
  fontconfig

  # Isolated Python environment for the REUSE tool.
  python3
  python3-venv
  pipx

  # Perl modules that latexindent needs. Already present in some images.
  libyaml-tiny-perl
  libfile-homedir-perl
  libunicode-linebreak-perl
  liblog-log4perl-perl
  liblog-dispatch-perl
)

export DEBIAN_FRONTEND=noninteractive

# The TeX Live image mixes a bookworm line into /etc/apt/sources.list, while
# the system itself is Debian testing (see sources.list.d). Two suites make
# apt pick incompatible versions (bookworm libssl3 against testing
# libssl3t64), which breaks later apt installs such as dev container
# features. Keep only the testing suite the base system already uses.
if [[ -f /etc/apt/sources.list ]]; then
  tmp_sources="$(mktemp)"
  grep -v 'bookworm' /etc/apt/sources.list > "${tmp_sources}" || true
  cat "${tmp_sources}" > /etc/apt/sources.list
  rm -f "${tmp_sources}"
fi

log "installing ${#PACKAGES[@]} packages"
apt-get update
apt-get install --yes --no-install-recommends "${PACKAGES[@]}"

# Remove package lists and caches to keep the layer small.
apt-get clean
rm -rf /var/lib/apt/lists/*
