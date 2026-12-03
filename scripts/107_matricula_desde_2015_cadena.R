# ==============================================================================
# 107_matricula_desde_2015_cadena.R
# La matrícula con tratamiento desde 2015: test conjunto de la cadena, control sintético común,
# magnitud de 2019, cobertura del shock y costo.
#
# Criterio fijado y subido antes de correr: docs/criterio_matricula_desde_2015.md (commit aaa3c84; el bloque
# 2018-2019 como dato adicional en 12ad226). Usa las brechas y los ATT del script 104.
#  1. Test conjunto (script 98): el componente de matrícula pasa a ser el ATT desde 2015 de cada carrera.
#     Misma regla: suma de rangos, p = rango / n, margen con la segunda; mismas sensibilidades. Dato
#     adicional: la misma suma con el bloque 2018-2019 como componente de matrícula.
#  2. Control sintético común (script 90): el período de ajuste pasa a 2007-2014 (2014 es previo a la ley
#     en los cuatro eslabones); efecto 2015-2019 como antes. Regla: el índice se distingue con 1 o 2 de 18
#     y ajuste fuera del tercio peor.
#  3. Magnitud de 2019 (Sección VI): contrafactual con el ATT nuevo y con la brecha nueva de 2019.
#  4. Cobertura del shock (VII.F, script 55): cohortes 2015-2019 con las brechas nuevas, curvas de titulación
#     del script 55, techo del shock con 10, 12 y 14 horas diarias y parques de 2.110 y 2.952 locales.
#  5. Costo (script 69): la matrícula adicional nueva por el arancel de 2019.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(osqp); library(Matrix)})
qf <- "QUIMICA Y FARMACIA"
nuc <- readRDS("data/processed/matricula_desde_2015_nucleo.rds")
renombra <- function(x) { names(x)[names(x) == "QF"] <- qf; x }
att15 <- renombra(nuc$principal$atts)
blq15 <- renombra(sapply(nuc$gaps, function(g) mean(g[c("2018", "2019")])))

# --- 1. Test conjunto -----------------------------------------------------------------------------
base <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
pa <- readRDS("data/processed/demre_bateria_sdid.rds")$resultados$b$att; names(pa)[names(pa) == "QF"] <- qf
base$plan_a <- unname(pa[base$carrera])
a14 <- renombra(nuc$guarda_2014$atts); stopifnot(max(abs(a14[base$carrera] - base$matricula)) < 1e-10)
rangos_de <- function(d, vars, dos_lados = FALSE) {
  r <- sapply(vars, function(v) { x <- d[[v]]; if (dos_lados) x <- abs(x - median(x)); rank(-x, ties.method = "average") })
  matrix(r, nrow = nrow(d), dimnames = list(d$carrera, vars))
}
test_rangos <- function(d, vars, dos_lados = FALSE) {
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  R <- rangos_de(d, vars, dos_lados); S <- rowSums(R); n <- length(S); orden <- sort(S)
  list(n = n, R = R, S = S, s_qf = unname(S[qf]), p = sum(S <= S[qf]) / n, rango_qf = unname(rank(S, ties.method = "min")[qf]),
       segunda = names(orden)[2], s_segunda = unname(orden[2]), margen = unname(orden[2] - orden[1]), s_min = length(vars),
       primera = names(orden)[1])
}
test_anderson <- function(d, vars) {
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  Z <- scale(as.matrix(d[, vars, drop = FALSE])); Si <- solve(stats::cov(Z)); uno <- rep(1, length(vars))
  idx <- as.numeric(Z %*% Si %*% uno) / as.numeric(t(uno) %*% Si %*% uno); names(idx) <- d$carrera
  list(n = length(idx), rango_qf = unname(rank(-idx, ties.method = "min")[qf]), p = sum(idx >= idx[qf]) / length(idx))
}
linea <- function(x, titulo) data.frame(version = titulo, n = x$n, suma_qf = x$s_qf, minimo = x$s_min, rango_qf = x$rango_qf,
                                        p = round(x$p, 3), primera = x$primera, segunda = x$segunda, s_segunda = x$s_segunda,
                                        margen = x$margen)
vars4 <- c("ingreso", "plan_a", "aperturas", "matricula")
g98 <- test_rangos(base, vars4)
cat(sprintf("Guarda test conjunto (2014): QF suma %.1f, segunda %s %.1f\n", g98$s_qf, g98$segunda, g98$s_segunda))
stopifnot(g98$s_qf == 5, g98$s_segunda == 12)
b15 <- base |> mutate(matricula = unname(att15[carrera]), bloque = unname(blq15[carrera]))
tc <- bind_rows(
  linea(test_rangos(b15, vars4), "Principal: ingreso, plan A, aperturas, matrícula 2015-2019"),
  linea(test_rangos(b15, c("ingreso", "demanda", "aperturas", "matricula")), "Demanda definida antes (aceleración)"),
  linea(test_rangos(b15, vars4, dos_lados = TRUE), "Dos lados"),
  linea(test_rangos(b15, c("ingreso", "plan_a", "corte", "aperturas", "matricula")), "Cinco, con el corte"),
  linea(test_rangos(b15, c("plan_a", "aperturas", "matricula")), "Sin ingreso (18 carreras)"),
  bind_rows(lapply(vars4, function(v) linea(test_rangos(b15, setdiff(vars4, v)), paste("Sin", v)))),
  linea(test_rangos(b15, c("ingreso", "plan_a", "aperturas", "bloque")), "Dato adicional: matrícula como bloque 2018-2019"),
  linea(test_rangos(b15, c("ingreso", "demanda", "aperturas", "bloque")), "Dato adicional: bloque y demanda definida antes"))
an <- test_anderson(b15, vars4)
cat("\n=== Test conjunto con la matrícula desde 2015 ===\n"); print(tc, row.names = FALSE)
cat(sprintf("Índice de Anderson: QF %d de %d (p = %.3f)\n", an$rango_qf, an$n, an$p))
R15 <- test_rangos(b15, vars4)
cat("\nRangos por eslabón, principal (orden por suma):\n"); tab <- as.data.frame(R15$R); tab$suma <- R15$S
print(tab[order(tab$suma), ], digits = 3)

# --- 2. Control sintético común -------------------------------------------------------------------
anios <- 2007:2019; POST <- 2015:2019; esl <- c("demanda", "corte", "oferta", "matricula")
series <- readRDS("data/processed/orden_de_la_cadena.rds")$series |>
  mutate(valor = ifelse(eslabon == "oferta", log(valor), valor)) |> filter(eslabon %in% esl)
carreras <- sort(unique(series$carrera)); stopifnot(length(carreras) == 18)
Y <- lapply(setNames(esl, esl), function(e) {
  m <- series |> filter(eslabon == e) |> select(carrera, anio, valor) |> pivot_wider(names_from = anio, values_from = valor) |> arrange(carrera)
  mm <- as.matrix(m[, as.character(anios)]); rownames(mm) <- m$carrera; mm })
pesos_simplex <- function(X0, x1) {
  J <- ncol(X0); P <- Matrix(2 * crossprod(X0) + diag(1e-8, J), sparse = TRUE); q <- as.numeric(-2 * crossprod(X0, x1))
  A <- Matrix(rbind(rep(1, J), diag(J)), sparse = TRUE)
  s <- solve_osqp(P, q, A, l = c(1, rep(0, J)), u = c(1, rep(Inf, J)),
                  pars = osqpSettings(verbose = FALSE, eps_abs = 1e-10, eps_rel = 1e-10, max_iter = 200000L, polishing = TRUE))
  w <- pmax(s$x, 0); w / sum(w)
}
csc <- function(tratada, donantes, PRE) {
  pre <- as.character(PRE)
  Z <- lapply(Y, function(m) { m <- m[c(donantes, tratada), , drop = FALSE]; cen <- m - rowMeans(m[, pre, drop = FALSE])
    s <- sd(as.numeric(cen[donantes, pre])); list(cen = cen, z = cen / s) })
  X0 <- do.call(rbind, lapply(Z, function(z) t(z$z[donantes, pre, drop = FALSE])))
  x1 <- unlist(lapply(Z, function(z) z$z[tratada, pre]))
  w <- setNames(pesos_simplex(X0, x1), donantes)
  gz <- lapply(Z, function(z) z$z[tratada, ] - as.numeric(w %*% z$z[donantes, , drop = FALSE]))
  go <- lapply(Z, function(z) z$cen[tratada, ] - as.numeric(w %*% z$cen[donantes, , drop = FALSE]))
  ef <- sapply(gz, function(g) mean(g[as.character(POST)]))
  list(indice = mean(ef), ef = ef, rmspe = sqrt(mean(unlist(lapply(gz, function(g) g[pre]))^2)),
       mat_blq = mean(go$matricula[c("2018", "2019")]), mat_1519 = mean(go$matricula[as.character(POST)]), w = w)
}
correr_csc <- function(PRE) {
  don <- setdiff(carreras, qf)
  r <- c(list(QF = csc(qf, don, PRE)), lapply(setNames(don, don), function(d) csc(d, setdiff(don, d), PRE)))
  ind <- sapply(r, `[[`, "indice"); fit <- sapply(r, `[[`, "rmspe")
  list(r = r, rango = 1 + sum(ind[-1] > ind[1]), rango_fit = 1 + sum(fit[-1] < fit[1]),
       lugar_k = sapply(esl, function(e) 1 + sum(sapply(r[-1], function(p) p$ef[[e]]) > r$QF$ef[[e]])))
}
c13 <- correr_csc(2007:2013)
cat(sprintf("\nGuarda control sintético común (ajuste 2007-2013): índice %d de 18\n", c13$rango)); stopifnot(c13$rango == 3)
c14 <- correr_csc(2007:2014)
lect_csc <- if (c14$rango_fit >= 13) "NO CONCLUYENTE (ajuste en el tercio peor)" else if (c14$rango <= 2) "DISTINGUE LA CADENA" else "NO DISTINGUE"
cat(sprintf("=== Control sintético común, ajuste 2007-2014 ===\nÍndice %+.2f, lugar %d de 18, ajuste %d de 18: %s\n",
            c14$r$QF$indice, c14$rango, c14$rango_fit, lect_csc))
cat("Lugar por eslabón (efecto estandarizado 2015-2019):\n"); print(c14$lugar_k)
cat(sprintf("Matrícula en el sintético común: 2015-2019 %+.3f log; bloque 2018-2019 %+.3f\n", c14$r$QF$mat_1519, c14$r$QF$mat_blq))

# --- 3. Magnitud de 2019 ----------------------------------------------------------------------------
M19 <- 1539; att <- nuc$principal$att; g19 <- nuc$qf$gap[["2019"]]
mag <- data.frame(base = c("ATT 2015-2019", "Brecha de 2019"), efecto = c(att, g19),
                  contrafactual = round(M19 / exp(c(att, g19))), brecha = round(M19 - M19 / exp(c(att, g19))))
cat("\n=== Magnitud de 2019 ===\n"); print(mag, row.names = FALSE)

# --- 4. Cobertura del shock -------------------------------------------------------------------------
t55 <- readRDS("data/processed/titulados_adicionales_ecuacion2.rds")
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera == qf, anio %in% 2015:2019) |> arrange(anio)
adic <- tibble(cohorte = 2015:2019, M = panel$n_matricula_nueva, brecha = as.numeric(nuc$qf$gap[as.character(2015:2019)])) |>
  mutate(dM = M * (1 - exp(-brecha)))
cat("\n=== Matrícula adicional por cohorte (brechas desde 2015) ===\n"); print(as.data.frame(adic |> mutate(across(c(brecha, dM), ~ round(.x, 3)))), row.names = FALSE)
ADIC <- sum(adic$dM)
cat(sprintf("Total 2015-2019: %.0f (la versión con 2014 daba 1.514)\n", ADIC))
K_MAX <- 14; HOR <- 2026
prof <- function(Fk, horizonte) { k <- if (horizonte == "2026") pmin(HOR - adic$cohorte, K_MAX) else rep(K_MAX, nrow(adic))
  sum(adic$dM * Fk$F[match(k, Fk$k)]) }
P <- expand_grid(grupo = c("todas", "baja"), horizonte = c("2026", "14 años")) |> rowwise() |>
  mutate(profesionales = prof(if (grupo == "todas") t55$curva_todas else t55$curva_baja, horizonte)) |> ungroup()
techo <- expand_grid(horas = c(10, 12, 14), locales = c(2110, 2952)) |> mutate(techo = locales * (horas * 7 - 56) / 45)
cob <- techo |> group_by(horas) |> summarise(techo_min = min(techo), techo_max = max(techo), .groups = "drop") |>
  cross_join(P |> group_by(horizonte) |> summarise(p_min = min(profesionales), p_max = max(profesionales), .groups = "drop")) |>
  mutate(cobertura_min = 100 * p_min / techo_max, cobertura_max = 100 * p_max / techo_min)
cat("\n=== Profesionales adicionales ===\n"); print(as.data.frame(P |> mutate(profesionales = round(profesionales))), row.names = FALSE)
cat(sprintf("Equivalen a entre %.1f y %.1f años de la titulación anual previa (497) en el horizonte largo\n",
            min(P$profesionales[P$horizonte == "14 años"]) / 497, max(P$profesionales[P$horizonte == "14 años"]) / 497))
cat("\n=== Techo del shock y cobertura (%) ===\n"); print(as.data.frame(techo |> mutate(techo = round(techo))), row.names = FALSE)
print(as.data.frame(cob |> mutate(across(where(is.numeric), ~ round(.x, 1)))), row.names = FALSE)

# --- 5. Costo ---------------------------------------------------------------------------------------
ar19 <- readRDS("data/processed/costo_matricula_adicional.rds")$arancel_2019
costo <- c(cota_alta = ADIC * ar19 * 5, titula_42 = ADIC * ar19 * (0.4244 * 5 + 0.5756 * 2),
           titula_35 = ADIC * ar19 * (0.3478 * 5 + 0.6522 * 2)) / 1e9
cat(sprintf("\n=== Costo (arancel de 2019, $%.2f millones anuales) ===\nCinco años todos: %.1f mil millones | con deserción: %.1f y %.1f mil millones\n",
            ar19 / 1e6, costo[1], costo[2], costo[3]))

saveRDS(list(test_conjunto = tc, anderson = an, rangos = R15, csc = list(rango = c14$rango, rango_fit = c14$rango_fit,
             lugar_k = c14$lugar_k, qf = c14$r$QF, lectura = lect_csc), magnitud = mag, adicional = adic, total_adicional = ADIC,
             profesionales = P, techo = techo, cobertura = cob, costo = costo),
        "data/processed/matricula_desde_2015_cadena.rds")
cat("[guardado] data/processed/matricula_desde_2015_cadena.rds\n")
