#!/usr/bin/env bash
# Creates the unprivileged account and the writable cache folder.
#
# Matching the host user and group IDs prevents root-owned files in bind mounts.
#
# Required variables:
#   USER_NAME  Account name, lowercase letters, digits, underscore and hyphen.
#   USER_UID   Numeric user ID. Zero is rejected.
#   USER_GID   Numeric group ID. Zero is rejected.
#   TEXMFVAR   LuaTeX cache folder, which must be under the account home.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

require_root
require_env USER_NAME USER_UID USER_GID TEXMFVAR
require_match USER_NAME '^[a-z_][a-z0-9_-]{0,31}$'
require_match USER_UID '^[1-9][0-9]{0,8}$'
require_match USER_GID '^[1-9][0-9]{0,8}$'
require_match TEXMFVAR '^/home/[a-z_][a-z0-9_-]*/\.cache/texlive$'

# If the base image already uses this UID for another account, remove that account.
if existing="$(getent passwd "${USER_UID}")"; then
  existing_name="${existing%%:*}"
  log "removing existing account that uses the requested UID: ${existing_name}"
  userdel --remove "${existing_name}" || log "warning: could not fully remove ${existing_name}"
fi

# Reuse the group when the GID exists, otherwise create it.
if ! getent group "${USER_GID}" > /dev/null; then
  groupadd --gid "${USER_GID}" "${USER_NAME}"
fi

useradd --uid "${USER_UID}" --gid "${USER_GID}" --create-home --shell /bin/bash "${USER_NAME}"

# The cache folder must exist and belong to the account. A named volume mounted
# here later inherits this ownership on first use.
install -d -o "${USER_UID}" -g "${USER_GID}" -m 0755 "$(dirname "${TEXMFVAR}")" "${TEXMFVAR}"

# The workspace is a bind mount owned by the host user. Tell Git to trust it.
git config --system --replace-all safe.directory /workspace

log "account ${USER_NAME} created with UID ${USER_UID} and GID ${USER_GID}"
