# ==============================================================================
# 52_reversion_agregados_placebo.R
# Chequeo del script 51: QF agregada frente a SUMAS AL AZAR DE SIETE PROGRAMAS, para que QF y
# sus comparadores tengan el mismo nivel de ruido.
#
# POR QUÉ: en el script 51 (hallazgo 1x) QF entra como la suma de sus siete universidades
# incumbentes y los comparadores entran como programas individuales, más ruidosos.
#   - En la prueba 2 (momento) eso puede favorecer a QF: si hubo un alza común alrededor de
#     2015, una serie sumada la registra con un t mayor. Resultado del 51: percentil 99,1;
#     con las siete incumbentes una por una, mediana 81.
#   - En la prueba 1 (magnitud) juega en contra de QF. Resultado del 51: percentil 87,5,
#     bajo el umbral de 90; 96,1 con programas grandes.
#
# DATOS Y UNIDADES: idénticos al script 51 (panel DEMRE 2007-2019, universidad × carrera
# normalizada, balanceadas los 13 años, primera preferencia media 2007-2008 >= 30; QF = suma de
# las siete incumbentes). Mismas ventanas (A 2007-2008, B 2012-2014, C 2018-2019) y mismo modelo
# de la prueba 2: y_t = c + f * y_{t-1} + d * 1{t >= 2015}, y = log(pp + 1), t = 2008-2019.
#
# AGREGADOS PLACEBO: 5.000 sorteos (semilla 52) de siete programas no QF de siete universidades
# distintas, como QF. Se suman sus primeras preferencias año a año y se tratan igual que QF.
#
# ------------------------------------------------------------------------------
# PRUEBA 2A. MOMENTO FRENTE A AGREGADOS.
#   Sorteo desde el mismo grupo del script 51: programas no QF con caida <= -0,20 y
#   alza >= 0,20 (116). Estadístico: t del salto en 2015 de cada agregado. Percentil del t de
#   QF (el del script 51) entre los 5.000.
#   CRITERIO, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego). Este chequeo protege
#   contra un falso positivo, así que solo puede confirmar o retirar el resultado del 51:
#     - SE CONFIRMA: percentil >= 90. El paper puede decir que el momento de la recuperación no
#       es el de una reversión típica, también frente a sumas de siete programas.
#     - SE RETIRA: percentil < 75. El resultado del 51 se atribuye a la agregación y el paper no
#       lo afirma.
#     - NO CONCLUYENTE: entre 75 y 90. El paper no lo afirma.
#
# PRUEBA 1A. MAGNITUD FRENTE A AGREGADOS.
#   Sorteo desde los programas no QF que cayeron, sin condicionar en la recuperación: caida
#   <= -0,20 (las siete incumbentes QF cumplen esa condición una por una). Para cada agregado se
#   calculan caida y alza; la regla de reversión se estima con MCO sobre los 5.000 agregados
#   (alza = a + r * caida) y el exceso de QF se ubica entre los residuos de los agregados.
#   CRITERIO, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego). Esta comparación se
#   diseñó DESPUÉS de ver que la prueba 1 del 51 quedó cerca del umbral y por qué (programas
#   chicos y ruidosos). Para no premiar esa segunda mirada, el umbral sube de 90 a 95:
#     - LA REVERSIÓN NO EXPLICA LA MAGNITUD FRENTE A AGREGADOS COMPARABLES: exceso > 0 y
#       percentil >= 95. El paper reporta igual los dos números (87,5 frente a programas y el de
#       este chequeo).
#     - COMPATIBLE CON REVERSIÓN: exceso <= 0 o percentil < 75.
#     - NO CONCLUYENTE: cualquier otro caso. Se mantiene el veredicto del 51.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN LOS VEREDICTOS: (i) sin exigir universidades
# distintas; (ii) solo agregados de tamaño parecido a QF (B entre la mitad y 1,5 veces el de QF);
# (iii) prueba 2A con salto en 2016; (iv) otra semilla (520); (v) cuántos agregados de la prueba
# 1A caen tanto como QF o más, para saber si la regla se está extrapolando.
#
# DECLARACIÓN DE HONESTIDAD: este chequeo se diseñó después de ver los resultados del script 51:
# los percentiles de QF, la lista de los 55 programas que la superan en la prueba 1 y la mediana
# del t del grupo en la prueba 2. No se calculó ningún agregado antes del commit; el código se
# verificó con primeras preferencias falsas al azar (modo --falso), y el t rápido (lm.fit)
# coincide con el de lm del script 51. En esa verificación, las sumas de siete paseos
# aleatorios seleccionados por caer y recuperarse dieron un t de 2015 con mediana 3,8 y p90
# 5,6: sumar series con forma de U produce saltos nítidos aunque no haya ningún quiebre. La
# comparación es, por eso, exigente con QF, que es lo que se busca.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(stringr)
  library(purrr)
})

args <- commandArgs(trailingOnly = TRUE)
MODO_FALSO <- "--falso" %in% args

ANIOS <- 2007:2019
MIN_A <- 30
N_SORTEOS <- 5000

# --- Unidades: misma construcción que el script 51 ---------------------------------
panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
normalizar <- function(x) {
  x <- toupper(stringi::stri_trans_general(x, "Latin-ASCII"))
  str_squish(str_replace(x, ",.*$", ""))
}
base <- panel %>%
  mutate(carrera_n = normalizar(carrera)) %>%
  group_by(universidad, carrera_n, anio) %>%
  summarise(pp = sum(post_primera, na.rm = TRUE), es_qf = any(es_qf), .groups = "drop") %>%
  group_by(universidad, carrera_n) %>% mutate(es_qf = any(es_qf)) %>% ungroup()
balance <- base %>%
  group_by(universidad, carrera_n, es_qf) %>%
  summarise(n_anios = n_distinct(anio), media_A = mean(pp[anio %in% 2007:2008]), .groups = "drop") %>%
  filter(n_anios == length(ANIOS), media_A >= MIN_A)
unidades <- base %>% semi_join(balance, by = c("universidad", "carrera_n"))

if (MODO_FALSO) {
  set.seed(51)
  unidades <- unidades %>% group_by(universidad, carrera_n) %>%
    mutate(pp = round(exp(log(50) + cumsum(rnorm(n(), 0, 0.2))))) %>% ungroup()
  cat("*** MODO FALSO: primeras preferencias reemplazadas por paseos aleatorios ***\n")
}

mat <- unidades %>% arrange(anio) %>%
  pivot_wider(id_cols = c(universidad, carrera_n, es_qf), names_from = anio, values_from = pp)
M <- as.matrix(mat[, as.character(ANIOS)])
cat(sprintf("Unidades: %d (QF %d, no QF %d)\n", nrow(M), sum(mat$es_qf), sum(!mat$es_qf)))

# --- Estadísticos para una serie ----------------------------------------------------
ventanas <- function(s) {
  A <- mean(s[ANIOS %in% 2007:2008]); B <- mean(s[ANIOS %in% 2012:2014]); C <- mean(s[ANIOS %in% 2018:2019])
  c(B = B, caida = log(B) - log(A), alza = log(C) - log(B))
}
t_salto <- function(s, anio_q = 2015) {
  y <- log(s + 1)
  d <- data.frame(y = y[-1], y1 = y[-length(y)], salto = as.numeric(ANIOS[-1] >= anio_q))
  X <- cbind(1, d$y1, d$salto)
  ajuste <- tryCatch(lm.fit(X, d$y), error = function(e) NULL)
  if (is.null(ajuste) || any(is.na(ajuste$coefficients))) return(NA_real_)
  gl <- nrow(X) - ncol(X)
  s2 <- sum(ajuste$residuals^2) / gl
  v <- s2 * solve(crossprod(X))
  unname(ajuste$coefficients[3] / sqrt(v[3, 3]))
}
percentil <- function(valor, ref) 100 * mean(ref < valor, na.rm = TRUE)

stats_ind <- t(apply(M, 1, ventanas))
qf_serie <- colSums(M[mat$es_qf, , drop = FALSE])
qf_v <- ventanas(qf_serie)
qf_t15 <- t_salto(qf_serie, 2015)
qf_t16 <- t_salto(qf_serie, 2016)
cat(sprintf("QF agregado: caida %.3f | alza %.3f | t salto 2015 %.2f | t salto 2016 %.2f\n",
            qf_v["caida"], qf_v["alza"], qf_t15, qf_t16))

no_qf <- which(!mat$es_qf & is.finite(stats_ind[, "caida"]) & is.finite(stats_ind[, "alza"]))
grupo_p2 <- no_qf[stats_ind[no_qf, "caida"] <= -0.20 & stats_ind[no_qf, "alza"] >= 0.20]
grupo_p1 <- no_qf[stats_ind[no_qf, "caida"] <= -0.20]
cat(sprintf("Pool prueba 2A: %d programas | pool prueba 1A: %d programas\n", length(grupo_p2), length(grupo_p1)))

sortear <- function(pool, semilla, distintas = TRUE) {
  set.seed(semilla)
  univ <- mat$universidad
  map(seq_len(N_SORTEOS), function(i) {
    for (intento in 1:100) {
      idx <- sample(pool, 7)
      if (!distintas || n_distinct(univ[idx]) == 7) return(idx)
    }
    NULL
  }) %>% compact()
}

agregados <- function(pool, semilla, distintas = TRUE) {
  sorteos <- sortear(pool, semilla, distintas)
  map_dfr(sorteos, function(idx) {
    s <- colSums(M[idx, , drop = FALSE])
    v <- ventanas(s)
    tibble(B = v["B"], caida = v["caida"], alza = v["alza"],
           t2015 = t_salto(s, 2015), t2016 = t_salto(s, 2016))
  })
}

# ------------------------------------------------------------------------------
cat("\n================ PRUEBA 2A: MOMENTO FRENTE A AGREGADOS ================\n")
ag2 <- agregados(grupo_p2, 52)
pct2 <- percentil(qf_t15, ag2$t2015)
cat(sprintf("Agregados: %d | t 2015: mediana %.2f, p90 %.2f, p95 %.2f | percentil de QF %.1f\n",
            nrow(ag2), median(ag2$t2015, na.rm = TRUE), quantile(ag2$t2015, 0.90, na.rm = TRUE),
            quantile(ag2$t2015, 0.95, na.rm = TRUE), pct2))
ver2 <- if (pct2 >= 90) "SE CONFIRMA" else if (pct2 < 75) "SE RETIRA" else "NO CONCLUYENTE"
cat("VEREDICTO PRUEBA 2A:", ver2, "\n")

cat("\n================ PRUEBA 1A: MAGNITUD FRENTE A AGREGADOS ================\n")
ag1 <- agregados(grupo_p1, 52)
m1 <- lm(alza ~ caida, data = ag1)
ag1$resid <- residuals(m1)
exceso1 <- unname(qf_v["alza"] - (coef(m1)[1] + coef(m1)[2] * qf_v["caida"]))
pct1 <- percentil(exceso1, ag1$resid)
cat(sprintf("Agregados: %d | regla: alza = %.3f + %.3f * caida | exceso QF %.3f | percentil %.1f\n",
            nrow(ag1), coef(m1)[1], coef(m1)[2], exceso1, pct1))
ver1 <- if (exceso1 <= 0 || pct1 < 75) "COMPATIBLE CON REVERSIÓN" else
  if (pct1 >= 95) "LA REVERSIÓN NO EXPLICA LA MAGNITUD FRENTE A AGREGADOS COMPARABLES" else "NO CONCLUYENTE"
cat("VEREDICTO PRUEBA 1A:", ver1, "\n")

# ------------------------------------------------------------------------------
cat("\nChequeos (no cambian los veredictos):\n")
ag2_nd <- agregados(grupo_p2, 52, distintas = FALSE)
ag1_nd <- agregados(grupo_p1, 52, distintas = FALSE)
m1_nd <- lm(alza ~ caida, data = ag1_nd)
ex_nd <- unname(qf_v["alza"] - (coef(m1_nd)[1] + coef(m1_nd)[2] * qf_v["caida"]))
cat(sprintf("(i) sin exigir universidades distintas: prueba 2A percentil %.1f | prueba 1A percentil %.1f\n",
            percentil(qf_t15, ag2_nd$t2015), percentil(ex_nd, residuals(m1_nd))))
rango_B <- c(0.5, 1.5) * qf_v["B"]
t2_tam <- ag2 %>% filter(B >= rango_B[1], B <= rango_B[2])
t1_tam <- ag1 %>% filter(B >= rango_B[1], B <= rango_B[2])
cat(sprintf("(ii) tamaño parecido a QF (B entre %.0f y %.0f): prueba 2A n = %d, percentil %.1f | prueba 1A n = %d, percentil %.1f\n",
            rango_B[1], rango_B[2], nrow(t2_tam), percentil(qf_t15, t2_tam$t2015),
            nrow(t1_tam), percentil(exceso1, t1_tam$resid)))
cat(sprintf("(iii) prueba 2A con salto en 2016: t QF %.2f | percentil %.1f\n", qf_t16, percentil(qf_t16, ag2$t2016)))
ag2_s <- agregados(grupo_p2, 520)
ag1_s <- agregados(grupo_p1, 520)
m1_s <- lm(alza ~ caida, data = ag1_s)
ex_s <- unname(qf_v["alza"] - (coef(m1_s)[1] + coef(m1_s)[2] * qf_v["caida"]))
cat(sprintf("(iv) semilla 520: prueba 2A percentil %.1f | prueba 1A percentil %.1f\n",
            percentil(qf_t15, ag2_s$t2015), percentil(ex_s, residuals(m1_s))))
cat(sprintf("(v) prueba 1A: agregados que caen tanto como QF o más: %.1f%% (caída mediana de los agregados %.3f)\n",
            100 * mean(ag1$caida <= qf_v["caida"]), median(ag1$caida)))

cat("\nVEREDICTOS:", ver2, "(momento) /", ver1, "(magnitud)\n")

if (!MODO_FALSO) {
  saveRDS(list(qf = list(v = qf_v, t2015 = qf_t15, t2016 = qf_t16),
               prueba2A = list(agregados = ag2, percentil = pct2, veredicto = ver2),
               prueba1A = list(agregados = ag1, modelo = coef(m1), exceso = exceso1, percentil = pct1, veredicto = ver1)),
          "data/processed/reversion_agregados_placebo.rds")
  cat("\n[guardado] data/processed/reversion_agregados_placebo.rds\n")
}
