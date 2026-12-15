#!/usr/bin/env bash
# Installs the Vale prose linter from the official GitHub release.
#
# Required variables:
#   VALE_VERSION       Release number, for example 3.31.0.
#   TARGETARCH         amd64 or arm64. BuildKit sets it automatically.
#   VALE_SHA256_AMD64  SHA-256 of the amd64 tarball. Needed when TARGETARCH is amd64.
#   VALE_SHA256_ARM64  SHA-256 of the arm64 tarball. Needed when TARGETARCH is arm64.
#
# The checksum is mandatory. The script refuses to install an unverified binary.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

require_root
require_env VALE_VERSION TARGETARCH
require_match VALE_VERSION '^[0-9]+\.[0-9]+\.[0-9]+$'

case "${TARGETARCH}" in
  amd64)
    asset_arch="64-bit"
    expected_sha="${VALE_SHA256_AMD64:-}"
    ;;
  arm64)
    asset_arch="arm64"
    expected_sha="${VALE_SHA256_ARM64:-}"
    ;;
  *)
    die "unsupported architecture: ${TARGETARCH}"
    ;;
esac

# Accept the checksum with or without a leading algorithm label.
expected_sha="${expected_sha#sha256:}"

[[ -n "${expected_sha}" ]] || die "no checksum set for ${TARGETARCH}, see the Vale release page"
require_match expected_sha '^[0-9a-f]{64}$'

readonly ASSET="vale_${VALE_VERSION}_Linux_${asset_arch}.tar.gz"
readonly URL="https://github.com/vale-cli/vale/releases/download/v${VALE_VERSION}/${ASSET}"

workdir="$(mktemp -d)"
trap 'rm -rf "${workdir}"' EXIT

log "downloading ${ASSET}"
curl --proto '=https' --tlsv1.2 --fail --silent --show-error --location \
  --retry 3 --output "${workdir}/${ASSET}" "${URL}"

log "verifying checksum"
(cd "${workdir}" && printf '%s  %s\n' "${expected_sha}" "${ASSET}" | sha256sum --check --strict -)

# Extract only the vale binary. The other archive members are ignored.
tar --extract --gzip --no-same-owner \
  --file "${workdir}/${ASSET}" --directory "${workdir}" vale

install --mode 0755 --owner root --group root "${workdir}/vale" /usr/local/bin/vale

vale --version
