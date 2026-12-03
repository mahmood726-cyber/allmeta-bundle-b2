# Multilevel extras validation for archive v1.1.0

Checks CR2 study-cluster inference (Satterthwaite degrees of freedom and confidence intervals) and profile-likelihood intervals/coordinates for both variance components. Native references use **R 4.6.0, metafor 5.2-1, metadat 1.6-0, clubSandwich 0.7.0 and jsonlite 2.0.0**. The unchanged upstream [README-plus.md](validate/README-plus.md) documents models, scope, search-bound divergences, generation and tolerances.

The release run dated **2026-10-21** on allmeta **1cb3f84** records **3,835/3,835 numerical**, **10,749/10,749 extras browser replay**, and **528/528 original replay** checks passing. See [the release log](../provenance/run_plan-2026-10-21-release.log); the corrected run date and post-recopy attribution come from TASK_provfix.md; the commit comes from TASK_finalize.md. Copied numerical-plus.json and plus-evidence/ remain upstream evidence; the release log records the archive run.

The 65 configurations comprise 44 from 41 metadat datasets and 21 explicitly **synthetic** few-cluster/boundary fixtures. No reference values, tolerances, corpus records or upstream scripts were edited. The synthetic fixtures are validation designs, not clinical findings. Live webR uses a separate metafor 4.8-0 tier without clubSandwich; it is not a live native-CR2 cross-check.

## Re-run from the archive root

`RUN_PLAN.cmd` uses the environment setup documented in RUN_PLAN_EXPECTED.md and exact ordered commands. Its extras steps are:

```text
python -X utf8 -B analysis/recut.py stage
node rerun/plus/validate/compare-plus.mjs
python -X utf8 -B analysis/recut.py report-plus
node validation-plus/replay.mjs
```

Use existing Node, Playwright and Chrome. `PLAYWRIGHT_MODULE` may point to an existing Playwright package; nothing installs dependencies. The browser wrapper serves `app/` at `http://127.0.0.1:8000/multilevel-ma/index.html`, invokes the release adapters, checks their exact totals/failures and restored state, and rejects missing assets, page errors and external requests. It writes `rerun/replay-plus.json`. Numerical output goes to `rerun/plus/validate/numerical-plus.json`. A fresh stage refuses an existing `rerun/plus`; rename prior run evidence before repeating the plan.

## Layout and optional native-reference regeneration

Upstream files live in `validate/` so paths such as `validate/plus-corpus/` still work; `plus-engine.js` supports the unchanged `../plus-engine.js` import. `validate/corpus/` and `dataset-disposition-plus.csv` are required generator/comparator inputs. All files in the release validation directory were retained. The original Playwright spec and fixture are preserved in `upstream-tests/` as provenance; their original allmeta-relative test paths are not an archive entrypoint. `replay.mjs` is the archive wrapper for their original/extras replay contract, not a claim to execute every upstream negative/a11y/live test.

For optional native regeneration, first stage as above and use the same R environment. Run these commands **inside `rerun/plus` only**; do not regenerate in the immutable archive copies:

```bat
move validate\plus-corpus\reference-plus.json validate\plus-corpus\reference-plus.pinned.json
Rscript validate/generate-plus.R
Rscript validate/refine-reference-plus.R
copy /y validate\plus-corpus\refined-reference-plus.json validate\plus-corpus\reference-plus.json
Rscript validate/regime-corpus-plus.R
Rscript validate/generate-regimes-plus.R
node validate/pin-plus.mjs
node validate/compare-plus.mjs
```

Stop on the first nonzero exit. The move avoids the generator's resume shortcut; without it, already-complete references would be reused. Record the package versions and compare the fresh output before considering any reference update. These optional commands are not part of the required pinned-reference recut run, and never replace the original archive references.

Upstream manifest base hashes remain historical provenance. Release identifiers: allmeta v1.8.0, 1cb3f8409c7af75ed41f7e1811f9c502f900fc79, DOI 10.5281/zenodo.23515177. See ../RECUT_PROVENANCE.json for the separate blob identity gate.
