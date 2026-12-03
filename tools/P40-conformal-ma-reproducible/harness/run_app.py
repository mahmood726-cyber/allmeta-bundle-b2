"""Run the conformal-ma engine (the repository's own Python modules, unchanged) on a Pairwise70 corpus.

python -I harness/run_app.py current <variant_dir> <corpus_dir> <out.json>
    variant_dir holds pipeline.py and src/conformal_core.py of one app state (HEAD original or the fix branch).
    Per eligible MA (app loader, k >= 5): extraction, full-data fit and the three intervals (conformal_core.all_pis),
    every LOO fold interval (conformal_core.all_pis on the other k-1 at the held-out SE), and the variant's own
    pipeline LOO-coverage function (loo_coverage if present, else heldout_interval_coverage).
python -I harness/run_app.py h0 <variant_dir> <corpus_dir> <out.json>
    variant_dir holds the d8914fe pipeline.py. Per eligible MA: the original in-sample intervals and coverages.
python -I harness/run_app.py main <variant_dir> <corpus_dir> <out_dir>
    Runs the variant's own main() in a temporary copy of the variant: `python pipeline.py --data <corpus> --out <out_dir>`.
    For the d8914fe state (hard-coded data/output paths) only those two module constants are set before main().

The captured JSON contains per-study values derived from Pairwise70 and must stay out of git (work/ is ignored).
"""
import importlib.util, json, math, os, shutil, subprocess, sys, tempfile
from pathlib import Path

PINNED = {"python": "3.13.13", "numpy": "2.5.4", "scipy": "1.18.1", "pandas": "3.1.0", "pyreadr": "0.5.9"}


def check_versions():
    import numpy, scipy, pandas, pyreadr
    got = {"python": "%d.%d.%d" % sys.version_info[:3], "numpy": numpy.__version__, "scipy": scipy.__version__,
           "pandas": pandas.__version__, "pyreadr": pyreadr.__version__}
    bad = {k: (got[k], v) for k, v in PINNED.items() if got[k] != v}
    if bad:
        sys.exit("version check FAILED (got, pinned): %r" % bad)
    return got


def load_module(name, path, extra_path=None):
    if extra_path:
        sys.path.insert(0, str(extra_path))
    spec = importlib.util.spec_from_file_location(name, str(path))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def f(x):
    return None if x is None else float(x)


def pi_dict(p):
    return None if p is None else {"lo": f(p["lo"]), "hi": f(p["hi"]), "mult": f(p["mult"])}


def run_current(vdir, corpus, out):
    vdir = Path(vdir).resolve()
    import numpy as np
    C = load_module("conformal_core", vdir / "src" / "conformal_core.py", vdir / "src")
    P = load_module("pipeline_variant", vdir / "pipeline.py", vdir)
    loo_fn = "loo_coverage" if hasattr(P, "loo_coverage") else "heldout_interval_coverage"
    rows = []
    for rda in sorted(Path(corpus).glob("*.rda")):
        rv = P.load_review(rda)
        if rv is None or rv["k"] < 5:
            rows.append({"file": rda.name, "eligible": False, "k": None if rv is None else int(rv["k"])})
            continue
        yi = np.asarray(rv["yi"], float); sei = np.asarray(rv["sei"], float); vi = sei ** 2; k = len(yi)
        full = C.all_pis(yi, vi, alpha=0.05)
        fit = full["fit"]
        folds = []
        for i in range(k):
            pis = C.all_pis(np.delete(yi, i), np.delete(vi, i), alpha=0.05, se_new=float(np.sqrt(vi[i])))
            folds.append({m: pi_dict(pis[m]) for m in ("standard", "hksj", "conformal")})
        if loo_fn == "loo_coverage":
            lc = P.loo_coverage(rv["yi"], rv["sei"], alpha=0.05)["cov"]
        else:
            lc = P.heldout_interval_coverage(rv["yi"], rv["sei"])
        rows.append({"file": rda.name, "eligible": True, "review_id": rv["review_id"], "k": int(k), "scale": rv["scale"],
                     "yi": [float(v) for v in yi], "sei": [float(v) for v in sei],
                     "fit": {"mu": f(fit["mu"]), "se": f(fit["se_mu"]), "tau2": f(fit["tau2"]), "Q": f(fit["Q"])},
                     "se_new": f(full["se_new"]),
                     "standard": pi_dict(full["standard"]), "hksj": pi_dict(full["hksj"]),
                     "conformal": pi_dict(full["conformal"]),
                     "scores": [float(s) for s in full["conformal"]["scores"]],
                     "folds": folds, "loo_cov": {m: f(lc[m]) for m in ("standard", "hksj", "conformal")}})
    return {"mode": "current", "loo_function": loo_fn, "rows": rows}


def run_h0(vdir, corpus, out):
    vdir = Path(vdir).resolve()
    import numpy as np
    P = load_module("pipeline_h0", vdir / "pipeline.py", vdir)
    rows = []
    for rda in sorted(Path(corpus).glob("*.rda")):
        rv = P.load_review(rda)
        if rv is None or rv["k"] < 5:
            rows.append({"file": rda.name, "eligible": False})
            continue
        yi, sei, k = rv["yi"], rv["sei"], rv["k"]
        conf = P.conformal_prediction_set(yi, sei, alpha=0.05)
        std = P.standard_prediction_interval(conf["theta"], conf["se_theta"], conf["tau2"], k, 0.05)
        hk = P.hksj_prediction_interval(yi, sei, conf["theta"], conf["tau2"], k, 0.05)
        rows.append({"file": rda.name, "eligible": True, "review_id": rv["review_id"], "k": int(k),
                     "threshold": f(conf["threshold"]), "conformal_lo": f(conf["conformal_lo"]),
                     "conformal_hi": f(conf["conformal_hi"]), "standard_lo": f(std["standard_lo"]),
                     "standard_hi": f(std["standard_hi"]), "hksj_lo": f(hk["hksj_lo"]), "hksj_hi": f(hk["hksj_hi"]),
                     "cov_conformal": f(P.leave_one_out_coverage(yi, sei, conf["conformal_lo"], conf["conformal_hi"])),
                     "cov_standard": f(P.leave_one_out_coverage(yi, sei, std["standard_lo"], std["standard_hi"])),
                     "cov_hksj": f(P.leave_one_out_coverage(yi, sei, hk["hksj_lo"], hk["hksj_hi"]))})
    return {"mode": "h0", "rows": rows}


def run_main(vdir, corpus, outdir):
    vdir = Path(vdir).resolve(); outdir = Path(outdir).resolve(); corpus = Path(corpus).resolve()
    outdir.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp(prefix="p40main_"))
    try:
        work = tmp / "app"
        shutil.copytree(vdir, work)
        src = (work / "pipeline.py").read_text(encoding="utf-8")
        env = {k: v for k, v in os.environ.items() if k not in ("PAIRWISE70_DATA", "CONFORMAL_DATA_DIR", "CONFORMAL_OUT_DIR")}
        if "PAIRWISE_DIR = Path(" in src:          # d8914fe: hard-coded constants; set only these two
            code = ("import sys; from pathlib import Path; sys.path.insert(0, %r); import pipeline as P; "
                    "P.PAIRWISE_DIR = Path(%r); P.OUTPUT_DIR = Path(%r); P.main()") % (str(work), str(corpus), str(outdir))
            cmd = [sys.executable, "-c", code]
        else:                                      # README contract
            cmd = [sys.executable, str(work / "pipeline.py"), "--data", str(corpus), "--out", str(outdir)]
        r = subprocess.run(cmd, cwd=str(work), env=env, capture_output=True, text=True, encoding="utf-8", errors="replace")
        (outdir / "stdout.txt").write_text(r.stdout, encoding="utf-8")
        (outdir / "stderr.txt").write_text(r.stderr, encoding="utf-8")
        (outdir / "returncode.txt").write_text(str(r.returncode), encoding="utf-8")
        stray = sorted(str(p.relative_to(work)) for p in (work / "data" / "output").glob("*") if p.is_file()) \
            if (work / "data" / "output").is_dir() else []
        (outdir / "files_in_app_output.txt").write_text("\n".join(stray), encoding="utf-8")
        print("main rc=%d (%s)" % (r.returncode, vdir.name))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    mode, vdir, corpus, out = sys.argv[1:5]
    vers = check_versions()
    if mode == "main":
        run_main(vdir, corpus, out)
        sys.exit(0)
    res = run_current(vdir, corpus, out) if mode == "current" else run_h0(vdir, corpus, out)
    res["versions"] = vers
    res["corpus_files"] = len([r for r in res["rows"]])
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    with open(out, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(res, fh, sort_keys=True, separators=(",", ":"), allow_nan=False)
    print("%s: %d files, %d eligible -> %s" % (mode, len(res["rows"]), sum(r["eligible"] for r in res["rows"]), out))
