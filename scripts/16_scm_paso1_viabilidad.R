# ==============================================================================
# 16_scm_paso1_viabilidad.R
# CONTROL SINTÉTICO — PASO 1: diagnóstico de VIABILIDAD (solo pre-2014).
#
# OUTCOME-BLIND: NO se estima el efecto de tratamiento. Solo se pregunta si es
# viable construir un QF sintético que replique la trayectoria PRE-reforma
# (2007-2013) de QF, y si los pesos son económicamente sensatos.
#
# ⚠ ETIQUETA DE INTEGRIDAD. SCM se adopta como identificación central de matrícula
# DESPUÉS de ver el resultado de Hagemann → es un análisis SECUNDARIO / POST-HOC /
# NO PREREGISTRADO. El pool sigue congelado (commit baaf3df); se usa completo como
# donor pool, sin cambiar composición. Bioquímica y Química excluidas por SUTVA.
#
# Método del diagnóstico: SCM de trayectoria de outcome (log-matrícula), pesos
# w>=0, sum(w)=1, minimizando el error de ajuste pre-2014. Reparametrización
# softmax + optim (R base) — no requiere paquete. El estimador PRIMARIO del efecto
# (Paso 3) se fija en el Paso 2 y puede requerir instalar un paquete validado.
#
# CAVEAT clave (Paso 1d): QF es plana y hay solo 7 años pre con 18 donantes → el
# ajuste pre es fácil y poco diagnóstico (sistema sobre-parametrizado). Buen RMSPE
# pre NO prueba validez contrafactual; solo que ambos son planos. Se cuantifica.
# ==============================================================================

library(dplyr)
library(tidyr)

set.seed(2014)
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

tratada  <- "QUIMICA Y FARMACIA"
pre_anios <- 2007:2013

salud <- c("QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","OBSTETRICIA Y PUERICULTURA")

# Matriz log-matrícula, solo pre-período -------------------------------------
d <- panel %>% filter(anio %in% pre_anios) %>%
  transmute(carrera, anio, log_m = log(n_matricula_nueva))

wide <- d %>% pivot_wider(names_from = anio, values_from = log_m) %>%
  arrange(carrera)
Y1 <- as.numeric(wide[wide$carrera == tratada, as.character(pre_anios)])
donantes <- setdiff(wide$carrera, tratada)
Y0 <- as.matrix(wide[match(donantes, wide$carrera), as.character(pre_anios)])  # donantes x años

# SCM de outcome: minimiza ||Y1 - w'Y0||^2, w = softmax(theta) ---------------
K <- length(donantes)
obj <- function(theta) {
  w <- exp(theta - max(theta)); w <- w / sum(w)
  pred <- as.numeric(t(Y0) %*% w)
  sum((Y1 - pred)^2)
}
# múltiples arranques → chequear estabilidad de pesos (no-unicidad)
mejores <- lapply(1:40, function(i) {
  th0 <- rnorm(K, 0, 2)
  op <- optim(th0, obj, method = "BFGS", control = list(maxit = 2000))
  w <- exp(op$par - max(op$par)); w <- w / sum(w)
  list(rmspe = sqrt(op$value / length(Y1)), w = w)
})
best <- mejores[[which.min(sapply(mejores, `[[`, "rmspe"))]]
w <- best$w; names(w) <- donantes
rmspe_pre <- best$rmspe

# Dispersión de RMSPE entre arranques (¿solución estable?)
rmspe_range <- range(sapply(mejores, `[[`, "rmspe"))

# Pre-tendencia de cada carrera (para juzgar sensatez de pesos) ---------------
pend <- d %>% mutate(t = anio - 2013) %>% group_by(carrera) %>%
  summarise(pend = coef(lm(log_m ~ t))[2], .groups = "drop")

# ---------------------------------------------------------------------------
cat("================ SCM PASO 1 — VIABILIDAD (solo pre-2014) ================\n")
cat(sprintf("Tratada: %s | donantes: %d | años pre: %d (%d-%d)\n",
            tratada, K, length(pre_anios), min(pre_anios), max(pre_anios)))

cat("\n--- (a) RMSPE pre del sintético ---\n")
cat(sprintf("RMSPE pre óptimo: %.4f  (en log-puntos)\n", rmspe_pre))
cat(sprintf("Rango RMSPE en 40 arranques: [%.4f, %.4f]  (estabilidad de la solución)\n",
            rmspe_range[1], rmspe_range[2]))
# comparador: control equal-weight (proxy del DiD promediado)
w_eq <- rep(1/K, K); pred_eq <- as.numeric(t(Y0) %*% w_eq)
cat(sprintf("RMSPE pre control equal-weight (proxy DiD): %.4f\n",
            sqrt(mean((Y1 - pred_eq)^2))))

cat("\n--- (c) Pesos del sintético (donantes con w >= 1%) ---\n")
tab_w <- tibble(donante = donantes, peso = w) %>%
  left_join(pend, by = c("donante" = "carrera")) %>%
  mutate(grupo = if_else(donante %in% salud, "Salud", "No-salud"),
         pct_anual_pre = round((exp(pend) - 1) * 100, 1)) %>%
  arrange(desc(peso)) %>%
  filter(peso >= 0.01) %>%
  transmute(donante, grupo, peso = round(peso, 3), pct_anual_pre)
print(as.data.frame(tab_w), row.names = FALSE)
cat(sprintf("Suma de pesos mostrados: %.3f | nº donantes con w>=1%%: %d\n",
            sum(tab_w$peso), nrow(tab_w)))

cat("\n--- (c') Chequeo: ¿Obstetricia y TO reciben peso bajo, como esperamos? ---\n")
print(as.data.frame(tibble(donante = c("OBSTETRICIA Y PUERICULTURA","TERAPIA OCUPACIONAL"),
                           peso = round(w[c("OBSTETRICIA Y PUERICULTURA","TERAPIA OCUPACIONAL")], 4))),
      row.names = FALSE)

cat("\n--- (b) Casco convexo: ¿QF cae DENTRO de la envolvente de donantes? ---\n")
# condición necesaria: en cada año pre, QF dentro de [min,max] de donantes
hull <- sapply(seq_along(pre_anios), function(j) {
  rng <- range(Y0[, j]); Y1[j] >= rng[1] & Y1[j] <= rng[2]
})
hull_tab <- tibble(anio = pre_anios,
                   QF = round(Y1, 2),
                   min_donante = round(apply(Y0, 2, min), 2),
                   max_donante = round(apply(Y0, 2, max), 2),
                   dentro = hull)
print(as.data.frame(hull_tab), row.names = FALSE)
cat(sprintf("QF dentro del rango en %d de %d años pre.\n", sum(hull), length(hull)))

cat("\n--- (d) Caveat de diagnosticidad (sobre-parametrización) ---\n")
cat(sprintf("Grados: %d pesos libres vs %d ecuaciones (años pre). Ratio %.1f:1.\n",
            K, length(pre_anios), K / length(pre_anios)))
cat("Con QF plana + 7 puntos + 18 donantes, un RMSPE pre bajo es ESPERABLE y poco\n")
cat("informativo; los pesos pueden ser no únicos (ver rango entre arranques).\n")
cat("NO se estima aquí ningún efecto post-2014 (outcome-blind).\n")

saveRDS(list(pesos = w, rmspe_pre = rmspe_pre, hull = hull_tab,
             rmspe_range = rmspe_range),
        "data/processed/scm_paso1_viabilidad.rds")
cat("\nGuardado: data/processed/scm_paso1_viabilidad.rds\n")
