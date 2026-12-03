# ==============================================================================
# 17_scm_paso1c_demeaned_proxy.R
# CONTROL SINTÉTICO — PASO 1c: proxy DE-MEDIADO (outcome-blind).
#
# El SCM clásico en NIVELES (script 16) falló: QF fuera del casco convexo (es la
# carrera más chica) → RMSPE pre 0.28, pesos perversos (91% Obstetricia, el
# donante contaminado). Diagnóstico → estimador con offset de unidad.
#
# Este script es un PROXY de Synthetic DiD: de-media cada serie por su media
# pre-2014 y ajusta el sintético sobre las trayectorias DE-MEDIADAS. Pregunta:
# ¿el de-mediado (a) resuelve el casco y (b) da pesos sensatos, bajando el peso
# de Obstetricia (+16%/año) y TO (+27%/año) porque su FORMA no calza la de QF
# (plana)? Sigue siendo outcome-blind: solo usa 2007-2013.
#
# ⚠ Proxy diagnóstico, NO el estimador primario (se fija en Paso 2). El pool
# sigue CONGELADO y COMPLETO — este script NO saca ninguna carrera.
# ==============================================================================

library(dplyr)
library(tidyr)

set.seed(2014)
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

tratada <- "QUIMICA Y FARMACIA"
pre_anios <- 2007:2013
salud <- c("QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","OBSTETRICIA Y PUERICULTURA")

d <- panel %>% filter(anio %in% pre_anios) %>%
  transmute(carrera, anio, log_m = log(n_matricula_nueva)) %>%
  group_by(carrera) %>% mutate(dm = log_m - mean(log_m)) %>% ungroup()  # DE-MEDIADO

wide <- d %>% select(carrera, anio, dm) %>%
  pivot_wider(names_from = anio, values_from = dm) %>% arrange(carrera)
Y1 <- as.numeric(wide[wide$carrera == tratada, as.character(pre_anios)])
donantes <- setdiff(wide$carrera, tratada)
Y0 <- as.matrix(wide[match(donantes, wide$carrera), as.character(pre_anios)])
K <- length(donantes)

obj <- function(theta) {
  w <- exp(theta - max(theta)); w <- w / sum(w)
  sum((Y1 - as.numeric(t(Y0) %*% w))^2)
}
mejores <- lapply(1:60, function(i) {
  op <- optim(rnorm(K, 0, 2), obj, method = "BFGS", control = list(maxit = 3000))
  w <- exp(op$par - max(op$par)); w <- w / sum(w)
  list(rmspe = sqrt(op$value / length(Y1)), w = w)
})
best <- mejores[[which.min(sapply(mejores, `[[`, "rmspe"))]]
w <- best$w; names(w) <- donantes
rmspe_pre <- best$rmspe
rmspe_range <- range(sapply(mejores, `[[`, "rmspe"))

pend <- panel %>% filter(anio %in% pre_anios) %>%
  transmute(carrera, anio, log_m = log(n_matricula_nueva), t = anio - 2013) %>%
  group_by(carrera) %>% summarise(pend = coef(lm(log_m ~ t))[2], .groups = "drop")

cat("============ SCM PASO 1c — PROXY DE-MEDIADO (SDID), outcome-blind ============\n")
cat(sprintf("RMSPE pre (de-mediado): %.4f | rango en 60 arranques: [%.4f, %.4f]\n",
            rmspe_pre, rmspe_range[1], rmspe_range[2]))

cat("\n--- Pesos del sintético de-mediado (donantes con w >= 1%) ---\n")
tab_w <- tibble(donante = donantes, peso = w) %>%
  left_join(pend, by = c("donante" = "carrera")) %>%
  mutate(grupo = if_else(donante %in% salud, "Salud", "No-salud"),
         pct_anual_pre = round((exp(pend) - 1) * 100, 1)) %>%
  arrange(desc(peso)) %>% filter(peso >= 0.01) %>%
  transmute(donante, grupo, peso = round(peso, 3), pct_anual_pre)
print(as.data.frame(tab_w), row.names = FALSE)

cat("\n--- Chequeo directo de la pregunta de Diego ---\n")
foco <- c("OBSTETRICIA Y PUERICULTURA","TERAPIA OCUPACIONAL")
cat("Peso en NIVELES (script 16): Obstetricia 0.909, TO 0.000\n")
cat(sprintf("Peso DE-MEDIADO (este):    Obstetricia %.3f, TO %.3f\n",
            w["OBSTETRICIA Y PUERICULTURA"], w["TERAPIA OCUPACIONAL"]))
peso_salud <- sum(w[names(w) %in% salud]); peso_nosalud <- sum(w[!names(w) %in% salud])
cat(sprintf("Peso total Salud: %.3f | No-salud: %.3f\n", peso_salud, peso_nosalud))

cat("\n--- Interpretación automática ---\n")
if (w["OBSTETRICIA Y PUERICULTURA"] < 0.10) {
  cat("→ De-mediar BAJA a Obstetricia por sí solo (peso <10%): el método la\n")
  cat("  descarta por mal ajuste de FORMA, sin sacarla del pool. Objetivo de\n")
  cat("  Diego logrado por los datos, no por decisión manual.\n")
} else {
  cat("→ Obstetricia sigue con peso alto aun de-mediando: el problema NO es solo\n")
  cat("  de nivel; hay una decisión de diseño real que discutir (chat de diseño).\n")
}
cat("\n(Pool completo y congelado; ninguna carrera fue excluida. Outcome-blind.)\n")

saveRDS(list(pesos = w, rmspe_pre = rmspe_pre),
        "data/processed/scm_paso1c_demeaned.rds")
