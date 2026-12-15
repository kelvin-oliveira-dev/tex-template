#!/usr/bin/env bash
# Runs on the host before the dev container is built.
#
# It records the host user and group IDs in the file named .env, which Compose
# reads. The override file then builds the image and runs the container with the
# same IDs, so files written to build/ belong to the host user.
#
# The script is portable on purpose. It uses only Bash and standard tools, so it
# works on Linux, macOS, WSL and Git Bash. It does not source the shared library,
# because the host may have an older Bash than the container.

set -Eeuo pipefail
umask 077

# Work from the repository root, wherever the script was started.
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

readonly ENV_FILE=".env"

host_uid="$(id -u)"
host_gid="$(id -g)"

# Never map root into the container. Keep the defaults from the Compose file.
if [[ "${host_uid}" -eq 0 ]]; then
  printf 'initialize.sh: running as root, keeping the default IDs.\n' >&2
  exit 0
fi

# Build the new file next to the old one, then replace it in one step.
tmp_file="$(mktemp ".env.XXXXXX")"
trap 'rm -f "${tmp_file}"' EXIT

# Keep every existing line except the two this script owns.
if [[ -f "${ENV_FILE}" ]]; then
  grep -v -e '^HOST_UID=' -e '^HOST_GID=' "${ENV_FILE}" > "${tmp_file}" || true
fi

{
  printf 'HOST_UID=%s\n' "${host_uid}"
  printf 'HOST_GID=%s\n' "${host_gid}"
} >> "${tmp_file}"

mv -f "${tmp_file}" "${ENV_FILE}"
chmod 600 "${ENV_FILE}"

printf 'initialize.sh: wrote HOST_UID and HOST_GID to %s\n' "${ENV_FILE}" >&2
