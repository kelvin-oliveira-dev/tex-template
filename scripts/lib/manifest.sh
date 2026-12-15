#!/usr/bin/env bash

MF_MAIN=""
MF_ENGINE=""
MF_MAX_PAGES=""
MF_PROFILE=""

validate_main_value() {
  local value="$1"
  local where="${2:-}"
  local suffix=""
  [[ -n "${where}" ]] && suffix=" at ${where}"
  [[ "${value}" =~ ^[A-Za-z0-9_][A-Za-z0-9_./-]*\.tex$ ]] || die "invalid MAIN value${suffix}"
  [[ "${value}" != *..* ]] || die "MAIN must not contain parent references${suffix}"
}

validate_engine_value() {
  local value="$1"
  local where="${2:-}"
  local suffix=""
  [[ -n "${where}" ]] && suffix=" at ${where}"
  case "${value}" in
    lualatex | pdflatex) ;;
    *) die "invalid ENGINE value${suffix}: use lualatex or pdflatex" ;;
  esac
}

validate_max_pages_value() {
  local value="$1"
  local where="${2:-}"
  local suffix=""
  [[ -n "${where}" ]] && suffix=" at ${where}"
  [[ "${value}" =~ ^[0-9]{1,5}$ ]] || die "invalid MAX_PAGES value${suffix}: use digits"
}

validate_profile_value() {
  local value="$1"
  local where="${2:-}"
  local suffix=""
  [[ -n "${where}" ]] && suffix=" at ${where}"
  case "${value}" in
    none | arxiv) ;;
    *) die "invalid PROFILE value${suffix}: use none or arxiv" ;;
  esac
}

manifest_load() {
  local file="$1"
  local line key value
  local line_no=0
  MF_MAIN=""
  MF_ENGINE=""
  MF_MAX_PAGES=""
  MF_PROFILE=""

  if [[ ! -e "${file}" ]]; then
    return 0
  fi
  [[ -f "${file}" ]] || die "manifest is not a regular file: ${file}"

  while IFS= read -r line || [[ -n "${line}" ]]; do
    (( line_no += 1 ))
    (( ${#line} <= 4096 )) || die "${file}:${line_no}: line is too long"
    [[ -z "${line}" || "${line}" == \#* ]] && continue

    if [[ ! "${line}" =~ ^[A-Z_]+=[A-Za-z0-9_./-]*$ ]]; then
      die "${file}:${line_no}: invalid manifest line"
    fi

    key="${line%%=*}"
    value="${line#*=}"
    case "${key}" in
      MAIN)
        [[ -z "${MF_MAIN}" ]] || die "${file}:${line_no}: duplicate key MAIN"
        validate_main_value "${value}" "${file}:${line_no}"
        MF_MAIN="${value}"
        ;;
      ENGINE)
        [[ -z "${MF_ENGINE}" ]] || die "${file}:${line_no}: duplicate key ENGINE"
        validate_engine_value "${value}" "${file}:${line_no}"
        MF_ENGINE="${value}"
        ;;
      MAX_PAGES)
        [[ -z "${MF_MAX_PAGES}" ]] || die "${file}:${line_no}: duplicate key MAX_PAGES"
        validate_max_pages_value "${value}" "${file}:${line_no}"
        MF_MAX_PAGES="${value}"
        ;;
      PROFILE)
        [[ -z "${MF_PROFILE}" ]] || die "${file}:${line_no}: duplicate key PROFILE"
        validate_profile_value "${value}" "${file}:${line_no}"
        MF_PROFILE="${value}"
        ;;
      *)
        die "${file}:${line_no}: unknown key ${key}"
        ;;
    esac
  done < "${file}"
}
