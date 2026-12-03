"""Scan every non-ignored publication file, including binary files, fail on new hits."""
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
POLICY = ROOT / "provenance/publication-scan.json"

def publication_files(root):
    # The archive uses these simple rules only; fail if the ignore contract changes.
    rules = {x.strip() for x in (root / ".gitignore").read_text().splitlines()
             if x.strip() and not x.startswith("#")}
    expected = {"__pycache__/", "*.pyc", "PROGRESS.md", "rerun/", "node_modules/"}
    if rules != expected:
        raise ValueError("Review publication scanner against changed ignore rules")
    def fail_walk(error):
        raise error
    for folder, dirs, names in os.walk(root, onerror=fail_walk):
        dirs[:] = sorted(d for d in dirs if d not in {".git", "__pycache__", "rerun", "node_modules"})
        for name in sorted(names):
            if name != "PROGRESS.md" and not name.endswith(".pyc"):
                yield Path(folder) / name

def patterns():
    accounts = b"|".join([b"mah" + b"mo", b"Us" + b"er", b"BASE" + b"IMAGE", b"MAH" + b"MOOD"])
    markers = b"|".join([b"gh" + b"p_", b"github" + b"_pat_", b"s" + b"k-", b"AK" + b"IA", b"-----" + b"BEGIN"])
    return {
        "path": rb"[A-Za-z]:[\\/](?:Us[e]rs|Program Files|Projects)[\\/][^\s" + b'"<>' + rb"]*|/ho[m]e/[^\s" + b'"<>' + rb"]*|\\\\\?\\[^\s" + b'"<>' + rb"]*",
        "username": rb"(?<![A-Za-z0-9])(?:" + accounts + rb")(?![A-Za-z0-9])",
        "email": rb"(?<![A-Za-z0-9._%+-])[A-Za-z0-9._%+-]{1,64}@[A-Za-z0-9.-]{1,253}\.[A-Za-z]{2,24}",
        "token": markers,
        "hostname": rb"(?i)\bdesktop-[a-z0-9]+\b",
    }

def scan(root=ROOT):
    hits = []
    files = list(publication_files(root))
    compiled = {kind: re.compile(pattern) for kind, pattern in patterns().items()}
    for p in files:
        raw = p.read_bytes()
        for kind, regex in compiled.items():
            for match in regex.finditer(raw):
                start = raw.rfind(b"\n", 0, match.start()) + 1
                end = raw.find(b"\n", match.end())
                line_bytes = raw[start:end if end >= 0 else len(raw)].rstrip(b"\r")
                hits.append({"file": p.relative_to(root).as_posix(),
                             "line": raw.count(b"\n", 0, match.start()) + 1,
                             "kind": kind,
                             "match_sha256": hashlib.sha256(match.group()).hexdigest(),
                             "line_sha256": hashlib.sha256(line_bytes).hexdigest()})
    hits.sort(key=lambda h: (h["file"], h["line"], h["kind"], h["match_sha256"]))
    return files, hits

def main():
    files, hits = scan()
    reviewed = json.loads(POLICY.read_text(encoding="utf-8"))["retained_hits"]
    expected = [{k: h[k] for k in ("file", "line", "kind", "match_sha256", "line_sha256")} for h in reviewed]
    if hits != expected:
        keys = lambda entries: Counter(json.dumps(h, sort_keys=True) for h in entries)
        new = keys(hits) - keys(expected)
        missing = keys(expected) - keys(hits)
        for entry, count in new.items():
            h = json.loads(entry)
            print(f"UNREVIEWED: {h['file']}:{h['line']} {h['kind']} x{count}")
        for entry, count in missing.items():
            h = json.loads(entry)
            print(f"STALE REVIEW: {h['file']}:{h['line']} {h['kind']} x{count}")
        raise SystemExit("PUBLICATION SCAN FAIL: review differs from current bytes")
    print(f"PUBLICATION SCAN PASS: {len(files)} non-ignored files; "
          f"{len(hits)} individually reviewed retained matches; no unreviewed hits.")

if __name__ == "__main__":
    main()
