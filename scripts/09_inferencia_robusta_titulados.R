# ==============================================================================
# 09_inferencia_robusta_titulados.R
# Inferencia robusta para el event-study de TITULADOS (script 04), análoga a la
# de matrícula (script 08). Mismo problema de diseño: 6 clusters (carreras) y
# UN SOLO grupo tratado (Química y Farmacia).
#
# Corre las mismas dos inferencias apropiadas para pocos clusters y las compara
# con las analíticas del plm:
#   1. Wild cluster bootstrap RESTRINGIDO (WCR), enumeración EXACTA de 2^6 = 64
#      vectores de signo Rademacher (vcov cluster-robusta via sandwich::vcovCL;
#      fwildclusterboot no está disponible para R 4.6.0).
#   2. Permutación / placebo in-space: cada carrera control tratada como placebo.
#      Piso de resolución = 1/6 ≈ 0.167.
#
# Diferencia con matrícula: ventana COMPLETA 2007-2024 (titulados tiene rezago
# ~5-6 años; el efecto de la ola de matrícula 2018-2019 recién debería asomar
# hacia 2023-2024). Recordar que el event-study analítico (script 04) ya mostró
# el único coef. significativo en 2021 (negativo, rezago pandémico).
#
# Chequeo de equivalencia plm-within vs lm-LSDV incluido antes de confiar.
# Ver CLAUDE.md, hallazgo "1b" (matrícula) para la interpretación del método.
# ==============================================================================

library(dplyr)
library(plm)
library(sandwich)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Reconstruir la especificación EXACTA del script 04
# ------------------------------------------------------------------------------

panel_titulados <- readRDS("data/processed/panel_titulados_2007_2024.rds")
panel_es <- panel_titulados %>%
  mutate(log_titulados = log(n_titulados), anio_relativo = anio - 2014)

ars  <- setdiff(sort(unique(panel_es$anio_relativo)), -1)   # años relativos, sin base 2013
anio <- ars + 2014
dums <- paste0("trat_x_t", ifelse(ars < 0, paste0("m", abs(ars)), paste0("p", ars)))
for (i in seq_along(ars)) {
  panel_es[[dums[i]]] <- panel_es$tratamiento * as.integer(panel_es$anio_relativo == ars[i])
}

pdata <- pdata.frame(panel_es, index = c("nomb_carrera", "anio"))
f_plm <- as.formula(paste("log_titulados ~", paste(dums, collapse = " + "), "+ factor(anio)"))
m_plm <- plm(f_plm, data = pdata, model = "within", effect = "individual")

f_lm <- as.formula(paste("log_titulados ~", paste(dums, collapse = " + "),
                         "+ factor(anio) + factor(nomb_carrera)"))
m_lm <- lm(f_lm, data = panel_es)

# ------------------------------------------------------------------------------
# 2. Chequeo de equivalencia plm within vs lm LSDV
# ------------------------------------------------------------------------------

max_dif <- max(abs(coef(m_plm)[dums] - coef(m_lm)[dums]))
cat("=== Equivalencia plm within vs lm LSDV: max |dif| sobre las dummies ===\n")
cat("   ", format(max_dif, scientific = TRUE), "  (debe ser ~1e-12; si no, DETENERSE)\n\n")
stopifnot(max_dif < 1e-8)

# ------------------------------------------------------------------------------
# 3. Inferencias analíticas: plm iid (actual) y cluster-robusta t(G-1)
# ------------------------------------------------------------------------------

G     <- length(unique(panel_es$nomb_carrera))     # 6 clusters
b     <- coef(m_lm)[dums]
V_cr  <- vcovCL(m_lm, cluster = ~nomb_carrera, type = "HC0", cadjust = FALSE)
se_cr <- sqrt(diag(V_cr))[dums]
t_cr  <- b / se_cr

se_plm <- sqrt(diag(vcov(m_plm)))[dums]            # SE homoscedástica del plm (la ACTUAL)
p_plm  <- 2 * pnorm(-abs(coef(m_plm)[dums] / se_plm))
p_cr_t <- 2 * pt(-abs(t_cr), df = G - 1)

# ------------------------------------------------------------------------------
# 4. Wild cluster bootstrap restringido (WCR), enumeración exacta 2^6 = 64
# ------------------------------------------------------------------------------

X      <- model.matrix(m_lm)
y      <- panel_es$log_titulados
cl_idx <- as.integer(factor(panel_es$nomb_carrera))
signos <- as.matrix(expand.grid(rep(list(c(-1, 1)), G)))   # 64 x 6

vcovCL0_k <- function(Xm, resid_v, k_name) {
  bread <- solve(crossprod(Xm))
  meat  <- matrix(0, ncol(Xm), ncol(Xm))
  for (g in unique(cl_idx)) {
    Xg <- Xm[cl_idx == g, , drop = FALSE]; ug <- resid_v[cl_idx == g]
    sg <- crossprod(Xg, ug); meat <- meat + sg %*% t(sg)
  }
  (bread %*% meat %*% bread)[k_name, k_name]
}

wcr_p <- function(k_name) {
  keep     <- setdiff(colnames(X), k_name)         # imponer H0: beta_k = 0
  Xr       <- X[, keep, drop = FALSE]
  br       <- qr.solve(Xr, y)
  fitted_r <- as.vector(Xr %*% br)
  resid_r  <- y - fitted_r
  t_obs    <- abs(t_cr[k_name])
  cnt <- 0
  for (j in seq_len(nrow(signos))) {
    ystar <- fitted_r + signos[j, cl_idx] * resid_r        # null impuesto
    bstar <- lm.fit(X, ystar)$coefficients
    ustar <- ystar - as.vector(X %*% bstar)
    t_st  <- abs(bstar[k_name] / sqrt(vcovCL0_k(X, ustar, k_name)))
    if (t_st >= t_obs - 1e-12) cnt <- cnt + 1
  }
  cnt / nrow(signos)
}

p_wcr <- sapply(dums, wcr_p)

# ------------------------------------------------------------------------------
# 5. Permutación / placebo in-space: cada carrera como "tratada"
# ------------------------------------------------------------------------------

carreras <- sort(unique(panel_es$nomb_carrera))
coefs_para <- function(carrera_tratada) {
  d <- panel_es
  d$trt <- as.integer(d$nomb_carrera == carrera_tratada)
  for (i in seq_along(ars)) d[[dums[i]]] <- d$trt * as.integer(d$anio_relativo == ars[i])
  coef(lm(f_lm, data = d))[dums]
}
M <- t(sapply(carreras, coefs_para)); colnames(M) <- as.character(anio)  # 6 x n_años
qf <- "QUIMICA Y FARMACIA"; stopifnot(qf %in% carreras)

p_perm_1c <- sapply(seq_along(anio), function(j) mean(M[, j] >= M[qf, j] - 1e-12))          # una cola +
p_perm_1c_neg <- sapply(seq_along(anio), function(j) mean(M[, j] <= M[qf, j] + 1e-12))      # una cola -
p_perm_2c <- sapply(seq_along(anio), function(j) mean(abs(M[, j]) >= abs(M[qf, j]) - 1e-12)) # dos colas
rank_qf   <- sapply(seq_along(anio), function(j) sum(M[, j] >= M[qf, j] - 1e-12))

# ------------------------------------------------------------------------------
# 6. Tabla comparada y guardado
# ------------------------------------------------------------------------------

tabla_inferencia <- data.frame(
  anio,
  coef           = round(b, 3),
  p_plm_iid      = round(p_plm, 4),
  p_cluster_t5   = round(p_cr_t, 4),
  p_wild_boot    = round(p_wcr, 4),
  rank_QF_de6    = paste0(rank_qf, "/6"),
  p_perm_pos     = round(p_perm_1c, 3),
  p_perm_neg     = round(p_perm_1c_neg, 3),
  p_perm_2colas  = round(p_perm_2c, 3)
)[order(anio), ]

cat("=== Inferencia robusta comparada (TITULADOS, event-study) ===\n")
cat("Piso de resolución: wild boot = 1/64 =", round(1/64, 4),
    "| permutación = 1/6 =", round(1/6, 3), "\n")
cat("p_perm_pos = share con coef >= QF (test de efecto +) ; p_perm_neg = share con coef <= QF (test de efecto -)\n\n")
print(tabla_inferencia, row.names = FALSE)

saveRDS(tabla_inferencia, "data/processed/inferencia_robusta_titulados.rds")
saveRDS(M, "data/processed/permutacion_inspace_coefs_titulados.rds")
cat("\nGuardado: data/processed/inferencia_robusta_titulados.rds y permutacion_inspace_coefs_titulados.rds\n")
