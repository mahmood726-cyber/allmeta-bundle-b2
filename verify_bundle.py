#!/usr/bin/env python3
"""Verify this bundle archive (Python 3 standard library only).

Checks:
  1. every file listed in MANIFEST.sha256 exists and has the listed SHA-256;
  2. no file in the folder is missing from MANIFEST.sha256 (the .git directory
     and MANIFEST.sha256 itself are not listed);
  3. for each tool in SOURCES.json, the number of files under its folder equals
     the recorded file count.
Run from anywhere:  python verify_bundle.py [bundle folder]
Exit status 0 = all checks pass; 1 = any problem (each problem is printed).
"""
import hashlib
import json
import os
import sys


def main():
    root = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__)))
    if os.name == "nt" and not root.startswith("\\\\?\\"):  # allow paths longer than 260 characters
        root = "\\\\?\\" + root
    problems = []
    manifest_path = os.path.join(root, "MANIFEST.sha256")
    try:
        with open(manifest_path, "r", encoding="utf-8", newline="") as fh:
            lines = fh.read().split("\n")
    except OSError as exc:
        print("FAIL: cannot read MANIFEST.sha256:", exc)
        return 1
    listed = {}
    for n, line in enumerate(lines, 1):
        if not line:
            continue
        sha, sep, rel = line.partition("  ")
        if not sep or len(sha) != 64 or not rel:
            problems.append("malformed MANIFEST line %d: %r" % (n, line))
            continue
        if rel in listed:
            problems.append("duplicate MANIFEST entry: " + rel)
        listed[rel] = sha.lower()

    present = set()
    for dirpath, dirnames, filenames in os.walk(root):
        if dirpath == root and ".git" in dirnames:
            dirnames.remove(".git")
        for name in filenames:
            rel = os.path.relpath(os.path.join(dirpath, name), root).replace(os.sep, "/")
            if rel == "MANIFEST.sha256":
                continue
            present.add(rel)

    for rel in sorted(set(listed) - present):
        problems.append("missing file: " + rel)
    for rel in sorted(present - set(listed)):
        problems.append("file not in MANIFEST: " + rel)
    checked = 0
    for rel in sorted(set(listed) & present):
        h = hashlib.sha256()
        with open(os.path.join(root, *rel.split("/")), "rb") as fh:
            for block in iter(lambda: fh.read(1 << 20), b""):
                h.update(block)
        if h.hexdigest() != listed[rel]:
            problems.append("hash mismatch: " + rel)
        checked += 1

    try:
        with open(os.path.join(root, "SOURCES.json"), "r", encoding="utf-8") as fh:
            sources = json.load(fh)
        tools = sources["tools"]
    except (OSError, ValueError, KeyError, TypeError) as exc:
        problems.append("cannot read SOURCES.json tools: %s" % exc)
        tools = []
    if not tools:
        problems.append("SOURCES.json lists no tools")
    for t in tools:
        folder = t.get("folder", "")
        want = t.get("file_count")
        prefix = folder.rstrip("/") + "/"
        if not folder.startswith("tools/") or not isinstance(want, int):
            problems.append("bad SOURCES.json entry: %r" % t.get("paper"))
            continue
        got = sum(1 for rel in present if rel.startswith(prefix))
        if got != want:
            problems.append("%s: %d files under %s, SOURCES.json says %d" % (t.get("paper"), got, folder, want))
        else:
            print("ok  %-4s %s  %d files" % (t.get("paper"), folder, got))

    print("files hashed: %d of %d listed" % (checked, len(listed)))
    if problems:
        for p in problems:
            print("FAIL:", p)
        print("BUNDLE VERIFY FAIL (%d problems)" % len(problems))
        return 1
    print("BUNDLE VERIFY PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
