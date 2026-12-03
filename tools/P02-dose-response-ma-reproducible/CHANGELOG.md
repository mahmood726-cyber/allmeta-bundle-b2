# Changelog

## 1.1.0 - 2026-10-22

- Update the app and loaded dependencies to allmeta v1.8.0, commit
  `1cb3f8409c7af75ed41f7e1811f9c502f900fc79`,
  DOI [10.5281/zenodo.23515177](https://doi.org/10.5281/zenodo.23515177).
- Include the browser validation widget, frozen upstream corpus, PDF export
  dependency and local webR runtime with the dose-response package closure.
- Document PR #161 usability/input-refusal changes; no numerical plus suite
  exists for this app.
- Preserve the original validation implementation, expected values and
  tolerances. Expected full count: 724/724 (576 fitted, 148 matched refusals)
  and 49/49 paper numbers; quick: 137/137 and 9/9.
- Add source/provenance manifests and a portable Windows run plan that
  preserves earlier outputs in ignored folders.
- Release run on 2026-10-22: RUN_EXIT 0. Full: 724/724 combinations,
  576/576 fitted, 148/148 matched refusals and 49/49 paper numbers.
  Quick: 137/137 combinations, 124/124 fitted, 13/13 matched refusals
  and 9/9 paper numbers. These match the original expectations.
- Record the redacted release log in `provenance/` and document the
  `--allow-version-mismatch` tool-version deviations in RECUT_NOTES.md.
  Historical paper artifacts remain unchanged. This Windows run does not
  establish browser usability, live webR or fresh cross-platform results.

## Validated v1.0.0 source (historical)

Version 1.0.0 validated the allmeta dose-response app at **allmeta commit `0f8b86d984e4cba36f4f517f674a233d205e5e22`**,
the merge of [allmeta PR #76](https://github.com/mahmood726-cyber/allmeta/pull/76). The v1.0.0 `app/` copy was byte-identical to that commit.

## Earlier versions of the app (history)

Versions of the app before PR #76 had known issues. All of them were found by this repository's first validation run, against allmeta `ac5435b`, and fixed in PR #76.

| Issue | Before PR #76 | Since PR #76 |
|---|---|---|
| Linear trend | Used raw doses rather than doses relative to each study's reference dose. It agreed with dosresmeta on 4 of 16 datasets. | Doses measured from each study's reference, as in dosresmeta: 16 of 16. |
| Four-knot spline pooling | Nelder–Mead from a clamped start, with a fixed step and an iteration cap, stopped far from the REML optimum. It agreed on 0 of 3 datasets. | mixmeta's algorithm, ported: RIGLS start, then BFGS with the analytic gradient. 3 of 3 agree. |
| Unidentifiable fits | Studies with fewer non-reference doses than spline coefficients were not checked. The app returned estimates for 14 fits that dosresmeta refuses, with coefficients up to about 10¹². | Two-stage fits are refused and the studies named, as in dosresmeta. |
| Example data | Labelled `dosresmeta::alcohol_cvd`, but 4 of its 6 studies differed from that dataset. | Replaced with the real `alcohol_cvd` data. |

PR #76 also added:
- quadratic and 5-knot or user-chosen-knot splines;
- Hamling and independent covariance;
- the one-stage approach;
- ML, method of moments and fixed-effect pooling;
- one-covariate meta-regression;
- Q and I²;
- Wald tests;
- goodness of fit and a residual plot;
- predictions at any reference dose.

PR #76 includes a regression test pinned to dosresmeta, `hub/shared/tests/dose-response-rcs4-regression.spec.mjs`. It failed on the earlier code (allmeta `511aa72`) and passes since. It also includes a parity test over the full grid used here, `dose-response-dosresmeta-parity.spec.mjs`.

## This repository

- **v1.0.0 (historical):** validation of allmeta `0f8b86d` against dosresmeta 2.2.0 on 724 model × covariance × approach × method combinations. All 724 agree: 576 fits within tolerance and the same 148 refusals.
