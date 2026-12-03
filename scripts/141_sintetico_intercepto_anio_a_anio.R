# ==============================================================================
# 141_sintetico_intercepto_anio_a_anio.R
# El control sintético con intercepto de la cadena, año a año, frente al SDID (hallazgo 1df).
#
# Exploratorio, sin criterio fijado antes: se corrió a pedido de Diego el 2026-10-20, al ver que el
# sintético de la matrícula no sigue a QF antes de la ley. Reproduce el bloque 5 del script 135 (synthdid con omega.intercept, eta.omega = 1e-6 y pesos de tiempo
# uniformes; hallazgo 1da y Sección VI) y el SDID del 134, con QF y cada placebo, y guarda lo que el 135 no guarda:
# el contrafactual y la brecha de cada año, el ajuste previo y los pesos. Sus cifras no entran al manuscrito;
# son insumo de D13 (2018-2019 frente a 2015-2017) y D14 (el estimador por su ajuste fuera de muestra).
# Guardas: SDID matrícula +0,350 y programas +0,387; sintético con intercepto matrícula +0,465, programas +0,425 y
# demanda +5,72 (Sección VI).
# Salida: data/processed/sintetico_intercepto_anio_a_anio.rds y output/figuras/sintetico_intercepto_*.png
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2); library(cowplot); library(synthdid)})
out <- "output/figuras"
pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; VENT <- list(demanda = 2015:2019, programas = 2018:2019, matricula = 2018:2019)
coma <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
cu <- readRDS("data/processed/cadena_universo_programas.rds")
datos <- list(demanda = s88 |> filter(eslabon == "demanda") |> transmute(carrera, anio, valor),
              programas = cu$series_programas_pool |> transmute(carrera, anio, valor = log(prog)),
              matricula = s88 |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor))
estimar <- function(dat, tratada, donantes, metodo) {
  df <- dat |> filter(carrera %in% c(tratada, donantes), anio %in% 2007:2019) |> mutate(treat = as.integer(carrera == tratada & anio >= 2015))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat"); T0 <- S$T0
  e <- switch(metodo, sdid = synthdid_estimate(S$Y, S$N0, T0),
              sc_int = synthdid_estimate(S$Y, S$N0, T0, eta.omega = 1e-6, omega.intercept = TRUE, weights = list(lambda = rep(1 / T0, T0))))
  w <- attr(e, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:T0] - sc[1:T0]))
  aa <- as.integer(colnames(Y))
  list(y = setNames(Y[tr, ], aa), cf = setNames(cf, aa), gap = setNames(Y[tr, ] - cf, aa), omega = setNames(as.numeric(w$omega), rownames(Y)[1:S$N0]))
}
res <- list()
for (m in c("sdid", "sc_int")) for (k in names(VENT)) {
  r <- lapply(setNames(pool, pool), function(u) estimar(datos[[k]], u, setdiff(pool, if (u == qf) u else c(u, qf)), m))
  ef <- sapply(r, function(u) mean(u$gap[as.character(VENT[[k]])])); pre <- sapply(r, function(u) sqrt(mean(u$gap[as.character(2007:2014)]^2)))
  res[[m]][[k]] <- list(r = r, ef = ef, pre = pre, lugar = sum(ef >= ef[[qf]]), fit = sum(pre <= pre[[qf]]))
  cat(sprintf("%-6s %-10s QF %s | lugar %d de 18 | ajuste previo %s, lugar %d | primeras: %s\n", m, k, coma(ef[[qf]]), res[[m]][[k]]$lugar,
              coma(pre[[qf]]), res[[m]][[k]]$fit, paste(sprintf("%s %s", substr(names(sort(ef, decreasing = TRUE))[1:3], 1, 14),
                                                                  coma(sort(ef, decreasing = TRUE)[1:3])), collapse = "; ")))
}
stopifnot(round(res$sdid$matricula$ef[[qf]], 3) == 0.350, round(res$sdid$programas$ef[[qf]], 3) == 0.387,
          round(res$sc_int$matricula$ef[[qf]], 3) == 0.465, round(res$sc_int$programas$ef[[qf]], 3) == 0.425,
          round(res$sc_int$demanda$ef[[qf]], 2) == 5.72)
g_mat <- res$sc_int$matricula$r[[qf]]$gap
cat("\nBrecha de la matrícula de QF con el sintético con intercepto:\n"); print(round(g_mat, 3))
cat(sprintf("Rango previo (2007-2014): %s a %s\n", coma(min(g_mat[as.character(2007:2014)])), coma(max(g_mat[as.character(2007:2014)]))))
cat("\nPesos del sintético con intercepto en la matrícula de QF (mayores):\n")
print(round(sort(res$sc_int$matricula$r[[qf]]$omega, decreasing = TRUE)[1:6], 3))

# Figura: QF frente a los dos contrafactuales, en unidades naturales, y la brecha de cada uno frente a su rango previo
ROJO <- "#B22222"; tema <- theme_minimal(base_size = 13) + theme(panel.grid.minor = element_blank(), legend.position = "bottom")
fig <- function(k, f, ylab, fmt) {
  a <- 2007:2019; ch <- as.character(a)
  d <- bind_rows(data.frame(anio = a, serie = "QF", v = f(res$sdid[[k]]$r[[qf]]$y[ch])),
                 data.frame(anio = a, serie = "Contrafactual SDID (versión del paper)", v = f(res$sdid[[k]]$r[[qf]]$cf[ch])),
                 data.frame(anio = a, serie = "Contrafactual del sintético con intercepto", v = f(res$sc_int[[k]]$r[[qf]]$cf[ch])))
  d$serie <- factor(d$serie, levels = unique(d$serie))
  arriba <- ggplot(d, aes(anio, v, color = serie, linetype = serie, linewidth = serie)) +
    annotate("rect", xmin = min(VENT[[k]]) - 0.5, xmax = 2019.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
    geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey40") + geom_line() +
    scale_color_manual(values = c(ROJO, "black", "#2B6F8E"), name = NULL) +
    scale_linetype_manual(values = c("solid", "22", "solid"), name = NULL) + scale_linewidth_manual(values = c(1.3, 1.1, 1), name = NULL) +
    scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = fmt) + labs(x = NULL, y = ylab) + tema +
    guides(color = guide_legend(nrow = 3))
  g <- bind_rows(data.frame(anio = a, est = "SDID (versión del paper)", g = res$sdid[[k]]$r[[qf]]$gap[ch]),
                 data.frame(anio = a, est = "Sintético con intercepto", g = res$sc_int[[k]]$r[[qf]]$gap[ch]))
  rg <- g |> filter(anio <= 2014) |> group_by(est) |> summarise(lo = min(g), hi = max(g))
  abajo <- ggplot(g, aes(anio, g)) + facet_wrap(~est, nrow = 1) +
    geom_rect(data = rg, aes(xmin = 2006.5, xmax = 2019.5, ymin = lo, ymax = hi), inherit.aes = FALSE, fill = "grey80", alpha = 0.6) +
    geom_hline(yintercept = 0, color = "grey50", linewidth = 0.3) + geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey40") +
    geom_col(data = filter(g, anio >= 2015), fill = ROJO, width = 0.6) + geom_point(data = filter(g, anio <= 2014), color = ROJO, size = 1.6) +
    scale_x_continuous(breaks = seq(2007, 2019, 4)) + labs(x = NULL, y = "Brecha") + theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank())
  ggsave(file.path(out, sprintf("sintetico_intercepto_%s.png", k)), plot_grid(arriba, abajo, ncol = 1, rel_heights = c(1.35, 1)),
         width = 7.5, height = 7.4, dpi = 140, bg = "white")
}
fig("matricula", exp, "Matrícula de primer año", function(x) formatC(round(x), format = "d", big.mark = ".", decimal.mark = ","))
fig("programas", exp, "Programas", function(x) coma(x, 0))
fig("demanda", identity, "% en primera preferencia", function(x) coma(x, 0))
saveRDS(res, "data/processed/sintetico_intercepto_anio_a_anio.rds")
cat("Listo:", out, "y data/processed/sintetico_intercepto_anio_a_anio.rds\n")
