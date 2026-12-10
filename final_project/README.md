# The Cost of Being Defensive
**Marcus Maraia · STAT 5200, Applied Econometrics I · Fall 2026**

## Research question
Does volatility management improve recent U.S. equity-factor risk-adjusted performance after exposure limits and trading costs? The final project builds on the restricted historical replication and extends the proposal's fixed 1963–2018 calibration / 2019–2025 evaluation. It adds a pre-calibrated static exposure, a realized-risk-matched diagnostic, return-gap accounting, high-volatility regime attribution, lagged-variance and return regressions, complete spanning-regression estimates with HC0/HAC inference, risk-aversion break-even diagnostics, and a complete sensitivity grid. These additional analyses are exploratory.

## Read and reproduce
- `paper/main.pdf`: compiled final report; `paper/main.tex` and `paper/tables/`: editable LaTeX, generated tables, and BibTeX bibliography (`paper/references.bib`).
- `baseline/`: separate, preserved source-repository snapshot, including raw ZIPs, base R code, original documentation, results and presentation. Rebuilt from the raw archives and all internal checks passed.
- `code/extension.R`: independently computes the fixed recent strategy and additional diagnostics; asserts agreement with the R primary exposures and returns.
- `code/diagnostics.R`: reconstructs full spanning regression coefficients and HC0/HAC inference; computes signal regressions and CER break-even thresholds.
- `code/tables.R`: creates LaTeX table fragments from computed CSVs.
- `code/figures.R`: generates four journal-style vector PDF charts in the original Beamer green palette.
- `results/`: full numerical output, including the 72-row sensitivity grid.
- `figures/`: vector PDF figures.

Requirements: R (tested 4.4.2; base R only, no contributed packages) and pdfLaTeX plus BibTeX with standard packages geometry, fontenc, lmodern (Latin Modern), amsmath, amssymb, booktabs, graphicx, xcolor, float, natbib, hyperref, and TikZ/PGF (for the timing diagram). Reproduction requires no Python or internet connection after the listed TeX packages are installed. A minimal TeX Live distribution may require its package manager to install Latin Modern, PGF/TikZ, and their dependencies before compiling (for example, `tlmgr install lm pgf` on a compatible TeX Live installation).

```bash
bash run_all.sh
```

To rebuild only the paper after editing citations: from `paper/`, run `pdflatex main`, `bibtex main`, then `pdflatex main` twice.

The paper's prose describes the frozen data snapshot, while generated tables and figures recalculate. For a different dataset, do not assume the prose remains valid. The original R workflow may also be run separately from `baseline/` with `Rscript scripts/run_all.R`. The baseline and final R bootstrap routines have distinct documented random seeds; both are reproducible. The final paper reports the final R inference stream.

## Data provenance and audit
- Existing remote: https://github.com/marcusmaraia/volatility-management-replication
- Cloned read-only on 2026-12-06 (Eastern time), commit `0fb0da7eb241d9b09523d263b1bab59f964f910e`. No remote changes or commits made. The baseline code and source archives derive from that commit.
- Provider: Kenneth R. French Data Library: https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/data_library.html
- Estimated data vintage: archive headers identify 202609 CRSP. Monthly and daily ZIP SHA-256 values are documented in `baseline/data/raw/README.md`. The original download timestamp is not independently known; do not refresh from a moving URL to reproduce this study.
- Baseline verification: `baseline/reports/validation.txt`; exact historical and extension inference in `baseline/results/inference/`. See `AUDIT.md` for discrepancies between the annotated slide deck and the older verbatim script.
- Respect the data provider's terms when redistributing. The included archives were already present in the existing replication repository.
- Dates are encoded YYYYMM; raw and path returns are decimals. Reported annual percentages are arithmetic means/volatility/CER multiplied by 100, and are not annualized geometric return. Sharpe is annualized; drawdown is signed percent of an excess-return wealth index.
- The 2026 vintage can revise pre-2019 values, and the proposal was written after the evaluation period. This is a historical holdout, not a live or pre-registered trial.

## Output dictionary
| CSV | Definition |
|---|---|
| performance | Seven variants per factor: unit unmanaged, uncapped gross, capped gross, capped net, pre-2019 static net, realized matched static gross, unit with entry cost |
| calibration | Fixed c; training count; ex-ante static exposure and realized oracle multiplier; training lag-variance quartile; evaluation mean exposure, cap-hit count, turnover, annual cost |
| paths | One factor-month row, raw and managed returns, both exposures, turnover, static paths, lagged variance |
| decomposition | Exact annual mean gap in percentage points: average exposure effect, timing covariance, costs, and total |
| regimes | Counts, average exposure, conditional raw monthly % mean, and gross annualized contribution (common full sample denominator) |
| inference | Factor/benchmark/block length, SR/CER gaps and percentile intervals, centered paired-bootstrap p-values, raw and Holm SR p-values, HAC mean gap and CI |
| descriptive | Calibration and evaluation monthly mean, SD, minimum and maximum for MKT, SMB, HML, RF |
| spanning_full | Complete historical OLS alpha, beta, HC0 standard errors, alpha confidence interval, adjusted R-squared, and HAC alpha robustness check |
| signal_regressions | Factor-period OLS log variance and subsequent return regressions on lagged log variance; HAC SEs, p-values, confidence intervals, intercepts and R-squared |
| risk_aversion | Realized CER gaps at four risk-aversion values, dominance classification, and break-even gamma versus unit and both static benchmarks |
| sensitivity | All factorial configurations: power 0.5/1, cap 1/2/3, cost 0/10/25/50 bp; metrics and mean exposure/turnover |

## How to add to the existing GitHub project
The provided folder is self-contained and meant to be added as a new directory (for example `final_project/`) in the existing repository; do not replace the original files. Extract the ZIP, place the `final_project` directory inside a checkout, review it, and commit/push it yourself. The link in the report points to the existing repository. As of the December 7, 2026 remote check, the final-project directory was not yet hosted there. The assignment requires that both the original replication and the final project be present in GitHub; upload the directory and check that the repository link opens its files before submission. Review the paper in light of the course's individual-work expectations before submission.
