# conformal-ma-reproducible

Validation archive for the `conformal-ma` engine (paper P40, working title "Conformal prediction intervals in
meta-analysis: an honest out-of-sample re-evaluation"). The engine is Python: `src/conformal_core.py`
(DerSimonian-Laird pooling; standard, HKSJ and leave-one-out conformal prediction intervals on one predictive scale),
`pipeline.py` (Pairwise70 loader and real-data evaluation) and `honest_coverage.py` (known-truth simulation). The
repository's web pages hold no computation, so the engine is run in Python, importing the repository's own modules.

- Original: commit `34b7a40263b475eb4606d7e5565e63a7802a9ec5` (`app/original`).
- Corrected: local branch `f1000/p40-conformal`, commit `266718b833744132754e83874eb73853abef1db4` (`app/fixed`,
  `app/fix.patch`; not pushed). The failing test came first (commit `7a201aa`).
- History reproduced: `d8914fe` (in-sample evaluation, `app/h0_d8914fe`) and `a444ebd` (leave-one-out, `app/h1_a444ebd`).
- `app/SOURCE_SHA256` lists every snapshot file; `app/committed/` holds the source repository's committed result files.

## One command

    Rscript --no-environ R/validate.R          # about 25 min on 4 cores
    Rscript --no-environ R/validate.R --sim    # also re-runs the 2 x 320,000-replicate simulation (about 16 min more)

It verifies the corpus hashes (fetching the corpus if absent), re-runs every app capture in Python and requires the
captures byte-identical to `captured/SHA256SUMS`, rebuilds the R oracle, scores both engines and the history runs,
runs the planted defects, writes the pre-registered analyses and compares the counts with `expected/paper_values.json`.
Exit 0 = GATE PASS. Version checks fail closed: R 4.6.0, metafor 5.2.1, jsonlite 2.0.0 (from `../Rlib`, `P40_RLIB` or
the default library); Python 3.13.13 with numpy 2.5.4, scipy 1.18.1, pandas 3.1.0, pyreadr 0.5.9 (interpreter from
`P40_PYTHON`, default `../venv`). `P40_PW70_CLONE` may name an existing Pairwise70 clone.

## Result (2 Nov 2026)

| gate | count |
|---|---|
| original engine (34b7a40) | 64,918 of 65,820 checks |
| corrected engine | 65,820 of 65,820 |
| history runs (in-sample and leave-one-out results reproduced, per MA and summaries) | 7,896 of 7,896 |
| oracle self-checks (R closed form vs metafor; Cochrane PI vs `predict(test = "t")`; HK PI vs `test = "knha"`; tau2 = 0 flag as amended) | 42,115 of 42,115 |
| tau2 = 0 self-check as pre-registered (mis-specified, PREREG A2) | 0 of 200 |
| planted defects | 3 of 3 rejected |
| simulation re-run vs the source repository's committed values | 130 of 130 common values equal, at each tau2 |

Fresh-copy check (2 Nov 2026): `git archive` of commit `494ee79` extracted outside the lane, corpus fetched from GitHub
by `corpus/fetch_corpus.py` (595/595 and 501/501 hashes verified), `Rscript --no-environ R/validate.R` -> GATE PASS
(exit 0), captures byte-identical, and every file it wrote to `results/` byte-identical to the committed `results/`.

The original engine fails 872 of 1,095 per-MA leave-one-out coverage checks and 30 of 30 contract checks: at 34b7a40
`pipeline.py` no longer computes the reported evaluation (it no longer uses `conformal_core`, has no `--data/--out` and
grades the held-out study against standard/HKSJ intervals that omit its own sampling variance), so the committed
`conformal_loo_summary.json` could not be regenerated from the repository. Every other category passes on both
engines. Failing checks: `results/failures-original.csv`.

## Findings that bear on the paper (all in `expected/paper_values.json`)

- The in-sample result is reproduced exactly (C501: 307 reviews, conformal 0.921, standard 0.705, HKSJ 0.670), and so
  is the leave-one-out result (365 reviews, 6,595 held-out studies, micro 0.9565 / 0.9557 / 0.9407).
- Under leave-one-out the micro difference conformal - standard is -0.0158 (cluster bootstrap 95% CI -0.0252 to
  -0.0072; B = 2000, seed 20261102); macro -0.0649 (-0.0757 to -0.0536).
- The 2 x 2 table (`results/a1_table.csv`) shows where the original gain came from. With the original interval
  definitions the conformal advantage is +0.213 (macro) in-sample and still +0.184 under leave-one-out; with the
  corrected definitions it is +0.014 in-sample and -0.065 under leave-one-out. Most of the original gain therefore
  came from the interval definitions (standard and HKSJ intervals graded on observed effects without the graded study's
  sampling variance), and a smaller part from grading in-sample.
- The negative result is regime-dependent: conformal under-covers at k 5-9 (macro 0.846 vs 0.985) and over-covers at
  k >= 20 (0.966 vs 0.950); at I2 > 75% it is slightly above standard (0.940 vs 0.933). The simulation shows the same
  pattern (normal law, tau2 = 0.05: conformal 0.829 at k = 5, 0.965 at k = 25, standard 0.936 at k = 25).
- A Cochrane v6.5 interval (t_(k-1), same predictive scale) covers 0.9638 macro / 0.9545 micro under leave-one-out.

## Layout

| path | content |
|---|---|
| PREREG.md | pre-registration and amendments A1 (count correction) and A2 (post hoc, tau2 = 0 self-check) |
| app/ | snapshots of the original, corrected and two historical states; `fix.patch`; committed source results |
| corpus/ | `fetch_corpus.py` and `inputs_595.sha256`, `inputs_501.sha256` (the corpus itself is not included) |
| harness/run_app.py | runs the engine in Python and captures per-MA values (captures stay in the git-ignored `work/`) |
| R/ | `common.R` (extraction, closed forms), `oracle.R`, `compare.R`, `analysis.R`, `validate.R` |
| captured/SHA256SUMS | hashes of the four captures |
| results/ | per-category summaries, failures, oracle self-checks, A1 table, strata, per-review coverage, simulation output |
| expected/paper_values.json | every headline number with its source file |
| MANIFEST.sha256, verify_archive.py | inventory and its checker |

## Oracles

metafor 5.2.1 `rma(method = "DL")` for every full-data and leave-one-out fit; an R implementation of the interval
definitions written from the manuscript (not ported from the Python); an R re-implementation of the documented
extraction rule; the Cochrane v6.5 interval mu +/- t_(k-1) sqrt(tau2 + se^2) checked against `predict(rma(...,
test = "t"))`. A default `rma()` `predict()` is z-based and is not used as a reference.

## Limits

- The app's "standard" interval is the IntHout t_(k-2) interval with the new study's sampling variance added; it is not
  the Cochrane v6.5 interval (reported separately). The "conformal" interval uses the largest leave-one-out score when
  ceil(0.95(n+1)) > n (n < 19), so for small k it is not a finite-sample-valid conformal set.
- Leave-one-out coverage on real data has no ground truth; the known-truth simulation has no separate R oracle (it uses
  the same `conformal_core` validated above).
- Extraction keeps every row of the selected analysis, including subgroup rows, as the app does.
- No worked example: no dataset with a confirmed CC BY licence and tabulated per-study estimates was found in a bounded
  search, and none was used.

## Licences

Archive tooling: MIT (LICENSE). Pairwise70 is derived from Cochrane reviews; its licence position for redistribution is
**not settled**, so no Pairwise70 file or per-study value derived from one is included. `corpus/fetch_corpus.py`
retrieves it from https://github.com/mahmood726-cyber/Pairwise70 at the pinned commits and verifies it by sha256.

## Related publication

The paper must declare the published sibling paper on the same corpus, "One corpus, six lenses" (Synthesis #169).

Cite the validated source via the conformal-ma release <CONFORMAL_MA_RELEASE> (<CONFORMAL_MA_RELEASE_DOI>).
