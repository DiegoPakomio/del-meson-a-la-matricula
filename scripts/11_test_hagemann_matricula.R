# ==============================================================================
# 11_test_hagemann_matricula.R
# Test de rearrangement de Hagemann (2025, Review of Economic Studies) para
# inferencia con un ÚNICO cluster tratado (QF), sobre matrícula de primer año.
#
# Mapeo a nuestro diseño = Ejemplo 3.3 (two-way FE). Para cada carrera k y año
# post τ se construye un "cambio":
#   θ̂_k(τ) = log(matrícula_k en τ) − promedio_{2010-2013} log(matrícula_k)
# y se aplica stc() con x1 = θ̂_QF(τ), x0 = {θ̂_control(τ)} (17 controles).
#
# Fuente del test: lib/hagemann_rea.R (paquete oficial hgmn.github.io/rea).
# NOTA: se usa stc() (decisión, correcta). NO se usa stc.robust() del paquete:
# tiene un loop infinito por llaves faltantes (while sin bloque). El ϱ-máximo
# se calcula acá con una búsqueda propia sobre grid, llamando a stc().
#
# Eficiencia: w = stc.weight(q, alpha, rho) NO depende de los datos y q=17 es
# fijo → se precomputa una tabla de w y se reutiliza en todos los años.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr)})
source("lib/hagemann_rea.R")

# ------------------------------------------------------------------------------
# 1. θ̂_k(τ): log-matrícula demeaneada por baseline 2010-2013
# ------------------------------------------------------------------------------
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")
carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"

d <- panel %>% filter(carrera %in% carreras_principal, anio <= 2019) %>%
  mutate(logm = log(n_matricula_nueva))
base_k <- d %>% filter(anio %in% 2010:2013) %>%
  group_by(carrera) %>% summarise(base = mean(logm), .groups = "drop")
theta <- d %>% left_join(base_k, by = "carrera") %>%
  mutate(theta = logm - base) %>%
  select(carrera, anio, theta) %>%
  pivot_wider(names_from = anio, values_from = theta)
theta <- as.data.frame(theta); rownames(theta) <- theta$carrera; theta$carrera <- NULL

q <- length(carreras_principal) - 1L   # 17 controles
stopifnot(q == 17)

# ------------------------------------------------------------------------------
# 2. Precomputar tabla de w (q fijo) para el grid de ϱ y ambos α
# ------------------------------------------------------------------------------
rho_grid <- seq(0.25, 8, by = 0.25)
alphas   <- c(0.05, 0.10)
w_tab <- array(NA_real_, dim = c(length(rho_grid), length(alphas)),
               dimnames = list(as.character(rho_grid), as.character(alphas)))
for (ia in seq_along(alphas)) for (ir in seq_along(rho_grid)) {
  w_tab[ir, ia] <- tryCatch(
    stc.weight(q = q, alpha = alphas[ia], rho = rho_grid[ir], steps = 1e4),
    error = function(e) NA_real_)   # NA = infeasible (rho demasiado alto para q)
}

# Decisión stc con w precomputado (una cola, >)
dec_con_w <- function(x1, x0, w) {
  if (is.na(w)) return(NA)
  stc(x1 = x1, x0 = x0, w = w, verbose = FALSE)
}
# ϱ-máximo: mayor ϱ del grid en que aún se rechaza (dec monótona en ϱ)
rho_max_de <- function(x1, x0, ia) {
  decs <- vapply(seq_along(rho_grid),
                 function(ir) isTRUE(dec_con_w(x1, x0, w_tab[ir, ia])), logical(1))
  if (!any(decs)) return(NA_real_)
  rg <- rho_grid[decs]; mx <- max(rg)
  # marcar si tocó el techo de factibilidad (w NA justo encima)
  ir_mx <- which(rho_grid == mx)
  techo <- ir_mx < length(rho_grid) && is.na(w_tab[ir_mx + 1, ia]) &&
           all(is.na(w_tab[(ir_mx + 1):length(rho_grid), ia]))
  if (techo) attr(mx, "techo_factibilidad") <- TRUE
  mx
}
rank_qf <- function(x1, x0) sum(c(x1, x0) >= x1 - 1e-12)  # 1 = más alto

# w en ϱ=2 (decisión reportada por default)
ir2 <- which(rho_grid == 2)
w2 <- w_tab[ir2, ]   # named por alpha

# ------------------------------------------------------------------------------
# 3. Test año por año 2014-2019
# ------------------------------------------------------------------------------
anios_post <- 2014:2019
res <- lapply(anios_post, function(a) {
  col <- as.character(a)
  x1 <- theta[qf, col]; x0 <- theta[setdiff(carreras_principal, qf), col]
  data.frame(
    anio = a,
    theta_QF = round(x1, 3),
    rank_QF = paste0(rank_qf(x1, x0), "/18"),
    rechaza_a05_rho2 = isTRUE(dec_con_w(x1, x0, w2["0.05"])),
    rechaza_a10_rho2 = isTRUE(dec_con_w(x1, x0, w2["0.10"])),
    rho_max_a05 = rho_max_de(x1, x0, 1),
    rho_max_a10 = rho_max_de(x1, x0, 2))
})
res <- do.call(rbind, res)

cat("=== TEST DE HAGEMANN — matrícula, año por año (q=17 controles, QF tratada) ===\n")
cat("Una cola (QF > controles). w precomputado. ϱ=2 default.\n")
cat("Feasibilidad (Tabla 1): α=.10 pide q≥10; α=.05 pide q≥15; α=.01 pide q≥20.\n")
cat("Con q=17: α=.05 y α=.10 factibles; α=.01 NO alcanzable.\n\n")
print(res, row.names = FALSE)

# ------------------------------------------------------------------------------
# 4. Pooled 2018-2019 (promedio de θ̂ post vs base)
# ------------------------------------------------------------------------------
theta_pool <- rowMeans(theta[, c("2018","2019")])
x1p <- theta_pool[qf]; x0p <- theta_pool[setdiff(carreras_principal, qf)]
cat("\n=== Pooled 2018-2019 ===\n")
cat("theta_QF =", round(x1p, 3), "| rank =", rank_qf(x1p, x0p), "/18\n")
cat("Rechaza α=.05 (ϱ=2):", isTRUE(dec_con_w(x1p, x0p, w2["0.05"])),
    "| Rechaza α=.10 (ϱ=2):", isTRUE(dec_con_w(x1p, x0p, w2["0.10"])), "\n")
cat("ϱ-máximo α=.05:", round(rho_max_de(x1p, x0p, 1), 3),
    "| ϱ-máximo α=.10:", round(rho_max_de(x1p, x0p, 2), 3), "\n")

# ------------------------------------------------------------------------------
# 5. Placebo pre-período 2007-2012 (mismo pool). Esperado: NO rechazar.
# ------------------------------------------------------------------------------
anios_pre <- 2007:2012
resp <- lapply(anios_pre, function(a) {
  col <- as.character(a)
  x1 <- theta[qf, col]; x0 <- theta[setdiff(carreras_principal, qf), col]
  data.frame(
    anio = a,
    theta_QF = round(x1, 3),
    rank_QF = paste0(rank_qf(x1, x0), "/18"),
    rechaza_a05_rho2 = isTRUE(dec_con_w(x1, x0, w2["0.05"])),
    rechaza_a10_rho2 = isTRUE(dec_con_w(x1, x0, w2["0.10"])))
})
resp <- do.call(rbind, resp)
cat("\n=== PLACEBO pre-período 2007-2012 (queremos NO rechazo, QF rango intermedio) ===\n")
cat("(2013 está dentro del baseline 2010-2013, por eso el placebo llega hasta 2012)\n\n")
print(resp, row.names = FALSE)

saveRDS(list(anual = res, pooled = c(theta_QF = x1p, rank = rank_qf(x1p, x0p)),
             placebo = resp, w2 = w2, q = q),
        "data/processed/hagemann_matricula_resultados.rds")
cat("\n[guardado] data/processed/hagemann_matricula_resultados.rds\n")
