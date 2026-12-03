@echo off
echo === Begin local release environment
setlocal
echo === Use inherited R_BIN when supplied
if defined R_BIN set "PATH=%R_BIN%;%PATH%"
echo === Disable user R environ file
set "R_ENVIRON_USER=NUL"
echo === Verify source manifests before running
python -X utf8 scripts/recut_integrity.py --verify || exit /b 1
echo === Preserve previous quick and full run directories
python -X utf8 scripts/release_support.py backup || exit /b 1
echo === Original quick validation
python -X utf8 reproduce.py --allow-version-mismatch --quick || exit /b 1
echo === Print original quick N/N from fresh outputs
python -X utf8 scripts/release_support.py summary quick || exit /b 1
echo === Original full validation
python -X utf8 reproduce.py --allow-version-mismatch || exit /b 1
echo === Print original full N/N from fresh outputs
python -X utf8 scripts/release_support.py summary full || exit /b 1
echo === Extras applicability
python -X utf8 scripts/release_support.py extras || exit /b 1
echo === Verify source manifests after running
python -X utf8 scripts/recut_integrity.py --verify || exit /b 1
echo === Release run commands completed
endlocal
exit /b 0
