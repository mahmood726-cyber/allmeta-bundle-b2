# v1.1.0 re-cut release notes

Release date: **2026-10-22**. Numerical validation status:
**passed in the final Windows release run (RUN_EXIT 0)**. Full: 724/724
combinations and 49/49 paper numbers; quick: 137/137 and 9/9.
The [redacted release log](provenance/run_plan-2026-10-22-release.log)
is the release-run evidence. Finalization is local archive preparation;
it does not establish publication, a new archive DOI or new cross-platform results.

## Source and original build

The supplied source is allmeta **v1.8.0**, commit
`1cb3f8409c7af75ed41f7e1811f9c502f900fc79`, release DOI
`10.5281/zenodo.23515177`, concept DOI `10.5281/zenodo.20516880`.
The tag/commit identity is supplied by TASK.md; Git was not run.
The prior archive is v1.0.0, DOI `10.5281/zenodo.23135712`, with app commit
`0f8b86d984e4cba36f4f517f674a233d205e5e22` named in README/CHANGELOG.
`RECUT_PROVENANCE.json` records both identities and SHA-256 values of all
51 original archive files. Neither checkout's .git directory was changed.

Read the original README, reproduce.py, all bench and analysis scripts,
expected-value files, workflow, metadata and upstream adapter manifests.
There was no validate.R or archive-wide SOURCE_SHA256/MANIFEST file in v1.0.0.
The original build is:

1. `reproduce.py` checks pinned R/Node/Python dependency versions.
2. `bench/build_corpus.R` constructs 17 datasets from dosresmeta 2.2.0 using
   17-digit numeric serialization; quick mode selects three datasets.
3. `bench/reference_dosresmeta.R` constructs the model grid and R fits using
   dosresmeta 2.2.0, rms 8.1-1, mvmeta 1.0.3 and mixmeta 1.2.2. The original
   archive stores the reference generator, not precomputed R result files.
4. `bench/run_engine.mjs` loads archived ma-core.js and dose-response.js and
   runs the same inputs/options. It prints engine-file hashes.
5. `analysis/make_outputs.py` uses the original per-metric tolerances, builds
   tables/figures/stats and compares rounded paper values with expected JSON.
   Original full expectations are 724/724 combinations (576 fitted and 148
   matched refusals), plus 49/49 paper numbers; quick 137/137 and 9/9.
6. CI runs quick/full on Docker, Linux, Windows and macOS. compare_runs.py
   compares corpus and engine output across strict runs and reports R and ARM
   differences. A single Windows re-run will not establish fresh parity on
   all those platforms. set_expected.py is a one-time baseline writer and
   must not be run for this re-cut.

The original README identified app version by commit, with .zenodo/CITATION
linking the archived release and allmeta concept DOI. The new metadata adds
the actual v1.8.0 release DOI and commit while retaining old links and creators.
CITATION's top-level v1.0.0 DOI was removed to avoid labelling it as the new
release; it remains explicitly identified as the archived v1.0.0 DOI.

## App dependency closure and bytes

All eight files in the original app copy were recopied from matching upstream
paths. Five changed and three remain identical. No existing file was removed.
The page's script src/link href references were parsed, and shared JS was
followed for import/fetch and script-relative URL loads. Runtime-computed URLs
were resolved from the source: adapter CORPUS_FILES, plot-export's jsPDF URL,
and webr-runner's local base URL and package manifest. Dependency reasons for
every copied path are recorded in RECUT_PROVENANCE.json.

The resulting app contains **141 files, 66,036,006 bytes**: original assets,
new lifecycle/export/validation scripts, the frozen corpus with its original
manifest and README, and webR's runtime plus virtual filesystem. The unchanged
webR package manifest serves multiple apps. Only dosresmeta 2.2.0 and mixmeta
1.2.2 are needed by this adapter; their complete dependency closure is copied
and hash-checked. Other apps' packages, TypeScript declarations, tests and the
unused R.js.bak are not required by this page and are not bundled.

`app/shared/build-info.js` is copied unchanged from v1.8.0. Its SHA is the
upstream build-time commit `42a94da2110a02200d0b5bff4c56f636b9cbffa9`, not the
release commit. Do not edit the copied file to disguise this difference;
RECUT_PROVENANCE.json and README carry the exact release identity.

## Extras and protected validation

APP.txt explicitly says there are no numerical extras: PR #161 is a usability
update (input refusals, no number changes). No plus files, plus corpus or plus
reference generator exist in upstream dose-response-ma/validate. Therefore
validation-plus contains an applicability README, and the run plan prints
EXTRAS: N/A, with no invented N/N or generic plus-count placeholder. This does
not claim to test new usability refusal cases.

All **38 protected non-app original files** remain byte-identical, including
both expected JSON files, every original bench/analysis script, reproduce.py,
and historical paper values/artifacts. dose-response.js is also unchanged.
The copied adapter corpus is a separate upstream browser fixture; it does not
replace the original validation's corpus generator or expected values.
The adapter manifest's two packaged-file hashes and all four present original
source hashes match exactly, including original line endings. Its two
historical generated-output hashes are provenance, not checks on fresh
platform-dependent R outputs. **No line-ending exception was needed.**

## Integrity and checks performed

Added scripts/recut_integrity.py and generated SOURCE_SHA256.json with Python.
The manifest excludes itself, .git, caches, results, outputs and *.prev-*
folders. It covers the app, protected originals, scripts and release documents.
Regeneration checks protected-original hashes before accepting any new hash
inventory. Verify with `python -X utf8 scripts/recut_integrity.py --verify`;
add `--upstream ../allmeta` to check exact upstream bytes.

Preparation checks: 141/141 app files match upstream bytes; 38/38 protected
originals match their starting hashes; 2/2 adapter corpus hashes, 4/4 historical
source hashes and 2/2 required webR package hashes verify. All archive Python
files parse. Synthetic helper checks exercised backup-name collisions and
success/failure summaries for both modes; these are tests of bookkeeping,
not numerical validation. The source-manifest check also rejects changed
recorded hashes. See RUN_PLAN_EXPECTED.md for the final source-file count.

RUN_PLAN.cmd uses inherited R_BIN/R_HOME/R_LIBS_USER/R_LIBS and the portable
R_ENVIRON_USER=NUL setting. No local installation path is published. Previous
quick/full results and outputs are renamed to the next *.prev-<n> folder before
running; .gitignore and the manifest exclude backups from publication.
The original runner and its expected-value checks are unchanged.

## Remaining scope and release identity

- The v1.1.0 archive DOI has not been assigned. The old archive DOI remains
  explicitly labelled v1.0.0; no new identifier was invented.
- The final numerical run and its tool-version warnings are recorded below.
  Preparation itself did not execute R, Node, Git, browser or cross-platform
  validation. Finalization used Python to inspect the supplied log, recompute
  summaries from its outputs, scan the archive and verify integrity.
- Browser usability, live webR and fresh cross-platform validation remain
  outside the recorded numerical run.
- The preparation scratch directory was outside archive/ and is not a release
  artifact. All temporary and preserved-run directories are excluded from
  publication by .gitignore; the final scan reports their exclusion.

## Preparation file inventory

The inventory below records preparation, before finalization. Paths are relative to archive/. Each new app file preserves upstream
bytes; its reason identifies the loader or dependency group. Original SHA-256
values are in RECUT_PROVENANCE.json; final hashes are in SOURCE_SHA256.json.

Added: **141**. Changed: **10**. Removed: **0**.

### Changed files

| Path | Why |
|---|---|
| `.gitignore` | Exclude every preserved *.prev-* run folder. |
| `.zenodo.json` | Version/date, release scope and validation status, preserve creators and old identifiers, add source release DOI. |
| `CHANGELOG.md` | v1.1.0 entry and clear historical v1.0.0 scope. |
| `CITATION.cff` | Version/date and allmeta source release identity; retain old DOI as a labelled v1.0.0 identifier. |
| `README.md` | New release section, source identity, historical baseline labels, recorded results and run instructions. |
| `app/dose-response-ma/index.html` | existing archived app file. |
| `app/hub/shared/results-export.js` | existing archived app file; script src in dose-response-ma/index.html. |
| `app/shared/build-info.js` | existing archived app file; script src in dose-response-ma/index.html. |
| `app/shared/forced-colors.css` | existing archived app file; link href in dose-response-ma/index.html. |
| `app/shared/ma-core.js` | existing archived app file; script src in dose-response-ma/index.html. |

### Added files

| Path | Why |
|---|---|
| `RECUT_NOTES.md` | Build method, exact file inventory, checks, limitations and remaining scope. |
| `RECUT_PROVENANCE.json` | Source identities, original hashes, dependency reasons and extras applicability. |
| `RUN_PLAN.cmd` | Portable external quick/full validation, computed summaries and manifest checks. |
| `RUN_PLAN_EXPECTED.md` | Per-command expectations, prerequisites, variables and second-pass instructions. |
| `SOURCE_SHA256.json` | New regenerated archive-wide source integrity manifest. |
| `app/dose-response-ma/validate/.gitattributes` | validation provenance accompanying adapter. |
| `app/dose-response-ma/validate/MANIFEST.json` | validation provenance accompanying adapter. |
| `app/dose-response-ma/validate/README.md` | validation provenance accompanying adapter. |
| `app/dose-response-ma/validate/adapter.js` | script src in dose-response-ma/index.html. |
| `app/dose-response-ma/validate/corpus/paper_values.json` | adapter corpus in dose-response-ma/index.html. |
| `app/dose-response-ma/validate/corpus/reference.json` | adapter corpus in dose-response-ma/index.html. |
| `app/hub/shared/analysis-lifecycle.js` | script src in dose-response-ma/index.html. |
| `app/hub/shared/plot-export.js` | script src in dose-response-ma/index.html. |
| `app/hub/shared/vendor/jspdf.min.js` | script-relative URL in hub/shared/plot-export.js. |
| `app/r-shiny/shinylive/webr/R.js` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/R.wasm` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/libRblas.so` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/libRlapack.so` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/library.data.gz` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/library.js.metadata` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/repo/bin/emscripten/contrib/4.5/dosresmeta_2.2.0.tgz` | live R package dependency: dosresmeta. |
| `app/r-shiny/shinylive/webr/repo/bin/emscripten/contrib/4.5/mixmeta_1.2.2.tgz` | live R package dependency: mixmeta. |
| `app/r-shiny/shinylive/webr/repo/manifest.json` | webR package manifest. |
| `app/r-shiny/shinylive/webr/vfs/etc/fonts/fonts.conf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/etc/ssl/cert.pem` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/doc.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/doc.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/demo.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/demo.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/compiler/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/compiler/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/compiler/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/compiler/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/datasets/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/datasets/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/datasets/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/datasets/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/afm.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/afm.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/demo.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/demo.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/enc.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/enc.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/fonts.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/fonts.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/libs.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/libs.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/graphics/demo.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/graphics/demo.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/graphics/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/graphics/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/graphics/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/graphics/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/doc.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/doc.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/methods/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/methods/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/methods/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/methods/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/parallel.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/parallel.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/splines/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/splines/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/splines/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/splines/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/demo.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/demo.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/doc.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/doc.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats4/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats4/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats4/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats4/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tcltk.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tcltk.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tools/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tools/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tools/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tools/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/translations.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/translations.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/translations/DESCRIPTION` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/doc.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/doc.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/misc.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/misc.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/webr/help.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/webr/help.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/webr/html.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/webr/html.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/share.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/share.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-Bold.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-BoldItalic.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-Italic.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-Regular.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSansMono-Bold.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSansMono-Regular.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-Bold.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-BoldItalic.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-Italic.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-Regular.ttf` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/gdal.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/gdal.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/proj.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/proj.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/udunits.data.gz` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/udunits.js.metadata` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/var/cache/fontconfig/3830d5c3ddfd5cd38a049b759396e72e-le32d8.cache-9` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/vfs/var/cache/fontconfig/CACHEDIR.TAG` | webR lazy virtual filesystem. |
| `app/r-shiny/shinylive/webr/webr-worker.js` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/webr-worker.js.map` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/webr.cjs` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/webr.cjs.map` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/webr.mjs` | webR runtime dependency. |
| `app/r-shiny/shinylive/webr/webr.mjs.map` | webR runtime dependency. |
| `app/shared/alm-validate.js` | script src in dose-response-ma/index.html. |
| `app/shared/webr-runner.js` | script src in dose-response-ma/index.html; script-relative URL in shared/alm-validate.js. |
| `scripts/recut_integrity.py` | Regenerate/verify hashes while protecting original validation files. |
| `scripts/release_support.py` | Preserve prior run directories and print actual counts without changing original validation. |
| `validation-plus/README.md` | Document that numerical extras and a plus count are not applicable. |

### Removed files

None.

### Unchanged existing app files

- `app/hub/shared/a11y-landmarks.js` (recopied; identical to the original archive).
- `app/hub/shared/chart-export-auto.js` (recopied; identical to the original archive).
- `app/shared/dose-response.js` (recopied; identical to the original archive).


## Tool-version deviation (coordinator, 2026-10-22)

The coordinator added `reproduce.py --allow-version-mismatch` to both
quick and full RUN_PLAN.cmd calls. Both final-log warnings list the same
eight deviations:

| Tool | Observed | Pinned |
|---|---|---|
| node | 24.16.0 | 24.15.0 |
| contourpy | 1.3.3 | 1.4.0 |
| fonttools | 4.63.0 | 4.66.1 |
| kiwisolver | 1.5.0 | 1.5.1 |
| numpy | 2.4.6 | 2.4.4 |
| packaging | 26.2 | 26.3 |
| pillow | 12.2.0 | 12.3.0 |
| pyparsing | 3.3.2 | 3.3.3 |

The recorded environment is R 4.6.0 (dosresmeta 2.2.0, rms 8.1.1,
mvmeta 1.0.3, mixmeta 1.2.2), Node 24.16.0, Python 3.13.13, Windows AMD64.
Pins, expected values, numerical checks, tolerances and corpus are unchanged.
This is a successful Windows numerical run with disclosed version deviations.

## Finalize (2026-10-22)

Evidence is the final `../run_plan.log`, copied byte-for-byte except for
four local account-root redactions to
[provenance/run_plan-2026-10-22-release.log](provenance/run_plan-2026-10-22-release.log).
Each account-root prefix becomes `<LOCAL>\`; the remaining relative suffix,
line endings, warnings, results and timing are preserved. The sibling
`../run_plan.exit` contains `RUN_EXIT 0`. Earlier attempt logs are not evidence.

Exact final-log summaries:

```text
ORIGINAL quick: 137/137 combinations agree
ORIGINAL quick: 124/124 fitted combinations agree; 13/13 matched refusals
ORIGINAL quick: 9/9 paper numbers reproduced
ORIGINAL full: 724/724 combinations agree
ORIGINAL full: 576/576 fitted combinations agree; 148/148 matched refusals
ORIGINAL full: 49/49 paper numbers reproduced
EXTRAS: N/A - PR #161 usability only; no numerical plus suite or N/N count
```

**Expected-count differences: none in the numerical run.** The log verifies
191/191 source files before and after that run, exactly as originally expected.
The final source manifest additionally covers the redacted log and publication
scan ledger; its post-finalization count is recorded in the verifier transcript
below. This inventory increase does not alter an expected numerical value.

The release date is corrected in CITATION.cff, .zenodo.json, CHANGELOG.md,
README.md, these notes and RECUT_PROVENANCE.json. Historical v1.0.0 artifacts,
upstream release metadata, app bytes and all protected originals are preserved.
RUN_PLAN_EXPECTED.md now separates original expectations from observed results
and shows the coordinator's actual version-mismatch flags. The extras README
records the final applicability result.

| Item | Static or dynamic | Evidence / validation |
|---|---|---|
| Release identity and release date | Static supplied release metadata | TASK_finalize2.md; existing source identifiers retained |
| Numerical results and environment | Dynamic recorded execution | Final release log; Python summaries recomputed from fresh stats and unchanged expectations |
| Expected values, tolerances and corpus | Protected static inputs | Original hashes, adapter corpus hashes and upstream byte comparison |
| Source inventory and privacy ledger | Dynamic on-disk inspection | Regenerated Python manifests and publication-tree scan |
| Historical paper, figures and screenshots | Static v1.0.0 artifacts | Protected-original SHA-256 checks |
| Browser usability, live webR and new cross-platform runs | Not measured by this run | No new result claimed |

### Publication scan and actions

The [per-hit ledger](provenance/publication-scan-2026-10-22.tsv) lists every
match with file, view, zero-based byte offset, byte length, one-based line,
category, action and reason. Locations identify the original bytes without
duplicating private values in this report. Raw-file line numbers for binaries
count newline bytes; expanded-view offsets refer to the decompressed byte
stream (including the tar stream for package archives).

The scan covers all **194 non-ignored archive files**, including binary files,
the manifest, published log and the ledger itself. It also inspects the
decompressed contents of **49 gzip/package files**. Git-ignore scope was
evaluated with Python pathspec, checked against the archive manifest inventory,
and cross-checked against the existing Git index using Python; no Git executable
was run. No tracked file is hidden by an ignore rule.

There are **406 raw-file matches**, **2687 expanded-content matches**, and
**12 matches removed from the input log** by its four account-root redactions.
All **3105 matches** have ledger entries and actions. Of these, **3046** are
in verbatim upstream files, **29** are public author/repository identities or
an HTTP agent option in archive-owned files, and **18** are non-sensitive
workflow syntax, public automation identity or incidental image-byte matches.
Those public references and code identifiers are retained. No private account,
host name or credential was identified in archive-owned published content.

The path, supplied account-name, e-mail-like and credential-marker patterns
were scanned across the whole byte stream. Account fragments were also checked
without case sensitivity; the generic capitalized account-word pattern was
checked literally. E-mail-like syntax deliberately includes false positives
such as action versions and binary sequences. Every result remains listed.
The credential-marker matches include public certificate headers, task module
substrings in source maps and incidental binary/documentation patterns;
no complete credential or private-key header was identified.

All verbatim upstream matches are preserved and listed below. These include
the runtime's virtual home paths, a third-party image's build-path metadata
inside the compressed library, documented example paths, public maintainer
addresses, the public trust store and incidental pattern matches. They are
upstream provenance, not this runner's private installation paths. All 141
copied app files are checked against the supplied allmeta checkout after
finalization.

### Verbatim upstream files with scan matches

| File | Raw + expanded matches | Action |
|---|---:|---|
| `app/dose-response-ma/validate/MANIFEST.json` | 1 | Preserve byte-identical upstream copy. |
| `app/dose-response-ma/validate/README.md` | 1 | Preserve byte-identical upstream copy. |
| `app/dose-response-ma/validate/adapter.js` | 2 | Preserve byte-identical upstream copy. |
| `app/hub/shared/vendor/jspdf.min.js` | 14 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/R.js` | 51 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/R.wasm` | 60 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/library.data.gz` | 1778 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/library.js.metadata` | 7 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/repo/bin/emscripten/contrib/4.5/dosresmeta_2.2.0.tgz` | 5 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/repo/bin/emscripten/contrib/4.5/mixmeta_1.2.2.tgz` | 4 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/etc/fonts/fonts.conf` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/etc/ssl/cert.pem` | 146 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/doc.data.gz` | 85 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/help.data.gz` | 2 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/base/html.data.gz` | 2 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/fonts.data.gz` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/help.data.gz` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grDevices/libs.data.gz` | 8 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/grid/html.data.gz` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/parallel.data.gz` | 4 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/help.data.gz` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/stats/html.data.gz` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tcltk.data.gz` | 5 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/tools/html.data.gz` | 5 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/translations.data.gz` | 671 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/translations/DESCRIPTION` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/doc.data.gz` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/library/utils/html.data.gz` | 8 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/lib/R/share.data.gz` | 26 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-BoldItalic.ttf` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-Italic.ttf` | 3 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSans-Regular.ttf` | 5 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-BoldItalic.ttf` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-Italic.ttf` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/fonts/NotoSerif-Regular.ttf` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/gdal.data.gz` | 11 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/vfs/usr/share/proj.data.gz` | 80 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/webr-worker.js` | 3 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/webr-worker.js.map` | 18 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/webr.cjs` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/webr.cjs.map` | 13 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/webr.mjs` | 1 | Preserve byte-identical upstream copy. |
| `app/r-shiny/shinylive/webr/webr.mjs.map` | 13 | Preserve byte-identical upstream copy. |
| `app/shared/build-info.js` | 1 | Preserve byte-identical upstream copy. |

### Archive-owned scan matches and redactions

| File | Matches | Action |
|---|---:|---|
| `../run_plan.log` | 12 | Account-root prefix replaced with local-root marker; numerical text and suffix preserved. |
| `.github/workflows/devcontainer.yml` | 2 | Action version, environment-variable reference or public automation identity. |
| `.github/workflows/reproduce.yml` | 17 | Action version, environment-variable reference or public automation identity; Published author or repository identity; retain working citations and attribution. |
| `.zenodo.json` | 3 | Published author or repository identity; retain working citations and attribution. |
| `CHANGELOG.md` | 1 | Published author or repository identity; retain working citations and attribution. |
| `CITATION.cff` | 3 | Published author or repository identity; retain working citations and attribution. |
| `LICENSE` | 1 | Published author or repository identity; retain working citations and attribution. |
| `README.md` | 10 | Published author or repository identity; retain working citations and attribution. |
| `RECUT_PROVENANCE.json` | 1 | Published author or repository identity; retain working citations and attribution. |
| `SOURCE_SHA256.json` | 1 | Published author or repository identity; retain working citations and attribution. |
| `analysis/make_outputs.py` | 1 | Published author or repository identity; retain working citations and attribution. |
| `bench/install_r_packages.R` | 1 | HTTP agent option identifier, not a local account. |
| `docs/paper.md` | 4 | Published author or repository identity; retain working citations and attribution. |
| `docs/screenshots/step3.png` | 1 | Incidental pattern in compressed image bytes; original image unchanged. |
| `docs/screenshots/step4.png` | 1 | Incidental pattern in compressed image bytes; original image unchanged. |

### Publication exclusions

No preserved-run or temporary directory is in the non-ignored publication tree.
.gitignore covers results, outputs, preserved run folders and logs, local
checkpoints, temporary directories and scratch files. The integrity script
was aligned with the added exclusions. A Python fixture contract verified that
these paths are ignored and omitted from source hashes, while ordinary source
files remain included. The runtime's upstream virtual-filesystem cache is a
required app asset and remains published unchanged.

Publish the non-ignored archive source tree, not a zip of the working directory.
The sibling checkout, input logs, earlier attempts and finalization scratch
directory are outside archive/ and are not publication inputs.

### Final Python verification

Run from archive/ after the documentation and provenance updates. The actual
last lines of `python -X utf8 scripts/recut_integrity.py --write --upstream ../allmeta`
and `python -X utf8 scripts/recut_integrity.py --verify --upstream ../allmeta`
were:

```text
Wrote SOURCE_SHA256.json: 193 files
Protected originals: 38/38 byte-identical
Upstream app bytes: 141/141 identical
Adapter corpus manifest: 2/2 verified
Historical source files: 4/4 verified; generated-run hashes are provenance
webR package manifest (adapter dependency closure): 2/2 verified
SOURCE_SHA256: 193/193 files verified
```

Both commands exited 0. The final source manifest covers 193 files; the
manifest itself is the 194th non-ignored publication file. The increase from
the logged 191 source files is exactly the two added provenance artifacts.
After recording this transcript, the manifest was regenerated and verified
again to include this final text.

The Python quick/full summary checks passed against the untouched expected
JSON, extras applicability passed, archive Python syntax parsed, and the
publication-scope and temporary-exclusion contract passed. Release date,
source commit/DOIs, exact logged numerical counts, raw-log transformation,
original-file hashes and upstream app bytes were checked a second time.
R, Node, Git and browser executables were not run during finalization.
