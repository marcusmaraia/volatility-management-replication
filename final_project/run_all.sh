#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
(cd baseline && Rscript scripts/run_all.R)
Rscript code/extension.R
Rscript code/diagnostics.R
Rscript code/tables.R
Rscript code/figures.R
(cd paper && pdflatex -interaction=nonstopmode -halt-on-error main.tex && bibtex main && pdflatex -interaction=nonstopmode -halt-on-error main.tex && pdflatex -interaction=nonstopmode -halt-on-error main.tex)
