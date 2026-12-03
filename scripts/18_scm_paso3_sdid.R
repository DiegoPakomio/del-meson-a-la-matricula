# ==============================================================================
# 18_scm_paso3_sdid.R
# CONTROL SINTÉTICO — PASO 3: estimación Synthetic DiD (Arkhangelsky et al. 2021).
#
# PRIMER VISTAZO AL POST-2014. Todo lo de este script está pre-comprometido en
# docs/preregistro_scm_matricula.md (commit 36cf743). Estimador, pool, ventana,
# transformación y estimandos NO se eligen acá; se ejecutan.
#
# Estimandos pre-registrados:
#   - PRIMARIO:  ATT agregado SDID sobre el bloque post 2014-2019 completo.
#   - SECUNDARIO (teórico, pre-comprometido): ATT agregado sobre 2016-2019
#     (1ª ola de aperturas; rezago de 2-5 años para acreditar programa nuevo).
#   - DIAGNÓSTICO (no inferencial): trayectoria del gap año a año 2007-2019.
#
# Inferencia (placebo in-space) = PASO 4, script 19. Acá NO se hace inferencia.
#
# Pool CONGELADO: QF + 17 controles = carreras_principal (idéntico a script 11).
# Trabajo Social está en el panel pero NO en el pool congelado → se excluye.
# ==============================================================================

library(dplyr)
library(synthdid)
library(ggplot2)

# --- Pool congelado, idéntico a script 11 (NO usar las 19 del panel) ----------
carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
stopifnot(length(setdiff(carreras_principal, qf)) == 17)  # 17 controles

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

# --- Preparación: log(matrícula), ventana 2007-2019, indicador de tratamiento -
prep <- function(anios) {
  df <- panel %>%
    filter(carrera %in% carreras_principal, anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == qf & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))                      # sin ceros/log(0)
  stopifnot(nrow(df) == length(carreras_principal) * length(anios))  # balanceado
  panel.matrices(as.data.frame(df), unit = "carrera", time = "anio",
                 outcome = "logm", treatment = "treat")
}

# ============================ ESTIMANDO PRIMARIO ==============================
# Bloque completo: pre 2007-2013 (T0=7), post 2014-2019 (6 años).
S_full <- prep(2007:2019)
est_full <- synthdid_estimate(S_full$Y, S_full$N0, S_full$T0)
att_primario <- as.numeric(est_full)

# --- Contrafactual SDID explícito (para trayectoria y pre-RMSPE) --------------
# Ŷ_QF,t^0 = Σω·Y_ctrl,t + offset, con offset = Σλ·(Y_QF,s − Σω·Y_ctrl,s) en pre.
w  <- attr(est_full, "weights")
om <- w$omega; lam <- w$lambda
Y  <- S_full$Y; N0 <- S_full$N0; T0 <- S_full$T0
Ntot <- nrow(Y); ctrl <- 1:N0; trt <- Ntot
sc     <- as.numeric(om %*% Y[ctrl, , drop = FALSE])       # sintético (nivel) por año
offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))             # offset DiD (pre)
cf     <- sc + offset                                      # QF sintético, todos los años
gap    <- Y[trt, ] - cf                                    # gap real − sintético
anios  <- as.integer(colnames(Y))
names(gap) <- anios
pre_rmspe <- sqrt(mean(gap[anios <= 2013]^2))

# Cross-check contra la función nativa del paquete (deben coincidir en post)
ec <- as.numeric(synthdid_effect_curve(est_full))          # efectos post 2014-2019
chk <- max(abs(ec - gap[anios >= 2014]))

# =========================== ESTIMANDO SECUNDARIO =============================
# 1ª ola: pre 2007-2013 (T0=7), post 2016-2019 (se omiten 2014-2015 del panel).
S_2 <- prep(c(2007:2013, 2016:2019))
est_2016 <- synthdid_estimate(S_2$Y, S_2$N0, S_2$T0)
att_secundario <- as.numeric(est_2016)

# ================================ REPORTE =====================================
cat("========== SCM PASO 3 — Synthetic DiD (pre-registrado, commit 36cf743) ==========\n")
cat(sprintf("Pool: QF + 17 controles | pre 2007-2013 (T0=%d) | ajuste pre-RMSPE = %.4f\n",
            T0, pre_rmspe))
cat(sprintf("Cross-check effect_curve vs gap explícito (max |dif|): %.2e\n\n", chk))

cat("--- ESTIMANDOS PRE-REGISTRADOS (log-puntos; %% aprox = exp(att)-1) ---\n")
cat(sprintf("  PRIMARIO   ATT 2014-2019 = %+.4f  (%+.1f%%)\n",
            att_primario, (exp(att_primario) - 1) * 100))
cat(sprintf("  SECUNDARIO ATT 2016-2019 = %+.4f  (%+.1f%%)\n",
            att_secundario, (exp(att_secundario) - 1) * 100))

cat("\n--- DIAGNÓSTICO: trayectoria del gap real − sintético (no inferencial) ---\n")
tab_gap <- data.frame(anio = anios, gap = round(as.numeric(gap), 4),
                      etapa = ifelse(anios <= 2013, "pre", "post"))
print(tab_gap, row.names = FALSE)

cat("\n--- Pesos de unidad (donantes con ω >= 1%) ---\n")
tab_w <- data.frame(donante = rownames(Y)[ctrl], omega = round(om, 3)) %>%
  arrange(desc(omega)) %>% filter(omega >= 0.01)
print(tab_w, row.names = FALSE)

cat("\n--- Pesos de tiempo (años pre con λ >= 1%) ---\n")
tab_l <- data.frame(anio = anios[1:T0], lambda = round(lam, 3)) %>%
  arrange(desc(lambda)) %>% filter(lambda >= 0.01)
print(tab_l, row.names = FALSE)

# ================================ FIGURA ======================================
# QF real vs QF sintético (casa: #B22222 QF, gris sintético), línea en 2014.
df_fig <- data.frame(
  anio = rep(anios, 2),
  matricula = exp(c(Y[trt, ], cf)),                        # de vuelta a niveles
  serie = rep(c("QF observada", "QF sintética (SDID)"), each = length(anios)))
p <- ggplot(df_fig, aes(anio, matricula, color = serie)) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey50") +
  geom_line(linewidth = 1) + geom_point(size = 1.6) +
  scale_color_manual(values = c("QF observada" = "#B22222",
                                "QF sintética (SDID)" = "grey55")) +
  labs(title = "Matrícula de primer año: QF observada vs. sintético SDID",
       subtitle = "Pool congelado QF + 17 controles · pre 2007-2013 · post 2014-2019 (pre-registrado)",
       x = NULL, y = "Matrícula de primer año", color = NULL) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("output/figuras/scm_sdid_matricula.png", p, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/scm_sdid_matricula.png\n")

# ================================ GUARDAR =====================================
saveRDS(list(
  att_primario = att_primario, att_secundario = att_secundario,
  gap = gap, pre_rmspe = pre_rmspe, omega = om, lambda = lam,
  est_full = est_full, est_2016 = est_2016
), "data/processed/scm_paso3_sdid.rds")
cat("[guardado] data/processed/scm_paso3_sdid.rds\n")
cat("\n(Inferencia placebo in-space = PASO 4. Acá solo estimación puntual.)\n")
