# ==============================================================================
# 115_cadena_estimador_y_sin_cada_carrera.R
# Parte A del criterio docs/criterio_cadena_estimadores_y_cobertura.md (commit acec7dd).
#
# La cadena con calendario en el pool de 18, con la oferta medida en programas (1ch):
#  1. Control sintético con intercepto (lambda = 1/T0, como en 1bv y 1ca) en lugar del SDID, en demanda,
#     programas y matrícula; el ingreso no cambia. Regla de 1cd: QF 1 o 2 en cada eslabón con ajuste fuera del
#     tercio peor.
#  2. Sin cada carrera: se saca una de las 17 de comparación y se repite toda la prueba (QF y 16), con SDID.
#     La cadena no depende de una sola carrera si se cumple en las 17 versiones.
#  3. Tendencias previas con programas: cociente efecto / error previo y exclusión de los placebos con error
#     previo cuadrático mayor a cinco veces el de QF.
# Orden con signo, empates en contra de QF; QF fuera de los donantes de cada placebo.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; ANIOS <- 2007:2019

s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
prog <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool
datos <- list(demanda = s88 |> filter(eslabon == "demanda") |> select(carrera, anio, valor),
              programas = prog |> transmute(carrera, anio, valor = log(prog)),
              matricula = s88 |> filter(eslabon == "matricula") |> select(carrera, anio, valor))
fechas <- c(demanda = 2015, programas = 2018, matricula = 2018)
stopifnot(all(sapply(datos, function(d) nrow(d) == 18 * 13 && all(is.finite(d$valor)))))
ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
ingreso <- setNames(ing$ingreso, ing$carrera)

est <- function(dat, tratada, donantes, inicio, metodo) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat"); T0 <- S$T0
  e <- switch(metodo, sdid = synthdid_estimate(S$Y, S$N0, T0),
              sc_int = synthdid_estimate(S$Y, S$N0, T0, eta.omega = 1e-6, omega.intercept = TRUE, weights = list(lambda = rep(1 / T0, T0))))
  w <- attr(e, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE]); gap <- Y[tr, ] - (sc + sum(w$lambda * (Y[tr, 1:T0] - sc[1:T0])))
  aa <- as.integer(colnames(Y)); names(gap) <- aa
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
lugar <- function(x, u = qf) sum(x >= x[[u]])
eslabon <- function(k, unidades = pool, metodo = "sdid") {
  ctl <- setdiff(unidades, qf)
  r <- c(setNames(list(est(datos[[k]], qf, ctl, fechas[[k]], metodo)), qf),
         setNames(lapply(ctl, function(d) est(datos[[k]], d, setdiff(ctl, d), fechas[[k]], metodo)), ctl))
  ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); n <- length(ef); l <- lugar(ef); fit <- sum(pre <= pre[[qf]])
  o <- sort(ef, decreasing = TRUE)
  list(ef = ef, pre = pre, n = n, lugar = l, p = l / n, fit = fit, pasa = l <= 2 && fit <= floor(2 * n / 3),
       primeras = paste(sprintf("%s %.3f", substr(names(o)[1:3], 1, 22), o[1:3]), collapse = "; "))
}
eslabon_ingreso <- function(unidades = pool) {
  ef <- ingreso[intersect(unidades, names(ingreso))]; ef <- ef[!is.na(ef)]; l <- lugar(ef)
  list(ef = ef, n = length(ef), lugar = l, p = l / length(ef), fit = NA, pasa = l <= 2, primeras = "")
}
cadena <- function(unidades = pool, metodo = "sdid") c(list(ingreso = eslabon_ingreso(unidades)),
                                                       lapply(setNames(names(fechas), names(fechas)), eslabon, unidades = unidades, metodo = metodo))
resumen <- function(E, nombre) {
  p <- sapply(E, `[[`, "p"); pasa <- sapply(E, `[[`, "pasa")
  data.frame(version = nombre, lugares = paste(sapply(E, function(e) paste0(e$lugar, "/", e$n)), collapse = " | "),
             ajustes = paste(sapply(E, function(e) ifelse(is.na(e$fit), "-", e$fit)), collapse = " | "),
             p_cadena = round(max(p), 3), mas_debil = names(which.max(p)), se_cumple = all(pasa),
             fallan = paste(names(pasa)[!pasa], collapse = ", "))
}
tabla <- function(E) bind_rows(lapply(names(E), function(k) { e <- E[[k]]
  data.frame(eslabon = k, efecto_QF = round(e$ef[[qf]], 3), lugar = paste0(e$lugar, "/", e$n), ajuste = ifelse(is.na(e$fit), "-", as.character(e$fit)),
             pasa = e$pasa, primeras = e$primeras) }))

# --- Guardas -----------------------------------------------------------------------------------
Es <- cadena()
cat("Guarda SDID con programas (1ch):", sapply(Es, `[[`, "lugar"), "\n"); stopifnot(all(sapply(Es, `[[`, "lugar") == 1))
g15 <- { k <- "matricula"; ctl <- controles
  r <- c(setNames(list(est(datos[[k]], qf, ctl, 2015, "sc_int")), qf), setNames(lapply(ctl, function(d) est(datos[[k]], d, setdiff(ctl, d), 2015, "sc_int")), ctl))
  ef <- sapply(r, `[[`, "att"); c(att = ef[[qf]], lugar_abs = sum(abs(ef) >= abs(ef[[qf]]))) }
cat(sprintf("Guarda control sintético con intercepto, matrícula desde 2015 (1ca): %.3f, %d de 18\n", g15[["att"]], g15[["lugar_abs"]]))
stopifnot(abs(g15[["att"]] - 0.257) < 5e-4, g15[["lugar_abs"]] == 4)

# --- 1. Control sintético con intercepto ---------------------------------------------------------
Ec <- cadena(metodo = "sc_int")
cat("\n=== 1. La cadena con control sintético con intercepto ===\n"); print(tabla(Ec), row.names = FALSE)
r1 <- resumen(Ec, "Control sintético con intercepto"); print(r1, row.names = FALSE)

# --- 2. Sin cada carrera -----------------------------------------------------------------------------
cat("\n=== 2. Sin cada carrera (SDID; QF y 16) ===\n")
loo <- lapply(setNames(controles, controles), function(x) cadena(setdiff(pool, x)))
tl <- bind_rows(lapply(names(loo), function(x) cbind(sin = substr(x, 1, 26), resumen(loo[[x]], ""))))
print(tl |> select(-version), row.names = FALSE)
rng <- sapply(names(fechas), function(k) range(sapply(loo, function(E) E[[k]]$ef[[qf]])))
cat("Rango del efecto de QF sin cada carrera:\n"); print(round(rng, 3))
n_ok <- sum(tl$se_cumple)
cat(sprintf("La cadena se cumple en %d de 17 versiones. LECTURA: %s\n", n_ok,
            ifelse(n_ok == 17, "NO DEPENDE DE UNA SOLA CARRERA", paste("depende de:", paste(tl$sin[!tl$se_cumple], collapse = ", ")))))

# --- 3. Tendencias previas con programas -------------------------------------------------------------
coci <- lapply(Es, function(e) { if (is.na(e$fit)) return(e); ef <- e$ef / e$pre; e$lugar <- lugar(ef); e$p <- e$lugar / e$n; e$pasa <- e$lugar <= 2; e })
abad <- lapply(Es, function(e) { if (is.na(e$fit)) return(e); keep <- names(e$pre)[e$pre^2 <= 5 * e$pre[[qf]]^2]; ef <- e$ef[keep]
  e$excluidas <- setdiff(names(e$pre), keep); e$lugar <- lugar(ef); e$n <- length(ef); e$p <- e$lugar / e$n; e$pasa <- e$lugar <= 2 && e$fit <= 12; e })
cat("\n=== 3. Tendencias previas, con programas ===\n")
r3 <- bind_rows(resumen(Es, "SDID (principal, programas)"), resumen(coci, "Cociente efecto / error previo"),
                resumen(abad, "Sin placebos con error previo > 5 veces el de QF"))
print(r3, row.names = FALSE)
for (k in names(fechas)) cat(sprintf("  excluidas en %s: %s\n", k, paste(abad[[k]]$excluidas, collapse = ", ")))

saveRDS(list(sdid = Es, sc_int = Ec, resumen_sc_int = r1, sin_cada = tl, rango_sin_cada = rng, n_cumple = n_ok,
             tendencias = r3), "data/processed/cadena_estimador_y_sin_cada_carrera.rds")
cat("\n[guardado] data/processed/cadena_estimador_y_sin_cada_carrera.rds\n")
