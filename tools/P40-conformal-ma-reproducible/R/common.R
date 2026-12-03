# Shared helpers: version checks, Pairwise70 extraction (R re-implementation of the documented rule),
# DerSimonian-Laird closed form and the interval definitions (written from the method definitions).
rlib <- Sys.getenv("P40_RLIB", "../Rlib")
if (dir.exists(rlib)) .libPaths(c(normalizePath(rlib), .libPaths()))

check_versions <- function() {
  want <- c(R = "4.6.0", metafor = "5.2.1", jsonlite = "2.0.0")
  got <- c(R = paste(R.version$major, R.version$minor, sep = "."),
           metafor = as.character(packageVersion("metafor")), jsonlite = as.character(packageVersion("jsonlite")))
  bad <- names(want)[want != got]
  if (length(bad)) stop("version check FAILED: ", paste(sprintf("%s got %s want %s", bad, got[bad], want[bad]), collapse = "; "))
  invisible(got)
}

ALPHA <- 0.05
LVL <- 1 - ALPHA

## ---- extraction: largest-k analysis with any binary events (else largest-k), ratio measures on the log scale ----
extract_review <- function(path) {
  e <- new.env(); nm <- load(path, envir = e); df <- get(nm[1], envir = e)
  names(df) <- gsub(" ", ".", names(df), fixed = TRUE)
  keep <- !is.na(df$Analysis.group) & !is.na(df$Analysis.number)
  d <- df[keep, , drop = FALSE]
  if (!nrow(d)) return(NULL)
  key <- unique(d[, c("Analysis.group", "Analysis.number")])
  key <- key[order(key$Analysis.group, key$Analysis.number, method = "radix"), , drop = FALSE]
  pos <- function(x) !is.na(x) & x > 0
  key$k <- NA_integer_; key$binary <- NA
  for (j in seq_len(nrow(key))) {
    s <- d[d$Analysis.group == key$Analysis.group[j] & d$Analysis.number == key$Analysis.number[j], , drop = FALSE]
    key$k[j] <- nrow(s); key$binary[j] <- any(pos(s$Experimental.cases))
  }
  cand <- if (any(key$binary)) key[key$binary, , drop = FALSE] else key
  best <- cand[which.max(cand$k), ]
  pr <- d[d$Analysis.group == best$Analysis.group & d$Analysis.number == best$Analysis.number, , drop = FALSE]
  has_bin <- any(pos(pr$Experimental.cases))
  m <- pr$Mean
  scale <- if (has_bin) "ratio" else if (all(m[!is.na(m)] > 0)) "ratio" else "difference"
  if (scale == "ratio") {
    v <- pos(pr$Mean) & pos(pr$CI.start) & pos(pr$CI.end)
    s <- pr[v, , drop = FALSE]; if (nrow(s) < 4) return(NULL)
    yi <- log(as.numeric(s$Mean)); sei <- (log(as.numeric(s$CI.end)) - log(as.numeric(s$CI.start))) / (2 * 1.96)
  } else {
    v <- !is.na(pr$Mean) & !is.na(pr$CI.start) & !is.na(pr$CI.end)
    s <- pr[v, , drop = FALSE]; if (nrow(s) < 4) return(NULL)
    yi <- as.numeric(s$Mean); sei <- (as.numeric(s$CI.end) - as.numeric(s$CI.start)) / (2 * 1.96)
  }
  ok <- !is.na(sei) & sei > 0 & is.finite(yi) & is.finite(sei)
  yi <- yi[ok]; sei <- sei[ok]
  if (length(yi) < 4) return(NULL)
  list(review_id = strsplit(sub("\\.rda$", "", basename(path)), "_")[[1]][1], yi = yi, sei = sei, k = length(yi), scale = scale)
}

## ---- DerSimonian & Laird (1986), closed form ----
dl <- function(y, v) {
  w <- 1 / v; sw <- sum(w); mfe <- sum(w * y) / sw
  Q <- sum(w * (y - mfe)^2); C <- sw - sum(w^2) / sw; k <- length(y)
  tau2 <- if (C > 0) max(0, (Q - (k - 1)) / C) else 0
  ws <- 1 / (v + tau2)
  list(mu = sum(ws * y) / sum(ws), se = sqrt(1 / sum(ws)), tau2 = tau2, Q = Q, k = k, sws = sum(ws))
}

## ---- H1 definitions (manuscript; shared predictive scale, differ only in the multiplier) ----
conf_scores_h1 <- function(y, v) vapply(seq_along(y), function(j) {
  f <- dl(y[-j], v[-j]); abs(y[j] - f$mu) / sqrt(f$tau2 + f$se^2 + v[j]) }, 0)

pis_h1 <- function(y, v, se_new) {
  n <- length(y); f <- dl(y, v); sp <- sqrt(f$tau2 + f$se^2 + se_new^2)
  out <- list(fit = f)
  if (n >= 3) {
    t2 <- qt(1 - ALPHA / 2, n - 2); out$standard <- c(lo = f$mu - t2 * sp, hi = f$mu + t2 * sp, mult = t2)
    q <- max(1, sum((1 / (v + f$tau2)) * (y - f$mu)^2) / (n - 1))
    sph <- sqrt(f$tau2 + q / f$sws + se_new^2); t1 <- qt(1 - ALPHA / 2, n - 1)
    out$hksj <- c(lo = f$mu - t1 * sph, hi = f$mu + t1 * sph, mult = t1)
    out$cochrane <- c(lo = f$mu - t1 * sp, hi = f$mu + t1 * sp, mult = t1)   # Cochrane v6.5 t_(n-1) on the same scale (S1)
  }
  if (n >= 4) {
    s <- conf_scores_h1(y, v); m <- ceiling(LVL * (n + 1)); q <- if (m <= n) sort(s)[m] else max(s)
    out$conformal <- c(lo = f$mu - q * sp, hi = f$mu + q * sp, mult = q); out$scores <- s
  }
  out
}

## ---- H0 definitions (d8914fe) ----
pis_h0 <- function(y, se) {
  k <- length(y); v <- se^2
  s <- vapply(seq_len(k), function(j) {
    yl <- y[-j]; vl <- v[-j]; w <- 1 / vl; sw <- sum(w); mfe <- sum(w * yl) / sw
    Q <- sum(w * (yl - mfe)^2); C <- sw - sum(w^2) / sw
    t2 <- if (C > 0) max(0, (Q - (k - 2)) / C) else 0
    ws <- 1 / (vl + t2); th <- sum(ws * yl) / sum(ws)
    abs(y[j] - th) / sqrt(v[j] + t2) }, 0)
  lev <- min(ceiling(LVL * (k + 1)) / k, 1)
  thr <- unname(quantile(s, lev, type = 7))
  f <- dl(y, v); sig <- sqrt(median(se)^2 + f$tau2)
  tt2 <- qt(1 - ALPHA / 2, k - 2); pse <- sqrt(f$tau2 + f$se^2)
  q <- sum((1 / (v + f$tau2)) * (y - f$mu)^2) / (k - 1)
  tt1 <- qt(1 - ALPHA / 2, k - 1); hse <- sqrt(f$tau2 + q / f$sws)
  qf <- max(1, q); hsef <- sqrt(f$tau2 + qf / f$sws)
  list(threshold = thr, conformal = c(lo = f$mu - thr * sig, hi = f$mu + thr * sig),
       standard = c(lo = f$mu - tt2 * pse, hi = f$mu + tt2 * pse),
       hksj = c(lo = f$mu - tt1 * hse, hi = f$mu + tt1 * hse),
       hksj_floor = c(lo = f$mu - tt1 * hsef, hi = f$mu + tt1 * hsef))   # HEAD variant (floor added in 34b7a40)
}

inside <- function(x, iv) as.integer(iv[["lo"]] <= x && x <= iv[["hi"]])
near <- function(x, iv) min(abs(x - iv[["lo"]]) / max(1, abs(iv[["lo"]])), abs(x - iv[["hi"]]) / max(1, abs(iv[["hi"]]))) <= 1e-9
close_rel <- function(a, r, tol = 1e-9) !is.null(a) && !is.na(a) && is.finite(a) && abs(a - r) <= tol * max(1, abs(r))
I2 <- function(Q, k) if (Q <= 0) 0 else max(0, (Q - (k - 1)) / Q) * 100
