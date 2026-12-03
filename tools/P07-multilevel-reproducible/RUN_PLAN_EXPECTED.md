# Windows run plan: expected results

Run `RUN_PLAN.cmd` from the archive root with existing Python, Node, R and Chrome. The plan does not install packages or publish anything. It stops at the first failed command. The supplied release run dated **2026-10-21** on allmeta **1cb3f84** passed every stage; see [the redacted log](provenance/run_plan-2026-10-21-release.log). TASK_provfix.md corrects the date and identifies the final run after blob recopy; TASK_finalize.md supplies the commit. Neither is stamped in the log. The table retains the same acceptance counts and records the observed release results.

`REPLAY_PORT` selects the local HTTP port for `validation-plus/replay.mjs` and `bench/ui_smoke.mjs`. It defaults to `8000` when unset. If that port is occupied, set an available port before running the plan, for example `set REPLAY_PORT=8765` in Command Prompt. `RUN_PLAN.cmd` preserves an existing value; both wrappers use the selected port for their loopback origin and listener.

| Label | Release observation / repeat-run requirement |
|---|---|
| 00 Local environment | Local environment scope established. |
| 01 R executable path | Existing R 4.6.0 selected through R_BIN or PATH. |
| 02 R personal libraries | R_LIBS_USER inherited when supplied. |
| 03 Shared R libraries | R_LIBS inherited when supplied. |
| 04 Ignore personal R environ | R_ENVIRON_USER=NUL set. |
| 05 CR2 library | Optional CR2_R_LIB appended to R_LIBS_USER; installed clubSandwich must be 0.7.0. |
| 06 Playwright | Existing Playwright module selected; no junction/download required for the wrappers. |
| 07 Integrity before execution | RECUT INTEGRITY PASS; release copies, original-file hashes and corpus pins agree. |
| 08 Runtime preflight | PREFLIGHT PASS; Rscript/Node on PATH, all command targets and Python native imports available. A Pillow DLL import failure is a blocker, not a pass. |
| 09 R package versions | R ENVIRONMENT PASS: R 4.6.0; metafor 5.2.1 (=5.2-1), metadat 1.6.0, clubSandwich 0.7.0, jsonlite 2.0.0. |
| 10 Original R refit | 44 reference configurations refitted in rerun/; original corpus copied there. |
| 11 Enter original rerun | Current directory becomes rerun/. |
| 12 Updated whole-page original run | 44/44 browser configurations run; 0 page errors. Writes rerun/app-patched.json from the release page. |
| 13 Return to archive | Current directory returns to the archive root. |
| 14 Original comparison | RERUN PASS: **528/528** checks; no page errors. Original comparator/tolerances unchanged. |
| 15 Stage extras | STAGED: rerun/plus. The plan first retains any previous stage under the first unused plus.prev-N name; the staging script still refuses an existing stage. |
| 16 Extras numerical | 65 configurations, complete=true, checks=passed=3835, no failures; 130/130 profile limits interior; likelihood gate 65/65. |
| 17 Print extras numerical total | EXTRAS NUMERICAL: **3835/3835** checks pass. |
| 18 Browser contracts | ORIGINAL REPLAY **528/528** and EXTRAS REPLAY **10749/10749**; empty failure arrays, state restored, no missing assets/page errors/external requests. |
| 19 Historical output reproduction | **52/52** paper-value assertions and **528/528** historical final checks; **506/528** historical pre-fix checks are intentional. Outputs written only to rerun/historical-outputs/. |
| 20 Integrity after execution | RECUT INTEGRITY PASS; execution has not changed the archived sources/references. |
| 21 Regenerate integrity manifests | MANIFESTS REGENERATED; deterministic app/source inventories, no tolerance/reference changes. Step 20 must pass first. |
| 22 Full archive verifier | ARCHIVE INTEGRITY/HISTORICAL REPRODUCTION PASS, including table/image byte reproducibility and unchanged historical 20/20 UI smoke evidence. This does not substitute for steps 12-18. |
| 23 Finish | RUN_PLAN_COMPLETE and exit code 0, only after all preceding steps pass. |

Sources: v1.0.0 README/expected assertions/original comparator; APP.txt (paper 7, PR #151); `validation-plus/validate/MANIFEST-plus.json`; unchanged upstream `numerical-plus.json` and `plus-evidence/replay-plus.json`. The original 528 comprises 44 configurations times 12 checks. The numerical extras comprise 65 times 59 = 3,835. Browser extras comprise 65 times 165 plus 24 refusal checks = 10,749. The 21 synthetic regime configurations are labelled fixtures.

Node engine profiling may take several minutes; the replay wrapper has a 35-minute watchdog (the upstream test uses 30 minutes). The original R refit may also take time. Browser contract execution is the E2E gate for this recut; the entire upstream test suite and optional live-webR tier are not claimed to run.

Preserve logs and `rerun/` for the second pass. If repeating the plan, rename the previous `rerun/plus` directory first. Do not relax tolerances, replace expected data, or re-pin source references to obtain a pass.

Release identifiers are resolved: allmeta v1.8.0, commit 1cb3f8409c7af75ed41f7e1811f9c502f900fc79, DOI 10.5281/zenodo.23515177 (concept DOI 10.5281/zenodo.20516880).

## Environment setup

Set these variables in Command Prompt before RUN_PLAN.cmd; values are existing local installation directories, never archive defaults. Python and Node must already be on PATH. The plan does not install anything.

| Variable | Purpose |
|---|---|
| R_BIN | Optional existing R 4.6.0 bin directory, prepended to PATH. Omit if Rscript is already on PATH. |
| R_LIBS_USER | Optional semicolon-separated existing personal R libraries. |
| R_LIBS | Optional semicolon-separated shared R libraries. |
| CR2_R_LIB | Optional existing library containing clubSandwich 0.7.0; appended to R_LIBS_USER. Omit if already discoverable. |
| PLAYWRIGHT_MODULE | Optional existing Playwright package directory; otherwise the wrappers use normal module resolution. |
| REPLAY_PORT | Local loopback port, defaults to 8000; an explicitly supplied available port is preserved. |
| R_ENVIRON_USER | Set to NUL by the plan for reproducibility. |

Use the package versions in stage 09. Missing or incorrect dependencies fail the preflight/package gate. Existing Chrome must be available to Playwright.

## Final Git-blob gate

From the enclosing task folder, run FINAL_BLOBS.cmd using existing Python and Git. It reads COPY_MAP.json, checks full release/tag identity, copies all 216 files with binary subprocess output from the pinned commit, and verifies bytes before reporting BLOB PASS 216/216. It then refreshes source-copy provenance hashes and invokes:

~~~text
python -X utf8 -B analysis/recut.py manifest
python -X utf8 -B analysis/recut.py verify
python -X utf8 -B analysis/verify_archive.py
~~~

These commands run inside archive/. The helper rejects non-line-ending source drift, path traversal, missing/duplicate mappings, changed protected original files, and pin mismatches. A failure exits nonzero and never prints FINAL_BLOBS_COMPLETE. This gate is assigned to the human-side runner because Git and native image libraries cannot run in the editing sandbox. It does not change expected values, references, tolerances or count contracts.
