# syntax=docker/dockerfile:1.7

# tex-template: LaTeX toolchain image for the dev container and CI.
#
# Base image: official TeX Live, historic tag, scheme full. The historic tag
# freezes the package snapshot and the digest pins the exact image contents.
#
# The reference is written out in full, without build arguments, because
# Dependabot does not update images that come from ARG values. It reads this
# first FROM line and opens a pull request when the tag or digest changes. To
# refresh the digest by hand, run:
#   docker buildx imagetools inspect texlive/texlive:TL2025-historic
# Before moving to TL2026, check Docker Hub. Historic tags usually appear only
# after the next release freezes that year.
#
# All installation logic lives in the scripts folder. This file declares
# versions, wires the steps in order and sets the runtime user.

FROM texlive/texlive:TL2025-historic@sha256:3d914d7a71f700f1f77a6f4a4b357f05254218befd0e2c3fed14e872475f63c5

# Fail a build step when any command in a pipe fails.
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# UTF-8 output in the terminal and in tools that read the locale.
ENV LANG=C.UTF-8

# Tool versions and checksums are pinned on purpose. Dependabot cannot update
# these values, so bump each version and its checksum together by hand. The Vale
# checksum is per architecture, and the script refuses to install without it.
# Both values come from the checksums file of the release.
#   Vale releases: https://github.com/vale-cli/vale/releases
#   REUSE releases: https://git.fsfe.org/reuse/reuse-tool
ARG VALE_VERSION=3.31.0
ARG VALE_SHA256_AMD64=78a1eb4c3ba135e90867cad31d4c3833aa14fb996a1ac1c8c15b1bdadf95c407
ARG VALE_SHA256_ARM64=629043e627a97d05001d1a81bf5dde2b8aa338428d126b233c070273a4f61be0
ARG REUSE_VERSION=6.3.0

# Set by BuildKit from the target platform, either amd64 or arm64.
ARG TARGETARCH

# Account used at runtime. Pass the host IDs to avoid root-owned files in bind
# mounts. The Compose override file does this for local development.
ARG USER_NAME=tex
ARG USER_UID=1000
ARG USER_GID=1000

# The scripts folder is mounted only while each step runs, so it never becomes
# part of an image layer. Build arguments are visible to the scripts as
# environment variables, and each script validates what it reads.

RUN --mount=type=bind,source=scripts,target=/opt/scripts,readonly \
    bash /opt/scripts/install-system-packages.sh

RUN --mount=type=bind,source=scripts,target=/opt/scripts,readonly \
    bash /opt/scripts/install-vale.sh

RUN --mount=type=bind,source=scripts,target=/opt/scripts,readonly \
    bash /opt/scripts/install-reuse.sh

# LuaTeX stores its font cache here. The path is shared with the Compose volume
# in compose.override.yaml, so change both together.
ENV TEXMFVAR=/home/${USER_NAME}/.cache/texlive

# Tells the Makefile to run local scripts instead of calling Docker Compose.
ENV TEX_IN_CONTAINER=1

RUN --mount=type=bind,source=scripts,target=/opt/scripts,readonly \
    bash /opt/scripts/setup-user.sh

RUN --mount=type=bind,source=scripts,target=/opt/scripts,readonly \
    bash /opt/scripts/configure-shell.sh

WORKDIR /workspace
USER ${USER_NAME}

# Final check, run as the unprivileged user to catch permission problems.
RUN --mount=type=bind,source=scripts,target=/opt/scripts,readonly \
    bash /opt/scripts/verify-tools.sh

CMD ["bash"]