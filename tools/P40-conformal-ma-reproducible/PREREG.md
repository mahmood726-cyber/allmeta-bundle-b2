# PREREG - conformal-ma validation (paper P40)

Written 2 Nov 2026, before any evaluation in this archive was run. Before writing it the following had been done and
nothing else: the source repository was cloned, its own unit tests were run (`pytest tests -q`: 20 passed), its files and
git history were read, and the Pairwise70 repository was cloned and its `.rda` files counted (595 at the pinned commit,
501 at the original commit). The numbers quoted below as "claimed" are copied from files committed in the source
repository; none was produced here.

## 1. Object under test

Source: `mahmood726-cyber/conformal-ma`, commit `34b7a40263b475eb4606d7e5565e63a7802a9ec5` (HEAD, 20 Jun 2026). The
engine is Python, not a web page script: `src/conformal_core.py` (DerSimonian-Laird pooling and the three prediction
intervals), `pipeline.py` (Pairwise70 loader and the real-data evaluation) and `honest_coverage.py` + `src/dgp.py`
(known-truth simulation). The landing web page `index.html` and `e156-submission/` contain no computation. The engine is
therefore run in Python, importing the repository's own modules unchanged ("app" below).

Three historical states matter and are snapshotted:

| state | commit | what it computes | claimed numbers |
|---|---|---|---|
| H0 original | `d8914fe` | in-sample: one interval from all k studies, then the share of the same k studies inside it | 307 reviews; conformal 92.1%, standard 70.5%, HKSJ 67.0%; standard < 90% in 76.5% of reviews; mean width ratio 3.06 (`e156-submission/paper.md`) |
| H1 honest | `a444ebd` | leave-one-out (LOO): each study predicted from the other k-1 at its own SE, `src/conformal_core.py` | 365 reviews, 6,595 held-out studies; macro 0.9684 / 0.9654 / 0.9034, micro 0.9565 / 0.9557 / 0.9407 (standard / HKSJ / conformal) (`data/output/conformal_loo_summary.json`) |
| HEAD | `34b7a40` | `pipeline.py` replaced: `main()` again uses the H0 interval definitions, scored by `heldout_interval_coverage` | none committed |

Observation made by reading the code (before any run): at HEAD, `src/conformal_core.py` is byte-identical to `a444ebd`,
but `pipeline.py` no longer imports it, has no `--data/--out` arguments and writes `conformal_summary.json`, so the
README command `python pipeline.py --data ... --out data/output` cannot regenerate the committed
`conformal_loo_summary.json`. HEAD's held-out function also scores the observed y_i against an interval that omits the
held-out study's own sampling variance. **Hypothesis H-D1 (pre-registered): HEAD fails the contract checks in category R
and the LOO-coverage checks in category LC.** Planned fix (branch `f1000/p40-conformal`, local only): a failing test
first, then restore an honest `main()` (LOO via `conformal_core`, `--data/--out`, writes `conformal_loo_summary.json`)
while keeping HEAD's pinned functions so the existing 20 tests still pass.

## 2. Corpus

Pairwise70 (`mahmood726-cyber/Pairwise70`), Cochrane-derived `.rda` files. **Licence position is not settled by
Mahmood; no Pairwise70 file, and no per-study value derived from one, is committed to this archive.** The archive ships
`corpus/fetch_corpus.py` (clones the repository, extracts `data/` at a pinned commit, verifies every file against the
committed `corpus/inputs_*.sha256`) and fails closed on any hash difference.

- C595: commit `c9115b3acde1a0c4df2834de3b57ce1f74322f85`, `data/*.rda` (595 files; `data/` last changed in `de39438`).
- C501: commit `cdc933f739307a57340a377c7c68a1815476f825`, `data/*.rda` (501 files), used only to reproduce the H0
  claim (307 reviews), which predates C595.

Per-study captures (yi, sei, fold intervals) are written to `work/` (git-ignored); only their sha256 and aggregate
results are committed.

Eligibility and extraction: exactly the app's `load_review` (largest-k analysis with any binary events, else largest-k
analysis; log scale for ratio measures; SE = (upper - lower)/(2 x 1.96); SE > 0 and finite; k >= 4 after filtering), then
k >= 5 for the evaluation. An independent R re-implementation of this documented rule (category X) checks it.

## 3. Oracles (R 4.6.0, metafor 5.2.1, jsonlite 2.0.0; written from the method definitions, not ported from Python)

- O-DL: `metafor::rma(yi, vi, method = "DL")` (mu, se, tau2, QE) for every full-data fit and every LOO training fit;
  an R closed form of DerSimonian-Laird 1986 is used inside conformal score loops and must equal metafor on all of the
  former (self-check category M).
- O-PI (app convention, per the manuscript): standard = mu +/- qt(.975, n-2) * sqrt(tau2 + se^2 + se_new^2); HKSJ =
  mu +/- qt(.975, n-1) * sqrt(tau2 + max(1, q) / sum(w*) + se_new^2), q = sum w*(y-mu)^2/(n-1); conformal = mu +/-
  s_(m) * sqrt(tau2 + se^2 + se_new^2) with s_j = |y_j - mu_(-j)| / sqrt(tau2_(-j) + se_(-j)^2 + v_j), m =
  ceil(0.95 (n+1)), s_(m) the m-th smallest score, and the largest score when m > n (n = number of studies fitted).
- O-H0 (original definitions, `d8914fe`): score denominator sqrt(v_j + tau2_(-j)); threshold = R `quantile(type = 7)`
  at level min(1, ceil(0.95 (n+1))/n); sigma = sqrt(se_med^2 + tau2); standard t_(n-2) * sqrt(tau2 + se^2); HKSJ
  t_(n-1) * sqrt(tau2 + q/sum w*) without floor.
- O-Cochrane (reference PI required by the coordinator): mu +/- qt(.975, k-1) * sqrt(tau2 + se^2), checked against
  `predict(rma(yi, vi, method = "DL", test = "t"))` and, for the HK-adjusted variant, `test = "knha"`. A default
  `rma()` `predict()` is z-based and is not used. Red-flag check: for every MA with tau2 = 0 the reference PI must be
  strictly wider than the CI.

The app's "standard" PI follows IntHout 2016 (t_(k-2)) plus se_new^2, so it is NOT expected to equal O-Cochrane; that
comparison is reported descriptively (section 5, S1) and is not a gate category.

## 4. Gate (one row per scalar check; tolerance 1e-9 relative to max(1,|R|) for every real number; integers exact)

Per eligible MA of C595 (app = current engine; the same checks run on HEAD = "original" and the fix branch = "fixed"):

| cat | checks |
|---|---|
| X | k, scale, and every yi and sei from the app loader vs the R extraction |
| F | full-data mu, se, tau2, Q vs metafor DL |
| P | full-data standard lo/hi, HKSJ lo/hi, conformal multiplier/lo/hi (se_new = median SE) vs O-PI |
| S | full-data conformal scores (k per MA) vs O-PI |
| LP | every LOO fold: standard/HKSJ/conformal lo and hi (se_new = held-out SE) from `conformal_core.all_pis` vs O-PI |
| LC | per MA LOO coverage per method from the variant's own `pipeline.py` evaluation function vs O-PI |
| R | contract: the variant's `python pipeline.py --data <C595> --out <tmp>` must write `conformal_loo_summary.json` whose 28 values (n_reviews, n_heldout, macro mean x3, macro median x3, micro x3, micro CI x6, width ratio, 3 strata x 4) equal the committed file at 4 dp |
| M | oracle self-checks: closed-form DL = metafor (all full and LOO fits), O-Cochrane closed form = metafor predict (test = "t"), tau2 = 0 red flag |

Provenance gate (app snapshots run as committed; same tolerance):
- G-H0: `d8914fe` functions on C501 and C595, per MA (threshold, conformal lo/hi, standard lo/hi, HKSJ lo/hi, three
  in-sample coverages) vs O-H0, and its `main()` summary vs the claimed values (C501: 307, 0.921, 0.705, 0.670, 76.5,
  3.06; C595: 365, 0.919, 0.706, 0.669 from `VALIDATION.md`), compared at the printed precision.
- G-H1: `a444ebd` `main()` on C595 vs the committed `conformal_loo_summary.json` (28 values, 4 dp) and vs the R oracle
  summary (1e-9).

Ties: a coverage check where the held-out y lies within 1e-9 * max(1,|bound|) of a bound is listed as a tie; it is
still scored.

Pass means N/N. Any other count is reported as the exact count and is not called a pass.

## 5. Pre-registered analyses (computed by the R oracle; the app's values must agree where the app computes them)

Held-out scheme (primary, unchanged from H1): within-review LOO, k >= 5, the held-out study predicted at its own SE,
nominal 95%. Coverage: macro (mean of per-review coverages) and micro (pooled over held-out studies; Wilson 95% CI).
Width: median full-data conformal/standard width ratio (se_new = median SE) and median per-fold width ratio.

A1-table (the artefact, shown not asserted): a 2 x 2 of {in-sample, LOO} x {H0 definitions, H1 definitions}. In-sample
with H1 definitions grades each study i against the all-k interval built with se_new = se_i, so the only difference from
LOO is whether study i was in the fit. Each cell: macro and micro coverage per method, conformal - standard.

Uncertainty: review-level cluster bootstrap, B = 2000, `set.seed(20261102)` (Mersenne-Twister, R 4.6.0 defaults), for
macro and micro coverage per method and for conformal - standard (macro, micro), in every A1 cell; percentile 95% CI,
bootstrap SE, and Monte Carlo SE of the bootstrap SE approximated by SE / sqrt(2(B - 1)).

Strata: I^2 (< 25, 25-75, > 75%) and k (5-9, 10-19, >= 20).

S1 (comparator sensitivity): LOO coverage and width of the Cochrane v6.5 PI mu +/- qt(.975, n-1) * sqrt(tau2 + se^2 +
se_i^2) alongside the app's three intervals.

Simulation: the app's own `honest_coverage.py --reps 2000` at tau2 = 0.05 and 0.30 (its fixed seed 20260619), compared
with the committed `sim_output/honest_coverage_main.json` / `_tau2hi.json` on every value present in both (4 dp), and
Monte Carlo SE sqrt(p(1-p)/n) reported for every coverage. The per-replicate interval code is the same `conformal_core`
validated above; the simulation has no separate R oracle (stated limit).

Decision rules: the negative result is reproduced if the G-H1 values match and the bootstrap 95% CI of micro (conformal -
standard) under LOO lies below 0. The in-sample gain is reproduced if G-H0 matches. The artefact is attributed to
circular grading if, under the H1 definitions, conformal - standard is > 0 in-sample and < 0 under LOO.

## 6. Planted defects (each must make the gate FAIL on the fixed capture)

- PD1: one full-data conformal upper bound x (1 + 1e-8).
- PD2: one LOO fold dropped from one MA.
- PD3: one MA's standard interval recomputed with t_(k-1) instead of t_(k-2).

## 7. Software pinned (fail closed)

Python 3.13.13, numpy 2.5.4, scipy 1.18.1, pandas 3.1.0, pyreadr 0.5.9 (lane venv); R 4.6.0, metafor 5.2.1,
jsonlite 2.0.0. The source repository's committed results were produced with unrecorded versions; a mismatch in G-H0 or
G-H1 is reported as such and investigated, not tuned away.

## Amendments

A1 (2 Nov 2026, written while coding the comparison, before any app output was scored). Section 4 says the summary
file holds 28 values; the list given there (n_reviews, n_heldout, 3 macro means, 3 macro medians, 3 micro, 6 CI
bounds, width ratio, 3 strata x 4) has 30. The 30 listed values are checked. No check was added or removed.

A2 (2 Nov 2026, **post hoc**: made after the first oracle run showed 0/108 on the tau2 = 0 self-check and before any app
output was scored). The pre-registered red-flag check compared the t_(k-1) reference PI with the CI of the same
`test = "t"` fit. When tau2 = 0 both are mu +/- t_(k-1) * se, so they are equal by construction and the check fails on
every such MA (0/108) without indicating any error. The coordinator's red flag concerns the default z-based fit, whose
`predict()` PI equals its z CI when tau2 = 0. Amended check: the t_(k-1) reference PI must be strictly wider than the
default `rma()` z CI on every tau2 = 0 MA; a descriptive self-check also records that the default z-based `predict()` PI
equals its CI on those MAs. Both the pre-registered result (as written) and the amended result are reported; only the
amended check enters the oracle self-check count.

A3 (2 Nov 2026, **post hoc**, after the first full `validate.R` run; no app output or count changed). The capture-hash
check in `R/validate.R` indexed the computed hashes by the capture names instead of the file paths, so it reported
"captures byte-identical: NO" although all four sha256 values equal `captured/SHA256SUMS` (checked with `sha256sum`).
The index was corrected; the hash values and every gate count are unchanged. The first run's other results (original
64,918/65,820; fixed 65,820/65,820; provenance 7,896/7,896; self-checks 42,115/42,115; planted 3/3; simulation 130/130 x 2;
expected counts MATCH) are those reported.
