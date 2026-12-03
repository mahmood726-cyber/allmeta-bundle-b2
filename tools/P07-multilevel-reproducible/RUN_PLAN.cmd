@echo off
rem Run from the archive root. Stop on any failed command.
rem Configure existing dependencies as documented in RUN_PLAN_EXPECTED.md.
echo === 00 Local environment
setlocal
echo === 01 R executable path
if defined R_BIN set "PATH=%R_BIN%;%PATH%"
echo === 02 R personal libraries
rem R_LIBS_USER is inherited when supplied.
echo === 03 Shared R libraries
rem R_LIBS is inherited when supplied.
echo === 04 Ignore personal R environ
set R_ENVIRON_USER=NUL
echo === 05 CR2 library
if not defined CR2_R_LIB goto recut_cr2_ready
if defined R_LIBS_USER goto recut_cr2_append
set "R_LIBS_USER=%CR2_R_LIB%"
goto recut_cr2_ready
:recut_cr2_append
set "R_LIBS_USER=%R_LIBS_USER%;%CR2_R_LIB%"
:recut_cr2_ready
echo === 06 Playwright
rem PLAYWRIGHT_MODULE is inherited; otherwise normal module resolution applies.
if not defined REPLAY_PORT set REPLAY_PORT=8000
echo === 07 Integrity before execution
python -X utf8 -B analysis/recut.py verify
if errorlevel 1 exit /b 1
echo === 08 Runtime preflight
python -X utf8 -B analysis/recut.py preflight
if errorlevel 1 exit /b 1
echo === 09 R package versions
Rscript analysis/check_r_environment.R
if errorlevel 1 exit /b 1
echo === 10 Original R refit
Rscript bench/rerun_reference.R rerun
if errorlevel 1 exit /b 1
echo === 11 Enter original rerun
pushd rerun
if errorlevel 1 exit /b 1
echo === 12 Updated whole-page original run
node ../bench/run-app.mjs ../app
if errorlevel 1 exit /b 1
echo === 13 Return to archive
popd
if errorlevel 1 exit /b 1
echo === 14 Original comparison
python -X utf8 -B bench/compare_rerun.py
if errorlevel 1 exit /b 1
echo === 15 Preserve previous extras stage
set "RECUT_PLUS_ATTEMPT=1"
:recut_plus_find_backup
if not exist "rerun\plus" goto recut_plus_ready
if not exist "rerun\plus.prev-%RECUT_PLUS_ATTEMPT%" goto recut_plus_rename
set /a RECUT_PLUS_ATTEMPT+=1 >nul
goto recut_plus_find_backup
:recut_plus_rename
ren "rerun\plus" "plus.prev-%RECUT_PLUS_ATTEMPT%"
if errorlevel 1 exit /b 1
:recut_plus_ready
echo === 15 Stage extras
python -X utf8 -B analysis/recut.py stage
if errorlevel 1 exit /b 1
echo === 16 Extras numerical
node rerun/plus/validate/compare-plus.mjs
if errorlevel 1 exit /b 1
echo === 17 Print extras numerical total
python -X utf8 -B analysis/recut.py report-plus
if errorlevel 1 exit /b 1
echo === 18 Browser contracts
node validation-plus/replay.mjs
if errorlevel 1 exit /b 1
echo === 19 Historical output reproduction
python -X utf8 -B analysis/make_outputs.py --outputs rerun/historical-outputs
if errorlevel 1 exit /b 1
echo === 20 Integrity after execution
python -X utf8 -B analysis/recut.py verify
if errorlevel 1 exit /b 1
echo === 21 Regenerate integrity manifests
python -X utf8 -B analysis/recut.py manifest
if errorlevel 1 exit /b 1
echo === 22 Full archive verifier
python -X utf8 -B analysis/verify_archive.py
if errorlevel 1 exit /b 1
echo === 23 Finish
echo RUN_PLAN_COMPLETE
endlocal
exit /b 0
