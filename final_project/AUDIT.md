# Reconciliation and replication audit

The current repository was cloned at 0fb0da7eb241d9b09523d263b1bab59f964f910e and executed with base R. The raw route reconstructed the preserved 1,203-row processed snapshot and all baseline checks passed. The original repository remains unchanged. No original author code or original-vintage identity is claimed.

The submitted source documents were the proposal screenshot, requirements screenshots, annotated slide deck and verbatim script. They show two distinct historical inference methods and slightly different versions of the preliminary extension.

| Result | Verbatim PDF | Annotated slide deck | Rebuilt repository |
|---|---|---|---|
| Table 1 direct Sharpe p (MKT, SMB, HML) | .347, .095, .727 (block bootstrap) | .310, .095, .738 (JK/Memmel) | .310073, .094511, .737784 |
| Table 3 alpha p | .0021, insignificant SMB, ~.085 HML | .0021, .3870, .0846 (HC0) | .002144, .386976, .084584 |
| Table 5 recursive Sharpe p | .681, .513, .351 (block bootstrap) | .617, .362, .333 (JK/Memmel) | .617324, .361620, .332750 |
| Table 5 CER p | not reported | .811, .258, .679 (DGU) | .811406, .258121, .679172 |
| Recent net MKT Sharpe | .452 | corrected chart | .432331 |
| Recent net MKT annual mean | 4.77% | not shown in text | 4.238127% |
| Recent net Sharpe block p | .178, .096, .014 | .169, .104, .017 | .169366, .104179, .016997 |

The historical tests target the same Sharpe difference but use different sampling approximations. The current R code implements paper-aligned JK/Memmel and DGU, not the verbatim historical bootstrap. The repository audit also documents the correction to July 1963–December 2018 calibration, explaining in particular why older market net outcomes should not be copied. Earlier exact bootstrap seeds and every older calculation were not identified conclusively; do not assert exact historical bootstrap reproduction. The verbatim extension CER and HAC values refer to the older preliminary run and are not imported into the final evidence.

The independent extension re-estimates training-only constants and matches the R exposures and net returns element by element, then adds a base R 3/6/12-month circular paired-block sensitivity procedure, HAC inference on the new return paths, and Holm adjustment across the three factors for each Sharpe test family. The seed formula is 5200 + 100 × zero-based factor index + block length; 5,000 replicates. The final R 12-month p-values are .185563, .097781, and .016397; separately seeded baseline R values are .169366, .104179, and .016997. The Holm-adjusted HML p-value is .049190 in the final run versus .050990 from the baseline, illustrating threshold and random-stream sensitivity. The 3- and 6-month HML p-values are .057988 and .050190. No robust significance claim is made. Inference is exploratory, conditional on generated return paths, and not corrected across the entire research grid.

The paper's historical published benchmarks match the selected comparisons stored in the cloned repository. The actual paper is Cederburg et al. (2020), https://www.lehigh.edu/~xuy219/research/COWY.pdf. The French Data Library explains the 2025 CIZ methodology transition; vintage mismatch is a limitation.

The original proposal specifies 750 monthly and 15,731 daily observations July 1963–December 2025, a fixed 2019–2025 holdout with costs/caps, and code/data provenance. The baseline internal checks verify the proposal's counts and descriptive statistics at reported precision. The recent supplement retains these windows and adds only explicitly exploratory analyses.

## Extended econometric diagnostics
The final R diagnostic script independently reconstructs all historical spanning coefficients and HC0 intercept covariance and validates them against the stored baseline. A supplementary Bartlett HAC lag-3 sandwich addresses short-run dependence. Factor-level log-variance and return regressions are estimated separately by sample (666 and 84 months); no holdout regression is used for portfolio construction. Break-even mean–variance preference is an algebraic function of realized sample moments, not a fitted risk-aversion parameter, and is checked against the primary CER at gamma=5. These diagnostic comparisons are exploratory and do not alter the primary strategy.
