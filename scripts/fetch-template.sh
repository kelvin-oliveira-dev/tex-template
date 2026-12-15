#!/usr/bin/env bash
# Usage: fetch-template.sh [--force] sbc-legacy

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../.devcontainer/scripts/lib/common.sh"

REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"
readonly SBC_LEGACY_URL="https://sbc.org.br/wp-content/uploads/2024/07/modelosparapublicaodeartigos.zip"
readonly SBC_LEGACY_SHA256="2c4524a43fa1a6cc20b2f444448bb74ba42a3d33d56e9c8a4aba4654fdc6731a"
readonly DEST="${REPO_ROOT}/examples/sbc/legacy"

force=0
template=""

usage() {
  printf '%s\n' 'Usage: fetch-template.sh [--force] sbc-legacy'
}

while (( $# > 0 )); do
  case "$1" in
    --force)
      force=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*)
      die "unknown option: $1"
      ;;
    *)
      [[ -z "${template}" ]] || die "only one template may be fetched at a time"
      template="$1"
      shift
      ;;
  esac
done

[[ -n "${template}" ]] || die "missing template name; available: sbc-legacy"
[[ "${template}" == "sbc-legacy" ]] || die "unknown template: ${template} (available: sbc-legacy)"

if [[ -e "${DEST}" || -L "${DEST}" ]] && (( force == 0 )); then
  die "destination already exists: examples/sbc/legacy; pass --force to replace it"
fi

for tool in curl sha256sum unzip; do
  command -v "${tool}" >/dev/null 2>&1 || die "required command not found: ${tool}"
done

mkdir -p "${REPO_ROOT}/build"
stage="$(mktemp -d "${REPO_ROOT}/build/fetch-template.XXXXXX")"
cleanup() {
  if [[ -n "${stage:-}" && "${stage}" == "${REPO_ROOT}/build/fetch-template."* ]]; then
    rm -rf -- "${stage}"
  fi
}
trap cleanup EXIT

archive="${stage}/sbc-legacy.zip"
extracted="${stage}/extracted"
template_dir="${stage}/template"
mkdir -p "${extracted}" "${template_dir}"

log "downloading ${SBC_LEGACY_URL}"
curl --fail --location --silent --show-error --proto '=https' --tlsv1.2 --output "${archive}" "${SBC_LEGACY_URL}"

if ! printf '%s  %s\n' "${SBC_LEGACY_SHA256}" "${archive}" | sha256sum --check --status -; then
  die "checksum mismatch for downloaded sbc-legacy package"
fi

readonly ZIP_PREFIX="modelosparapublicaodeartigos/Template_SBC/template-latex"
readonly TEMPLATE_FILES=(
  caption2.sty
  fig1.jpg
  fig2.jpg
  sbc-template.bib
  sbc-template.sty
  sbc-template.tex
  sbc.bst
  table.jpg
)
zip_members=()
for file in "${TEMPLATE_FILES[@]}"; do
  zip_members+=("${ZIP_PREFIX}/${file}")
done

unzip -q "${archive}" "${zip_members[@]}" -d "${extracted}"

source_dir="${extracted}/${ZIP_PREFIX}"
for file in "${TEMPLATE_FILES[@]}"; do
  src="${source_dir}/${file}"
  [[ -f "${src}" && ! -L "${src}" ]] || die "expected file missing from archive: ${file}"
  cp -- "${src}" "${template_dir}/${file}"
done

cat > "${template_dir}/main.tex" <<'LATEX'
\documentclass[12pt]{article}

\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\usepackage{sbc-template}
\usepackage{graphicx,url}
\usepackage[brazil]{babel}

\sloppy

\title{Modelo de artigo para conferências da SBC}

\author{Autor Um\inst{1} e Autor Dois\inst{2}}

\address{Instituto de Computação -- Universidade Exemplo\\
  Cidade, País
\nextinstitute
  Departamento de Sistemas -- Universidade Exemplo\\
  Cidade, País
}

\begin{document}

\maketitle

\begin{abstract}
This short example presents the legacy SBC conference style. Replace this text and the metadata with the content of your paper.
\end{abstract}

\begin{resumo}
Este exemplo curto apresenta o estilo legado de conferências da SBC. Substitua este texto e os metadados pelo conteúdo do seu artigo.
\end{resumo}

\section{Introdução}

Use o arquivo \texttt{main.tex} como ponto de entrada e mantenha os arquivos do modelo original sem alterações. As referências podem ser escritas em português com acentuação e citações como \cite{knuth:84}.

\section{Conclusão}

Antes de enviar o artigo, confira o limite de páginas e as regras vigentes no site oficial do evento.

\bibliographystyle{sbc}
\bibliography{sbc-template}

\end{document}
LATEX

printf 'MAIN=main.tex\nENGINE=pdflatex\n' > "${template_dir}/document.conf"

mkdir -p "${DEST%/*}"
if [[ -e "${DEST}" || -L "${DEST}" ]]; then
  mv -- "${DEST}" "${stage}/previous"
fi
mv -- "${template_dir}" "${DEST}"

log "fetched sbc-legacy into examples/sbc/legacy"
