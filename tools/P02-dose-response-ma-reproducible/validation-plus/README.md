# Additional validation for v1.1.0

There is no numerical plus suite for this app. The task's APP.txt identifies
allmeta PR #161 as a usability update (input refusals, no number changes).
The v1.8.0 dose-response-ma/validate directory contains no plus files, plus
corpus, generators, or plus reference values. No numerical extras count was
stated, so a numerical plus-count placeholder is not applicable and is not
used as a result.

The original validation still checks the model grid against dosresmeta 2.2.0
with rms 8.1-1, mvmeta 1.0.3 and mixmeta 1.2.2. Although APP.txt also mentions
metafor, it is not loaded by this archive's original reference scripts and has
no version pin here. No new package requirement or numerical test is invented.

From the archive root, run:

```cmd
python -X utf8 scripts/release_support.py extras
```

This reports `EXTRAS: N/A`, not a passing numerical test count. Run
`RUN_PLAN.cmd` for the unchanged original quick and full numerical validation.
Expected full result: 724/724 combinations, including 576 fitted combinations
and 148 matched refusals, and 49/49 paper numbers.
The 2026-10-22 release run observed those counts exactly; quick validation
also passed 137/137 combinations and 9/9 paper numbers. The log reports
`EXTRAS: N/A - PR #161 usability only; no numerical plus suite or N/N count`.
See [release evidence](../provenance/run_plan-2026-10-22-release.log) and
[tool-version deviations](../RECUT_NOTES.md). The numerical release run
does not exercise the new usability refusal cases.
