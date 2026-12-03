"""Regenerate or verify archive hashes, protected originals, and shipped app data."""
import argparse
import hashlib
from fnmatch import fnmatchcase
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "SOURCE_SHA256.json"
EDITABLE_ORIGINALS = {".zenodo.json", "CITATION.cff", "README.md", "CHANGELOG.md", ".gitignore"}
EXCLUDED_DIRS = {".git", "__pycache__", ".venv", "venv", "results", "outputs",
                 "tmp", "temp", ".tmp", ".temp", ".finalize2"}
PROVENANCE = ROOT / "RECUT_PROVENANCE.json"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inventory():
    return {
        p.relative_to(ROOT).as_posix(): digest(p)
        for p in sorted(ROOT.rglob("*"))
        if p.is_file()
        and not any(part in EXCLUDED_DIRS or ".prev-" in part or fnmatchcase(part, "recut_checks_*")
                    for part in p.relative_to(ROOT).parts)
        and p.name != "PROGRESS.md"
        and p != MANIFEST
        and p.suffix not in {".pyc", ".sqlite", ".tmp"}
        and not p.name.startswith("_full_")
    }


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def verify_inputs(provenance, upstream=None):
    protected = {
        p: h for p, h in provenance["original_sha256"].items()
        if not p.startswith("app/") and p not in EDITABLE_ORIGINALS
    }
    for name, expected in protected.items():
        p = ROOT / name
        require(p.is_file() and digest(p) == expected, "Protected original changed: " + name)
    print(f"Protected originals: {len(protected)}/{len(protected)} byte-identical")
    app_root = ROOT / "app"
    actual = {p.relative_to(app_root).as_posix() for p in app_root.rglob("*") if p.is_file()}
    require(actual == set(provenance["app_dependencies"]), "App dependency inventory differs")
    if upstream is not None:
        for name in provenance["app_dependencies"]:
            source = upstream / name
            require(source.is_file() and source.read_bytes() == (app_root / name).read_bytes(),
                    "Upstream byte mismatch: " + name)
        print(f"Upstream app bytes: {len(actual)}/{len(actual)} identical")
    manifest = json.loads((app_root / "dose-response-ma/validate/MANIFEST.json").read_text())
    for row in manifest["files"]:
        p = app_root / "dose-response-ma" / row["path"]
        require(p.is_file() and digest(p) == row["sha256"] and p.stat().st_size == row["bytes"],
                "Packaged corpus mismatch: " + row["path"])
    print(f"Adapter corpus manifest: {len(manifest['files'])}/{len(manifest['files'])} verified")
    # 'sources' describes the published v1.0.0 run. New R outputs may differ by
    # platform and must not be compared to historical raw-output hashes.
    sources = [row for row in manifest["sources"] if row["path"] in protected]
    for row in sources:
        require(digest(ROOT / row["path"]) == row["sha256"],
                "Historical source mismatch: " + row["path"])
    print(f"Historical source files: {len(sources)}/{len(sources)} verified; generated-run hashes are provenance")
    base = app_root / "r-shiny/shinylive/webr"
    manifest = json.loads((base / "repo/manifest.json").read_text())
    records = {r["package"]: r for r in manifest["packages"]}
    closure = set()
    def visit(name):
        if name in closure or name not in records:
            return
        closure.add(name)
        for dep in records[name].get("dependencies", []):
            visit(dep)
    for name in ("dosresmeta", "mixmeta"):
        visit(name)
    require(closure == set(provenance["webr_packages"]), "webR package closure differs")
    for name in sorted(closure):
        row = records[name]
        p = base / row.get("path", "repo/" + manifest["layout"] + row["file"])
        require(p.is_file() and digest(p) == row["sha256"] and p.stat().st_size == row["bytes"],
                "webR package mismatch: " + name)
    print(f"webR package manifest (adapter dependency closure): {len(closure)}/{len(closure)} verified")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--write", action="store_true")
    group.add_argument("--verify", action="store_true")
    parser.add_argument("--upstream", type=Path, help="Optional allmeta v1.8.0 checkout for exact byte comparison")
    args = parser.parse_args()
    provenance = json.loads(PROVENANCE.read_text())
    verify_inputs(provenance, args.upstream)
    current = inventory()
    if args.write:
        data = {"schema": "archive-source-sha256-v1", "archive_version": "1.1.0",
                "upstream": provenance["upstream"], "files": current}
        MANIFEST.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8", newline="\n")
        print(f"Wrote SOURCE_SHA256.json: {len(current)} files")
    else:
        recorded = json.loads(MANIFEST.read_text())
        require(recorded["upstream"] == provenance["upstream"], "Manifest upstream identity differs")
        require(recorded["archive_version"] == provenance["archive_version"], "Manifest release differs")
        expected = recorded["files"]
        different = sorted(p for p in set(current) | set(expected) if current.get(p) != expected.get(p))
        require(not different, "SOURCE_SHA256 mismatch: " + ", ".join(different))
        print(f"SOURCE_SHA256: {len(current)}/{len(current)} files verified")


if __name__ == "__main__":
    main()
