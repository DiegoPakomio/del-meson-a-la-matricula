# ==============================================================================
# 50_desborde_bioquimica_a_qf.R
# ¿El salto de matrícula de Bioquímica en 2018-2019 es demanda por QF que se desborda?
#
# POR QUÉ: el placebo del script 49 (hallazgo 1u) encontró que Bioquímica, afectada por el
# Decreto N°17 pero no por la Ley 20.724, salta +0,147 en log en 2018-2019, el 45% del salto de
# QF y más que cualquier control. Hipótesis de Diego, planteada DESPUÉS de ver ese resultado:
# postulantes que no alcanzan QF (su corte subió 46 puntos) entran a Bioquímica, en la misma
# facultad en la mayoría de las universidades (8 de las 11 con Bioquímica dictan QF en 2019), para
# cambiarse después. Si fuera así, el salto de Bioquímica sería desborde de la demanda por QF y no
# efecto del decreto.
#
# DATOS: microdatos de matrícula MINEDUC con identificador anónimo por estudiante (mrun), 2014-2021.
# Entrante a Bioquímica de la cohorte t: mrun matriculado en t en una de las cuatro glosas de
# Bioquímica del script 49, pregrado profesional, con anio_ing_carr_ori == t. Se cambia a QF si ese
# mrun aparece matriculado en QF (regla de glosa base + cola LICENCIATURA del script 10, pregrado)
# en t+1 o t+2, en cualquier institución, sin estar matriculado en QF en t.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego):
#   EL DESBORDE EXPLICA UNA PARTE RELEVANTE DEL SALTO DE BIOQUÍMICA si se cumplen las dos:
#     (1) la tasa de cambio a QF de las cohortes 2018-2019 (agrupadas) supera la de las cohortes
#         2014-2017 (agrupadas); y
#     (2) los cambios adicionales, (tasa 2018-19 - tasa 2014-17) x entrantes 2018-19, suman al
#         menos UN TERCIO del exceso de entrantes de Bioquímica en 2018-2019.
#   EL DESBORDE NO LO EXPLICA en cualquier otro caso.
#   Exceso de entrantes = suma sobre 2018 y 2019 de N_t x (1 - exp(-gap_t)), con gap_t la brecha
#   SDID de Bioquímica del script 49 (log real menos log sintético).
#   Se usa un tercio y no la mitad porque no todo el que entra con la intención de cambiarse lo
#   logra: los cambios observados subestiman la entrada estratégica.
#   Lectura simétrica: si el desborde no lo explica, la lectura del decreto sale MÁS fuerte y se
#   reporta así. El veredicto del script 49 (NO CONCLUYENTE) no se reetiqueta en ningún caso.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO: tasas cohorte por cohorte; cambio solo en
# t+1; cambio dentro de la misma institución; y, del lado de QF, cuántos matriculados en QF en el
# año s estaban en Bioquímica en s-1 (cualquier año de ingreso).
#
# DECLARACIÓN DE HONESTIDAD: la hipótesis es posterior al resultado del script 49. Se conocían los
# niveles de matrícula de Bioquímica 2007-2019. Las tasas de cambio no se miraron antes de
# commitear; el script se verificó con la lectura de datos (solo conteos de entrantes, ya
# conocidos) y con cambios asignados al azar.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr)})

ANIOS <- 2014:2021
GLOSAS_BQ <- c("BIOQUIMICA", "BIOQUIMICA Y LICENCIATURA EN BIOQUIMICA",
               "BIOQUIMICA, LICENCIATURA EN BIOQUIMICA", "LICENCIATURA EN BIOQUIMICA")
es_qf <- function(g) g == "QUIMICA Y FARMACIA" | startsWith(g, "QUIMICA Y FARMACIA, LICENCIATURA") |
  startsWith(g, "QUIMICA Y FARMACIA LICENCIATURA")
PROF <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

# ---- 1. Lectura: solo registros de Bioquímica y QF, con mrun -----------------------
cols <- c("cat_periodo", "mrun", "nivel_global", "nivel_carrera_1", "anio_ing_carr_ori", "nomb_carrera", "nomb_inst")
arch <- list.files("data/raw/mineduc", pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)
arch <- arch[as.integer(str_match(basename(arch), "Superior_(20[0-9]{2})_")[, 2]) %in% ANIOS]
stopifnot(length(arch) == length(ANIOS))
leer <- function(p) {
  hdr <- gsub('^﻿|"', "", strsplit(readLines(p, n = 1, encoding = "latin1"), ";")[[1]])
  d <- read.csv2(p, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "Latin1")
  names(d) <- hdr[hdr %in% cols]
  d |> filter(nivel_global == "Pregrado", nomb_carrera %in% GLOSAS_BQ | es_qf(nomb_carrera)) |>
    transmute(anio = as.integer(cat_periodo), mrun, nomb_inst, nivel_carrera_1,
              ing = as.integer(anio_ing_carr_ori), carrera = ifelse(es_qf(nomb_carrera), "QF", "BQ"))
}
reg <- bind_rows(lapply(arch, leer)) |> filter(mrun != "", !is.na(mrun))

entrantes <- reg |> filter(carrera == "BQ", nivel_carrera_1 %in% PROF, ing == anio, anio <= 2019) |>
  distinct(cohorte = anio, mrun, inst_bq = nomb_inst)
qf <- reg |> filter(carrera == "QF") |> distinct(anio, mrun, inst_qf = nomb_inst)
cat("Entrantes a Bioquímica por cohorte:\n"); print(table(entrantes$cohorte))

# ---- 2. Cambios a QF -----------------------------------------------------------------
cambios <- function(ent, qfreg, ventana = 1:2) {
  en_qf_t <- ent |> semi_join(qfreg, by = c("cohorte" = "anio", "mrun")) |> distinct(cohorte, mrun)
  pos <- ent |> anti_join(en_qf_t, by = c("cohorte", "mrun")) |>
    inner_join(qfreg, by = "mrun", relationship = "many-to-many") |>
    filter((anio - cohorte) %in% ventana)
  ent |> distinct(cohorte, mrun, inst_bq) |>
    left_join(pos |> group_by(cohorte, mrun) |>
                summarise(cambia = TRUE, misma_inst = any(inst_qf == inst_bq), .groups = "drop"),
              by = c("cohorte", "mrun")) |>
    mutate(cambia = coalesce(cambia, FALSE), misma_inst = coalesce(misma_inst, FALSE))
}

evaluar <- function(tab, exceso, verbose = TRUE, etiqueta = "") {
  por_coh <- tab |> group_by(cohorte) |>
    summarise(entrantes = n_distinct(mrun), cambian = sum(cambia), misma_inst = sum(misma_inst), .groups = "drop") |>
    mutate(tasa = cambian / entrantes)
  pre  <- por_coh |> filter(cohorte %in% 2014:2017); post <- por_coh |> filter(cohorte %in% 2018:2019)
  t_pre <- sum(pre$cambian) / sum(pre$entrantes); t_post <- sum(post$cambian) / sum(post$entrantes)
  adicionales <- (t_post - t_pre) * sum(post$entrantes)
  c1 <- t_post > t_pre; c2 <- adicionales >= exceso / 3
  veredicto <- if (c1 && c2) "EL DESBORDE EXPLICA UNA PARTE RELEVANTE DEL SALTO DE BIOQUÍMICA" else "EL DESBORDE NO LO EXPLICA"
  if (verbose) {
    cat(sprintf("\n=== %s ===\n", etiqueta))
    print(as.data.frame(por_coh |> mutate(tasa = round(100 * tasa, 1))), row.names = FALSE)
    cat(sprintf("  Tasa de cambio a QF: cohortes 2014-2017 %.1f%% | cohortes 2018-2019 %.1f%%\n", 100 * t_pre, 100 * t_post))
    cat(sprintf("  (1) la tasa sube: %s\n", ifelse(c1, "SE CUMPLE", "NO SE CUMPLE")))
    cat(sprintf("  (2) cambios adicionales %.1f contra un tercio del exceso de entrantes (%.1f / 3 = %.1f): %s\n",
                adicionales, exceso, exceso / 3, ifelse(c2, "SE CUMPLE", "NO SE CUMPLE")))
    cat(sprintf("  --> %s\n", veredicto))
  }
  invisible(list(por_cohorte = por_coh, tasa_pre = t_pre, tasa_post = t_post, adicionales = adicionales,
                 exceso = exceso, c1 = c1, c2 = c2, veredicto = veredicto))
}

# ---- 3. Exceso de entrantes de Bioquímica en 2018-2019 (brecha SDID del script 49) -----
r49 <- readRDS("data/processed/placebo_bioquimica_decreto17.rds")
gap <- r49$principal$bq$gap
N <- r49$serie_bq |> filter(anio %in% 2018:2019)
exceso <- sum(N$n_matricula_nueva * (1 - exp(-gap[as.character(N$anio)])))
cat(sprintf("\nExceso de entrantes de Bioquímica 2018-2019 según el SDID del script 49: %.1f\n", exceso))

# ---- 4. Especificación principal y chequeos -------------------------------------------
tab <- cambios(entrantes, qf)
princ <- evaluar(tab, exceso, etiqueta = "PRINCIPAL: cambio a QF en t+1 o t+2, cualquier institución")
ch_1  <- evaluar(cambios(entrantes, qf, ventana = 1), exceso, etiqueta = "CHEQUEO: cambio solo en t+1")
ch_mi <- evaluar(tab |> mutate(cambia = misma_inst), exceso, etiqueta = "CHEQUEO: solo cambios dentro de la misma institución")

cat("\n=== CHEQUEO: matriculados en QF en el año s que estaban en Bioquímica en s-1 ===\n")
bq_any <- reg |> filter(carrera == "BQ") |> distinct(anio, mrun)
desde_bq <- qf |> distinct(anio, mrun) |> filter(anio >= 2015) |>
  inner_join(bq_any |> mutate(anio = anio + 1), by = c("anio", "mrun")) |>
  anti_join(qf |> distinct(anio, mrun) |> mutate(anio = anio + 1), by = c("anio", "mrun")) |>
  count(anio, name = "llegan_desde_bq")
print(as.data.frame(desde_bq), row.names = FALSE)

cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", princ$veredicto))

saveRDS(list(principal = princ, solo_t1 = ch_1, misma_inst = ch_mi, llegan_desde_bq = desde_bq, exceso = exceso),
        "data/processed/desborde_bioquimica_a_qf.rds")
cat("\n[guardado] data/processed/desborde_bioquimica_a_qf.rds\n")
