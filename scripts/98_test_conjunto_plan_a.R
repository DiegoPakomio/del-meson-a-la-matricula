# ==============================================================================
# 98_test_conjunto_plan_a.R
# Test conjunto de la cadena (1ay, script 75) con un solo cambio: la medida de
# demanda pasa de la aceleración de las primeras preferencias al ATT del SDID de
# "de plan B a plan A" (1bi, script 85). Ingreso, aperturas y matrícula, igual.
#
# Criterio: docs/criterio_test_conjunto_plan_a.md (commit aff6eb5). No es a ciegas:
# todos los componentes se conocían; el objetivo es dejar el número con la medida de
# demanda vigente.
# ==============================================================================

suppressMessages(library(dplyr))

qf <- "QUIMICA Y FARMACIA"
base <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
stopifnot(nrow(base) == 18, abs(base$matricula[base$carrera == qf] - 0.2387) < 5e-4)

pa <- readRDS("data/processed/demre_bateria_sdid.rds")$resultados$b$att
names(pa)[names(pa) == "QF"] <- qf
stopifnot(length(pa) == 18, setequal(names(pa), base$carrera), abs(pa[qf] - 5.749) < 0.001)
base$plan_a <- unname(pa[base$carrera])

# --- Maquinaria del script 75 (sin cambios) ---------------------------------------------
rangos_de <- function(d, vars, dos_lados = FALSE) {
  r <- sapply(vars, function(v) { x <- d[[v]]; if (dos_lados) x <- abs(x - median(x)); rank(-x, ties.method = "average") })
  matrix(r, nrow = nrow(d), dimnames = list(d$carrera, vars))
}
test_rangos <- function(d, vars, dos_lados = FALSE) {
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  R <- rangos_de(d, vars, dos_lados); S <- rowSums(R); n <- length(S); orden <- sort(S)
  list(n = n, R = R, S = S, s_qf = unname(S[qf]), p = sum(S <= S[qf]) / n,
       rango_qf = unname(rank(S, ties.method = "min")[qf]), segunda = names(orden)[2],
       s_segunda = unname(orden[2]), margen = unname(orden[2] - orden[1]), s_min = length(vars))
}
test_anderson <- function(d, vars) {
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  Z <- scale(as.matrix(d[, vars, drop = FALSE])); Si <- solve(stats::cov(Z)); uno <- rep(1, length(vars))
  idx <- as.numeric(Z %*% Si %*% uno) / as.numeric(t(uno) %*% Si %*% uno); names(idx) <- d$carrera
  list(n = length(idx), idx_qf = unname(idx[qf]), p = sum(idx >= idx[qf]) / length(idx),
       rango_qf = unname(rank(-idx, ties.method = "min")[qf]),
       pesos = as.numeric(Si %*% uno) / as.numeric(t(uno) %*% Si %*% uno))
}
imprime <- function(x, titulo) cat(sprintf("%-55s n = %d | suma QF %.1f (mín. %d) | rango %d | p = %.3f | segunda %s (%.1f), margen %.1f\n",
                                           titulo, x$n, x$s_qf, x$s_min, x$rango_qf, x$p, x$segunda, x$s_segunda, x$margen))

# --- Principal ------------------------------------------------------------------------------
vars4 <- c("ingreso", "plan_a", "aperturas", "matricula")
P <- test_rangos(base, vars4)
cat("=== Principal: ingreso, plan A, aperturas, matrícula (un lado) ===\n")
tab <- as.data.frame(P$R); tab$suma <- P$S; print(tab[order(tab$suma), ], digits = 3)
imprime(P, "\nRESULTADO PRINCIPAL")
ant <- test_rangos(base, c("ingreso", "demanda", "aperturas", "matricula"))
imprime(ant, "Referencia 1ay (demanda = aceleración)")

# --- Sensibilidades de 1ay ------------------------------------------------------------------
cat("\n=== Sensibilidades ===\n")
A <- test_anderson(base, vars4)
cat(sprintf("(i) Anderson: rango %d de %d, p = %.3f; pesos %s\n", A$rango_qf, A$n, A$p,
            paste(sprintf("%s %.2f", vars4, A$pesos), collapse = " | ")))
imprime(test_rangos(base, vars4, dos_lados = TRUE), "(ii) dos lados")
imprime(test_rangos(base, c("ingreso", "plan_a", "corte", "aperturas", "matricula")), "(iii) cinco, con el corte")
imprime(test_rangos(base, c("plan_a", "aperturas", "matricula")), "(iv) pool de 18, sin ingreso")
for (v in vars4) imprime(test_rangos(base, setdiff(vars4, v)), sprintf("(v) sin %s", v))

saveRDS(list(base = base, principal = P, anderson = A), "data/processed/test_conjunto_plan_a.rds")
cat("\n[guardado] data/processed/test_conjunto_plan_a.rds\n")
