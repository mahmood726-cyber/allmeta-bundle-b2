# Heterogeneity, meta-regression and multivariate models in the browser: validation archive

This repository collects, in one place, the validation archives of the papers in bundle B2 of the allmeta series (heterogeneity, meta-regression and multivariate models). Each folder under `tools/` is a copy of one paper's own validation archive at a pinned commit: its protocol or design notes, corpus, R reference values, page or engine snapshot, outputs, checks and logs. On 28 December 2026 personal folder paths were removed from some of these files, and the hash lists were updated. No input, reference value, result or count changed. The field `edited_after_import` in `SOURCES.json` lists the files. The files at the top level only describe, hash and check the copies.

| Paper | Tool (paper title) | Folder | Pinned commit | Per-tool archive DOI | Status |
|---|---|---|---|---|---|
| P02 | Dose-response meta-analysis in the browser (allmeta dose-response app validated against dosresmeta) | `tools/P02-dose-response-ma-reproducible/` | `f6b929138dba` | [10.5281/zenodo.23550228](https://doi.org/10.5281/zenodo.23550228) | released v1.1.0; archive verifier PASS |
| P07 | Three-level meta-analysis in the browser: a tool validated against the R package metafor | `tools/P07-multilevel-reproducible/` | `542e49862d4e` | [10.5281/zenodo.23538016](https://doi.org/10.5281/zenodo.23538016) | released v1.1.0; archive verifier PASS |
| P08 | Random-effects meta-regression in the browser: a tool validated against the R package metafor | `tools/P08-metaregression-reproducible/` | `939668d80fd5` | [10.5281/zenodo.23539088](https://doi.org/10.5281/zenodo.23539088) | released v1.1.0; archive verifier PASS |
| P15 | Robust variance estimation meta-regression in the browser: a tool validated against robumeta and clubSandwich | `tools/P15-rve-reproducible/` | `440738025ef2` | [10.5281/zenodo.23834697](https://doi.org/10.5281/zenodo.23834697) | released v1.1.0; archive verifier PASS |
| P18 | Bivariate random-effects meta-analysis inside a browser (a tool checked against the R packages mvmeta and metafor) | `tools/P18-multivariate-ma-reproducible/` | `a3ef448d47f6` | [10.5281/zenodo.23574707](https://doi.org/10.5281/zenodo.23574707) | released v1.0.0; archive verifier PASS |
| P29 | Unrestricted weighted least squares and multiplicative-heterogeneity pairwise and network meta-analysis in the browser: tools checked against metafor and netmeta | `tools/P29-multiplicative-ma-reproducible/` | `f81df6815789` | none | public archive, not yet released (no DOI); archive verifier PASS |
| P40 | Conformal prediction intervals in meta-analysis: an honest out-of-sample re-evaluation | `tools/P40-conformal-ma-reproducible/` | `0f4dada4ccd2` | none | public archive, not yet released (no DOI); archive verifier PASS |

Papers of this bundle that are not included are listed, with reasons, in `EXCLUDED.md`. Where each folder came from (repository, commit, git tree, file count, DOI, the allmeta release it cites, and its own verifier as run when this archive was assembled) is recorded in `SOURCES.json`.

## How to verify

1. `python verify_bundle.py` (Python 3, standard library only) re-hashes every file against `MANIFEST.sha256`, reports any missing or extra file, and checks the file count of each `tools/` folder against `SOURCES.json`. Exit status 0 means every check passed.
2. Each `tools/` folder is a byte copy of the committed tree of its own archive and keeps its own verifier and instructions (its README). Run those from inside the folder; the command used and the result obtained when this archive was assembled are in `SOURCES.json`.

## Licence

The bundle tooling (`verify_bundle.py` and the top-level metadata files) is under the MIT licence in `LICENSE`. Each folder under `tools/` keeps its own licence, stated in its `LICENSE` file: MIT for each archive's tooling, and the allmeta page snapshots under each `app/` folder are allmeta code under allmeta's MIT licence. Third-party files inside a folder keep their own licences, as recorded there; in particular the webR runtime copied with some allmeta snapshots (`app/r-shiny/shinylive/webr/`, for example `R.wasm`) is GPL-licensed R code distributed by webR, redistributed unchanged under its own licence, to which the MIT licence does not apply.
