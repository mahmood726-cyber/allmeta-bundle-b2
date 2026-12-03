# Scoring: one row per scalar check (category, review, item, app, ref, pass, tie).
ck <- function() { e <- new.env(); e$n <- 0L; e$cat <- e$rev <- e$item <- character(); e$a <- e$r <- numeric()
  e$pass <- e$tie <- logical(); e }
add <- function(e, cat, rev, item, a, r, pass = NULL, tie = FALSE) {
  a <- if (is.null(a) || length(a) == 0) NA_real_ else suppressWarnings(as.numeric(a))
  r <- suppressWarnings(as.numeric(r))
  if (is.null(pass)) pass <- close_rel(a, r)
  e$cat <- c(e$cat, cat); e$rev <- c(e$rev, rev); e$item <- c(e$item, item); e$a <- c(e$a, a); e$r <- c(e$r, r)
  e$pass <- c(e$pass, isTRUE(pass)); e$tie <- c(e$tie, isTRUE(tie)) }
as_df <- function(e) data.frame(category = e$cat, review = e$rev, item = e$item, app = e$a, ref = e$r,
                                pass = e$pass, tie = e$tie, stringsAsFactors = FALSE)
num <- function(x) if (is.null(x)) NA_real_ else as.numeric(x)

SUMMARY_KEYS <- function(s) {   # the 30 values of conformal_loo_summary.json
  M <- c("standard", "hksj", "conformal"); v <- c(n_reviews = s$n_reviews, n_heldout_studies = s$n_heldout_studies)
  for (m in M) v[paste0("macro_mean.", m)] <- s$loo_coverage_macro_mean[[m]]
  for (m in M) v[paste0("macro_median.", m)] <- s$loo_coverage_macro_median[[m]]
  for (m in M) v[paste0("micro.", m)] <- s$loo_coverage_micro[[m]]
  for (m in M) { v[paste0("micro_ci_lo.", m)] <- s$loo_coverage_micro_95CI[[m]][[1]]; v[paste0("micro_ci_hi.", m)] <- s$loo_coverage_micro_95CI[[m]][[2]] }
  v["median_width_ratio"] <- s$median_width_ratio_conf_std
  for (st in c("low (<25)", "mod (25-75)", "high (>75)")) for (m in c(M, "n")) v[paste0(st, ".", m)] <- num(s$by_heterogeneity[[st]][[m]])
  v
}

compare_current <- function(cap, ref, summary_file, committed) {
  e <- ck()
  rows <- setNames(cap$rows, vapply(cap$rows, `[[`, "", "file"))
  for (f in names(ref$rows)) {
    o <- ref$rows[[f]]; a <- rows[[f]]
    add(e, "X", f, "eligible", as.numeric(isTRUE(a$eligible)), as.numeric(o$eligible))
    if (!isTRUE(o$eligible)) next
    if (!isTRUE(a$eligible)) { add(e, "X", f, "k", NA, o$k); next }
    add(e, "X", f, "k", a$k, o$k, pass = identical(as.integer(a$k), as.integer(o$k)))
    add(e, "X", f, "scale", NA, NA, pass = identical(a$scale, o$scale))
    if (!identical(as.integer(a$k), as.integer(o$k))) next
    for (j in seq_len(o$k)) { add(e, "X", f, paste0("yi#", j), a$yi[[j]], o$yi[j]); add(e, "X", f, paste0("sei#", j), a$sei[[j]], o$sei[j]) }
    for (nm in c("mu", "se", "tau2", "Q")) add(e, "F", f, nm, a$fit[[nm]], o$metafor[[nm]])
    for (mm in c("standard", "hksj")) for (b in c("lo", "hi")) add(e, "P", f, paste(mm, b), a[[mm]][[b]], o$full[[mm]][[b]])
    for (b in c("mult", "lo", "hi")) add(e, "P", f, paste("conformal", b), a$conformal[[b]], o$full$conformal[[b]])
    for (j in seq_len(o$k)) add(e, "S", f, paste0("score#", j), a$scores[[j]], o$full$scores[j])
    for (i in seq_len(o$k)) {
      fa <- if (i <= length(a$folds)) a$folds[[i]] else NULL
      for (mm in c("standard", "hksj", "conformal")) for (b in c("lo", "hi"))
        add(e, "LP", f, sprintf("fold%d %s %s", i, mm, b), if (is.null(fa)) NA else fa[[mm]][[b]], o$folds[[i]][[mm]][[b]],
            tie = o$ties[i, mm] == 1L)
    }
    for (mm in c("standard", "hksj", "conformal")) add(e, "LC", f, mm, a$loo_cov[[mm]], mean(o$hits[, mm]), tie = any(o$ties[, mm] == 1L))
  }
  want <- SUMMARY_KEYS(committed)
  got <- if (file.exists(summary_file)) SUMMARY_KEYS(jsonlite::fromJSON(summary_file, simplifyVector = FALSE)) else NULL
  for (nm in names(want)) add(e, "R", "conformal_loo_summary.json", nm, if (is.null(got)) NA else got[[nm]], want[[nm]],
                              pass = !is.null(got) && isTRUE(abs(got[[nm]] - want[[nm]]) < 1e-9))
  as_df(e)
}

compare_h0 <- function(cap, ref) {
  e <- ck(); rows <- setNames(cap$rows, vapply(cap$rows, `[[`, "", "file"))
  for (f in names(ref$rows)) {
    o <- ref$rows[[f]]; a <- rows[[f]]
    add(e, "H0", f, "eligible", as.numeric(isTRUE(a$eligible)), as.numeric(o$eligible))
    if (!isTRUE(o$eligible) || !isTRUE(a$eligible)) next
    h <- o$h0
    vals <- c(threshold = h$threshold, conformal_lo = h$conformal[["lo"]], conformal_hi = h$conformal[["hi"]],
              standard_lo = h$standard[["lo"]], standard_hi = h$standard[["hi"]], hksj_lo = h$hksj[["lo"]], hksj_hi = h$hksj[["hi"]],
              cov_conformal = o$h0_insample[["conformal"]], cov_standard = o$h0_insample[["standard"]], cov_hksj = o$h0_insample[["hksj"]])
    for (nm in names(vals)) add(e, "H0", f, nm, a[[nm]], vals[[nm]])
  }
  as_df(e)
}

## R-oracle versions of the app summaries, rounded exactly as the app rounds before aggregating
oracle_h1_summary <- function(ref) {
  R <- Filter(function(o) isTRUE(o$eligible), ref$rows); M <- c("standard", "hksj", "conformal")
  cov <- sapply(M, function(m) sapply(R, function(o) round(mean(o$hits[, m]), 4)))
  hits <- sapply(M, function(m) sum(sapply(R, function(o) sum(o$hits[, m])))); n <- sum(sapply(R, `[[`, "k"))
  wil <- function(h, n, z = 1.96) { p <- h / n; d <- 1 + z^2 / n; c0 <- p + z^2 / (2 * n); hw <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)); c((c0 - hw) / d, (c0 + hw) / d) }
  i2 <- sapply(R, function(o) round(o$I2, 1)); wr <- sapply(R, function(o) round(o$width_ratio, 3))
  s <- list(n_reviews = length(R), n_heldout_studies = n,
            loo_coverage_macro_mean = as.list(round(colMeans(cov), 4)), loo_coverage_macro_median = as.list(round(apply(cov, 2, median), 4)),
            loo_coverage_micro = as.list(round(hits / n, 4)), loo_coverage_micro_95CI = lapply(setNames(M, M), function(m) as.list(round(wil(hits[[m]], n), 4))),
            median_width_ratio_conf_std = round(median(wr), 3), by_heterogeneity = list())
  st <- list("low (<25)" = i2 < 25, "mod (25-75)" = i2 >= 25 & i2 <= 75, "high (>75)" = i2 > 75)
  for (nm in names(st)) s$by_heterogeneity[[nm]] <- c(as.list(round(colMeans(cov[st[[nm]], , drop = FALSE]), 4)), list(n = sum(st[[nm]])))
  s
}

oracle_h0_summary <- function(ref) {
  R <- Filter(function(o) isTRUE(o$eligible), ref$rows)
  cv <- sapply(c("conformal", "standard", "hksj"), function(m) sapply(R, function(o) round(o$h0_insample[[m]], 3)))
  wr <- sapply(R, function(o) round(unname((o$h0$conformal[["hi"]] - o$h0$conformal[["lo"]]) / (o$h0$standard[["hi"]] - o$h0$standard[["lo"]])), 3))
  c(n_reviews = length(R), conformal_mean = round(mean(cv[, "conformal"]), 3), standard_mean = round(mean(cv[, "standard"]), 3),
    hksj_mean = round(mean(cv[, "hksj"]), 3), standard_undercov_pct = round(100 * mean(cv[, "standard"] < 0.90), 1),
    mean_ratio = round(mean(wr), 2))
}
