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

log "installing ${#PACKAGES[@]} packages"
apt-get update
apt-get install --yes --no-install-recommends "${PACKAGES[@]}"

# Remove package lists and caches to keep the layer small.
apt-get clean
rm -rf /var/lib/apt/lists/*
