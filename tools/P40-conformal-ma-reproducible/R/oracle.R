# R reference for every Pairwise70 file: extraction, metafor DL fits, the H1 / H0 / Cochrane intervals,
# every LOO fold, in-sample and LOO hits for the A1 table, and metafor self-checks.
# Usage (from archive root): Rscript --no-environ R/oracle.R <corpus_dir> <out.rds>
source("R/common.R")
suppressPackageStartupMessages(library(metafor))
check_versions()

oracle_corpus <- function(corpus) {
  files <- sort(list.files(corpus, "[.]rda$", full.names = TRUE))
  SC <- new.env(); SC$cat <- SC$rev <- SC$item <- character(); SC$a <- SC$r <- numeric(); SC$pass <- logical()
  addself <- function(cat, id, item, a, r, pass = close_rel(a, r)) {
    SC$cat <- c(SC$cat, cat); SC$rev <- c(SC$rev, id); SC$item <- c(SC$item, item)
    SC$a <- c(SC$a, a); SC$r <- c(SC$r, r); SC$pass <- c(SC$pass, pass) }
  out <- lapply(files, function(p) {
    rv <- extract_review(p)
    if (is.null(rv) || rv$k < 5) return(list(file = basename(p), eligible = FALSE))
    y <- rv$yi; se <- rv$sei; v <- se^2; k <- rv$k; id <- basename(p)
    m <- rma(y, v, method = "DL")
    fit <- dl(y, v)
    for (nm in c("mu", "se", "tau2", "Q")) addself("M_dl_full", id, nm, fit[[nm]],
      switch(nm, mu = as.numeric(m$beta), se = m$se, tau2 = m$tau2, Q = m$QE))
    # Cochrane v6.5 reference PI: closed form vs metafor predict(test = "t"); tau2 = 0 red flag; HK variant vs knha
    mt <- rma(y, v, method = "DL", test = "t"); pt <- predict(mt)
    cl <- fit$mu + c(-1, 1) * qt(0.975, k - 1) * sqrt(fit$tau2 + fit$se^2)
    addself("M_cochrane_pi", id, "pi.lb", cl[1], pt$pi.lb); addself("M_cochrane_pi", id, "pi.ub", cl[2], pt$pi.ub)
    if (fit$tau2 == 0) {
      # as pre-registered: PI vs the CI of the same test = "t" fit (equal by construction when tau2 = 0; see PREREG A2)
      addself("M_tau2zero_redflag_prereg", id, "PI wider than CI (test=t)", pt$pi.ub - pt$pi.lb, pt$ci.ub - pt$ci.lb,
        pass = (pt$pi.ub - pt$pi.lb) > (pt$ci.ub - pt$ci.lb))
      # A2: the t_(k-1) reference PI must be wider than the default z-based CI, and must differ from the z-based "PI"
      pz <- predict(m)
      addself("M_tau2zero_redflag", id, "t PI wider than z CI", pt$pi.ub - pt$pi.lb, pz$ci.ub - pz$ci.lb,
        pass = (pt$pi.ub - pt$pi.lb) > (pz$ci.ub - pz$ci.lb))
      addself("M_tau2zero_zpi_equals_ci", id, "default predict(): z PI equals z CI", pz$pi.ub - pz$pi.lb, pz$ci.ub - pz$ci.lb)
    }
    mk <- rma(y, v, method = "DL", test = "knha"); pk <- predict(mk)
    qk <- sum((1 / (v + fit$tau2)) * (y - fit$mu)^2) / (k - 1)
    kl <- fit$mu + c(-1, 1) * qt(0.975, k - 1) * sqrt(fit$tau2 + qk / fit$sws)
    addself("M_knha_pi", id, "pi.lb", kl[1], pk$pi.lb); addself("M_knha_pi", id, "pi.ub", kl[2], pk$pi.ub)
    full <- pis_h1(y, v, median(se))
    folds <- vector("list", k); hits <- matrix(0L, k, 4, dimnames = list(NULL, c("standard", "hksj", "conformal", "cochrane")))
    ins <- hits; tie <- hits; h0l <- matrix(0L, k, 3, dimnames = list(NULL, c("standard", "hksj", "conformal")))
    for (i in seq_len(k)) {
      fi <- pis_h1(y[-i], v[-i], se[i])
      mi <- rma(y[-i], v[-i], method = "DL")
      for (nm in c("mu", "se", "tau2")) addself("M_dl_fold", id, paste0(nm, "#", i), fi$fit[[nm]],
        switch(nm, mu = as.numeric(mi$beta), se = mi$se, tau2 = mi$tau2))
      folds[[i]] <- fi[c("standard", "hksj", "conformal", "cochrane")]
      ai <- pis_h1(y, v, se[i])                                # in-sample, H1 definitions, graded study at its own SE
      for (mm in colnames(hits)) {
        hits[i, mm] <- inside(y[i], fi[[mm]]); ins[i, mm] <- inside(y[i], ai[[mm]]); tie[i, mm] <- near(y[i], fi[[mm]])
      }
      g <- pis_h0(y[-i], se[-i])                               # HEAD held-out: H0 definitions, HKSJ floor
      h0l[i, ] <- c(inside(y[i], g$standard), inside(y[i], g$hksj_floor), inside(y[i], g$conformal))
    }
    h0 <- pis_h0(y, se)
    h0ins <- c(standard = mean(sapply(y, inside, iv = h0$standard)), hksj = mean(sapply(y, inside, iv = h0$hksj)),
               conformal = mean(sapply(y, inside, iv = h0$conformal)))
    h0loo_nofloor <- sapply(c("standard", "hksj", "conformal"), function(mm) mean(sapply(seq_len(k), function(i) {
      g <- pis_h0(y[-i], se[-i]); inside(y[i], g[[mm]]) })))
    list(file = id, eligible = TRUE, review_id = rv$review_id, k = k, scale = rv$scale, yi = y, sei = se,
         fit = fit, metafor = c(mu = as.numeric(m$beta), se = m$se, tau2 = m$tau2, Q = m$QE), I2 = I2(fit$Q, k), full = full, folds = folds, hits = hits, ties = tie, insample_h1 = ins,
         head_loo = h0l, h0 = h0, h0_insample = h0ins, h0_loo = h0loo_nofloor,
         width_ratio = unname((full$conformal["hi"] - full$conformal["lo"]) / (full$standard["hi"] - full$standard["lo"])),
         fold_width_ratio = median(sapply(folds, function(f) (f$conformal["hi"] - f$conformal["lo"]) / (f$standard["hi"] - f$standard["lo"]))))
  })
  names(out) <- basename(files)
  list(rows = out, self = data.frame(category = SC$cat, review = SC$rev, item = SC$item, app = SC$a, ref = SC$r,
                                     pass = SC$pass, stringsAsFactors = FALSE))
}

if (sys.nframe() == 0L) {
  a <- commandArgs(TRUE)
  t0 <- Sys.time(); res <- oracle_corpus(a[1]); saveRDS(res, a[2])
  cat(sprintf("oracle %s: %d files, %d eligible, %d self-checks (%d pass), %.0f s\n", a[1], length(res$rows),
              sum(sapply(res$rows, `[[`, "eligible")), nrow(res$self), sum(res$self$pass), as.numeric(Sys.time() - t0, units = "secs")))
}
