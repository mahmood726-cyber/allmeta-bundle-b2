# Release run plan: expected results

Run `RUN_PLAN.cmd` from this archive directory in Windows cmd. Capture the
output as `..\run_plan.log`. The 2026-10-22 release run completed with
`RUN_EXIT 0`; see the [redacted log](provenance/run_plan-2026-10-22-release.log).
The expected-outcome table below retains the original expectations. The
observed results are recorded separately below; no expected values,
tolerances or corpus files were changed. The batch exits nonzero at the
first failed stage.

## Prerequisites and environment

Use R 4.6.0, Node 24.15.0 (`.nvmrc`), Python 3.12/3.13 and the versions in
`requirements.txt`. The original runner checks these versions strictly by default.
For the recorded release run, the coordinator added
`--allow-version-mismatch` to both reproduce.py calls. Version warnings remain
visible; numerical checks are unchanged. The exact eight deviations and
observed environment are in [RECUT_NOTES.md](RECUT_NOTES.md).
It requires dosresmeta 2.2.0, rms 8.1-1 (reported by R as 8.1.1), mvmeta 1.0.3
and mixmeta 1.2.2. If setup is needed, the existing commands are
`Rscript bench/install_r_packages.R` and
`python -m pip install -r requirements.txt`; the release plan does not install
or alter the runner's libraries. `metafor` is mentioned by APP.txt but is not
used or version-pinned by this archive's original reference scripts.

| Variable | Meaning |
|---|---|
| `R_BIN` | Optional inherited directory containing Rscript; prepended to PATH if defined. No install path is hardcoded. |
| `PATH` | Inherited executable search path for Node/Python and, without R_BIN, Rscript. Modified only inside setlocal. |
| `R_HOME` | Optional inherited R installation root; leave unset if Rscript discovers it. Never set to a machine-specific value in published files. |
| `R_LIBS_USER` | Inherited user R library search paths. Must expose the pinned packages; preserved unchanged. |
| `R_LIBS` | Inherited additional R library search paths; preserved unchanged. |
| `R_ENVIRON_USER` | Set to `NUL`, the portable line from RENV.txt, to disable a user environ file. |
| `PLAYWRIGHT_MODULE` | Not used: there is no browser validation stage for this app's numerical re-cut. If one is added later, obtain Playwright through this variable. |
| `OMP_NUM_THREADS`, `OPENBLAS_NUM_THREADS`, `MKL_NUM_THREADS` | Existing reproduce.py sets these to 1 for its child R/Node commands. |

RENV.txt supplies local runner information, not publishable paths. Its R and
library locations are inherited through the variables above. No machine path
from RENV.txt is copied into this archive.

## Expected command outcomes

Each executable stage is preceded by its `echo ===` label. `@echo off`,
`setlocal`, `endlocal` and `exit /b` are batch control lines.

| Label / command | Expected outcome |
|---|---|
| Begin local release environment: `setlocal` | Environment changes remain local to this batch. |
| Use inherited R_BIN: `if defined R_BIN set "PATH=%R_BIN%;%PATH%"` | Adds inherited R_BIN if defined; otherwise preserves PATH. |
| Disable user R environ file: `set "R_ENVIRON_USER=NUL"` | R ignores the user environ file. |
| Verify source manifests before running: `python -X utf8 scripts/recut_integrity.py --verify` | 38/38 protected originals; 2/2 adapter corpus files; 4/4 historical source files; 2/2 required webR packages; 191/191 source files; exit 0. |
| Preserve previous directories: `python -X utf8 scripts/release_support.py backup` | Renames existing results/quick, results/full, outputs/quick and outputs/full to each directory's next `.prev-<n>` name. Reports missing folders without error. No old results deleted. |
| Original quick validation: `python -X utf8 reproduce.py --allow-version-mismatch --quick` | Rebuilds the original 3-dataset subset and its references, runs the copied engine, then prints `9/9 numbers reproduced: ALL PASS`; exit 0. |
| Quick N/N: `python -X utf8 scripts/release_support.py summary quick` | From fresh stats: 137/137 combinations, 124/124 fitted, 13/13 matched refusals, 9/9 paper numbers; exit 0. |
| Original full validation: `python -X utf8 reproduce.py --allow-version-mismatch` | Builds 17 datasets (203 studies, 890 rows), analyses 16 datasets (187 studies), runs 724 reference combinations and copied engine, then prints `49/49 numbers reproduced: ALL PASS`; exit 0. |
| Full N/N: `python -X utf8 scripts/release_support.py summary full` | From fresh stats: 724/724 combinations, 576/576 fitted, 148/148 matched refusals, 49/49 paper numbers; exit 0. Dataset-level expectations: linear 16/16; spline3 15/15, spline4 3/3, spline5 2/2 fitted; matched refusals 1, 13 and 14 respectively. |
| Extras applicability: `python -X utf8 scripts/release_support.py extras` | `EXTRAS: N/A - PR #161 usability only; no numerical plus suite or N/N count`; exit 0. This is not a usability test result or 0/0 passing tests. |
| Verify source manifests after running: `python -X utf8 scripts/recut_integrity.py --verify` | Same manifest counts as before; fresh results and outputs are excluded from source hashes; exit 0. |
| Release run commands completed / `endlocal`, `exit /b 0` | Restores inherited environment; exits successfully only after all stages complete. |

The unchanged `reproduce.py` already invokes the precise R and Node commands:
`Rscript bench/build_corpus.R`, `Rscript bench/reference_dosresmeta.R`,
`node bench/run_engine.mjs`, and `analysis/make_outputs.py`, with each run's
corpus/reference/output paths. The plan uses that orchestrator and its original
expected-value files; its explicit version-mismatch flag converts environment
mismatches into warnings, while numerical failures still fail the run. Do not run
`analysis/set_expected.py`: it would overwrite the protected expectations.

## Integrity and second pass

`SOURCE_SHA256.json` is new: v1.0.0 had no archive-wide hash manifest or generator.
At the release run it covered 191 files (excluding itself), with original-file hashes retained in
`RECUT_PROVENANCE.json`. Rebuild after an intentional documentation change with
`python -X utf8 scripts/recut_integrity.py --write`, then verify. Regeneration
also checks protected-original hashes and copied-data manifests; it refuses to
accept changed originals. The original `.gitattributes` preserves bytes.

The copied adapter's MANIFEST.json `files` entries verify its frozen corpus.
Its `sources` entries describe the published v1.0.0 run: the four archived
source files match exactly; the two old generated-output hashes are historical
provenance, not a requirement for fresh R output on another platform. No
line-ending exception or weakened check was needed. The copied webR manifest
is intact; verification covers dosresmeta and mixmeta, the complete package
closure requested by this page. Other apps' unused packages are not bundled.

Optional source-checkout check, when the sibling allmeta directory exists:
`python -X utf8 scripts/recut_integrity.py --verify --upstream ../allmeta`
adds **141/141 byte-identical app files**. It does not require Git or network.

`*.prev-*/`, results and outputs are ignored and excluded from source manifests.
Publish from the tracked source tree; do not zip the working directory with
ignored run/backup directories included. Finalization inspected only the
successful `../run_plan.log` and the fresh quick/full reports; earlier attempt
logs are excluded as evidence. Temporary folders and local checkpoints are
also ignored. RECUT_NOTES.md records the final regenerated manifest count.
The v1.1.0 archive DOI is also pending assignment; the old DOI remains explicitly
labelled as v1.0.0. Browser usability and live webR have not been executed here,
and one Windows release run does not establish new cross-platform results.

## Observed release run (2026-10-22)

| Check | Observed in the final log | Expected comparison |
|---|---|---|
| Corpus | 17 datasets, 203 studies, 890 rows | Matches |
| Analysed full corpus | 16 datasets, 187 studies | Matches |
| Quick combinations | 137/137 | Matches |
| Quick fitted / matched refusals | 124/124 / 13/13 | Matches |
| Quick paper numbers | 9/9 numbers reproduced: ALL PASS | Matches |
| Full combinations | 724/724 | Matches |
| Full fitted / matched refusals | 576/576 / 148/148 | Matches |
| Full paper numbers | 49/49 numbers reproduced: ALL PASS | Matches |
| Two-stage REML linear / spline3 / spline4 / spline5 | 16/16 / 15/15 / 3/3 / 2/2 fitted agreement; spline refusals 1, 13, 14 | Matches |
| Extras | EXTRAS: N/A - PR #161 usability only; no numerical plus suite or N/N count | Matches applicability |
| Source manifest before and after numerical run | 191/191 files verified | Matches the release-run expectation |
| Protected originals / adapter corpus / historical sources / webR packages | 38/38 / 2/2 / 4/4 / 2/2 | Matches |
| Exit evidence | RUN_EXIT 0 in the coordinator's sibling exit-status file | Successful completion |

Quick elapsed time was 39 s; full elapsed time was 122 s. The log reports
R 4.6.0 (dosresmeta 2.2.0, rms 8.1.1, mvmeta 1.0.3, mixmeta 1.2.2),
Node 24.16.0, Python 3.13.13, Windows AMD64.
No numerical expected count differs from the final log. Post-run documentation
and provenance additions change the final source-file count, not the
numerical expectations or the recorded release-run manifest count.
