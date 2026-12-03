"""Portable recut staging, integrity and report gates (Python standard library)."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
EXCLUDED = {".git", "__pycache__", "node_modules", "rerun", "outputs"}
def read(path):
    return json.loads(path.read_text(encoding="utf-8"))
def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def dump(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False, allow_nan=False)+"\n", encoding="utf-8")
def files(root):
    for folder, dirs, names in os.walk(root):
        dirs[:] = sorted(d for d in dirs if d not in EXCLUDED and not d.startswith(".verify-"))
        for name in sorted(names):
            p = Path(folder) / name
            if name not in {"SOURCE_SHA256.json", "PROGRESS.md"}:
                yield p
def app_hashes():
    return {p.relative_to(ROOT/"app").as_posix(): digest(p)
            for p in sorted(files(ROOT/"app")) if p.name != "app-sha256.json"}
def source_hashes():
    return {p.relative_to(ROOT).as_posix(): digest(p) for p in sorted(files(ROOT))}
def regenerate():
    dump(ROOT/"app/app-sha256.json", app_hashes())
    dump(ROOT/"SOURCE_SHA256.json", source_hashes())
    print("MANIFESTS REGENERATED (integrity only, not a validation pass)")
def require(condition, message):
    if not condition:
        raise SystemExit("FAIL: " + message)
def verify_pins(base, name):
    manifest = read(base/"validate"/name)
    for record in manifest["files"]:
        p = base/record["path"]
        require(p.is_file(), "missing pinned file: " + str(p))
        require(digest(p) == record["sha256"] and p.stat().st_size == record["bytes"],
                "pin mismatch: " + str(p))
    return len(manifest["files"])
def verify():
    require(app_hashes() == read(ROOT/"app/app-sha256.json"), "app manifest mismatch")
    require(source_hashes() == read(ROOT/"SOURCE_SHA256.json"), "source manifest mismatch")
    provenance = read(ROOT/"RECUT_PROVENANCE.json")
    for name, expected in provenance["original_validation_sha256"].items():
        require(digest(ROOT/name) == expected, "original validation changed: " + name)
    for name, record in provenance["candidate_app_files"].items():
        require(digest(ROOT/"app"/name) == record["sha256"], "candidate copy changed: " + name)
    for name, expected in provenance["extras_source_sha256"].items():
        require(digest(ROOT/"validation-plus"/name) == expected, "upstream extras changed: " + name)
    count = 0
    for base in (ROOT/"app/multilevel-ma", ROOT/"validation-plus"):
        for name in ("MANIFEST.json", "MANIFEST-plus.json"):
            count += verify_pins(base, name)
    # Verify both independent JavaScript pin arrays, not just the JSON manifests.
    import re
    for base in (ROOT/"app/multilevel-ma", ROOT/"validation-plus"):
        for script, manifest in (("plus-pins.js", "MANIFEST-plus.json"), ("adapter.js", "MANIFEST.json")):
            text = (base/"validate"/script).read_text(encoding="utf-8")
            expected = read(base/"validate"/manifest)["files"]
            for r in expected:
                require(r["path"] in text and r["sha256"] in text, "missing independent JS pin")
    plus = read(ROOT/"validation-plus/validate/MANIFEST-plus.json")
    require((plus["configurations"], plus["checks"], plus["numericalChecks"]) == (65,10749,3835),
            "unexpected extras count contract")
    a = read(ROOT/"data/corpus.json")
    b = read(ROOT/"app/multilevel-ma/validate/corpus/corpus.json")
    require(a == b, "candidate original corpus differs from archive data")
    require((ROOT/"data/dataset-disposition.csv").read_bytes() ==
            (ROOT/"validation-plus/validate/dataset-disposition-plus.csv").read_bytes(),
            "extras dataset disposition differs")
    web = ROOT/"app/r-shiny/shinylive/webr"
    wm = read(web/"repo/manifest.json")
    packages = {r["package"]: r for r in wm["packages"]}
    visited = set()
    def check_package(name):
        if name in visited:
            return
        visited.add(name)
        r = packages[name]
        p = web/r.get("path", "repo/"+wm["layout"]+r["file"])
        require(p.is_file() and digest(p) == r["sha256"] and p.stat().st_size == r["bytes"],
                "webR package mismatch: "+name)
        for dependency in r.get("dependencies", []):
            if dependency in packages:
                check_package(dependency)
    check_package("metafor")
    print(f"RECUT INTEGRITY PASS: {len(app_hashes())} app hashes; {len(source_hashes())} source hashes; "
          f"{count} validation pins; {len(visited)} webR package pins; original validation inputs unchanged.")
def stage():
    verify()
    destination = ROOT/"rerun/plus"
    # A rerun must not silently resume old generated R references or old reports.
    require(not destination.exists(), "rerun/plus already exists; retain it under another name before a fresh run")
    shutil.copytree(ROOT/"validation-plus/validate", destination/"validate")
    shutil.copyfile(ROOT/"app/multilevel-ma/plus-engine.js", destination/"plus-engine.js")
    (destination/"validate/numerical-plus.json").unlink()
    print("STAGED: rerun/plus; upstream scripts unchanged and relative paths preserved.")
def report():
    r = read(ROOT/"rerun/plus/validate/numerical-plus.json")
    require(r["complete"] and r["checks"] == r["passed"] == 3835 and not r["failed"],
            "extras numerical checks incomplete/failed")
    require(r["bounds"]["limits"] == r["bounds"]["interior"] == 130 and not r["bounds"]["atDefaultBound"],
            "profile-bound gate failed")
    require(r["likelihood"]["configurations"] == 65 and not r["likelihood"]["engineLower"],
            "likelihood gate failed")
    print(f"EXTRAS NUMERICAL: {r['passed']}/{r['checks']} checks pass; 130/130 profile limits interior.")
def preflight():
    require(Path.cwd().resolve() == ROOT, "run from archive root")
    for name in ("Rscript", "node"):
        require(shutil.which(name) is not None, name + " missing from PATH")
    for name in ("bench/rerun_reference.R", "bench/run-app.mjs", "bench/compare_rerun.py",
                 "validate.R", "validation-plus/replay.mjs", "data/corpus.json"):
        require((ROOT/name).is_file(), "missing command/input: " + name)
    from PIL import Image
    import matplotlib
    import yaml
    print("PREFLIGHT PASS: command targets, inputs and Python native imports available.")
if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=["manifest", "verify", "stage", "report-plus", "preflight"])
    args = parser.parse_args()
    {"manifest":regenerate, "verify":verify, "stage":stage, "report-plus":report, "preflight":preflight}[args.command]()
