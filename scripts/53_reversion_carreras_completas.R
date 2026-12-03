# ==============================================================================
# 53_reversion_carreras_completas.R
# Reversión a la media, tercera comparación: QF frente a OTRAS CARRERAS COMPLETAS.
#
# POR QUÉ: los scripts 51 y 52 (hallazgos 1x y 1y) compararon a QF, suma de sus siete
# universidades incumbentes, primero con programas sueltos (más ruidosos) y después con sumas al
# azar de siete programas de carreras distintas. Las sumas mezcladas igualan el ruido pero
# diluyen cualquier movimiento común a una carrera, y la objeción de reversión es precisamente
# que la demanda por la carrera, como un todo, tuvo un ciclo. Aquí cada comparador es una
# carrera completa, sumada igual que QF.
#
# DATOS Y UNIDADES: idénticos a los scripts 51 y 52 (panel DEMRE 2007-2019; universidad ×
# carrera con nombre normalizado; presentes los 13 años; primera preferencia media 2007-2008
# >= 30). Cada carrera = suma de sus universidades balanceadas. Entran las carreras con al
# menos 4 universidades balanceadas: QF (7) y 30 carreras no QF. Mismas ventanas (A 2007-2008,
# B 2012-2014, C 2018-2019; caida = log B - log A, alza = log C - log B) y mismo modelo de
# momento: y_t = c + f * y_{t-1} + d * 1{t >= 2015}, y = log(pp + 1), t = 2008-2019.
#
# PERCENTIL: % de las carreras de comparación con un valor estrictamente menor que el de QF.
# Con 30 carreras: puesto 1 = 100; 2 = 96,7; 3 = 93,3; 4 = 90,0; 8 = 76,7; 9 = 73,3.
#
# ------------------------------------------------------------------------------
# PRUEBA 2C. MOMENTO. Estadístico: t del salto en 2015.
#   Grupo de comparación, en cascada fijada de antemano (se usa el primero con al menos 8
#   carreras): (a) caida <= -0,20 y alza >= 0,20; (b) caida <= -0,10 y alza >= 0,10;
#   (c) caida <= -0,10, sin condición sobre el alza; (d) las 30 carreras, lo que se declara
#   como una comparación más débil.
#   CRITERIO, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego). Como en el 52, solo
#   confirma o retira:
#     - SE CONFIRMA: t_QF > 0 y percentil >= 90.
#     - SE RETIRA: t_QF <= 0 o percentil < 75.
#     - NO CONCLUYENTE: entre 75 y 90.
#
# PRUEBA 1C. MAGNITUD. Regla de reversión por MCO sin ponderar en las 30 carreras:
#   alza = a + r * caida. Exceso de QF = alza_QF - (a + r * caida_QF), ubicado entre los
#   residuos de las 30.
#   CRITERIO, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego). Es la tercera mirada a la
#   magnitud, así que se mantiene el umbral de 95 del script 52 (con 30 carreras, puesto 1 o 2):
#     - LA REVERSIÓN NO EXPLICA LA MAGNITUD FRENTE A OTRAS CARRERAS: exceso > 0 y percentil >= 95.
#     - COMPATIBLE CON REVERSIÓN: exceso <= 0 o percentil < 75.
#     - NO CONCLUYENTE: cualquier otro caso.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN LOS VEREDICTOS: (i) solo carreras con al menos 7
# universidades balanceadas, agregadas como QF (16 carreras); (ii) carreras con al menos 3
# universidades (41); (iii) MCO ponderado por el tamaño en B; (iv) salto en 2016; (v) en la
# prueba 1C, cuántas carreras caen tanto como QF o más y el puesto del alza de QF entre las que
# cayeron al menos 0,20, sin regla; (vi) las cinco carreras con mayor exceso y con mayor t,
# con sus valores, para que se vea quién supera a QF.
#
# LECTURA PARA EL PAPER (fijada antes):
#   - Si la prueba 2C confirma: el paper puede decir que el momento de la recuperación no es
#     el de una reversión típica frente a programas, a sumas de programas y a otras carreras.
#   - Si la prueba 2C retira o no concluye: el paper mantiene que la demanda no se distingue de
#     una reversión, y puede mencionar que el quiebre de 2015 destaca frente a programas pero no
#     frente a otras carreras.
#   - La magnitud se escribe solo si la prueba 1C da su primer veredicto, reportando los tres
#     niveles de comparación (87,5; 99,7; y el de este script).
#   - En cualquier caso la evidencia de demanda sigue siendo descriptiva.
#
# DECLARACIÓN DE HONESTIDAD: es la tercera comparación sobre la misma pregunta y se diseñó
# después de ver los resultados de los scripts 51 y 52. Para 18 de las carreras ya se conocían
# otras medidas de demanda DEMRE (participación, aceleración: QF 1/18, Obstetricia con alza
# previa a la reforma, Medicina Veterinaria con quiebre), aunque no estas. Antes del commit solo
# se listaron las carreras y su número de universidades, sin calcular caídas, alzas ni t; el
# código se verificó con primeras preferencias falsas al azar (modo --falso).
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(stringr)
  library(purrr)
})

args <- commandArgs(trailingOnly = TRUE)
MODO_FALSO <- "--falso" %in% args
SOLO_LECTURA <- "--solo-lectura" %in% args

ANIOS <- 2007:2019
MIN_A <- 30
MIN_UNIV <- 4

# --- Unidades: misma construcción que los scripts 51 y 52 -----------------------------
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

n_univ <- balance %>% count(carrera_n, es_qf, name = "n_univ")
carreras <- unidades %>%
  group_by(carrera_n, anio) %>% summarise(pp = sum(pp), .groups = "drop") %>%
  left_join(n_univ, by = "carrera_n")

cat(sprintf("Carreras con >= %d universidades balanceadas: %d (QF incluida: %s)\n",
            MIN_UNIV, n_distinct(carreras$carrera_n[carreras$n_univ >= MIN_UNIV]),
            any(carreras$es_qf & carreras$n_univ >= MIN_UNIV)))
if (SOLO_LECTURA) {
  print(n_univ %>% filter(n_univ >= 3) %>% arrange(desc(n_univ)) %>% as.data.frame())
  quit(save = "no")
}

# --- Estadísticos por carrera ---------------------------------------------------------
t_salto <- function(s, anio_q) {
  y <- log(s + 1)
  X <- cbind(1, y[-length(y)], as.numeric(ANIOS[-1] >= anio_q))
  ajuste <- lm.fit(X, y[-1])
  if (any(is.na(ajuste$coefficients))) return(NA_real_)
  s2 <- sum(ajuste$residuals^2) / (nrow(X) - ncol(X))
  unname(ajuste$coefficients[3] / sqrt((s2 * solve(crossprod(X)))[3, 3]))
}
stats <- carreras %>% arrange(anio) %>% group_by(carrera_n, es_qf, n_univ) %>%
  summarise(A = mean(pp[anio %in% 2007:2008]), B = mean(pp[anio %in% 2012:2014]),
            C = mean(pp[anio %in% 2018:2019]),
            t2015 = t_salto(pp, 2015), t2016 = t_salto(pp, 2016), .groups = "drop") %>%
  mutate(caida = log(B) - log(A), alza = log(C) - log(B))

percentil <- function(valor, ref) 100 * mean(ref < valor, na.rm = TRUE)
puesto <- function(valor, ref) 1 + sum(ref > valor, na.rm = TRUE)

analizar <- function(min_univ, pesos = FALSE, anio_q = "t2015") {
  sel <- stats %>% filter(n_univ >= min_univ)
  qf <- sel %>% filter(es_qf)
  ref <- sel %>% filter(!es_qf, is.finite(caida), is.finite(alza))
  # Prueba 1C
  m <- if (pesos) lm(alza ~ caida, data = ref, weights = B) else lm(alza ~ caida, data = ref)
  ref$resid <- residuals(m)
  exceso <- qf$alza - (coef(m)[1] + coef(m)[2] * qf$caida)
  # Prueba 2C: cascada
  grupos <- list(a = ref %>% filter(caida <= -0.20, alza >= 0.20),
                 b = ref %>% filter(caida <= -0.10, alza >= 0.10),
                 c = ref %>% filter(caida <= -0.10),
                 d = ref)
  g_usado <- names(grupos)[which(map_int(grupos, nrow) >= 8)[1]]
  grupo <- grupos[[g_usado]]
  tq <- qf[[anio_q]]
  list(n_ref = nrow(ref), a = unname(coef(m)[1]), r = unname(coef(m)[2]), qf = qf, ref = ref,
       exceso = unname(exceso), pct1 = percentil(exceso, ref$resid), puesto1 = puesto(exceso, ref$resid),
       grupo_usado = g_usado, n_grupo = nrow(grupo), t_qf = tq,
       pct2 = percentil(tq, grupo[[anio_q]]), puesto2 = puesto(tq, grupo[[anio_q]]), grupo = grupo)
}

p <- analizar(MIN_UNIV)

cat("\n================ PRUEBA 2C: MOMENTO FRENTE A OTRAS CARRERAS ================\n")
cat(sprintf("Grupo usado: (%s), %d carreras | t QF 2015 = %.2f | percentil %.1f | puesto %d de %d\n",
            p$grupo_usado, p$n_grupo, p$t_qf, p$pct2, p$puesto2, p$n_grupo + 1))
ver2 <- if (p$t_qf <= 0 || p$pct2 < 75) "SE RETIRA" else if (p$pct2 >= 90) "SE CONFIRMA" else "NO CONCLUYENTE"
if (p$grupo_usado == "d") cat("Nota: comparación con las 30 carreras sin condicionar (más débil).\n")
cat("VEREDICTO PRUEBA 2C:", ver2, "\n")

cat("\n================ PRUEBA 1C: MAGNITUD FRENTE A OTRAS CARRERAS ================\n")
cat(sprintf("Carreras: %d | regla: alza = %.3f + %.3f * caida | QF caida %.3f alza %.3f | exceso %.3f | percentil %.1f | puesto %d de %d\n",
            p$n_ref, p$a, p$r, p$qf$caida, p$qf$alza, p$exceso, p$pct1, p$puesto1, p$n_ref + 1))
ver1 <- if (p$exceso <= 0 || p$pct1 < 75) "COMPATIBLE CON REVERSIÓN" else
  if (p$pct1 >= 95) "LA REVERSIÓN NO EXPLICA LA MAGNITUD FRENTE A OTRAS CARRERAS" else "NO CONCLUYENTE"
cat("VEREDICTO PRUEBA 1C:", ver1, "\n")

cat("\nChequeos (no cambian los veredictos):\n")
p7 <- analizar(7)
cat(sprintf("(i) carreras con >= 7 universidades: momento grupo (%s) n = %d, percentil %.1f | magnitud n = %d, percentil %.1f\n",
            p7$grupo_usado, p7$n_grupo, p7$pct2, p7$n_ref, p7$pct1))
p3 <- analizar(3)
cat(sprintf("(ii) carreras con >= 3 universidades: momento grupo (%s) n = %d, percentil %.1f | magnitud n = %d, percentil %.1f\n",
            p3$grupo_usado, p3$n_grupo, p3$pct2, p3$n_ref, p3$pct1))
pw <- analizar(MIN_UNIV, pesos = TRUE)
cat(sprintf("(iii) MCO ponderado por B: exceso %.3f | percentil %.1f\n", pw$exceso, pw$pct1))
p16 <- analizar(MIN_UNIV, anio_q = "t2016")
cat(sprintf("(iv) salto en 2016: t QF %.2f | grupo (%s) n = %d | percentil %.1f\n", p16$t_qf, p16$grupo_usado, p16$n_grupo, p16$pct2))
cayeron <- p$ref %>% filter(caida <= -0.20)
cat(sprintf("(v) carreras que caen tanto como QF o más: %d de %d | puesto del alza de QF entre las %d que cayeron >= 0,20: %d\n",
            sum(p$ref$caida <= p$qf$caida), p$n_ref, nrow(cayeron), puesto(p$qf$alza, cayeron$alza)))
cat("(vi) cinco carreras con mayor exceso (prueba 1C):\n")
print(p$ref %>% arrange(desc(resid)) %>% head(5) %>% transmute(carrera_n, n_univ, caida = round(caida, 3), alza = round(alza, 3), resid = round(resid, 3)) %>% as.data.frame())
cat("     cinco carreras con mayor t 2015 en el grupo usado (prueba 2C):\n")
print(p$grupo %>% arrange(desc(t2015)) %>% head(5) %>% transmute(carrera_n, n_univ, caida = round(caida, 3), alza = round(alza, 3), t2015 = round(t2015, 2)) %>% as.data.frame())

cat("\nVEREDICTOS:", ver2, "(momento) /", ver1, "(magnitud)\n")

if (!MODO_FALSO) {
  saveRDS(list(stats = stats, principal = p, chequeos = list(min7 = p7, min3 = p3, ponderado = pw, salto2016 = p16),
               veredictos = c(momento = ver2, magnitud = ver1)),
          "data/processed/reversion_carreras_completas.rds")
  cat("\n[guardado] data/processed/reversion_carreras_completas.rds\n")
}
