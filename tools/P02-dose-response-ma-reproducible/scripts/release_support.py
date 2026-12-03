"""Release-run housekeeping and summaries; never modifies validation expectations."""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def backup():
    for parent in ("results", "outputs"):
        for mode in ("quick", "full"):
            source = ROOT / parent / mode
            source.resolve().relative_to(ROOT.resolve())
            if not source.exists():
                print(f"No previous {parent}/{mode}")
                continue
            if source.is_symlink():
                raise SystemExit("Refusing to rename a symlink: " + str(source))
            n = 1
            while source.with_name(f"{mode}.prev-{n}").exists():
                n += 1
            target = source.with_name(f"{mode}.prev-{n}")
            target.relative_to(ROOT.resolve())
            source.rename(target)
            print(f"Preserved {parent}/{mode} as {parent}/{target.name}")


def summary(mode):
    stats = json.loads((ROOT / "outputs" / mode / "stats.json").read_text())
    expected_file = ROOT / "expected" / ("quick_values.json" if mode == "quick" else "paper_values.json")
    expected = json.loads(expected_file.read_text())["values"]
    matched = 0
    for name, spec in expected.items():
        actual = stats.get(name)
        want = spec["value"]
        if isinstance(want, str):
            ok = actual == want
        else:
            ok = actual is not None and round(float(actual), spec["decimals"]) == round(float(want), spec["decimals"])
        matched += int(ok)
    total = stats["grid_fits"]
    within = stats["grid_within_tolerance"]
    refusals = stats["grid_refusals_matched"]
    print(f"ORIGINAL {mode}: {within}/{total} combinations agree")
    print(f"ORIGINAL {mode}: {within - refusals}/{stats['grid_R_fitted']} fitted combinations agree; "
          f"{refusals}/{stats['grid_R_refused']} matched refusals")
    print(f"ORIGINAL {mode}: {matched}/{len(expected)} paper numbers reproduced")
    if matched != len(expected) or within != total:
        raise SystemExit(1)


def extras():
    provenance = json.loads((ROOT / "RECUT_PROVENANCE.json").read_text())
    if provenance["extras"]["numerical_suite"]:
        raise SystemExit("A numerical extras suite requires a runner")
    if list((ROOT / "app/dose-response-ma/validate").rglob("*plus*")):
        raise SystemExit("Unexpected plus assets: review the extras plan")
    print("EXTRAS: N/A - PR #161 usability only; no numerical plus suite or N/N count")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["backup", "summary", "extras"])
    parser.add_argument("mode", nargs="?", choices=["quick", "full"])
    args = parser.parse_args()
    if args.action == "backup":
        backup()
    elif args.action == "extras":
        extras()
    elif args.mode:
        summary(args.mode)
    else:
        parser.error("summary requires quick or full")


if __name__ == "__main__":
    main()
