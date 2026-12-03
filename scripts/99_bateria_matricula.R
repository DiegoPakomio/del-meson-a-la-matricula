# ==============================================================================
# 99_bateria_matricula.R
# Batería de robustez del eslabón identificado (matrícula de primer año, SDID).
# Criterio fijado y subido antes de correr: docs/criterio_bateria_matricula.md
# (commit aff6eb5; desviación declarada antes de correr en el commit 026b409:
# el control sintético con intercepto usa λ = 1/T0).
#   1. Placebos en el tiempo: datos 2007-2013, ley fingida en 2009-2013, SDID de QF.
#   2. Control sintético con intercepto (Doudchenko e Imbens 2016; Ferman y Pinto 2021).
#   3. Rango de QF entre las 18 con SDID, DiD y control sintético con intercepto.
# Lectura: pasa los placebos si los cinco |ATT| falsos < +0,239; un estimador sostiene
# a QF si queda 1 o 2 de 18 por |ATT| con ajuste fuera del tercio peor.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid); library(ggplot2)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera %in% pool, anio %in% 2007:2019) |> mutate(logm = log(n_matricula_nueva))
stopifnot(n_distinct(panel$carrera) == 18, all(is.finite(panel$logm)))

matrices <- function(tratada, donantes, anios, inicio) {
  df <- panel |> filter(carrera %in% c(tratada, donantes), anio %in% anios) |>
    mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
}
estimar <- function(S, metodo) {
  T0 <- S$T0
  switch(metodo,
         sdid = synthdid_estimate(S$Y, S$N0, T0),
         did  = did_estimate(S$Y, S$N0, T0),
         sc_intercepto = synthdid_estimate(S$Y, S$N0, T0, eta.omega = 1e-6, omega.intercept = TRUE,
                                           weights = list(lambda = rep(1 / T0, T0))),
         sc_intercepto_lambda0 = synthdid_estimate(S$Y, S$N0, T0, eta.omega = 1e-6, omega.intercept = TRUE,
                                                   weights = list(lambda = rep(0, T0))))
}
ajuste <- function(est, S) {   # RMSPE previo y posterior del contrafactual implícito
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda; Y <- S$Y; N0 <- S$N0; T0 <- S$T0; trt <- nrow(Y)
  sc <- as.numeric(om %*% Y[1:N0, , drop = FALSE])
  gap <- Y[trt, ] - (sc + sum(lam * (Y[trt, 1:T0] - sc[1:T0])))
  c(pre = sqrt(mean(gap[1:T0]^2)), post = sqrt(mean(gap[-(1:T0)]^2)))
}

# --- Guarda: SDID de QF = +0,239 -------------------------------------------------------------
S_qf <- matrices(qf, controles, 2007:2019, 2014)
att_sdid <- as.numeric(estimar(S_qf, "sdid"))
cat(sprintf("Guarda: SDID de QF = %.4f (paper 0,2387)\n", att_sdid)); stopifnot(abs(att_sdid - 0.2387) < 5e-4)

# --- 1. Placebos en el tiempo ----------------------------------------------------------------
pt <- bind_rows(lapply(2009:2013, function(k) {
  S <- matrices(qf, controles, 2007:2013, k)
  data.frame(anio_fingido = k, att = as.numeric(estimar(S, "sdid")), anios_post = 2013 - k + 1)
}))
pasa <- all(abs(pt$att) < att_sdid)
cat("\n=== 1. Placebos en el tiempo (datos 2007-2013) ===\n"); print(pt, row.names = FALSE, digits = 3)
cat(sprintf("Máximo |ATT| falso %.3f frente al verdadero %.3f: %s\n", max(abs(pt$att)), att_sdid, ifelse(pasa, "PASA", "FALLA")))

# --- 2 y 3. Estimadores y placebo in-space ---------------------------------------------------
metodos <- c("sdid", "did", "sc_intercepto", "sc_intercepto_lambda0")
res <- bind_rows(lapply(metodos, function(m) {
  bind_rows(lapply(pool, function(u) {
    don <- if (u == qf) controles else setdiff(controles, u)
    S <- matrices(u, don, 2007:2019, 2014); e <- estimar(S, m); a <- ajuste(e, S)
    data.frame(metodo = m, carrera = u, att = as.numeric(e), rmspe_pre = a[["pre"]], cociente = a[["post"]] / a[["pre"]])
  }))
})) |> group_by(metodo) |>
  mutate(rango_att = rank(-abs(att), ties.method = "max"), rango_ajuste = rank(rmspe_pre, ties.method = "max"),
         rango_cociente = rank(-cociente, ties.method = "max")) |> ungroup()
q <- res |> filter(carrera == qf) |>
  mutate(sostiene = rango_att <= 2 & rango_ajuste <= 12,
         estado = ifelse(rango_ajuste > 12, "no concluyente (ajuste)", ifelse(rango_att <= 2, "SOSTIENE", "no sostiene")))
cat("\n=== 2-3. QF con cada estimador (placebo in-space entre 18) ===\n")
print(as.data.frame(q |> transmute(metodo, att = round(att, 3), rango_att, rango_ajuste, rango_cociente, estado)), row.names = FALSE)
for (m in metodos) {
  arriba <- res |> filter(metodo == m, rango_att < q$rango_att[q$metodo == m]) |> arrange(rango_att)
  if (nrow(arriba)) cat(sprintf("  %s, por encima de QF: %s\n", m,
                                paste(sprintf("%s %+.3f (ajuste %d)", arriba$carrera, arriba$att, arriba$rango_ajuste), collapse = "; ")))
}

nuevos <- q |> filter(metodo %in% c("did", "sc_intercepto"))
lectura <- if (!pasa) "NO SE SOSTIENE (falla un placebo en el tiempo)" else if (all(nuevos$sostiene)) "SE SOSTIENE" else "PARCIAL"
cat(sprintf("\nLECTURA: %s\n", lectura))

# --- Figura: placebos en el tiempo ----------------------------------------------------------
g <- ggplot(pt, aes(factor(anio_fingido), att)) + geom_col(width = 0.5, fill = "grey60") +
  geom_hline(yintercept = 0, color = "grey60") +
  geom_hline(yintercept = att_sdid, color = "#B22222", linetype = "dashed") +
  annotate("text", x = 0.6, y = att_sdid, label = sprintf("Efecto verdadero (2014-2019): +%.3f", att_sdid),
           hjust = 0, vjust = -0.6, color = "#B22222", size = 3.5) +
  labs(x = "Año en que se finge la ley (datos 2007-2013)", y = "ATT del SDID sobre log de la matrícula",
       title = "Placebos en el tiempo: la matrícula de QF antes de la ley",
       subtitle = "Ley fingida en cada año previo, con las 17 carreras donantes") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/placebos_en_el_tiempo_matricula.png", g, width = 8, height = 4.5, dpi = 150)
cat("\n[figura] output/figuras/placebos_en_el_tiempo_matricula.png\n")

saveRDS(list(placebos_tiempo = pt, estimadores = res, qf = q, lectura = lectura), "data/processed/bateria_matricula.rds")
cat("[guardado] data/processed/bateria_matricula.rds\n")
