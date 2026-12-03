# ==============================================================================
# 56_placebo_ventana_2014_2017.R
# Inferencia placebo para el efecto de 2014-2017 (+0,121 log puntos, +13%).
#
# POR QUÉ: a pedido del referato simulado (R1.3), el paper reporta desde el 2026-09-16 el efecto de
# 2014-2017, anterior al Decreto N°17, a la publicación del alza del ingreso y a las aperturas de
# 2018-2019, en la introducción, la Sección VI y la conclusión. Ese número no tiene inferencia propia:
# la placebo pre-registrada (script 19) cubre 2014-2019 y 2016-2019. Aquí se pregunta si el +13% destaca
# frente a las 17 carreras de control cuando a cada una se le asigna el tratamiento.
#
# PRINCIPAL: mismos ajustes del script 19 (ventana 2007-2019, pesos estimados con 2014-2019), que son
# los que producen el +13% del paper. El ATT de 2014-2017 de cada unidad es la media de sus brechas
# 2014-2017 (la brecha ya descuenta el promedio previo ponderado por los pesos de tiempo, así que la
# media de las brechas posteriores es el ATT). Se verifica que la media de las brechas 2014-2019
# reproduce el ATT guardado de cada unidad.
#   Métricas, con la misma jerarquía que el preregistro del script 19:
#     PRIMARIA: |ATT| dos colas; rango de QF entre 18; p = rango / 18.
#     SECUNDARIA: cociente RMSPE posterior (2014-2017) / previo.
#     SUPLEMENTARIA: ATT una cola positiva.
# CHEQUEO QUE NO CAMBIA EL VEREDICTO: reestimar el SDID con ventana 2007-2017 (posterior 2014-2017),
# para QF y los 17 placebos, de modo que 2018-2019 no entren en los pesos de tiempo.
#
# CRITERIO, FIJADO ANTES DE CORRER (2026-09-17; Diego pidió seguir). Sobre la métrica primaria:
#   (a) rango 1 o 2 (p <= 0,111): el efecto de 2014-2017 destaca igual que el de 2014-2019. El paper lo
#       mantiene en introducción, Sección VI y conclusión, con su p.
#   (b) rango 3 a 5 (p entre 0,167 y 0,278): QF está entre las primeras pero no se separa con claridad.
#       El paper lo mantiene en la Sección VI con su p y declara que en esa ventana QF no se distingue con
#       claridad de los placebos; introducción y conclusión lo presentan como la brecha anterior al
#       decreto, con esa salvedad.
#   (c) rango 6 o más (p >= 0,333): el +13% no se distingue del ruido entre carreras. Sale de la
#       introducción y la conclusión como resultado; la Sección VI lo reporta con su p y declara que la
#       brecha anterior a 2018 no se separa de los placebos y que la evidencia descansa en 2014-2019.
#   La secundaria y el chequeo se reportan en la Sección VI si difieren del veredicto, sin cambiarlo.
#
# DECLARACIÓN DE HONESTIDAD: antes de escribir este criterio se vio la tabla de ATT 2014-2019 de las 18
# unidades guardada por el script 19 (Terapia Ocupacional 0,255, QF 0,239, Medicina Veterinaria 0,193,
# Psicología 0,142, ...), que el paper ya reporta en rango. No se miraron las brechas anuales de los
# placebos ni ninguna medida de 2014-2017 para ellos.
#
# MODO: --solo-lectura carga los ajustes, verifica la identidad de la media de brechas y reproduce los
# p de 2014-2019 del script 19 (0,111 y 0,056), sin calcular nada de 2014-2017.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args

VENTANA <- 2014:2017
POST_COMPLETO <- 2014:2019

pl <- readRDS("data/processed/scm_paso4_placebo.rds")$res_full
unidades <- c(list(QF = pl$real), pl$plac)
stopifnot(length(unidades) == 18)

media_brecha <- function(u, anios) mean(u$gap[as.character(anios)])
pre_rmspe <- function(u) sqrt(mean(u$gap[as.character(2007:2013)]^2))
post_rmspe <- function(u, anios) sqrt(mean(u$gap[as.character(anios)]^2))

# --- Verificaciones de código con cifras conocidas -----------------------------------------
dif <- max(abs(sapply(unidades, media_brecha, anios = POST_COMPLETO) - sapply(unidades, `[[`, "att")))
cat(sprintf("Identidad: max |media de brechas 2014-2019 - ATT guardado| = %.2e\n", dif))
stopifnot(dif < 1e-6)

rango <- function(x, cola = "abs") {
  if (cola == "abs") sum(abs(x) >= abs(x["QF"])) else sum(x >= x["QF"])
}
att_full <- sapply(unidades, media_brecha, anios = POST_COMPLETO)
ratio_full <- sapply(unidades, function(u) post_rmspe(u, POST_COMPLETO) / pre_rmspe(u))
cat(sprintf("Reproducción 2014-2019: |ATT| p = %.3f (script 19: 0,111) | ratio p = %.3f (script 19: 0,056)\n",
            rango(att_full) / 18, rango(ratio_full, "pos") / 18))
stopifnot(abs(rango(att_full) / 18 - pl$p_abs) < 1e-9, abs(rango(ratio_full, "pos") / 18 - pl$p_ratio) < 1e-9)

if (SOLO_LECTURA) {
  cat("\n*** SOLO LECTURA: ajustes cargados y código verificado; no se calcula nada de 2014-2017 ***\n")
  quit(save = "no")
}

# --- PRINCIPAL: 2014-2017 con los ajustes del script 19 ------------------------------------
att <- sapply(unidades, media_brecha, anios = VENTANA)
ratio <- sapply(unidades, function(u) post_rmspe(u, VENTANA) / pre_rmspe(u))
r_abs <- rango(att); r_pos <- rango(att, "pos"); r_ratio <- rango(ratio, "pos")
cat("\n===== PRINCIPAL: ventana 2014-2017, ajustes 2007-2019 =====\n")
cat(sprintf("ATT(QF) = %+.4f (%+.1f%%)\n", att["QF"], 100 * (exp(att["QF"]) - 1)))
cat(sprintf("PRIMARIA   |ATT| dos colas : rango %d/18 -> p = %.3f\n", r_abs, r_abs / 18))
cat(sprintf("SECUNDARIA ratio RMSPE      : rango %d/18 -> p = %.3f\n", r_ratio, r_ratio / 18))
cat(sprintf("SUPLEM.    ATT una cola (+) : rango %d/18 -> p = %.3f\n", r_pos, r_pos / 18))
tab <- data.frame(unidad = names(att), att_2014_2017 = round(att, 4), ratio = round(ratio, 2)) %>%
  arrange(desc(att_2014_2017))
print(tab, row.names = FALSE)

veredicto <- if (r_abs <= 2) "(a) destaca igual que 2014-2019" else
  if (r_abs <= 5) "(b) entre las primeras, sin separarse con claridad" else "(c) no se distingue del ruido"
cat(sprintf("\nVEREDICTO (regla fijada antes): %s\n", veredicto))

# --- CHEQUEO: reestimación con ventana 2007-2017 -------------------------------------------
suppressPackageStartupMessages(library(synthdid))
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")
fit <- function(tratada, donantes) {
  df <- panel %>%
    filter(carrera %in% c(tratada, donantes), anio %in% 2007:2017) %>%
    mutate(logm = log(n_matricula_nueva), treat = as.integer(carrera == tratada & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
  as.numeric(synthdid_estimate(S$Y, S$N0, S$T0))
}
controles <- names(pl$plac)
att_re <- c(QF = fit("QUIMICA Y FARMACIA", controles),
            sapply(controles, function(d) fit(d, setdiff(controles, d))))
r_re <- rango(att_re)
cat("\n===== CHEQUEO: SDID reestimado con ventana 2007-2017 =====\n")
cat(sprintf("ATT(QF) = %+.4f (%+.1f%%) | |ATT| rango %d/18 -> p = %.3f\n",
            att_re["QF"], 100 * (exp(att_re["QF"]) - 1), r_re, r_re / 18))
print(data.frame(unidad = names(att_re), att = round(att_re, 4)) %>% arrange(desc(att)), row.names = FALSE)

saveRDS(list(att = att, ratio = ratio, rango_abs = r_abs, rango_pos = r_pos, rango_ratio = r_ratio,
             veredicto = veredicto, tabla = tab, att_reestimado = att_re, rango_reestimado = r_re),
        "data/processed/placebo_ventana_2014_2017.rds")
cat("\n[guardado] data/processed/placebo_ventana_2014_2017.rds\n")
