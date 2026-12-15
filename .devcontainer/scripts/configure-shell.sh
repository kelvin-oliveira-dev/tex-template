#!/usr/bin/env bash
# Installs the interactive shell defaults for the unprivileged account.
#
# The defaults live in shell/interactive.sh. This script copies that file to a
# shared folder and adds one guarded line to the account bashrc. It also creates
# the folder that holds the command history, so a named volume mounted there
# inherits the right owner.
#
# Required variables: USER_NAME, USER_UID, USER_GID. Run it after setup-user.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

require_root
require_env USER_NAME USER_UID USER_GID
require_match USER_NAME '^[a-z_][a-z0-9_-]{0,31}$'
require_match USER_UID '^[1-9][0-9]{0,8}$'
require_match USER_GID '^[1-9][0-9]{0,8}$'

readonly SHARE_DIR="/usr/local/share/tex-template"
readonly HISTORY_DIR="/commandhistory"
readonly BASHRC="/home/${USER_NAME}/.bashrc"
readonly MARKER="# tex-template interactive defaults"

install -d -m 0755 "${SHARE_DIR}"
install -m 0644 "${SCRIPT_DIR}/shell/interactive.sh" "${SHARE_DIR}/interactive.sh"

install -d -o "${USER_UID}" -g "${USER_GID}" -m 0700 "${HISTORY_DIR}"

# Add the source line once. Rebuilding on top of an old layer stays idempotent.
if [[ ! -f "${BASHRC}" ]]; then
  install -m 0644 -o "${USER_UID}" -g "${USER_GID}" /dev/null "${BASHRC}"
fi
if ! grep -qF "${MARKER}" "${BASHRC}"; then
  {
    printf '\n%s\n' "${MARKER}"
    printf '%s\n' '[ -r /usr/local/share/tex-template/interactive.sh ] && . /usr/local/share/tex-template/interactive.sh'
  } >> "${BASHRC}"
fi

log "shell defaults installed for ${USER_NAME}"
