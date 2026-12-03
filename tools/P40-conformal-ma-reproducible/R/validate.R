# One-command gate:  Rscript --no-environ R/validate.R   (run from the archive root)
# 1 verifies the Pairwise70 inputs against corpus/inputs_*.sha256 (fetching them if absent), 2 re-runs the app captures in
# Python and requires them byte-identical to captured/SHA256SUMS, 3 rebuilds the R oracle, 4 scores the original (34b7a40)
# and corrected (f1000/p40-conformal) engines and the H0/H1 provenance runs, 5 runs the planted defects, 6 writes the
# pre-registered analyses, 7 compares counts and headline values with expected/paper_values.json. Exit 0 = GATE PASS.
# Options: --write-sums (rewrite captured/SHA256SUMS), --sim (re-run the 2 x 2000-rep simulation, ~25 min).
source("R/common.R"); source("R/compare.R"); source("R/analysis.R"); source("R/oracle.R")
suppressPackageStartupMessages({ library(jsonlite); library(metafor) })
check_versions()
args <- commandArgs(TRUE); status <- 0L; fail <- function(...) { cat("FAIL:", ..., "\n"); status <<- 1L }
py <- Sys.getenv("P40_PYTHON", if (.Platform$OS.type == "windows") "../venv/Scripts/python.exe" else "../venv/bin/python")
if (!file.exists(py)) stop("python not found: set P40_PYTHON (needs numpy 2.5.4, scipy 1.18.1, pandas 3.1.0, pyreadr 0.5.9)")
py <- normalizePath(py, winslash = "\\")
digest_sha256 <- function(f) system2(py, c("-I", "-c", shQuote("import hashlib,sys;print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest())"), f), stdout = TRUE)
run <- function(...) { rc <- system2(py, c("-I", ...)); if (rc != 0) fail("command", paste(...)); rc }
dir.create("work", showWarnings = FALSE); dir.create("results", showWarnings = FALSE); dir.create("captured", showWarnings = FALSE)

## 1 corpus
clone <- Sys.getenv("P40_PW70_CLONE", "")
if (run("corpus/fetch_corpus.py", if (nzchar(clone)) c("--clone", clone)) != 0) stop("corpus verification failed")

## 2 captures (app engine, Python)
caps <- c(original = "current app/original corpus/data595 work/cap_original_595.json",
          fixed = "current app/fixed corpus/data595 work/cap_fixed_595.json",
          h0_595 = "h0 app/h0_d8914fe corpus/data595 work/cap_h0_595.json",
          h0_501 = "h0 app/h0_d8914fe corpus/data501 work/cap_h0_501.json")
for (cc in caps) run(c("harness/run_app.py", strsplit(cc, " ")[[1]]))
mains <- c(original = "app/original corpus/data595 work/main_original_595", fixed = "app/fixed corpus/data595 work/main_fixed_595",
           h1 = "app/h1_a444ebd corpus/data595 work/main_h1_595", h0_595 = "app/h0_d8914fe corpus/data595 work/main_h0_595",
           h0_501 = "app/h0_d8914fe corpus/data501 work/main_h0_501")
for (mm in mains) { unlink(strsplit(mm, " ")[[1]][3], recursive = TRUE); run(c("harness/run_app.py", "main", strsplit(mm, " ")[[1]])) }
capfiles <- unname(sub(".* ", "", caps)); sums <- vapply(capfiles, function(f) digest_sha256(f), "")
if ("--write-sums" %in% args) writeLines(sprintf("%s  %s", sums, capfiles), "captured/SHA256SUMS", sep = "\n") else {
  want <- read.table("captured/SHA256SUMS", col.names = c("sha", "file"), stringsAsFactors = FALSE)
  same <- identical(unname(sums[want$file]), want$sha)
  cat("captures byte-identical to captured/SHA256SUMS:", if (same) "yes" else "NO", "\n"); if (!same) status <- 1L
}

## 3 oracle
ref <- oracle_corpus("corpus/data595"); ref5 <- oracle_corpus("corpus/data501")
self <- rbind(ref$self, ref5$self)
selfsum <- aggregate(cbind(checks = 1, passed = pass) ~ category, data = transform(self, pass = as.integer(pass)), FUN = sum)
write.csv(selfsum, "results/oracle-selfchecks.csv", row.names = FALSE)
gate_self <- self[self$category != "M_tau2zero_redflag_prereg", ]
cat(sprintf("oracle self-checks (app-independent): %d/%d   [pre-registered tau2=0 check as written: %d/%d, see PREREG A2]\n",
            sum(gate_self$pass), nrow(gate_self), sum(self$pass[self$category == "M_tau2zero_redflag_prereg"]),
            sum(self$category == "M_tau2zero_redflag_prereg")))
if (!all(gate_self$pass)) status <- 1L

## 4 scoring
committed <- fromJSON("app/committed/conformal_loo_summary.json", simplifyVector = FALSE)
catsum <- function(ch) aggregate(cbind(checks = 1, passed = pass) ~ category, data = transform(ch, pass = as.integer(pass)), FUN = sum)
score <- function(v) {
  ch <- compare_current(fromJSON(sprintf("work/cap_%s_595.json", v), simplifyVector = FALSE), ref,
                        sprintf("work/main_%s_595/conformal_loo_summary.json", v), committed)
  saveRDS(ch, sprintf("work/checks-%s.rds", v))
  s <- catsum(ch); write.csv(s, sprintf("results/summary-%s.csv", v), row.names = FALSE)
  write.csv(transform(ch[!ch$pass, c("category", "review", "item", "app", "ref", "tie")]), sprintf("results/failures-%s.csv", v), row.names = FALSE)
  cat(sprintf("%-8s %d/%d checks passed (%d ties listed)  [%s]\n", v, sum(ch$pass), nrow(ch), sum(ch$tie),
              paste(sprintf("%s %d/%d", s$category, s$passed, s$checks), collapse = ", ")))
  ch
}
orig <- score("original"); fixed <- score("fixed"); if (!all(fixed$pass)) status <- 1L

# provenance: H0 per MA and summaries; H1 summary
h0c <- rbind(transform(compare_h0(fromJSON("work/cap_h0_595.json", simplifyVector = FALSE), ref), corpus = "C595"),
             transform(compare_h0(fromJSON("work/cap_h0_501.json", simplifyVector = FALSE), ref5), corpus = "C501"))
claims <- list(C501 = c(n_reviews = 307, conformal_mean = 0.921, standard_mean = 0.705, hksj_mean = 0.670, standard_undercov_pct = 76.5, mean_ratio = 3.06),
               C595 = c(n_reviews = 365, conformal_mean = 0.919, standard_mean = 0.706, hksj_mean = 0.669))
e <- ck()
for (cz in names(claims)) {
  app <- fromJSON(sprintf("work/main_h0_%s/conformal_summary.json", sub("C", "", cz)), simplifyVector = FALSE)
  appv <- c(n_reviews = app$n_reviews, unlist(app$coverage[c("conformal_mean", "standard_mean", "hksj_mean", "standard_undercov_pct")]), mean_ratio = app$width$mean_ratio)
  orv <- oracle_h0_summary(if (cz == "C595") ref else ref5)
  for (nm in names(claims[[cz]])) {
    add(e, "H0sum_app_vs_claim", cz, nm, appv[[nm]], claims[[cz]][[nm]]); add(e, "H0sum_oracle_vs_claim", cz, nm, orv[[nm]], claims[[cz]][[nm]])
  }
}
h1app <- SUMMARY_KEYS(fromJSON("work/main_h1_595/conformal_loo_summary.json", simplifyVector = FALSE))
h1orc <- SUMMARY_KEYS(oracle_h1_summary(ref)); h1cmt <- SUMMARY_KEYS(committed)
for (nm in names(h1cmt)) { add(e, "H1sum_app_vs_committed", "C595", nm, h1app[[nm]], h1cmt[[nm]]); add(e, "H1sum_oracle_vs_committed", "C595", nm, h1orc[[nm]], h1cmt[[nm]]) }
prov <- rbind(h0c[, names(as_df(e))], as_df(e))
pv <- catsum(prov); write.csv(pv, "results/summary-provenance.csv", row.names = FALSE)
write.csv(prov[!prov$pass, ], "results/failures-provenance.csv", row.names = FALSE)
cat(sprintf("provenance %d/%d  [%s]\n", sum(prov$pass), nrow(prov), paste(sprintf("%s %d/%d", pv$category, pv$passed, pv$checks), collapse = ", ")))
if (!all(prov$pass)) status <- 1L

## 5 planted defects on the corrected capture
base <- fromJSON("work/cap_fixed_595.json", simplifyVector = FALSE); fixedsum <- "work/main_fixed_595/conformal_loo_summary.json"
j <- which(vapply(base$rows, function(r) isTRUE(r$eligible), TRUE))[1]
P1 <- base; P1$rows[[j]]$conformal$hi <- P1$rows[[j]]$conformal$hi * (1 + 1e-8)
P2 <- base; P2$rows[[j]]$folds[[1]] <- NULL
P3 <- base; r3 <- P3$rows[[j]]$standard; sp <- (r3$hi - r3$lo) / (2 * r3$mult); t1 <- qt(0.975, P3$rows[[j]]$k - 1)
mu3 <- (r3$hi + r3$lo) / 2; P3$rows[[j]]$standard <- list(lo = mu3 - t1 * sp, hi = mu3 + t1 * sp, mult = t1)
plants <- list()
for (nm in c("P1", "P2", "P3")) {
  ch <- compare_current(get(nm), ref, fixedsum, committed); rej <- sum(!ch$pass) > sum(!fixed$pass)
  plants[[nm]] <- rej
  cat(sprintf("planted %s (%s, %s): %s (%d failing checks)\n", nm, c(P1 = "conformal upper bound x (1+1e-8)", P2 = "one LOO fold dropped",
      P3 = "standard PI with t_(k-1)")[[nm]], base$rows[[j]]$file, if (rej) "REJECTED" else "NOT REJECTED", sum(!ch$pass)))
  if (!rej) status <- 1L
}
cat(sprintf("PLANTED DEFECTS: %d/%d rejected\n", sum(unlist(plants)), length(plants)))

## 6 pre-registered analyses
an <- analyse(ref)
write.csv(an$a1, "results/a1_table.csv", row.names = FALSE); write.csv(an$strata, "results/strata_loo_h1.csv", row.names = FALSE)
R <- Filter(function(o) isTRUE(o$eligible), ref$rows)
per <- do.call(rbind, lapply(R, function(o) data.frame(review_id = o$review_id, k = o$k, scale = o$scale, tau2 = round(o$fit$tau2, 6),
  I2 = round(o$I2, 2), loo_standard = mean(o$hits[, "standard"]), loo_hksj = mean(o$hits[, "hksj"]), loo_conformal = mean(o$hits[, "conformal"]),
  loo_cochrane = mean(o$hits[, "cochrane"]), insample_h0_conformal = o$h0_insample[["conformal"]], insample_h0_standard = o$h0_insample[["standard"]])))
write.csv(per, "results/per_review_595.csv", row.names = FALSE)
writeLines(toJSON(list(n_reviews = an$n_reviews, n_heldout = an$n_heldout, widths = an$widths, ties_in_LOO_H1 = an$ties_in_LOO_H1,
                       bootstrap = an$bootstrap), auto_unbox = TRUE, pretty = TRUE, digits = NA), "results/analysis_meta.json")

## 7 simulation (app's honest_coverage.py; committed values vs source repository values, MCSE)
if ("--sim" %in% args) for (tt in c("0.05", "0.30")) {
  out <- sprintf("work/sim_tau2_%s.json", sub("[.]", "", sprintf("%.2f", as.numeric(tt))))
  old <- getwd(); setwd("app/original"); rc <- system2(normalizePath(file.path(old, py)), c("-I", "honest_coverage.py", "--reps", "2000", "--tau2", tt, "--out", file.path(old, out))); setwd(old)
  if (rc != 0) fail("simulation", tt)
  strip <- function(f) { x <- fromJSON(f, simplifyVector = FALSE); x$`_meta`$seconds <- NULL; toJSON(x, auto_unbox = TRUE, digits = NA) }
  same <- identical(strip(out), strip(sub("work/sim_", "results/sim_", out)))
  cat("simulation tau2", tt, "rerun identical to results/:", same, "\n"); if (!same) status <- 1L
}
simcmp <- list()
for (pair in list(c("results/sim_tau2_005.json", "app/committed/honest_coverage_main.json"), c("results/sim_tau2_030.json", "app/committed/honest_coverage_tau2hi.json"))) {
  if (!file.exists(pair[1])) { fail("missing", pair[1]); next }
  a <- fromJSON(pair[1], simplifyVector = FALSE); b <- fromJSON(pair[2], simplifyVector = FALSE)
  fl <- function(x, p = "") if (is.list(x)) unlist(lapply(names(x), function(n) fl(x[[n]], paste0(p, "/", n))), recursive = FALSE) else setNames(list(x), p)
  fa <- fl(a[setdiff(names(a), "_meta")]); fb <- fl(b[setdiff(names(b), "_meta")]); common <- intersect(names(fa), names(fb))
  nums <- common[vapply(common, function(n) is.numeric(fa[[n]]) && is.numeric(fb[[n]]), TRUE)]
  eq <- vapply(nums, function(n) abs(fa[[n]] - fb[[n]]) < 1e-9, TRUE)
  simcmp[[basename(pair[1])]] <- list(common_values = length(nums), equal = sum(eq), only_in_rerun = length(setdiff(names(fa), names(fb))),
                                      only_in_committed = length(setdiff(names(fb), names(fa))))
  cat(sprintf("simulation %s vs source-committed %s: %d/%d common values equal\n", basename(pair[1]), basename(pair[2]), sum(eq), length(nums)))
}

## 8 counts vs expected
tot <- function(ch) list(passed = sum(ch$pass), total = nrow(ch))
counts <- list(original = tot(orig), fixed = tot(fixed), provenance = tot(prov), oracle_selfchecks = tot(gate_self),
               oracle_tau2zero_check_as_preregistered = tot(self[self$category == "M_tau2zero_redflag_prereg", ]),
               planted = plants, simulation_vs_source = simcmp)
writeLines(toJSON(counts, auto_unbox = TRUE, pretty = TRUE), "results/gate_counts.json")
if (file.exists("expected/paper_values.json")) {
  ex <- fromJSON("expected/paper_values.json", simplifyVector = FALSE)$gate
  same <- identical(toJSON(ex, auto_unbox = TRUE), toJSON(counts, auto_unbox = TRUE))
  cat("expected/paper_values.json gate counts:", if (same) "MATCH" else "MISMATCH", "\n"); if (!same) status <- 1L
} else fail("expected/paper_values.json missing")
cat(if (status == 0) "GATE PASS\n" else "GATE FAIL\n")
quit(status = status)
