# ==============================================================================
# 135_cadena_fecha_unica_robustez.R
# La cadena con una sola fecha: la robustez fijada en el criterio (tarea D3 del plan de mejora).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_fecha_unica.md (commit 846596e). Núcleo: script 134
# (hallazgo 1cz). Mismo diseño: período previo común 2007-2014, primera cohorte expuesta 2015, ventanas de demanda
# 2015-2019 y de programas y matrícula 2018-2019, regla del Cuadro 1 (1 o 2 en el pool; las cinco primeras de 50 en el
# universo; ajuste fuera del tercio peor), orden con signo y empates en contra.
#  1. El universo de 50 (demanda, programas, matrícula; el ingreso en 34).
#  2. La ley fingida en 2009 y 2010, con datos hasta 2014 y el diseño corrido hacia atrás (sin ingreso).
#  3. Controles negativos: Bioquímica y Química frente a los 17 placebos del pool (sin ingreso).
#  4. Sacar cada carrera de comparación (17 versiones); la versión sin Obstetricia es la robustez de A3.
#  5. Control sintético con intercepto (lambda = 1/T0): el de synthdid y el convergido (A4 sigue abierta).
#  6. El pool de salud: QF y las nueve carreras de salud del pool (CINE 2013, script 105), piso 1/10.
# Guardas: el núcleo del 134; el universo reproduce la matrícula de QF con la fecha en 2018 (113: 0,2960); Bioquímica
# reproduce su matrícula con la fecha en 2018 (118: +0,147, 1 de 18); el control sintético con intercepto reproduce la
# demanda de QF del 115 (5,7192); el pool de salud reproduce la matrícula desde 2015 de 1ca (0,187, 1 de 10).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]
salud <- c("MEDICINA", "ODONTOLOGIA", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "ENFERMERIA", "KINESIOLOGIA",
           "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA", "OBSTETRICIA Y PUERICULTURA")
VENT <- list(demanda = 2015:2019, programas = 2018:2019, matricula = 2018:2019)
coma <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")

# --- Series ---------------------------------------------------------------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
cu <- readRDS("data/processed/cadena_universo_programas.rds")
datos <- list(demanda = s88 |> filter(eslabon == "demanda") |> transmute(carrera, anio, valor),
              programas = cu$series_programas_pool |> transmute(carrera, anio, valor = log(prog)),
              matricula = s88 |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor))
su <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
uni <- list(demanda = su |> filter(eslabon == "demanda") |> transmute(carrera, anio, valor),
            programas = cu$series_programas |> transmute(carrera, anio, valor),
            matricula = su |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor))
U <- sort(unique(uni$demanda$carrera)); qfu <- "Química y Farmacia"; stopifnot(length(U) == 50, qfu %in% U)
nb <- readRDS("data/processed/plan_a_controles_diagnosticos.rds")$neg_b |> transmute(carrera, anio, valor)
sn <- readRDS("data/processed/cadena_programas_falsificacion.rds")$series_negativo
neg <- list(demanda = nb, programas = sn |> transmute(carrera, anio, valor = log(prog)),
            matricula = sn |> transmute(carrera, anio, valor = matricula))
ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base; ingreso <- setNames(ing$ingreso, ing$carrera)
iu <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")$cambio_universo
ingreso_u <- setNames(iu$cambio, iu$carrera); stopifnot(length(ingreso_u) == 34)

# --- Estimadores ------------------------------------------------------------------------------------------------
estimar <- function(dat, tratada, donantes, inicio, metodo = "sdid") {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat"); T0 <- S$T0
  e <- switch(metodo,
    sdid = synthdid_estimate(S$Y, S$N0, T0),
    sc_int = synthdid_estimate(S$Y, S$N0, T0, eta.omega = 1e-6, omega.intercept = TRUE, weights = list(lambda = rep(1 / T0, T0))),
    sc_int_conv = do.call(synthdid_estimate, c(list(Y = S$Y, N0 = S$N0, T0 = T0, eta.omega = 1e-6, omega.intercept = TRUE,
                                                    weights = list(lambda = rep(1 / T0, T0)), max.iter = 1e6, min.decrease = 1e-12),
                                               list(sparsify = NULL))))
  w <- attr(e, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE]); gap <- Y[tr, ] - (sc + sum(w$lambda * (Y[tr, 1:T0] - sc[1:T0])))
  aa <- as.integer(colnames(Y)); names(gap) <- aa
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
lugar <- function(x, u) sum(x >= x[[u]], na.rm = TRUE)
# Un eslabón: el foco y cada placebo (las demás unidades, sin el foco entre los donantes)
eslabon <- function(dat, unidades, foco, inicio, ventana, top = 2, metodo = "sdid") {
  otras <- setdiff(unidades, foco)
  r <- c(setNames(list(estimar(dat, foco, otras, inicio, metodo)), foco),
         setNames(lapply(otras, function(d) estimar(dat, d, setdiff(otras, d), inicio, metodo)), otras))
  ef <- sapply(r, function(u) mean(u$gap[as.character(ventana)])); pre <- sapply(r, `[[`, "pre"); n <- length(ef)
  l <- lugar(ef, foco); fit <- sum(pre <= pre[[foco]])
  list(ef = ef, pre = pre, n = n, lugar = l, p = l / n, fit = fit, pasa = l <= top && fit <= floor(2 * n / 3))
}
eslabon_ingreso <- function(x, foco, top = 2) { x <- x[!is.na(x)]; l <- lugar(x, foco)
  list(ef = x, n = length(x), lugar = l, p = l / length(x), fit = NA, pasa = l <= top) }
cadena <- function(L, foco) {
  data.frame(lugares = paste(sapply(names(L), function(k) paste0(k, " ", L[[k]]$lugar, "/", L[[k]]$n)), collapse = "; "),
             ajustes = paste(sapply(L, function(e) ifelse(is.na(e$fit), "-", e$fit)), collapse = "|"),
             p = round(max(sapply(L, `[[`, "p")), 3), cumple = all(sapply(L, `[[`, "pasa")),
             fallan = paste(names(L)[!sapply(L, `[[`, "pasa")], collapse = ", "))
}
pool_cadena <- function(unidades, metodo = "sdid", con_ingreso = TRUE) {
  L <- lapply(setNames(names(VENT), names(VENT)), function(k) eslabon(datos[[k]], unidades, qf, 2015, VENT[[k]], 2, metodo))
  if (con_ingreso) L <- c(list(ingreso = eslabon_ingreso(ingreso[intersect(unidades, names(ingreso))], qf)), L)
  L
}

# --- Guardas ----------------------------------------------------------------------------------------------------
P <- pool_cadena(pool)
stopifnot(round(P$demanda$ef[[qf]], 3) == 5.749, round(P$programas$ef[[qf]], 3) == 0.387, round(P$matricula$ef[[qf]], 3) == 0.350,
          identical(unname(sapply(P, `[[`, "lugar")), c(1L, 1L, 2L, 1L)))
gu <- estimar(uni$matricula, qfu, setdiff(U, qfu), 2018); stopifnot(round(gu$att, 4) == 0.2960)
gb <- estimar(bind_rows(datos$matricula |> filter(carrera %in% controles), neg$matricula |> filter(carrera == "BIOQUIMICA")),
              "BIOQUIMICA", controles, 2018); stopifnot(round(gb$att, 3) == 0.147)
gs <- estimar(datos$demanda, qf, controles, 2015, "sc_int"); stopifnot(round(gs$att, 4) == 5.7192)
pm <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera %in% c(qf, salud), anio %in% 2007:2019) |>
  transmute(carrera, anio, valor = log(n_matricula_nueva))
gh <- eslabon(pm, c(qf, salud), qf, 2015, 2015:2019); stopifnot(round(gh$ef[[qf]], 3) == 0.187, sum(abs(gh$ef) >= abs(gh$ef[[qf]])) == 1)
cat("Guardas cumplidas: núcleo del 134 (1, 1, 2 y 1); universo con fecha 2018 (0,2960); Bioquímica con fecha 2018 (+0,147);",
    "control sintético con intercepto en la demanda (5,7192); pool de salud desde 2015 (0,187, 1 de 10).\n")

# --- 1. El universo de 50 -----------------------------------------------------------------------------------------
cat("\n=== 1. Universo de 50 (regla: entre las cinco primeras, ajuste fuera del tercio peor) ===\n")
LU <- c(list(ingreso = eslabon_ingreso(ingreso_u, qfu, 5)),
        lapply(setNames(names(VENT), names(VENT)), function(k) eslabon(uni[[k]], U, qfu, 2015, VENT[[k]], 5)))
for (k in names(LU)) { e <- LU[[k]]; o <- sort(e$ef, decreasing = TRUE)
  cat(sprintf("%-10s QF %s | %d de %d | ajuste %s | primeras: %s\n", k, coma(e$ef[[qfu]]), e$lugar, e$n, ifelse(is.na(e$fit), "-", e$fit),
              paste(sprintf("%s %s", substr(names(o)[1:4], 1, 24), coma(o[1:4])), collapse = "; "))) }
cu1 <- cadena(LU, qfu); print(cu1, row.names = FALSE)
completas_u <- U[sapply(U, function(cc) all(sapply(names(LU), function(k) { e <- LU[[k]]
  if (!cc %in% names(e$ef) || is.na(e$ef[[cc]])) return(FALSE); lugar(e$ef, cc) <= 5 })))]
cat("Carreras del universo entre las cinco primeras en los cuatro eslabones:", paste(completas_u, collapse = ", "), "\n")

# --- 2. La ley fingida ---------------------------------------------------------------------------------------------
cat("\n=== 2. Ley fingida (datos hasta 2014; sin ingreso). Pasa si la cadena fingida NO se cumple ===\n")
fing <- bind_rows(lapply(c(2009, 2010), function(L) {
  v <- list(demanda = (L + 1):2014, programas = (L + 4):min(L + 5, 2014), matricula = (L + 4):min(L + 5, 2014))
  E <- lapply(setNames(names(v), names(v)), function(k) eslabon(datos[[k]] |> filter(anio <= 2014), pool, qf, L + 1, v[[k]]))
  cbind(data.frame(ley = L, primera_expuesta = L + 1,
                   efectos = paste(sapply(names(E), function(k) paste0(k, " ", coma(E[[k]]$ef[[qf]]))), collapse = "; ")),
        cadena(E, qf))
}))
print(fing, row.names = FALSE)

# --- 3. Controles negativos ------------------------------------------------------------------------------------------
cat("\n=== 3. Bioquímica y Química frente a los 17 placebos del pool (sin ingreso). Pasa si ninguna completa la cadena ===\n")
negt <- bind_rows(lapply(c("BIOQUIMICA", "QUIMICA"), function(k) {
  E <- lapply(setNames(names(VENT), names(VENT)), function(esl) {
    e <- estimar(bind_rows(datos[[esl]] |> filter(carrera %in% controles), neg[[esl]] |> filter(carrera == k)), k, controles, 2015)
    ef <- c(setNames(mean(e$gap[as.character(VENT[[esl]])]), k), P[[esl]]$ef[controles])
    pre <- c(setNames(e$pre, k), P[[esl]]$pre[controles]); n <- length(ef); l <- lugar(ef, k); fit <- sum(pre <= pre[[k]])
    list(ef = ef, pre = pre, n = n, lugar = l, p = l / n, fit = fit, pasa = l <= 2 && fit <= floor(2 * n / 3))
  })
  cbind(data.frame(carrera = k, efectos = paste(sapply(names(E), function(esl) paste0(esl, " ", coma(E[[esl]]$ef[[k]]))), collapse = "; ")),
        cadena(E, k))
}))
print(negt, row.names = FALSE)

# --- 4. Sacar cada carrera de comparación --------------------------------------------------------------------------
cat("\n=== 4. Sin cada carrera de comparación (QF y 16 placebos) ===\n")
sin <- bind_rows(lapply(controles, function(cc) cbind(data.frame(sin = cc), cadena(pool_cadena(setdiff(pool, cc)), qf))))
print(sin |> mutate(sin = substr(sin, 1, 26)), row.names = FALSE)
cat(sprintf("La cadena se cumple en %d de 17 versiones.\n", sum(sin$cumple)))
cat("Sin Obstetricia (robustez de A3):\n"); print(sin |> filter(sin == "OBSTETRICIA Y PUERICULTURA"), row.names = FALSE)

# --- 5. Control sintético con intercepto ----------------------------------------------------------------------------
cat("\n=== 5. Control sintético con intercepto (lambda = 1/T0), el de synthdid y el convergido ===\n")
sc <- bind_rows(lapply(c(sc_int = "sc_int", sc_int_conv = "sc_int_conv"), function(m) {
  L <- pool_cadena(pool, m)
  cbind(data.frame(version = m, efectos = paste(sapply(names(VENT), function(k) paste0(k, " ", coma(L[[k]]$ef[[qf]]))), collapse = "; "),
                   primeras_programas = paste(sprintf("%s %s", substr(names(sort(L$programas$ef, decreasing = TRUE))[1:3], 1, 20),
                                                      coma(sort(L$programas$ef, decreasing = TRUE)[1:3])), collapse = "; ")),
        cadena(L, qf))
}))
print(sc, row.names = FALSE)

# --- 6. El pool de salud --------------------------------------------------------------------------------------------
cat("\n=== 6. Pool de salud: QF y nueve carreras de salud (piso 1/10) ===\n")
LS <- pool_cadena(c(qf, salud)); print(cadena(LS, qf), row.names = FALSE)
for (k in names(LS)) cat(sprintf("%-10s QF %s | %d de %d | ajuste %s\n", k, coma(LS[[k]]$ef[[qf]]), LS[[k]]$lugar, LS[[k]]$n,
                                 ifelse(is.na(LS[[k]]$fit), "-", LS[[k]]$fit)))

saveRDS(list(universo = lapply(LU, function(e) e[c("ef", "n", "lugar", "p", "fit", "pasa")]), cadena_universo = cu1,
             completas_universo = completas_u, ley_fingida = fing, negativos = negt, sin_cada = sin, sc_intercepto = sc,
             salud = lapply(LS, function(e) e[c("ef", "n", "lugar", "p", "fit", "pasa")])),
        "data/processed/cadena_fecha_unica_robustez.rds")
cat("\nGuardado data/processed/cadena_fecha_unica_robustez.rds\n")
