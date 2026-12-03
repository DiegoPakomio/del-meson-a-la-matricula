# ==============================================================================
# 08_inferencia_robusta_matricula.R
# Inferencia robusta para el event-study de matrícula (script 03).
#
# MOTIVO (sesión 2026-08-14): el diseño tiene 6 clusters (carreras) y UN SOLO
# grupo tratado (Química y Farmacia). En ese régimen, las SE homoscedásticas
# del plm (las que reportaba el script 03) sobre-rechazan porque ignoran el
# clustering, y la cluster-robusta asintótica t(G-1) es inestable (genera una
# pre-tendencia espuria en 2011-2012). Este script corre dos inferencias
# apropiadas para pocos clusters y las compara con las analíticas:
#   1. Wild cluster bootstrap RESTRINGIDO (WCR, Cameron-Gelbach-Miller), con
#      enumeración EXACTA de los 2^6 = 64 vectores de signo Rademacher posibles
#      (no hay muestreo: es exacto). Se implementó a mano porque
#      `fwildclusterboot` no está disponible para R 4.6.0; la matriz de
#      varianza cluster-robusta usa `sandwich::vcovCL` (paquete validado).
#   2. Permutación / placebo in-space: se trata a cada carrera control como si
#      fuera la tratada y se compara el coeficiente de QF contra esa
#      distribución. Piso de resolución = 1/6 ≈ 0.167.
#
# HALLAZGO: 2018-2019 dejan de ser "significativos al 1%" bajo inferencia
# honesta (wild boot p≈0.19; permutación en su piso 0.167). PERO la permutación
# muestra que QF es la carrera MÁS extrema de las 6 en ambos años post (rank
# 1/6), superando a la siguiente por 3-4x, y del montón en el pre-período. El
# claim del paper se reformula de "significativo al 1%" a "mayor salto de las 6
# carreras, en magnitud y patrón temporal, con significancia formal limitada
# por el diseño (6 clusters, 1 tratado)". Ver CLAUDE.md, sección de inferencia.
#
# Chequeo de reproducibilidad incluido: se verifica que el lm LSDV replica
# EXACTAMENTE los coeficientes del plm within antes de confiar en la inferencia.
# ==============================================================================

library(dplyr)
library(plm)
library(sandwich)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Reconstruir la especificación EXACTA del script 03
# ------------------------------------------------------------------------------

panel_matricula <- readRDS("data/processed/panel_matricula_2007_2024.rds")
panel_es <- panel_matricula %>%
  filter(anio <= 2019) %>%
  mutate(log_matricula = log(n_matricula_nueva), anio_relativo = anio - 2014)

ars  <- setdiff(sort(unique(panel_es$anio_relativo)), -1)   # años relativos, sin base 2013
anio <- ars + 2014
dums <- paste0("trat_x_t", ifelse(ars < 0, paste0("m", abs(ars)), paste0("p", ars)))
for (i in seq_along(ars)) {
  panel_es[[dums[i]]] <- panel_es$tratamiento * as.integer(panel_es$anio_relativo == ars[i])
}

# plm within (idéntico al modelo guardado en script 03)
pdata <- pdata.frame(panel_es, index = c("nomb_carrera", "anio"))
f_plm <- as.formula(paste("log_matricula ~", paste(dums, collapse = " + "), "+ factor(anio)"))
m_plm <- plm(f_plm, data = pdata, model = "within", effect = "individual")

# lm LSDV equivalente (permite sandwich y remuestreo)
f_lm <- as.formula(paste("log_matricula ~", paste(dums, collapse = " + "),
                         "+ factor(anio) + factor(nomb_carrera)"))
m_lm <- lm(f_lm, data = panel_es)

# ------------------------------------------------------------------------------
# 2. Chequeo de equivalencia plm within vs lm LSDV (estándar metodológico)
# ------------------------------------------------------------------------------

max_dif <- max(abs(coef(m_plm)[dums] - coef(m_lm)[dums]))
cat("=== Equivalencia plm within vs lm LSDV: max |dif| sobre las 15 dummies ===\n")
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
y      <- panel_es$log_matricula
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
M <- t(sapply(carreras, coefs_para)); colnames(M) <- as.character(anio)  # 6 x 15
qf <- "QUIMICA Y FARMACIA"; stopifnot(qf %in% carreras)

p_perm_1c <- sapply(seq_along(anio), function(j) mean(M[, j] >= M[qf, j] - 1e-12))       # una cola
p_perm_2c <- sapply(seq_along(anio), function(j) mean(abs(M[, j]) >= abs(M[qf, j]) - 1e-12)) # dos colas
rank_qf   <- sapply(seq_along(anio), function(j) sum(M[, j] >= M[qf, j] - 1e-12))

# ------------------------------------------------------------------------------
# 6. Tabla comparada y guardado
# ------------------------------------------------------------------------------

tabla_inferencia <- data.frame(
  anio,
  coef          = round(b, 3),
  p_plm_iid     = round(p_plm, 4),
  p_cluster_t5  = round(p_cr_t, 4),
  p_wild_boot   = round(p_wcr, 4),
  rank_QF_de6   = paste0(rank_qf, "/6"),
  p_perm_1cola  = round(p_perm_1c, 3),
  p_perm_2colas = round(p_perm_2c, 3)
)[order(anio), ]

cat("=== Inferencia robusta comparada (matrícula, event-study) ===\n")
cat("Piso de resolución: wild boot = 1/64 =", round(1/64, 4),
    "| permutación = 1/6 =", round(1/6, 3), "\n\n")
print(tabla_inferencia, row.names = FALSE)

saveRDS(tabla_inferencia, "data/processed/inferencia_robusta_matricula.rds")
saveRDS(M, "data/processed/permutacion_inspace_coefs_matricula.rds")
cat("\nGuardado: data/processed/inferencia_robusta_matricula.rds y permutacion_inspace_coefs_matricula.rds\n")

# ------------------------------------------------------------------------------
# 7. Figura del event-study para el MANUSCRITO: plot placebo de Abadie
#
# QF (rojo) vs. cada carrera control tratada como placebo (gris). Es la
# inferencia VÁLIDA representada gráficamente (no IC i.i.d., que sobre-rechazan).
# Se genera aquí, y no en el script 03, porque necesita M (la permutación); así
# se evita una dependencia 03<-08 al correr los scripts en orden.
# ------------------------------------------------------------------------------

library(ggplot2)
df_perm <- as.data.frame(as.table(M))
names(df_perm) <- c("carrera", "anio", "coef")
df_perm$anio <- as.integer(as.character(df_perm$anio))
df_perm <- rbind(df_perm, data.frame(carrera = rownames(M), anio = 2013, coef = 0))  # base 2013
df_perm$es_qf <- df_perm$carrera == qf

g_es <- ggplot() +
  geom_hline(yintercept = 0, color = "grey50") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "black") +
  geom_line(data = subset(df_perm, !es_qf), aes(anio, coef, group = carrera),
            color = "grey70", linewidth = 0.5) +
  geom_line(data = subset(df_perm, es_qf), aes(anio, coef), color = "#B22222", linewidth = 1.2) +
  geom_point(data = subset(df_perm, es_qf), aes(anio, coef), color = "#B22222", size = 2.3) +
  annotate("text", x = 2013.7, y = max(df_perm$coef) * 0.9, label = "Reforma\nArt. 129 A",
           hjust = 0, size = 3.3) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(title = "Event-study de matrícula: QF vs. distribución placebo in-space",
       subtitle = "Coeficientes relativos a 2013. QF en rojo; cada carrera control tratada como placebo (gris).",
       x = "Año", y = "Diferencia log(matrícula) vs. control (relativa a 2013)",
       caption = "Inferencia por permutación in-space; NO intervalos i.i.d. Ventana 2007-2019.") +
  theme_minimal(base_size = 12)
ggsave("output/figuras/event_study_formal_matricula.png", g_es, width = 10, height = 6.5, dpi = 300)
cat("[figura] output/figuras/event_study_formal_matricula.png (placebo in-space)\n")
