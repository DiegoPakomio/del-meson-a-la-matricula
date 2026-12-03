# ==============================================================================
# 122_potencia_cadena.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_potencia_cadena.md (2026-10-07).
# Responde al R3.2 del referato simulado de la octava corrida: tamaño y potencia de la prueba de la cadena.
#
# Comparación: las 17 carreras de control del pool, sin QF. Cada una hace por turno de tratada frente a las otras 16, con
# la tratada fuera de los donantes de cada placebo. Especificación del paper: ingreso (1t), "plan A" desde 2015, programas
# (región, umbral 5) y matrícula desde 2018, SDID, orden con signo. Un eslabón se cumple si la tratada queda 1 o 2 entre 17
# (16 en el ingreso, sin Derecho) con el ajuste en los 11 mejores (fuera del tercio peor de 17); para Derecho, tres eslabones.
# Cadena plantada: a la serie de la tratada se le suma delta x la brecha año a año de QF en cada eslabón desde su fecha, y
# delta x (+0,174) a su cambio del ingreso; delta = 0 (sin planta), 0,5 y 1.
# Lectura fijada: concluyente si con delta = 1 se detecta en al menos 14 de 17 y con delta = 0 arman su cadena a lo sumo 2.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; C <- pool[-1]; DELTAS <- c(0, 0.5, 1)
corto <- function(x) substr(x, 1, 26)

sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}

# --- Series del paper --------------------------------------------------------------------------------------------
bat <- readRDS("data/processed/demre_bateria_pool_universo.rds")$pool
planA <- bat |> filter(medida == "b") |> select(carrera, anio, valor)
prog <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool |> transmute(carrera, anio, valor = log(prog))
mat <- readRDS("data/processed/orden_de_la_cadena.rds")$series |> filter(eslabon == "matricula") |> select(carrera, anio, valor)
stopifnot(all(sapply(list(planA, prog, mat), function(d) nrow(d) == 18 * 13)))
eslabones <- list(demanda = list(d = planA, f = 2015), programas = list(d = prog, f = 2018), matricula = list(d = mat, f = 2018))
ing <- readRDS("data/processed/cadena_placebos_afinados.rds")$tablas_pool$ingreso$`1t`
ing <- setNames(ing$ef, ing$carrera)

# Brechas de QF que se plantan (QF frente a las 17).
gQF <- lapply(eslabones, function(L) sdid(L$d, qf, C, L$f))
stopifnot(round(gQF$demanda$att, 2) == 5.75, round(gQF$programas$att, 3) == 0.319, round(gQF$matricula$att, 3) == 0.328,
          round(ing[[qf]], 3) == 0.174)
cat("Guarda: brechas de QF con efectos +5,75, +0,319 y +0,328; ingreso +0,174\n")

# --- Simulación --------------------------------------------------------------------------------------------------
res <- list(); por_eslabon <- list()
for (c in C) {
  otras <- setdiff(C, c)
  fila <- list()
  for (k in names(eslabones)) {
    L <- eslabones[[k]]; dat <- L$d |> filter(carrera != qf)
    plac <- lapply(otras, function(d) sdid(dat, d, setdiff(otras, d), L$f)); names(plac) <- otras
    ef_p <- sapply(plac, `[[`, "att"); pre_p <- sapply(plac, `[[`, "pre")
    for (dl in DELTAS) {
      g <- gQF[[k]]$gap; post <- as.integer(names(g)) >= L$f
      add <- setNames(dl * g[post], names(g)[post])
      datc <- dat |> mutate(valor = ifelse(carrera == c & as.character(anio) %in% names(add), valor + add[as.character(anio)], valor))
      foc <- sdid(datc, c, otras, L$f)
      ef <- c(foc$att, ef_p); pre <- c(foc$pre, pre_p)
      r <- sum(ef >= foc$att); fit <- sum(pre <= foc$pre)
      fila[[paste(k, dl)]] <- data.frame(carrera = c, delta = dl, eslabon = k, ef = foc$att, lugar = r, ajuste = fit, n = length(ef),
                                         pasa = r <= 2 && fit <= floor(2 * length(ef) / 3))
    }
  }
  if (c != "DERECHO") {
    vi <- ing[setdiff(names(ing), qf)]; stopifnot(length(vi) == 16)
    for (dl in DELTAS) {
      v <- vi; v[c] <- v[c] + dl * ing[[qf]]
      r <- sum(v >= v[c])
      fila[[paste("ingreso", dl)]] <- data.frame(carrera = c, delta = dl, eslabon = "ingreso", ef = v[[c]], lugar = r, ajuste = NA, n = 16, pasa = r <= 2)
    }
  }
  res[[c]] <- bind_rows(fila); cat("lista:", c, "\n")
}
R <- bind_rows(res)
# Chequeo de la identidad: el efecto plantado es el observado más delta x el efecto de QF.
chk <- R |> filter(eslabon != "ingreso") |> group_by(carrera, eslabon) |>
  summarise(dif = max(abs(ef[delta == 1] - ef[delta == 0] - c(demanda = gQF$demanda$att, programas = gQF$programas$att,
                                                              matricula = gQF$matricula$att)[eslabon[1]])), .groups = "drop")
cat("Identidad del efecto plantado, diferencia máxima:", signif(max(chk$dif), 3), "\n")

cad <- R |> group_by(carrera, delta) |> summarise(eslabones = n(), cumple = all(pasa), lugares = paste(lugar, collapse = ","),
                                                  ajustes = paste(ifelse(is.na(ajuste), "-", ajuste), collapse = ","), .groups = "drop")
pot <- cad |> group_by(delta) |> summarise(detectadas = sum(cumple), de = n(), .groups = "drop")
cat("\n=== Detección de la cadena (todas sus partes) ===\n"); print(as.data.frame(pot), row.names = FALSE)
cat("\nPor eslabón (fracción que se cumple):\n")
print(as.data.frame(R |> group_by(delta, eslabon) |> summarise(se_cumple = sum(pasa), de = n(), por_lugar = sum(lugar <= 2), .groups = "drop")), row.names = FALSE)
cat("\nDetalle con delta = 1 (orden: demanda, programas, matrícula, ingreso):\n")
print(as.data.frame(cad |> filter(delta == 1) |> mutate(carrera = corto(carrera))), row.names = FALSE)
cat("\nSin planta (delta = 0), carreras que arman su cadena:\n")
print(as.data.frame(cad |> filter(delta == 0, cumple) |> mutate(carrera = corto(carrera))), row.names = FALSE)

pot1 <- pot$detectadas[pot$delta == 1]; falsas <- pot$detectadas[pot$delta == 0]
concl <- pot1 >= 14 && falsas <= 2
cat(sprintf("\nLECTURA: con la cadena de QF entera se detecta en %d de 17; sin planta, %d cadenas falsas -> %s\n", pot1, falsas,
            ifelse(concl, "CONCLUYENTE", "NO CONCLUYENTE")))
saveRDS(list(resultados = R, cadenas = cad, potencia = pot, concluyente = concl, brechas_QF = lapply(gQF, `[[`, "gap")),
        "data/processed/potencia_cadena.rds")
cat("[guardado] data/processed/potencia_cadena.rds\n")
