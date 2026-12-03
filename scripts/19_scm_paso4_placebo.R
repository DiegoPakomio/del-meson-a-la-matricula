# ==============================================================================
# 19_scm_paso4_placebo.R
# CONTROL SINTÉTICO — PASO 4: inferencia placebo (Synthetic DiD).
#
# Este es el número decisivo. Pre-registrado en docs/preregistro_scm_matricula.md
# (commit 36cf743). Aterrizado contra el checklist de aer-robustness (Coverage
# Gate: cubrir cross-unit + in-time placebo; reportar IC 95% junto al p-value).
#
# TESTS:
#   1. CROSS-UNIT (in-space): se reasigna el tratamiento 2014 a cada uno de los
#      17 controles (QF fuera del pool donante de cada placebo, estándar Abadie:
#      la tratada real no dona). Se rankea QF entre las 18 unidades.
#        - PRIMARIO (pre-registrado): |ATT|, dos colas. Piso p = 1/18 ≈ 0.056.
#        - SECUNDARIO (robustez): ratio RMSPE post/pre (Abadie clásico).
#        - Suplementario: una cola positiva.
#      Se corre para las DOS ventanas pre-registradas: 2014-2019 y 2016-2019.
#   2. IN-TIME (falsificación): fecha de tratamiento FICTICIA en 2011 (pre real).
#      pre 2007-2010, "post" 2011-2013. El ATT de QF debe dar ≈ 0.
#   3. IC 95% del ATT real vía SE placebo nativa de synthdid (vcov placebo).
#
# NO se hace robustez de muestra/estimador acá (leave-one-out, time-weights
# alternativos, AugSCM) → eso es PASO 5.
# ==============================================================================

library(dplyr)
library(synthdid)
library(ggplot2)

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf       <- "QUIMICA Y FARMACIA"
controles <- setdiff(carreras_principal, qf)          # 17
stopifnot(length(controles) == 17)

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

# --- Contrafactual SDID explícito → pre/post RMSPE (idéntico a script 18) ------
sdid_gap <- function(est, S) {
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; Ntot <- nrow(Y)
  ctrl <- 1:N0; trt <- Ntot
  sc <- as.numeric(om %*% Y[ctrl, , drop = FALSE])
  offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))
  gap <- Y[trt, ] - (sc + offset)
  yr <- as.integer(colnames(Y)); names(gap) <- yr
  list(gap = gap,
       pre_rmspe  = sqrt(mean(gap[yr <= 2013]^2)),
       post_rmspe = sqrt(mean(gap[yr >= 2014]^2)))
}

# --- Estima SDID para una unidad tratada, ventana y pool donante dados --------
fit_att <- function(anios, treated, donors) {
  df <- panel %>%
    filter(carrera %in% c(treated, donors), anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == treated & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0)
  g <- sdid_gap(est, S)
  list(att = as.numeric(est), ratio = g$post_rmspe / g$pre_rmspe,
       pre_rmspe = g$pre_rmspe, gap = g$gap, est = est, S = S)
}

# ============================ 1. CROSS-UNIT PLACEBO ===========================
run_window <- function(anios, etiqueta) {
  real <- fit_att(anios, qf, controles)                       # QF: 17 donantes
  plac <- lapply(controles, function(d)                       # placebo: 16 donantes
    fit_att(anios, d, setdiff(controles, d)))
  names(plac) <- controles

  att   <- c(QF = real$att,   sapply(plac, `[[`, "att"))
  ratio <- c(QF = real$ratio, sapply(plac, `[[`, "ratio"))
  n <- length(att)                                            # 18

  rank_abs   <- sum(abs(att) >= abs(att["QF"]))               # 1 = más extrema
  rank_pos   <- sum(att      >= att["QF"])
  rank_ratio <- sum(ratio    >= ratio["QF"])

  # IC 95% del ATT real vía SE placebo nativa
  se <- sqrt(as.numeric(vcov(real$est, method = "placebo")))
  ci <- real$att + c(-1, 1) * 1.96 * se

  cat(sprintf("\n===== CROSS-UNIT PLACEBO — ventana %s =====\n", etiqueta))
  cat(sprintf("ATT(QF) = %+.4f (%+.1f%%) | SE placebo = %.4f | IC95 = [%+.4f, %+.4f] (%+.1f%%, %+.1f%%)\n",
      real$att, (exp(real$att)-1)*100, se, ci[1], ci[2],
      (exp(ci[1])-1)*100, (exp(ci[2])-1)*100))
  cat(sprintf("PRIMARIO  |ATT| dos colas : rank %d/%d  → p = %.3f\n", rank_abs, n, rank_abs/n))
  cat(sprintf("suplem.   ATT una cola (+): rank %d/%d  → p = %.3f\n", rank_pos, n, rank_pos/n))
  cat(sprintf("SECUND.   ratio RMSPE     : rank %d/%d  → p = %.3f\n", rank_ratio, n, rank_ratio/n))

  ord <- order(-att)
  tab <- data.frame(unidad = names(att)[ord],
                    att = round(att[ord], 4),
                    ratio_rmspe = round(ratio[ord], 2))
  cat("\n--- Todas las unidades por ATT (desc.) ---\n"); print(tab, row.names = FALSE)

  list(att = att, ratio = ratio, real = real, plac = plac,
       p_abs = rank_abs/n, p_pos = rank_pos/n, p_ratio = rank_ratio/n,
       se = se, ci = ci, tab = tab)
}

res_full <- run_window(2007:2019, "2014-2019 (PRIMARIA)")
res_2016 <- run_window(c(2007:2013, 2016:2019), "2016-2019 (SECUNDARIA)")

# =============================== 2. IN-TIME PLACEBO ==========================
# Fecha ficticia 2011 dentro del pre real. pre 2007-2010, "post" 2011-2013.
df_it <- panel %>%
  filter(carrera %in% carreras_principal, anio %in% 2007:2013) %>%
  mutate(logm = log(n_matricula_nueva),
         treat = as.integer(carrera == qf & anio >= 2011))
S_it  <- panel.matrices(as.data.frame(df_it), "carrera", "anio", "logm", "treat")
est_it <- synthdid_estimate(S_it$Y, S_it$N0, S_it$T0)
att_it <- as.numeric(est_it)
cat(sprintf("\n===== IN-TIME PLACEBO (fecha ficticia 2011) =====\n"))
cat(sprintf("ATT(QF) fecha falsa 2011-2013 = %+.4f (%+.1f%%)  | real 2014-2019 = %+.4f\n",
    att_it, (exp(att_it)-1)*100, res_full$real$att))
msg_it <- if (abs(att_it) < 0.5 * abs(res_full$real$att)) {
  "→ Falsificación OK: efecto en fecha falsa muy por debajo del real.\n"
} else {
  "→ ATENCIÓN: efecto en fecha falsa no despreciable; revisar.\n"
}
cat(msg_it)

# ================================= 3. FIGURA ================================
# Placebo plot de Abadie: trayectorias de gap grises (placebos) + QF rojo.
gaps <- lapply(c(list(QF = res_full$real), res_full$plac), function(u) {
  data.frame(anio = as.integer(names(u$gap)), gap = as.numeric(u$gap))
})
df_fig <- bind_rows(gaps, .id = "unidad") %>%
  mutate(es_qf = unidad == "QF")
p <- ggplot() +
  geom_hline(yintercept = 0, color = "grey70") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey50") +
  geom_line(data = filter(df_fig, !es_qf), aes(anio, gap, group = unidad),
            color = "grey75", linewidth = 0.4) +
  geom_line(data = filter(df_fig, es_qf), aes(anio, gap),
            color = "#B22222", linewidth = 1.1) +
  labs(title = "Placebo in-space: gap real − sintético, QF vs. 17 controles",
       subtitle = sprintf("QF (rojo) | p(|ATT|, 2 colas) = %.3f · p(ratio RMSPE) = %.3f",
                          res_full$p_abs, res_full$p_ratio),
       x = NULL, y = "Gap (log-puntos)") +
  theme_minimal(base_size = 12)
ggsave("output/figuras/scm_placebo_inspace.png", p, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/scm_placebo_inspace.png\n")

# ================================= GUARDAR =================================
saveRDS(list(res_full = res_full, res_2016 = res_2016, att_it = att_it),
        "data/processed/scm_paso4_placebo.rds")
cat("[guardado] data/processed/scm_paso4_placebo.rds\n")
cat("\n(Robustez de muestra/estimador/time-weights = PASO 5.)\n")
