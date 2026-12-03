# ==============================================================================
# 90_control_sintetico_comun.R
# Un solo control sintético para toda la cadena (pesos comunes para varios
# resultados; Sun, Ben-Michael y Feller, 2025, REStat).
#
# Criterio fijado y subido antes de correr: docs/criterio_control_sintetico_comun.md
# (commit 7e0ab1c).
#
# Eslabones: demanda ("plan A"), corte, oferta (log instituciones), matrícula (log).
# Ajuste 2007-2013; cada serie centrada en su promedio 2007-2013 y dividida por la
# DE de las series centradas de los donantes en 2007-2013; pesos en el simplex que
# minimizan la distancia en los 28 puntos previos apilados (osqp). Efecto = brecha
# promedio 2015-2019; índice de la cadena = promedio de los efectos estandarizados.
# Placebo in-space con QF fuera del pool. Distingue si QF queda 1a o 2a por el índice
# (con signo) y su ajuste previo no está en el tercio peor.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2); library(osqp); library(Matrix)})

qf <- "QUIMICA Y FARMACIA"
anios <- 2007:2019; PRE <- 2007:2013; POST <- 2015:2019
esl <- c("demanda", "corte", "oferta", "matricula")

series <- readRDS("data/processed/orden_de_la_cadena.rds")$series %>%
  mutate(valor = ifelse(eslabon == "oferta", log(valor), valor)) %>% filter(eslabon %in% esl)
carreras <- sort(unique(series$carrera)); stopifnot(length(carreras) == 18)
Y <- lapply(setNames(esl, esl), function(e) {
  m <- series %>% filter(eslabon == e) %>% select(carrera, anio, valor) %>%
    pivot_wider(names_from = anio, values_from = valor) %>% arrange(carrera)
  mm <- as.matrix(m[, as.character(anios)]); rownames(mm) <- m$carrera; mm
})
stopifnot(all(sapply(Y, function(m) !anyNA(m))))

pesos_simplex <- function(X0, x1) {
  J <- ncol(X0)
  P <- Matrix(2 * crossprod(X0) + diag(1e-8, J), sparse = TRUE)
  q <- as.numeric(-2 * crossprod(X0, x1))
  A <- Matrix(rbind(rep(1, J), diag(J)), sparse = TRUE)
  s <- solve_osqp(P, q, A, l = c(1, rep(0, J)), u = c(1, rep(Inf, J)),
                  pars = osqpSettings(verbose = FALSE, eps_abs = 1e-10, eps_rel = 1e-10, max_iter = 200000L, polishing = TRUE))
  w <- pmax(s$x, 0); w / sum(w)
}

estimar <- function(tratada, donantes) {
  pre <- as.character(PRE)
  Z <- lapply(Y, function(m) {
    m <- m[c(donantes, tratada), , drop = FALSE]
    cen <- m - rowMeans(m[, pre, drop = FALSE])
    s <- sd(as.numeric(cen[donantes, pre]))
    list(cen = cen, z = cen / s, s = s)
  })
  X0 <- do.call(rbind, lapply(Z, function(z) t(z$z[donantes, pre, drop = FALSE])))
  x1 <- unlist(lapply(Z, function(z) z$z[tratada, pre]))
  w <- setNames(pesos_simplex(X0, x1), donantes)
  gaps <- lapply(Z, function(z) list(
    z = z$z[tratada, ] - as.numeric(w %*% z$z[donantes, , drop = FALSE]),
    orig = z$cen[tratada, ] - as.numeric(w %*% z$cen[donantes, , drop = FALSE])))
  ef_z <- sapply(gaps, function(g) mean(g$z[as.character(POST)]))
  ef_o <- sapply(gaps, function(g) mean(g$orig[as.character(POST)]))
  rmspe <- sqrt(mean(unlist(lapply(gaps, function(g) g$z[pre]))^2))
  rmspe_k <- sapply(gaps, function(g) sqrt(mean(g$z[pre]^2)))
  list(w = w, gaps = gaps, ef_z = ef_z, ef_o = ef_o, indice = mean(ef_z), rmspe = rmspe, rmspe_k = rmspe_k,
       mat_1419 = mean(gaps$matricula$orig[as.character(2014:2019)]), escala = sapply(Z, `[[`, "s"))
}

donantes <- setdiff(carreras, qf)
r_qf <- estimar(qf, donantes)
pl <- lapply(setNames(donantes, donantes), function(d) estimar(d, setdiff(donantes, d)))

indice <- c(QF = r_qf$indice, sapply(pl, `[[`, "indice"))
rmspe <- c(QF = r_qf$rmspe, sapply(pl, `[[`, "rmspe"))
rango <- 1 + sum(indice[-1] > indice[1]); rango_fit <- 1 + sum(rmspe[-1] < rmspe[1])
lect <- if (rango_fit >= 13) "NO CONCLUYENTE (ajuste en el tercio peor)" else if (rango <= 2) "DISTINGUE LA CADENA" else "NO DISTINGUE"

cat("=== Pesos comunes de la QF sintética (>= 0,01) ===\n")
w <- sort(r_qf$w, decreasing = TRUE); print(round(w[w >= 0.01], 3))
cat("\nEscalas (DE de las series centradas de los donantes, 2007-2013):\n"); print(round(r_qf$escala, 4))

cat("\n=== Brecha de QF por eslabón y año (unidades originales; demanda en pp, corte en puntos, oferta y matrícula en log) ===\n")
print(round(sapply(r_qf$gaps, function(g) g$orig), 3))

cat("\n=== Efecto 2015-2019 por eslabón ===\n")
tab_k <- data.frame(eslabon = esl, efecto_original = round(r_qf$ef_o, 3), efecto_estandarizado = round(r_qf$ef_z, 2),
                    rmspe_previo_z = round(r_qf$rmspe_k, 2),
                    lugar = sapply(esl, function(e) 1 + sum(sapply(pl, function(p) p$ef_z[[e]]) > r_qf$ef_z[[e]])))
print(tab_k, row.names = FALSE)
cat(sprintf("Matrícula 2014-2019: %+.3f log puntos\n", r_qf$mat_1419))

cat(sprintf("\n=== Índice de la cadena: %+.2f | lugar %d de 18 (p = %.3f) | ajuste previo %.2f, lugar %d de 18 ===\n",
            r_qf$indice, rango, rango / 18, r_qf$rmspe, rango_fit))
cat("LECTURA:", lect, "\n")
cat("\nÍndice de las 18 (ordenado):\n"); print(round(sort(indice, decreasing = TRUE), 2))
cat("\nAjuste previo de las 18 (ordenado):\n"); print(round(sort(rmspe), 2))

# --- Figura: brecha por eslabón con la banda de placebos (unidades estandarizadas) ----
etiq <- c(demanda = "Demanda (plan A)", corte = "Corte", oferta = "Oferta (log instituciones)", matricula = "Matrícula (log)")
fig <- bind_rows(lapply(esl, function(e) {
  plm <- sapply(pl, function(p) p$gaps[[e]]$z)
  data.frame(eslabon = etiq[[e]], anio = anios, qf = r_qf$gaps[[e]]$z,
             p10 = apply(plm, 1, quantile, 0.1), p90 = apply(plm, 1, quantile, 0.9))
})) %>% mutate(eslabon = factor(eslabon, etiq))
g <- ggplot(fig, aes(anio)) +
  geom_ribbon(aes(ymin = p10, ymax = p90), fill = "grey85") +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey45") +
  geom_line(aes(y = qf), color = "#B22222", linewidth = 1) + geom_point(aes(y = qf), color = "#B22222", size = 1.6) +
  facet_wrap(~ eslabon, ncol = 2) + scale_x_continuous(breaks = seq(2007, 2019, 3)) +
  labs(x = NULL, y = "QF menos su sintético (en desviaciones estándar)",
       title = "Toda la cadena frente a una sola QF sintética",
       subtitle = "Pesos comunes ajustados en 2007-2013. Gris: percentiles 10-90 de los placebos") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
ggsave("output/figuras/control_sintetico_comun.png", g, width = 9, height = 6.5, dpi = 150)
cat("\n[figura] output/figuras/control_sintetico_comun.png\n")

saveRDS(list(qf = r_qf, placebos = pl, indice = indice, rmspe = rmspe, rango = rango, rango_fit = rango_fit,
             lectura = lect, tabla = tab_k), "data/processed/control_sintetico_comun.rds")
cat("[guardado] data/processed/control_sintetico_comun.rds\n")
