# ==============================================================================
# replicacion_statspai/03_diagnostico_sc_intercepto.R
# Por qué el control sintético con intercepto de StatsPAI (synth, method = "demeaned") no coincide al decimal con el
# del script 115 (synthdid_estimate con eta.omega = 1e-6, omega.intercept = TRUE y lambda = 1/T0).
# Hipótesis: synthdid resuelve los pesos con Frank-Wolfe, se detiene en min.decrease = 1e-5 * noise.level o en
# 10.000 iteraciones y después "esparsifica" (anula los pesos menores a un cuarto del máximo y vuelve a optimizar);
# StatsPAI resuelve el mismo problema hasta el óptimo. Si es así, al quitar la esparsificación y exigir convergencia
# synthdid debe acercarse a StatsPAI, y el error previo de StatsPAI no debe ser mayor que el del original.
# Lee solo insumos/ y resultados/ de esta carpeta.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid)})
dir <- "replicacion_statspai"
datos <- read.csv(file.path(dir, "insumos/pool_eslabones.csv"), encoding = "UTF-8")
qf <- "QUIMICA Y FARMACIA"; fechas <- c(demanda = 2015, programas = 2018, matricula = 2018)

est <- function(dat, tratada, donantes, inicio, variante) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(df, "carrera", "anio", "valor", "treat"); T0 <- S$T0
  args <- list(Y = S$Y, N0 = S$N0, T0 = T0, eta.omega = 1e-6, omega.intercept = TRUE, weights = list(lambda = rep(1 / T0, T0)))
  if (grepl("sin_esparsificar", variante)) args["sparsify"] <- list(NULL)   # args$sparsify <- NULL borraría el elemento
  if (grepl("^convergida", variante)) { args$max.iter <- 1e6; args$min.decrease <- 1e-12 }
  as.numeric(do.call(synthdid_estimate, args))
}
variantes <- c("original", "sin_esparsificar", "convergida", "convergida_sin_esparsificar")
filas <- list()
for (esl in names(fechas)) {
  d <- datos |> filter(eslabon == esl); u <- unique(d$carrera); ctl <- setdiff(u, qf)
  spai <- read.csv(file.path(dir, sprintf("resultados/C_sc_intercepto_pool_%s_todas.csv", esl)), encoding = "UTF-8")
  for (cc in c(qf, ctl)) {
    don <- if (cc == qf) ctl else setdiff(ctl, cc)
    v <- sapply(variantes, function(x) est(d, cc, don, fechas[[esl]], x))
    filas[[length(filas) + 1]] <- data.frame(eslabon = esl, carrera = cc, t(v), statspai = spai$att[spai$carrera == cc])
  }
}
r <- bind_rows(filas) |> mutate(across(all_of(variantes), ~ statspai - .x, .names = "dif_{.col}"))
write.csv(r, file.path(dir, "resultados/C_diagnostico_sc_intercepto.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat("Máxima diferencia absoluta con StatsPAI, por eslabón y variante de synthdid:\n")
print(r |> group_by(eslabon) |> summarise(across(starts_with("dif_"), ~ max(abs(.x)))) |> as.data.frame(), digits = 3)
cat("\nQF:\n"); print(r |> filter(carrera == qf) |> select(eslabon, all_of(variantes), statspai), digits = 7)
cat("\nLugar de QF (orden con signo, empates en contra) en cada variante:\n")
print(r |> group_by(eslabon) |> summarise(across(c(all_of(variantes), statspai), ~ sum(.x >= .x[carrera == qf]))) |> as.data.frame())
