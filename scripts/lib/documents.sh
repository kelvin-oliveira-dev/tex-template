#!/usr/bin/env bash

# Callers read these resolver results after sourcing this library.
# shellcheck disable=SC2034

if [[ -z "${REPO_ROOT:-}" ]]; then
  REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
fi

SLUG_REGEX='^[a-z0-9][a-z0-9-]{0,62}$'

is_within_repo() {
  local target
  target="$(realpath -m -- "$1")"
  [[ "${target}" == "${REPO_ROOT}" || "${target}" == "${REPO_ROOT}/"* ]]
}

require_within_repo() {
  local target="$1"
  local label="$2"
  is_within_repo "${target}" || die "${label} resolves outside the repository: ${target}"
}

list_document_slugs() {
  local had_nullglob=0
  local entry slug
  DOCUMENTS_AVAILABLE=()
  shopt -q nullglob && had_nullglob=1
  shopt -s nullglob
  for entry in "${REPO_ROOT}/documents"/*; do
    [[ -d "${entry}" ]] || continue
    slug="$(basename "${entry}")"
    [[ "${slug}" =~ ${SLUG_REGEX} ]] || die "invalid document folder name: ${slug}"
    DOCUMENTS_AVAILABLE+=("${slug}")
  done
  (( had_nullglob )) || shopt -u nullglob
}

resolve_document() {
  local requested="${1:-}"
  local name path rel_dir slug

  DOC_NAME=""
  DOC_SLUG=""
  DOC_DIR=""
  DOC_REL_DIR=""
  DOC_MANIFEST_PATH=""
  DOC_MANIFEST_MAIN=""
  DOC_MANIFEST_ENGINE=""
  DOC_MANIFEST_MAX_PAGES=""
  DOC_MANIFEST_PROFILE=""

  if [[ -z "${requested}" ]]; then
    list_document_slugs
    if (( ${#DOCUMENTS_AVAILABLE[@]} == 0 )); then
      die "no document found in documents/; create one with make new DOC=<slug> FROM=<template>"
    fi
    if (( ${#DOCUMENTS_AVAILABLE[@]} > 1 )); then
      die "more than one document found; pass DOC=<slug> (available: ${DOCUMENTS_AVAILABLE[*]})"
    fi
    requested="${DOCUMENTS_AVAILABLE[0]}"
  fi

  if [[ "${requested}" =~ ${SLUG_REGEX} ]]; then
    name="${requested}"
    rel_dir="documents/${name}"
    path="${REPO_ROOT}/${rel_dir}"
    slug="${name}"
    [[ -d "${path}" ]] || die "document not found: ${name} (expected ${rel_dir})"
  elif [[ "${requested}" =~ ^documents/([a-z0-9][a-z0-9-]{0,62})$ ]]; then
    name="${BASH_REMATCH[1]}"
    rel_dir="documents/${name}"
    path="${REPO_ROOT}/${rel_dir}"
    slug="${name}"
    [[ -d "${path}" ]] || die "document not found: ${name} (expected ${rel_dir})"
  elif [[ "${requested}" == examples/* \
    && "${requested}" =~ ^examples/[A-Za-z0-9_][A-Za-z0-9_./-]*$ \
    && "${requested}" != *..* ]]; then
    rel_dir="${requested%/}"
    path="${REPO_ROOT}/${rel_dir}"
    slug="${rel_dir//\//-}"
    [[ -d "${path}" ]] || die "example document not found: ${requested}"
  else
    die "invalid DOC value: ${requested}"
  fi

  require_within_repo "${path}" "document folder"

  DOC_NAME="${requested}"
  DOC_SLUG="${slug}"
  DOC_REL_DIR="${rel_dir}"
  DOC_DIR="${path}"
  DOC_MANIFEST_PATH="${DOC_DIR}/document.conf"
  DOC_OUT_DIR="${REPO_ROOT}/build/${DOC_SLUG}"

  require_within_repo "${DOC_MANIFEST_PATH}" "document manifest"
  manifest_load "${DOC_MANIFEST_PATH}"
  DOC_MANIFEST_MAIN="${MF_MAIN}"
  DOC_MANIFEST_ENGINE="${MF_ENGINE}"
  DOC_MANIFEST_MAX_PAGES="${MF_MAX_PAGES}"
  DOC_MANIFEST_PROFILE="${MF_PROFILE}"
}

set_document_environment() {
  export TEXINPUTS="${REPO_ROOT}/shared/tex//:"
  export BIBINPUTS="${REPO_ROOT}/shared/bib//:"
}
