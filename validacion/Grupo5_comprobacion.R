# Practica II SGBD. Grupo 5. Integrantes: 
# Lucrezia Galli	(lugalli-blip)
# Marta Arias Mosquera	(maaria15-beep)
# Yuliya Sahanyuk	(yulia513)
# David González Martín	(pantlo)

# El orden de los recuentos es VP, FP, FN, VN.
library(diagdual)

casos <- list(clinico = c(11, 34, 2, 294),
              equilibrado = c(10, 10, 10, 10),
              sin_fp = c(11, 0, 2, 294),
              sin_enfermos = c(0, 34, 0, 294),
              perfecto = c(11, 0, 0, 294),
              or_cero = c(0, 3, 5, 6))

referencia <- function(vp, fp, fn, vn) {
  exitos <- c(vp, vn, vp, vn)
  totales <- exitos + c(fn, fp, fp, fn)
  ref <- matrix(NA_real_, 8, 3)
  for (i in seq_along(totales)) {
    if (totales[i] > 0) {
      prueba <- binom.test(exitos[i], totales[i])
      ref[i, ] <- c(prueba$estimate, prueba$conf.int)
    }
  }
  tasa_fp <- fp / (fp + vn)
  tasa_fn <- fn / (vp + fn)
  ref[5:8, 1] <- c(ref[1, 1] / tasa_fp, tasa_fn / ref[2, 1],
                     vp * vn / (fp * fn), ref[1, 1] + ref[2, 1] - 1)
  ref[!is.finite(ref)] <- NA_real_
  if (all(c(vp, fp, fn, vn) > 0)) {
    modelo <- glm(cbind(c(vp, fp), c(fn, vn)) ~ c(1, 0),
                  family = binomial())
    ref[7, ] <- exp(c(coef(modelo)[2], confint.default(modelo)[2, ]))
  }
  ref
}

resultados <- lapply(names(casos), function(caso) {
  tabla <- casos[[caso]]
  cat("\n", caso, " (VP, FP, FN, VN): ", paste(tabla, collapse = ", "),
      "\n", sep = "")
  resultado <- do.call(diagdual, as.list(tabla))
  print(round(resultado, 4))
  ref <- do.call(referencia, as.list(tabla))
  stopifnot(isTRUE(all.equal(round(unname(resultado), 4), round(ref, 4))))
  data.frame(caso = caso, indicador = rownames(resultado), round(resultado, 4),
             row.names = NULL)
})

invalidos <- list(c(0, 0, 0, 0), c(-1, 34, 2, 294),
                 c(1.5, 34, 2, 294), c(NA, 34, 2, 294),
                 c(Inf, 34, 2, 294), c("x", 34, 2, 294),
                 c(1, 2, 3), c(2147483647, 1, 0, 0))
for (tabla in invalidos) {
  error <- tryCatch(do.call(diagdual, as.list(tabla)), error = identity)
  stopifnot(inherits(error, "error"))
  cat("Error controlado [", paste(tabla, collapse = ", "), "]: ",
      conditionMessage(error), "\n", sep = "")
}

write.csv(do.call(rbind, resultados), "resultados_r.csv", row.names = FALSE,
          na = ".")
cat("Validacion R completada. Referencia: binom.test y glm/log-Wald.\n")

