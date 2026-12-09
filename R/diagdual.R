diagdual <- function(vp, fp, fn, vn) {
  counts <- list(vp, fp, fn, vn)
  valid <- vapply(counts, function(x) {
    is.null(dim(x)) && typeof(x) %in% c("integer", "double") &&
      !is.object(x) && length(x) == 1L && is.finite(x) &&
      x >= 0 && x == floor(x)
  }, logical(1))
  if (!all(valid) || sum(unlist(counts)) > 2147483647) {
    stop("Se requieren cuatro enteros no negativos con suma <= 2147483647.",
         call. = FALSE)
  }
  if (sum(unlist(counts)) == 0) {
    stop("La tabla no puede estar vacia.", call. = FALSE)
  }
  vp <- as.double(vp)
  fp <- as.double(fp)
  fn <- as.double(fn)
  vn <- as.double(vn)
  ratio <- function(x, y) {
    if (is.na(y) || y == 0) NA_real_ else x / y
  }
  proportion <- function(x, n) {
    if (n == 0) return(rep(NA_real_, 3L))
    lower <- if (x == 0) 0 else stats::qbeta(0.025, x, n - x + 1)
    upper <- if (x == n) 1 else stats::qbeta(0.975, x + 1, n - x)
    c(x / n, lower, upper)
  }

  sens <- proportion(vp, vp + fn)
  esp <- proportion(vn, fp + vn)
  or <- ratio(vp * vn, fp * fn)
  or_ci <- c(NA_real_, NA_real_)
  if (all(c(vp, fp, fn, vn) > 0)) {
    margin <- stats::qnorm(0.975) * sqrt(sum(1 / c(vp, fp, fn, vn)))
    or_ci <- exp(log(or) + c(-margin, margin))
  }
  values <- rbind(sens, esp, proportion(vp, vp + fp),
                  proportion(vn, fn + vn),
                  c(ratio(sens[1], ratio(fp, fp + vn)), NA, NA),
                  c(ratio(ratio(fn, vp + fn), esp[1]), NA, NA),
                  c(or, or_ci), c(sens[1] + esp[1] - 1, NA, NA))
  dimnames(values) <- list(c("sens", "esp", "vpp", "vpn", "lrp", "lrn",
                             "or", "youden"),
                           c("estimacion", "ic_inf", "ic_sup"))
  values
}

