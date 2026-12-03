# ==============================================================================
# 51_reversion_a_la_media_demre.R
# ¿Es la recuperación de la demanda por QF una reversión a la media?
# Dos pruebas con los demás programas del sistema centralizado como referencia.
#
# POR QUÉ IMPORTA: en las siete universidades que dictan QF desde 2007, la primera
# preferencia cae de 1.068 (2007) a una meseta de 592-673 (2009-2014) y vuelve a 1.092 en
# 2019. Si fue un ciclo que se dio vuelta solo, las universidades habrían abierto cupos y la
# matrícula habría subido igual, sin la ley (consulta 01, referato simulado 2026-09-16). El
# SDID sobre primeras preferencias no sirve de contrafactual (hallazgo 1j), así que la
# referencia pasa a ser cómo se comportan los otros programas del sistema que también caen.
#
# DATOS: panel DEMRE programa-año 2007-2019 (script 24), primeras preferencias.
# UNIDAD: universidad × carrera. El nombre de la carrera se normaliza (mayúsculas, sin
# tildes, sin lo que sigue a la primera coma, espacios simples) porque los códigos cambian de
# formato en 2012 (1137 -> 11037) y un tercio de los códigos cambia de glosa en el período;
# las sedes de una misma carrera en una universidad se suman. Entran las unidades presentes
# los 13 años con primera preferencia media 2007-2008 de al menos 30. QF entra como una sola
# unidad: la suma de las unidades QF balanceadas (se esperan las siete incumbentes). Las
# unidades QF quedan fuera del grupo de comparación.
#
# ------------------------------------------------------------------------------
# PRUEBA 1. MAGNITUD: ¿se recupera QF más de lo que se recuperan los que caen igual?
#   Ventanas (log de la media): A = 2007-2008, B = 2012-2014 (todas admisiones anteriores a
#   la ley), C = 2018-2019. caida = log B - log A; alza = log C - log B.
#   Referencia: MCO sin ponderar en las unidades no QF, alza = a + r * caida. Si r < 0 el
#   sistema revierte: lo que cae, sube. Exceso de QF = alza_QF - (a + r * caida_QF).
#   Se ubica ese exceso en la distribución de los residuos de las unidades no QF
#   (percentil = % de residuos estrictamente menores).
#   CRITERIO, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego):
#     - LA REVERSIÓN NO EXPLICA LA MAGNITUD: exceso > 0 y percentil >= 90.
#     - COMPATIBLE CON REVERSIÓN: exceso <= 0 o percentil < 75.
#     - NO CONCLUYENTE: percentil entre 75 y 90.
#   CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO: (i) vecinos: entre las unidades no QF
#   que cayeron al menos casi tanto como QF (caida <= caida_QF + 0,15), % con alza >= alza_QF;
#   (ii) MCO ponderado por el tamaño en B; (iii) las unidades QF una por una (percentil de
#   cada residuo y mediana); (iv) ventanas de un año (A = 2007, C = 2019); (v) comparación solo
#   con unidades grandes (media B >= 100), menos ruidosas.
#
# ------------------------------------------------------------------------------
# PRUEBA 2. MOMENTO: ¿empieza la recuperación de QF con la ley o cuando toca fondo?
#   Serie y_t = log(primeras preferencias + 1), 2007-2019. Para cada unidad:
#     y_t = c + f * y_{t-1} + d * 1{t >= 2015} + e_t,  t = 2008-2019 (12 obs.)
#   Sin el término d, el modelo es una reversión suave hacia una media constante. El
#   estadístico t de d mide cuánto mejora el ajuste un salto hacia arriba en 2015, la
#   primera admisión posterior a la ley; es invariante a la escala y al ruido de la serie.
#   Grupo de comparación: unidades no QF que cayeron y se recuperaron como QF, es decir con
#   caida <= -0,20 y alza >= 0,20 (Prueba 1). Si son menos de 15, se relaja a -0,10 y 0,10;
#   si siguen siendo menos de 15, la prueba queda NO EVALUABLE.
#   CRITERIO, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego):
#     - EL MOMENTO NO ES EL DE UNA REVERSIÓN TÍPICA: t_QF > 0 y percentil >= 90 entre las
#       unidades que cayeron y se recuperaron.
#     - COMPATIBLE CON REVERSIÓN: t_QF <= 0 o percentil < 75.
#     - NO CONCLUYENTE: percentil entre 75 y 90.
#   CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO: (i) quiebre de fecha libre: año entre
#   2010 y 2017 que maximiza el t de d, para QF y para el grupo de comparación (% con el
#   máximo en 2014-2016). Con series al azar ese máximo tiende a caer a mitad de muestra
#   (en la prueba con datos falsos, 66% en 2014-2016), así que el porcentaje del grupo se lee
#   como referencia y no contra 3 de 8 años; (ii) percentil entre todas las unidades no QF; (iii) quiebre en 2016
#   en vez de 2015; (iv) las unidades QF una por una.
#
# ------------------------------------------------------------------------------
# LECTURA CONJUNTA (fijada antes): si ambas pruebas dan su primer veredicto, el paper puede
# decir que la reversión a la media no explica ni la magnitud ni el momento de la
# recuperación. Si una lo da y la otra no, se dice solo lo que corresponde a la que lo da.
# Ninguna combinación convierte la evidencia de demanda en causal: sigue siendo descriptiva.
#
# DECLARACIÓN DE HONESTIDAD: la serie agregada de las siete incumbentes QF se conocía
# (consulta 01), y el argumento de la meseta se formuló después de verla. Las series de los
# demás programas NO se miraron: antes del commit solo se contaron unidades y tamaños, y el
# código se verificó con primeras preferencias falsas al azar (modo --falso). Las pruebas
# miden qué tan inusual es el patrón conocido de QF frente a programas no mirados. Los
# residuos de unidades chicas son más ruidosos que los del agregado QF, lo que ensancha la
# distribución de comparación y juega en contra de declarar a QF inusual.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(stringr)
  library(purrr)
  library(ggplot2)
})

args <- commandArgs(trailingOnly = TRUE)
MODO_FALSO <- "--falso" %in% args
SOLO_LECTURA <- "--solo-lectura" %in% args

ANIOS <- 2007:2019
MIN_A <- 30

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")

normalizar <- function(x) {
  x <- toupper(stringi::stri_trans_general(x, "Latin-ASCII"))
  x <- str_replace(x, ",.*$", "")
  str_squish(x)
}

base <- panel %>%
  mutate(carrera_n = normalizar(carrera)) %>%
  group_by(universidad, carrera_n, anio) %>%
  summarise(pp = sum(post_primera, na.rm = TRUE), es_qf = any(es_qf), .groups = "drop") %>%
  group_by(universidad, carrera_n) %>%
  mutate(es_qf = any(es_qf)) %>%
  ungroup()

balance <- base %>%
  group_by(universidad, carrera_n, es_qf) %>%
  summarise(n_anios = n_distinct(anio),
            media_A = mean(pp[anio %in% 2007:2008]),
            .groups = "drop") %>%
  filter(n_anios == length(ANIOS), media_A >= MIN_A)

unidades <- base %>% semi_join(balance, by = c("universidad", "carrera_n"))

cat(sprintf("Unidades balanceadas con media 2007-2008 >= %d: %d (QF: %d, no QF: %d)\n",
            MIN_A, nrow(balance), sum(balance$es_qf), sum(!balance$es_qf)))
cat("Unidades QF balanceadas:\n")
print(balance %>% filter(es_qf) %>% select(universidad, carrera_n) %>% as.data.frame())

if (MODO_FALSO) {
  set.seed(51)
  unidades <- unidades %>%
    group_by(universidad, carrera_n) %>%
    mutate(pp = round(exp(log(50) + cumsum(rnorm(n(), 0, 0.2))))) %>%
    ungroup()
  cat("\n*** MODO FALSO: primeras preferencias reemplazadas por paseos aleatorios ***\n")
}

if (SOLO_LECTURA) {
  cat("\nModo solo lectura: se cuentan unidades y tamaños, sin calcular caídas ni alzas.\n")
  cat("Distribución de la media 2007-2008 de las unidades no QF:\n")
  print(summary(balance$media_A[!balance$es_qf]))
  quit(save = "no")
}

# Serie QF agregada como una unidad
qf_serie <- unidades %>% filter(es_qf) %>% group_by(anio) %>%
  summarise(pp = sum(pp), .groups = "drop") %>%
  mutate(universidad = "QF (incumbentes)", carrera_n = "QUIMICA Y FARMACIA", tipo = "QF agregado")

series <- bind_rows(
  unidades %>% filter(!es_qf) %>% mutate(tipo = "no QF") %>% select(-es_qf),
  unidades %>% filter(es_qf) %>% mutate(tipo = "QF programa") %>% select(-es_qf),
  qf_serie
) %>% mutate(id = paste(tipo, universidad, carrera_n, sep = " | "))

# ------------------------------------------------------------------------------
# PRUEBA 1
ventanas <- function(s, a_anios = 2007:2008, c_anios = 2018:2019) {
  s %>% group_by(id, tipo, universidad, carrera_n) %>%
    summarise(A = mean(pp[anio %in% a_anios]),
              B = mean(pp[anio %in% 2012:2014]),
              C = mean(pp[anio %in% c_anios]), .groups = "drop") %>%
    mutate(caida = log(B) - log(A), alza = log(C) - log(B))
}

percentil <- function(valor, ref) 100 * mean(ref < valor)

prueba1 <- function(v, pesos = FALSE, filtro_ref = NULL) {
  ref <- v %>% filter(tipo == "no QF", is.finite(caida), is.finite(alza))
  if (!is.null(filtro_ref)) ref <- ref %>% filter(!!filtro_ref)
  m <- if (pesos) lm(alza ~ caida, data = ref, weights = B) else lm(alza ~ caida, data = ref)
  ref$resid <- residuals(m)
  v <- v %>% mutate(pred = coef(m)[1] + coef(m)[2] * caida, exceso = alza - pred)
  qf <- v %>% filter(tipo == "QF agregado")
  list(a = unname(coef(m)[1]), r = unname(coef(m)[2]), n_ref = nrow(ref),
       qf = qf, exceso_qf = qf$exceso, pct_qf = percentil(qf$exceso, ref$resid),
       programas = v %>% filter(tipo == "QF programa") %>%
         mutate(pct = map_dbl(exceso, percentil, ref = ref$resid)),
       ref = ref)
}

veredicto1 <- function(exceso, pct) {
  if (exceso <= 0 || pct < 75) "COMPATIBLE CON REVERSIÓN"
  else if (pct >= 90) "LA REVERSIÓN NO EXPLICA LA MAGNITUD"
  else "NO CONCLUYENTE"
}

v1 <- ventanas(series)
p1 <- prueba1(v1)
cat("\n================ PRUEBA 1: MAGNITUD ================\n")
cat(sprintf("Unidades de comparación: %d | referencia: alza = %.3f + %.3f * caida\n", p1$n_ref, p1$a, p1$r))
cat(sprintf("QF agregado: caida %.3f | alza %.3f | predicha %.3f | exceso %.3f | percentil %.1f\n",
            p1$qf$caida, p1$qf$alza, p1$qf$pred, p1$exceso_qf, p1$pct_qf))
ver1 <- veredicto1(p1$exceso_qf, p1$pct_qf)
cat("VEREDICTO PRUEBA 1:", ver1, "\n")

cat("\nChequeos (no cambian el veredicto):\n")
vec <- v1 %>% filter(tipo == "no QF", caida <= p1$qf$caida + 0.15)
cat(sprintf("(i) vecinos que cayeron casi tanto como QF: %d; con alza >= la de QF: %.1f%%\n",
            nrow(vec), 100 * mean(vec$alza >= p1$qf$alza)))
p1w <- prueba1(v1, pesos = TRUE)
cat(sprintf("(ii) MCO ponderado por B: r = %.3f | exceso QF %.3f | percentil %.1f\n", p1w$r, p1w$exceso_qf, p1w$pct_qf))
cat("(iii) unidades QF una por una:\n")
print(p1$programas %>% select(universidad, caida, alza, exceso, pct) %>% as.data.frame(), digits = 3)
cat(sprintf("     mediana de percentiles: %.1f\n", median(p1$programas$pct)))
p1v <- prueba1(ventanas(series, a_anios = 2007, c_anios = 2019))
cat(sprintf("(iv) ventanas de un año: r = %.3f | exceso QF %.3f | percentil %.1f\n", p1v$r, p1v$exceso_qf, p1v$pct_qf))
p1g <- prueba1(v1, filtro_ref = quote(B >= 100))
cat(sprintf("(v) solo unidades con B >= 100 (n = %d): exceso QF %.3f | percentil %.1f\n", p1g$n_ref, p1g$exceso_qf, p1g$pct_qf))

# ------------------------------------------------------------------------------
# PRUEBA 2
t_quiebre <- function(s, anio_q) {
  d <- s %>% arrange(anio) %>% mutate(y = log(pp + 1), y1 = lag(y), salto = as.numeric(anio >= anio_q)) %>%
    filter(!is.na(y1))
  m <- tryCatch(lm(y ~ y1 + salto, data = d), error = function(e) NULL)
  if (is.null(m) || !"salto" %in% rownames(summary(m)$coefficients)) return(NA_real_)
  summary(m)$coefficients["salto", "t value"]
}

stats2 <- series %>% group_by(id, tipo, universidad, carrera_n) %>%
  group_modify(function(s, k) {
    ts <- map_dbl(2010:2017, ~ t_quiebre(s, .x))
    tibble(t2015 = ts[2010:2017 == 2015], t2016 = ts[2010:2017 == 2016],
           anio_max = if (all(is.na(ts))) NA_integer_ else (2010:2017)[which.max(ts)])
  }) %>% ungroup() %>%
  left_join(v1 %>% select(id, caida, alza), by = "id")

grupo2 <- function(umbral) stats2 %>% filter(tipo == "no QF", caida <= -umbral, alza >= umbral, is.finite(t2015))
comp <- grupo2(0.20); umbral_usado <- 0.20
if (nrow(comp) < 15) { comp <- grupo2(0.10); umbral_usado <- 0.10 }
qf2 <- stats2 %>% filter(tipo == "QF agregado")

cat("\n================ PRUEBA 2: MOMENTO ================\n")
if (nrow(comp) < 15) {
  ver2 <- "NO EVALUABLE"
  cat(sprintf("Grupo de comparación insuficiente (%d unidades).\n", nrow(comp)))
} else {
  pct2 <- percentil(qf2$t2015, comp$t2015)
  cat(sprintf("Grupo: unidades no QF que cayeron y se recuperaron (umbral %.2f): %d\n", umbral_usado, nrow(comp)))
  cat(sprintf("QF agregado: t del salto en 2015 = %.2f | percentil %.1f\n", qf2$t2015, pct2))
  ver2 <- if (qf2$t2015 <= 0 || pct2 < 75) "COMPATIBLE CON REVERSIÓN"
          else if (pct2 >= 90) "EL MOMENTO NO ES EL DE UNA REVERSIÓN TÍPICA"
          else "NO CONCLUYENTE"
}
cat("VEREDICTO PRUEBA 2:", ver2, "\n")

cat("\nChequeos (no cambian el veredicto):\n")
cat(sprintf("(i) fecha libre: año de máximo t para QF = %s | grupo con máximo en 2014-2016: %.1f%%\n",
            qf2$anio_max, 100 * mean(comp$anio_max %in% 2014:2016)))
todos <- stats2 %>% filter(tipo == "no QF", is.finite(t2015))
cat(sprintf("(ii) percentil entre todas las unidades no QF (n = %d): %.1f\n", nrow(todos), percentil(qf2$t2015, todos$t2015)))
cat(sprintf("(iii) salto en 2016: t QF = %.2f | percentil en el grupo %.1f\n", qf2$t2016, percentil(qf2$t2016, comp$t2016)))
cat("(iv) unidades QF una por una (t 2015 y percentil en el grupo):\n")
print(stats2 %>% filter(tipo == "QF programa") %>%
        mutate(pct = map_dbl(t2015, percentil, ref = comp$t2015)) %>%
        select(universidad, t2015, pct, anio_max) %>% as.data.frame(), digits = 3)

cat("\nLECTURA CONJUNTA:", ver1, "/", ver2, "\n")

# ------------------------------------------------------------------------------
if (!MODO_FALSO) {
  saveRDS(list(prueba1 = p1, prueba1_chequeos = list(ponderado = p1w, un_anio = p1v, grandes = p1g, vecinos = vec),
               prueba2 = list(stats = stats2, grupo = comp, umbral = umbral_usado, qf = qf2),
               veredictos = c(prueba1 = ver1, prueba2 = ver2)),
          "data/processed/reversion_media_demre.rds")
  g <- ggplot(v1 %>% filter(tipo != "QF programa"), aes(caida, alza)) +
    geom_point(data = ~ filter(.x, tipo == "no QF"), colour = "grey70", size = 1.4) +
    geom_abline(intercept = p1$a, slope = p1$r, linetype = "dashed") +
    geom_point(data = ~ filter(.x, tipo == "QF agregado"), colour = "#B22222", size = 3) +
    labs(x = "Caída de la primera preferencia, 2007-2008 a 2012-2014 (log)",
         y = "Alza, 2012-2014 a 2018-2019 (log)",
         title = "Recuperación de la demanda frente a la caída previa, programas DEMRE") +
    theme_minimal(base_size = 11)
  ggsave("output/figuras/reversion_media_demre.png", g, width = 7, height = 5, dpi = 200)
  cat("\n[guardado] data/processed/reversion_media_demre.rds y output/figuras/reversion_media_demre.png\n")
}
