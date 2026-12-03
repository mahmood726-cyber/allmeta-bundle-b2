# Pre-registered analyses (PREREG section 5) from the R oracle of C595.
analyse <- function(ref, B = 2000L, seed = 20261102L) {
  R <- Filter(function(o) isTRUE(o$eligible), ref$rows); nR <- length(R)
  k <- sapply(R, `[[`, "k"); i2 <- sapply(R, `[[`, "I2")
  M4 <- c("standard", "hksj", "conformal", "cochrane"); M3 <- M4[1:3]
  # per-review hit counts for each cell: matrix reviews x methods
  hitsum <- function(get, M) t(sapply(R, function(o) { h <- get(o); sapply(M, function(m) sum(h[, m])) }))
  covk <- function(get, M) t(sapply(R, function(o) { v <- get(o); sapply(M, function(m) v[[m]] * o$k) }))
  cells <- list(
    "in-sample | H0 definitions (original)" = list(H = covk(function(o) o$h0_insample, M3), M = M3),
    "LOO | H0 definitions" = list(H = covk(function(o) o$h0_loo, M3), M = M3),
    "in-sample | H1 definitions" = list(H = hitsum(function(o) o$insample_h1, M4), M = M4),
    "LOO | H1 definitions (reported)" = list(H = hitsum(function(o) o$hits, M4), M = M4),
    "LOO | HEAD pipeline (H0 definitions, HKSJ floor)" = list(H = hitsum(function(o) o$head_loo, M3), M = M3))
  stat <- function(H, idx) { kk <- k[idx]; Hs <- H[idx, , drop = FALSE]
    c(setNames(colMeans(Hs / kk), paste0("macro.", colnames(H))), setNames(colSums(Hs) / sum(kk), paste0("micro.", colnames(H))),
      macro.diff = mean(Hs[, "conformal"] / kk - Hs[, "standard"] / kk), micro.diff = (sum(Hs[, "conformal"]) - sum(Hs[, "standard"])) / sum(kk)) }
  set.seed(seed); idx <- replicate(B, sample.int(nR, nR, replace = TRUE))     # one set of resamples, shared by all cells (paired)
  tab <- list(); boot <- list()
  for (cn in names(cells)) {
    H <- cells[[cn]]$H; est <- stat(H, seq_len(nR)); bs <- apply(idx, 2, function(ii) stat(H, ii))
    se <- apply(bs, 1, sd); ci <- apply(bs, 1, quantile, c(0.025, 0.975), type = 7)
    tab[[cn]] <- data.frame(cell = cn, quantity = names(est), estimate = unname(est), boot_se = se, mcse_of_se = se / sqrt(2 * (B - 1)),
                            ci_lo = ci[1, ], ci_hi = ci[2, ], stringsAsFactors = FALSE)
  }
  a1 <- do.call(rbind, tab); rownames(a1) <- NULL
  # strata on the reported cell (LOO, H1 definitions)
  H <- cells[["LOO | H1 definitions (reported)"]]$H
  bands <- list("I2 < 25" = i2 < 25, "I2 25-75" = i2 >= 25 & i2 <= 75, "I2 > 75" = i2 > 75,
                "k 5-9" = k <= 9, "k 10-19" = k >= 10 & k <= 19, "k >= 20" = k >= 20)
  strata <- do.call(rbind, lapply(names(bands), function(b) { s <- bands[[b]]
    data.frame(stratum = b, reviews = sum(s), heldout = sum(k[s]), t(round(stat(H, which(s)), 6)), check.names = FALSE) }))
  # widths: full data (se_new = median SE) and per-fold, LOO folds of the reported cell
  wfull <- sapply(R, `[[`, "width_ratio")
  fw <- function(a, b) unlist(lapply(R, function(o) sapply(o$folds, function(f) (f[[a]]["hi"] - f[[a]]["lo"]) / (f[[b]]["hi"] - f[[b]]["lo"]))))
  widths <- list(median_full_conformal_over_standard = median(wfull), share_full_conformal_wider = mean(wfull > 1),
                 median_fold_conformal_over_standard = median(fw("conformal", "standard")),
                 median_fold_cochrane_over_standard = median(fw("cochrane", "standard")),
                 median_fold_conformal_over_cochrane = median(fw("conformal", "cochrane")),
                 median_fold_hksj_over_standard = median(fw("hksj", "standard")))
  ties <- sum(sapply(R, function(o) sum(o$ties)))
  list(n_reviews = nR, n_heldout = sum(k), a1 = a1, strata = strata, widths = widths, ties_in_LOO_H1 = ties,
       bootstrap = list(B = B, seed = seed, rng = paste(RNGkind(), collapse = "/")))
}
