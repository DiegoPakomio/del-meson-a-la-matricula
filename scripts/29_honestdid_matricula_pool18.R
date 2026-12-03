# ==============================================================================
# 29_honestdid_matricula_pool18.R
# HonestDiD (Rambachan & Roth 2023) sobre el event-study de matrícula, pool 18
# (insumo del script 28). Sensibilidad de la conclusión a violaciones del
# supuesto de tendencias paralelas.
#
# QUÉ HACE HonestDiD: en vez de asumir que el pre-trend plano se extrapola exacto
# al post (=parallel trends), acota cuánto puede desviarse la tendencia diferencial
# y devuelve intervalos de confianza ROBUSTOS para el efecto. El BREAKDOWN es el
# nivel de violación en que el CI robusto toca el cero por primera vez.
#
# EJE QUE ATACA: identificación (tendencias paralelas). NO resuelve el eje de
# inferencia (N1=1); ese sigue en manos de la permutación in-space (script 19).
# Por eso se reporta bajo DOS matrices de varianza, como rango honesto:
#   - sigma_iid     : conservadora (SE grandes, todo ancho).
#   - sigma_cluster : Arellano HC1 por carrera (SE chicas; sobre-rechaza con 1 tratado).
# El promedio de ambas NO es defendible (una es válida-imprecisa, la otra tiene la
# distribución de referencia mal por 1 solo tratado); el rango expone la dependencia.
#
# DOS RESTRICCIONES:
#   - Relative Magnitudes (Mbar): violación post <= Mbar x mayor violación pre.
#     Primaria (es la que nombró el referato). OJO: el pre casi plano la hace
#     generosa (escala sobre una base chica).
#   - Smoothness (M): acota la curvatura (2a derivada) de la tendencia diferencial,
#     independiente de la magnitud pre. Complemento honesto al punto anterior.
#
# Objetivo de interes (l_vec): efecto de 2018 y de 2019 por separado (los headline).
# ==============================================================================

suppressMessages({ library(HonestDiD); library(dplyr); library(ggplot2) })

inp <- readRDS("data/processed/honestdid_input_matricula_pool18.rds")
betahat <- inp$betahat
nPre    <- inp$numPrePeriods    # 6  (2007..2012)
nPost   <- inp$numPostPeriods   # 6  (2014..2019)
stopifnot(length(betahat) == nPre + nPost)

# l_vec selecciona qué combinación de los coeficientes POST es el objetivo.
# Vector canonico e_j: aisla un año post individual. Post = [2014,15,16,17,18,19].
l_2018 <- c(0,0,0,0,1,0)   # 5º post = 2018
l_2019 <- c(0,0,0,0,0,1)   # 6º post = 2019

sigmas <- list(iid = inp$sigma_iid, cluster = inp$sigma_cluster)

# Grillas de sensibilidad
Mbar_grid <- c(0, 0.5, 1, 1.5, 2)          # relative magnitudes
M_grid    <- c(0, 0.01, 0.02, 0.03, 0.05)  # smoothness (en log-pts de curvatura/año)

# ------------------------------------------------------------------------------
# Helper: breakdown = menor valor de la grilla cuyo CI robusto incluye 0.
#         (Si ningún valor incluye 0 -> "> max grilla"; si el primero ya lo
#          incluye -> "<= primer valor".)
# ------------------------------------------------------------------------------
breakdown <- function(tab, grid_col) {
  incluye0 <- tab$lb <= 0 & tab$ub >= 0
  if (!any(incluye0)) return(paste0("> ", max(tab[[grid_col]])))
  primero <- min(tab[[grid_col]][incluye0])
  paste0("~", primero)
}

resultados <- list()

for (sig_nombre in names(sigmas)) {
  Sigma <- sigmas[[sig_nombre]]
  for (anio_obj in c("2018", "2019")) {
    l_vec <- if (anio_obj == "2018") l_2018 else l_2019

    # --- Relative Magnitudes -------------------------------------------------
    rm <- createSensitivityResults_relativeMagnitudes(
      betahat = betahat, sigma = Sigma,
      numPrePeriods = nPre, numPostPeriods = nPost,
      l_vec = l_vec, Mbarvec = Mbar_grid)

    # --- Smoothness ----------------------------------------------------------
    sd <- createSensitivityResults(
      betahat = betahat, sigma = Sigma,
      numPrePeriods = nPre, numPostPeriods = nPost,
      l_vec = l_vec, Mvec = M_grid)

    # CI original (M/Mbar = 0) para referencia
    orig <- constructOriginalCS(
      betahat = betahat, sigma = Sigma,
      numPrePeriods = nPre, numPostPeriods = nPost, l_vec = l_vec)

    resultados[[paste(sig_nombre, anio_obj, sep = "_")]] <- list(
      sigma = sig_nombre, anio = anio_obj,
      rm = rm, sd = sd, orig = orig,
      breakdown_Mbar = breakdown(rm, "Mbar"),
      breakdown_M    = breakdown(sd, "M"))
  }
}

# ------------------------------------------------------------------------------
# Reporte
# ------------------------------------------------------------------------------
cat("\n================= HonestDiD — matrícula QF, pool 18 =================\n")
cat("betahat post (2014-2019):", paste(round(betahat[(nPre+1):(nPre+nPost)],3), collapse=", "), "\n\n")

for (k in names(resultados)) {
  r <- resultados[[k]]
  cat(sprintf("--- Sigma = %-7s | Año = %s ---\n", r$sigma, r$anio))
  cat(sprintf("  CI original (Mbar=M=0):   [%.3f, %.3f]\n", r$orig$lb, r$orig$ub))
  cat("  Relative Magnitudes (Mbar -> CI robusto):\n")
  print(as.data.frame(r$rm[, c("Mbar","lb","ub")]), row.names = FALSE, digits = 3)
  cat(sprintf("    -> breakdown Mbar: %s\n", r$breakdown_Mbar))
  cat("  Smoothness (M -> CI robusto):\n")
  print(as.data.frame(r$sd[, c("M","lb","ub")]), row.names = FALSE, digits = 3)
  cat(sprintf("    -> breakdown M: %s\n\n", r$breakdown_M))
}

cat("=== RESUMEN breakdown (rango sobre las dos sigma) ===\n")
resumen <- data.frame(
  clave        = names(resultados),
  sigma        = sapply(resultados, `[[`, "sigma"),
  anio         = sapply(resultados, `[[`, "anio"),
  breakdown_Mbar = sapply(resultados, `[[`, "breakdown_Mbar"),
  breakdown_M    = sapply(resultados, `[[`, "breakdown_M"),
  row.names = NULL)
print(resumen, row.names = FALSE)

saveRDS(resultados, "data/processed/honestdid_resultados_matricula_pool18.rds")
cat("\n[guardado] data/processed/honestdid_resultados_matricula_pool18.rds\n")

# ------------------------------------------------------------------------------
# Figura: CI robusto vs Mbar (relative magnitudes), 2019, ambas sigma
# ------------------------------------------------------------------------------
plot_df <- bind_rows(lapply(c("iid","cluster"), function(s) {
  r <- resultados[[paste(s, "2019", sep = "_")]]
  data.frame(Mbar = r$rm$Mbar, lb = r$rm$lb, ub = r$rm$ub, sigma = s)
}))
p <- ggplot(plot_df, aes(Mbar, ymin = lb, ymax = ub, color = sigma)) +
  geom_hline(yintercept = 0, color = "grey40", linetype = "dashed") +
  geom_errorbar(width = 0.06, position = position_dodge(width = 0.08)) +
  labs(title = "HonestDiD (Relative Magnitudes) — efecto matrícula QF 2019",
       subtitle = "CI robusto vs. Mbar; el breakdown es donde el CI cruza 0.",
       x = expression(bar(M)~"(violación post / máxima violación pre)"),
       y = "CI robusto del efecto 2019 (log-pts)", color = "Sigma") +
  theme_minimal(base_size = 12)
ggsave("output/figuras/honestdid_rm_matricula_2019.png", p, width = 9, height = 6, dpi = 300)
cat("[guardado] output/figuras/honestdid_rm_matricula_2019.png\n")
