# ==============================================================================
# 109_cadena_calendario_pool.R
# La cadena con calendario en el pool de 18: prueba principal, secundarios 1 a 3 y sensibilidades.
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_con_calendario.md (commits fa6a2e5 y
# b6dd9b4, con las precisiones de implementación).
#
# Cuatro eslabones obligatorios, cada uno desde su fecha de inicio, frente a las 17 carreras del pool:
#   - ingreso: cambio del log de la razón del ingreso al primer año (1t), 17 carreras (falta Derecho);
#   - demanda: "plan A", SDID desde la admisión 2015, efecto = promedio de las brechas 2015-2019;
#   - aperturas: log del número de instituciones con matrícula de primer año, SDID desde 2018;
#   - matrícula: log de la matrícula de primer año, SDID desde 2018 (previos 2007-2017).
# Placebo in-space con QF fuera de los donantes (convención del script 19). Orden con signo, empates en
# contra de QF. Un eslabón pasa si QF queda 1 o 2 y su ajuste previo no está en el tercio peor (13 o peor).
# La cadena se cumple si pasan los cuatro (intersección-unión, Berger 1982): p de la cadena = el mayor p.
# Secundarios: fuerza (suma de efectos estandarizados), conteo de eslabones con QF 1 o 2, el corte.
# Sensibilidades: fechas 2017 y 2016; dos lados; exclusión de placebos con MSPE previo > 5 veces el de QF;
# cociente efecto / RMSPE previo; corte obligatorio; control sintético común de 1cc.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(osqp); library(Matrix)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; ANIOS <- 2007:2019
corto <- function(x) substr(x, 1, 28)

# --- Series ---------------------------------------------------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
series <- s88 |> mutate(valor = ifelse(eslabon == "oferta", log(valor), valor))
stopifnot(setequal(unique(series$carrera), pool), all(count(series, eslabon, carrera)$n == 13))
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera %in% pool, anio %in% ANIOS)
chk <- series |> filter(eslabon == "matricula") |> inner_join(panel, by = c("carrera", "anio"))
stopifnot(nrow(chk) == 18 * 13, max(abs(chk$valor - log(chk$n_matricula_nueva))) < 1e-10)   # matrícula = la del paper

ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base |> select(carrera, ingreso)
ingreso <- setNames(ing$ingreso, ing$carrera)[pool]
stopifnot(sum(!is.na(ingreso)) == 17, is.na(ingreso[["DERECHO"]]), round(ingreso[[qf]], 3) == 0.174)

# --- SDID con brechas -----------------------------------------------------------------------------
sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)), post = sqrt(mean(gap[aa >= inicio]^2)))
}
placebos <- function(esl, inicio) {
  dat <- series |> filter(eslabon == esl) |> select(carrera, anio, valor)
  c(setNames(list(sdid(dat, qf, controles, inicio)), qf),
    setNames(lapply(controles, function(d) sdid(dat, d, setdiff(controles, d), inicio)), controles))
}
lugar <- function(x, u = qf) sum(x >= x[[u]], na.rm = TRUE)      # 1 = el mayor; empates en contra

# Un eslabón: efectos de todas las carreras, lugar de QF con signo, p, ajuste, pasa.
eslabon_sdid <- function(r, nombre) {
  ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre")
  l <- lugar(ef); fit <- sum(pre <= pre[[qf]])
  list(nombre = nombre, ef = ef, pre = pre, lugar = l, n = length(ef), p = l / length(ef), fit = fit,
       pasa = l <= 2 && fit < 13, r = r)
}
eslabon_ingreso <- function() {
  ef <- ingreso[!is.na(ingreso)]; l <- lugar(ef)
  list(nombre = "ingreso", ef = ingreso, pre = NULL, lugar = l, n = length(ef), p = l / length(ef), fit = NA, pasa = l <= 2)
}

# --- Guardas ------------------------------------------------------------------------------------
m15 <- placebos("matricula", 2015)
cat("Guarda matrícula desde 2015 (1bz):", round(m15[[qf]]$gap[as.character(2015:2019)], 3), "\n")
stopifnot(all(round(m15[[qf]]$gap[as.character(2015:2019)], 3) == c(0.006, 0.018, 0.001, 0.288, 0.411)))
dem <- placebos("demanda", 2015)
cat(sprintf("Guarda plan A (1bi): ATT %.3f, lugar por |ATT| %d de 18\n", dem[[qf]]$att, lugar(abs(sapply(dem, `[[`, "att")))))
stopifnot(round(dem[[qf]]$att, 2) == 5.75, lugar(abs(sapply(dem, `[[`, "att"))) == 1)

# --- Prueba principal ----------------------------------------------------------------------------
correr <- function(f_baja = 2018, f_dem = 2015) {
  list(ingreso = eslabon_ingreso(),
       demanda = eslabon_sdid(if (f_dem == 2015) dem else placebos("demanda", f_dem), "demanda"),
       aperturas = eslabon_sdid(placebos("oferta", f_baja), "aperturas"),
       matricula = eslabon_sdid(placebos("matricula", f_baja), "matricula"))
}
cadena <- function(E, nombre) {
  p <- sapply(E, `[[`, "p"); pasa <- sapply(E, `[[`, "pasa")
  data.frame(version = nombre, lugares = paste(sapply(E, function(e) paste0(e$lugar, "/", e$n)), collapse = " | "),
             ajustes = paste(sapply(E, function(e) ifelse(is.na(e$fit), "-", e$fit)), collapse = " | "),
             p_cadena = round(max(p), 3), mas_debil = names(which.max(p)),
             se_cumple = all(pasa), fallan = paste(names(pasa)[!pasa], collapse = ", "))
}
E <- correr()
cat("\n=== PRUEBA PRINCIPAL: cada eslabón desde su fecha, QF frente a las 17 ===\n")
tab <- bind_rows(lapply(E, function(e) {
  o <- sort(e$ef[!is.na(e$ef)], decreasing = TRUE)
  data.frame(eslabon = e$nombre, efecto_QF = round(e$ef[[qf]], 3), lugar = paste0(e$lugar, "/", e$n), p = round(e$p, 3),
             ajuste = ifelse(is.na(e$fit), "-", paste0(e$fit, "/18")), pasa = e$pasa,
             primeras = paste(sprintf("%s %.3f", corto(names(o)[1:3]), o[1:3]), collapse = "; "))
}))
print(tab, row.names = FALSE)
principal <- cadena(E, "Principal (aperturas y matrícula desde 2018)")
cat(sprintf("\np de la cadena = %.3f (eslabón más débil: %s). LA CADENA %s%s\n", principal$p_cadena, principal$mas_debil,
            ifelse(principal$se_cumple, "SE CUMPLE", "NO SE CUMPLE"),
            ifelse(principal$se_cumple, "", paste0(" (fallan: ", principal$fallan, ")"))))

cat("\nBrechas de QF año a año por eslabón (desde su fecha):\n")
for (k in c("demanda", "aperturas", "matricula")) cat(sprintf("  %-10s %s\n", k, paste(sprintf("%d %+.3f", ANIOS, E[[k]]$r[[qf]]$gap), collapse = " ")))

# --- Secundario 1: fuerza -------------------------------------------------------------------------
fuerza_de <- function(E) {
  Z <- sapply(E, function(e) { ef <- e$ef; ef / sd(ef[names(ef) != qf], na.rm = TRUE) })
  S <- rowSums(Z); S <- S[!is.na(S)]; o <- sort(S, decreasing = TRUE)
  list(Z = Z, S = S, lugar = lugar(S), n = length(S), segunda = names(o)[names(o) != qf][1],
       s_qf = S[[qf]], s_seg = o[names(o) != qf][1], margen = S[[qf]] - o[names(o) != qf][1])
}
Fz <- fuerza_de(E)
cat(sprintf("\n=== Secundario 1: fuerza de la cadena (suma de efectos estandarizados) ===\nQF %.2f, lugar %d de %d; segunda %s (%.2f); margen %.2f\n",
            Fz$s_qf, Fz$lugar, Fz$n, Fz$segunda, Fz$s_seg, Fz$margen))
print(round(sort(Fz$S, decreasing = TRUE), 2))

# --- Secundario 2: conteo ----------------------------------------------------------------------
cuenta <- sapply(names(Fz$S), function(cc) sum(sapply(E, function(e) { ef <- e$ef[!is.na(e$ef)]; lugar(ef, cc) <= 2 })))
cat(sprintf("\n=== Secundario 2: eslabones con QF primera o segunda: %d de 4; carreras con %d o más: %d de %d ===\n",
            cuenta[[qf]], cuenta[[qf]], sum(cuenta >= cuenta[[qf]]), length(cuenta)))
print(sort(cuenta[cuenta > 0], decreasing = TRUE))

# --- Secundario 3: el corte -----------------------------------------------------------------------
cor15 <- eslabon_sdid(placebos("corte", 2015), "corte")
cat(sprintf("\n=== Secundario 3: corte desde 2015 ===\nQF %+.2f puntos, lugar %d de 18, ajuste %d de 18; brechas: %s\n",
            cor15$ef[[qf]], cor15$lugar, cor15$fit, paste(sprintf("%d %+.1f", ANIOS, cor15$r[[qf]]$gap), collapse = " ")))

# --- Sensibilidades -----------------------------------------------------------------------------
sens <- list(principal)
E17 <- correr(2017); E16 <- correr(2016)
sens <- c(sens, list(cadena(E17, "Aperturas y matrícula desde 2017"), cadena(E16, "Aperturas y matrícula desde 2016")))
dos <- lapply(E, function(e) { ef <- abs(e$ef); l <- lugar(ef); e$lugar <- l; e$p <- l / e$n; e$pasa <- l <= 2 && (is.na(e$fit) || e$fit < 13); e })
sens <- c(sens, list(cadena(dos, "Dos lados (tamaño absoluto)")))
abadie <- lapply(E, function(e) { if (is.null(e$pre)) return(e)
  keep <- names(e$pre)[e$pre^2 <= 5 * e$pre[[qf]]^2]; ef <- e$ef[keep]; l <- lugar(ef)
  e$lugar <- l; e$n <- length(ef); e$p <- l / length(ef); e$pasa <- l <= 2 && e$fit < 13; e })
sens <- c(sens, list(cadena(abadie, "Sin placebos con MSPE previo > 5 veces el de QF")))
coci <- lapply(E, function(e) { if (is.null(e$pre)) return(e)
  ef <- e$ef / e$pre; l <- lugar(ef); e$lugar <- l; e$p <- l / e$n; e$pasa <- l <= 2; e })
sens <- c(sens, list(cadena(coci, "Cociente efecto / RMSPE previo")))
sens <- c(sens, list(cadena(c(E, list(corte = cor15)), "Con el corte como quinto eslabón obligatorio")))

# Control sintético común (1cc): pesos con los cuatro eslabones en 2007-2014; efecto de cada eslabón desde su fecha.
esl4 <- c("demanda", "corte", "oferta", "matricula")
Ym <- lapply(setNames(esl4, esl4), function(e) {
  m <- series |> filter(eslabon == e) |> select(carrera, anio, valor) |> pivot_wider(names_from = anio, values_from = valor) |> arrange(carrera)
  mm <- as.matrix(m[, as.character(ANIOS)]); rownames(mm) <- m$carrera; mm })
pesos_simplex <- function(X0, x1) {
  J <- ncol(X0); P <- Matrix(2 * crossprod(X0) + diag(1e-8, J), sparse = TRUE); q <- as.numeric(-2 * crossprod(X0, x1))
  A <- Matrix(rbind(rep(1, J), diag(J)), sparse = TRUE)
  s <- solve_osqp(P, q, A, l = c(1, rep(0, J)), u = c(1, rep(Inf, J)),
                  pars = osqpSettings(verbose = FALSE, eps_abs = 1e-10, eps_rel = 1e-10, max_iter = 200000L, polishing = TRUE))
  w <- pmax(s$x, 0); w / sum(w)
}
csc <- function(tratada, donantes, PRE = 2007:2014) {
  pre <- as.character(PRE)
  Z <- lapply(Ym, function(m) { m <- m[c(donantes, tratada), , drop = FALSE]; cen <- m - rowMeans(m[, pre, drop = FALSE])
    s <- sd(as.numeric(cen[donantes, pre])); list(z = cen / s) })
  X0 <- do.call(rbind, lapply(Z, function(z) t(z$z[donantes, pre, drop = FALSE]))); x1 <- unlist(lapply(Z, function(z) z$z[tratada, pre]))
  w <- pesos_simplex(X0, x1)
  gz <- lapply(Z, function(z) z$z[tratada, ] - as.numeric(w %*% z$z[donantes, , drop = FALSE]))
  list(ef1519 = sapply(gz, function(g) mean(g[as.character(2015:2019)])),
       dem = mean(gz$demanda[as.character(2015:2019)]), ofe = mean(gz$oferta[c("2018", "2019")]),
       mat = mean(gz$matricula[c("2018", "2019")]), rmspe = sqrt(mean(unlist(lapply(gz, function(g) g[pre]))^2)))
}
rc <- c(setNames(list(csc(qf, controles)), qf), setNames(lapply(controles, function(d) csc(d, setdiff(controles, d))), controles))
ind <- sapply(rc, function(x) mean(x$ef1519)); fitc <- sapply(rc, `[[`, "rmspe")
cat(sprintf("\nGuarda control sintético común (1cc): índice 2015-2019 lugar %d de 18\n", lugar(ind))); stopifnot(lugar(ind) == 2)
fitq <- sum(fitc <= fitc[[qf]])
mk <- function(ef, nm) { l <- lugar(ef); list(nombre = nm, ef = ef, lugar = l, n = length(ef), p = l / length(ef), fit = fitq, pasa = l <= 2 && fitq < 13) }
Ec <- list(ingreso = E$ingreso, demanda = mk(sapply(rc, `[[`, "dem"), "demanda"),
           aperturas = mk(sapply(rc, `[[`, "ofe"), "aperturas"), matricula = mk(sapply(rc, `[[`, "mat"), "matricula"))
sens <- c(sens, list(cadena(Ec, "Control sintético común (pesos 2007-2014)")))
sens <- bind_rows(sens)
cat("\n=== Sensibilidades (lugares: ingreso | demanda | aperturas | matrícula [| corte]) ===\n"); print(sens, row.names = FALSE)

saveRDS(list(E = E, principal = principal, fuerza = Fz, cuenta = cuenta, corte = cor15, sens = sens,
             E17 = E17, E16 = E16, matricula_2015 = m15, csc = rc),
        "data/processed/cadena_calendario_pool.rds")
cat("\n[guardado] data/processed/cadena_calendario_pool.rds\n")
