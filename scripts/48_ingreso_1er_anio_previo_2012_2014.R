# ==============================================================================
# 48_ingreso_1er_anio_previo_2012_2014.R
# El eslabón de PRECIO con un punto previo cercano a la reforma: ingreso al 1er año
# de titulación en 2012-2014, para las 17 carreras del pool, contra el mismo
# indicador antes (Futuro Laboral, ~2006-2007) y después (2014-2019).
#
# QUÉ SE MIDE: razón entre el ingreso de cada carrera y la MEDIANA de las demás del
# pool (leave-self-out), dentro de cada edición. La razón no depende del deflactor ni
# del ciclo, así que ediciones con distinta base monetaria son comparables.
#
# TRES MOMENTOS (años en que se percibe el ingreso):
#   - ANTES LEJANO ~2006-2007 (punto medio 2006,5). Futuro Laboral, versión en pesos de
#     2009 (fichas con carrID <= 130): 1er año = cohortes 2005-2006. Rescatado de la
#     Wayback Machine (hallazgo 1p). Composición distinta: Kinesiología y Terapia
#     Ocupacional vienen fusionadas y no está Tecnología Médica, así que QF se compara
#     contra 14 grupos.
#   - JUSTO ANTES 2012-2014 (punto medio 2013). Estadísticas por Carrera, edición
#     2015-2016: 1er año = cohortes 2011-2013. Las 17 carreras, de dos fuentes que son la
#     misma base (quinto barrido): informes SIES N°5 y N°7 de 2016 (12 carreras) y fichas
#     del sitio viejo de mifuturo en la Wayback (las otras 5). Incluye 2014.
#   - DESPUÉS, sin pandemia: ediciones 2017-2018 (ingresos 2014-2016), 2019-2020
#     (2016-2018) y 2020-2021 (2017-2019); puntos medios 2015, 2017 y 2018. Las ediciones
#     2021-2022 a 2025-2026 (ventanas con 2020 en adelante) se reportan aparte.
#
# MAPEO DE AÑOS (verificado en las metodologías oficiales de cada edición, guardadas en
# data/raw/mifuturo_estadisticas_carrera/): el ingreso al 1er año de las cohortes c-1,
# c, c+1 se percibe en c, c+1, c+2. Ediciones 2018-2019: 2015-2017; 2019-2020:
# 2016-2018; 2020-2021: 2017-2019; 2021-2022: 2018-2020; 2022-2023: 2019-2021;
# 2023-2024: 2020-2022; 2025-2026: 2022-2024. La 2017-2018 no tiene metodología
# archivada: su ventana 2014-2016 se infiere de sus vecinas (la 2016-2017 mide
# 2013-2015, según sus fichas, y la 2018-2019 mide 2015-2017).
# Cambio de definición a declarar: desde el proceso 2017 el año de titulación va de marzo
# a febrero (metodología 2018-2019); la edición 2015-2016 usa el año calendario. Afecta a
# todas las carreras de una misma edición por igual.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego):
#   (a) La razón de QF en el DESPUÉS (promedio de las tres ediciones sin pandemia)
#       supera a la del JUSTO ANTES y a la del ANTES LEJANO.
#   (b) El cambio de QF entre el JUSTO ANTES y el DESPUÉS (log de la razón) queda en el
#       TERCIO ALTO de las 17 carreras: rango <= ceiling(17/3) = 6.
#   (c) Si QF ya venía subiendo (razón del JUSTO ANTES mayor que la del ANTES LEJANO),
#       su ritmo anual de subida posterior tiene que superar al previo. Ritmo previo =
#       cambio log entre 2006,5 y 2013; ritmo posterior = cambio log entre 2013 y el
#       punto medio del después (2016,67). Si QF venía plana o bajando, (c) se cumple.
#   VEREDICTO:
#     - NO SE SOSTIENE si el cambio de QF entre el JUSTO ANTES y el DESPUÉS es <= 0.
#     - SE SOSTIENE si se cumplen (a), (b) y (c).
#     - NO CONCLUYENTE en cualquier otro caso. No existe "parcialmente confirmado".
#
# DECISIONES FIJADAS CON EL CRITERIO:
#   1. El DESPUÉS llega hasta 2019: la pandemia movió los salarios de QF por otra vía
#      (farmacias como servicio esencial) y es la ventana del ATT de matrícula.
#   2. Se acepta que el JUSTO ANTES incluya 2014. Si la ley subió sueldos ya en 2014, el
#      punto previo queda inflado y la mejora es más difícil de encontrar: el sesgo juega
#      en contra de la hipótesis.
#   3. La edición 2016-2017 (ingresos 2013-2015) solo tiene 12 carreras del pool: no entra
#      al veredicto, se reporta como chequeo.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO: (i) promedio en vez de mediana;
# (ii) sacar una carrera a la vez del pool (solo condición b); (iii) ingreso al 5° año
# en vez del 1er año; (iv) DESPUÉS con las ventanas de pandemia; (v) trayectoria de QF
# en las ediciones 2015-2016, 2016-2017 y 2017-2018 con las 12 carreras comunes.
# Consistencia (se exige, detiene el script si falla): Medicina idéntica en informe y
# ficha 2015-2016; valores idénticos entre capturas de una misma ficha y edición.
#
# DECLARACIÓN DE HONESTIDAD: ya se conocía la posición de QF en el ANTES LEJANO (~1,27)
# y en el DESPUÉS (1,41 a 1,57 en las ediciones 2017-2018 a 2020-2021), por un cálculo
# suelto del hallazgo 1p con otra composición del pool; por eso la parte de (a) contra
# el ANTES LEJANO se esperaba cumplida. Los montos en pesos de 2012-2014 se vieron al
# transcribir los informes, pero no se calculó mediana, razón ni ranking de esa edición
# antes de commitear este script. Todo se recalcula acá con una sola definición.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

QF <- "Química y Farmacia"
POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología",
          "Medicina Veterinaria")
MID_LEJANO_1 <- 2006.5   # 1er año, cohortes 2005-2006
MID_LEJANO_5 <- 2005.5   # 5° año, cohortes 2000-2001
MID_PREVIO   <- 2013
ENT <- c("&aacute;" = "á", "&eacute;" = "é", "&iacute;" = "í", "&oacute;" = "ó", "&uacute;" = "ú",
         "&ntilde;" = "ñ", "&Aacute;" = "Á", "&Eacute;" = "É", "&Iacute;" = "Í", "&Oacute;" = "Ó",
         "&Uacute;" = "Ú")
decode <- function(x) { for (k in names(ENT)) x <- gsub(k, ENT[[k]], x, fixed = TRUE); x }
leer_txt <- function(f) paste(readLines(f, warn = FALSE, encoding = "latin1"), collapse = "\n")

# ---- 1. ANTES LEJANO: Futuro Laboral, versión en pesos de 2009 ----------------
FL_MAP <- c("Química y Farmacia" = "Química y Farmacia", "Medicina" = "Medicina",
            "Odontología" = "Odontología", "Enfermería" = "Enfermería",
            "Kinesiología y Terapia Ocupacional" = "Kinesiología + Terapia Ocupacional",
            "Fonoaudiología" = "Fonoaudiología", "Nutrición y Dietética" = "Nutrición y Dietética",
            "Obstetricia y Puericultura" = "Obstetricia y Puericultura",
            "Ingeniería Comercial" = "Ingeniería Comercial",
            "Ingeniería Civil Industrial y menciones" = "Ingeniería Civil Industrial",
            "Ingeniería en Construcción" = "Ingeniería en Construcción",
            "Contador y Auditor (Profesional Universitaria)" = "Contador Auditor",
            "Arquitectura" = "Arquitectura", "Psicología" = "Psicología",
            "Medicina Veterinaria" = "Medicina Veterinaria")
fl <- lapply(list.files("data/raw/futurolaboral_wayback/fichas", "^g1_[0-9]+[.]html$", full.names = TRUE), function(f) {
  id <- as.integer(str_match(basename(f), "g1_([0-9]+)")[, 2])
  if (id > 130) return(NULL)
  t <- leer_txt(f)
  tt <- str_match(t, "chtt=([^'>]+)")[, 2]
  if (is.na(tt)) return(NULL)
  nombre <- decode(gsub("[+]", " ", sub(".*[+]de[|]", "", tt)))
  v <- as.numeric(str_split(str_match(t, "chd=t:([0-9,]+)")[, 2], ",")[[1]])
  tibble(id = id, nombre = nombre, ing1 = v[1], ing5 = v[2], n_val = length(v),
         nota_ok = str_detect(t, "cohortes de titulados 2005 y 2006") & str_detect(t, "pesos del a"))
}) |> bind_rows()
fl <- fl |> filter(nombre %in% names(FL_MAP)) |> mutate(carrera = unname(FL_MAP[nombre]))
stopifnot(nrow(fl) == length(FL_MAP), all(fl$n_val == 2), all(fl$nota_ok), !anyDuplicated(fl$carrera))
lejano <- fl |> transmute(edicion = "Futuro Laboral 2009", momento = "antes lejano",
                          mid1 = MID_LEJANO_1, mid5 = MID_LEJANO_5, carrera, ing1, ing5)

# ---- 2. Referencia para identificar fichas: trayectorias 2000-2001 (ed. 2017-2018) ----
leer_xlsx <- function(archivo) {
  x <- suppressMessages(read_excel(file.path("data/raw/mifuturo_estadisticas_carrera", archivo),
                                   sheet = 1, col_names = FALSE, col_types = "text"))
  nn <- apply(x, 1, function(r) sum(!is.na(r) & r != ""))
  h  <- which(nn >= 5)[1]
  g  <- as.character(unlist(x[h, ]))
  for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]
  s  <- str_squish(str_replace_na(as.character(unlist(x[h + 1, ])), ""))
  list(d = x[(h + 2):nrow(x), ], g = str_replace_na(g, ""), s = s,
       cg = which(str_detect(s, "Carrera gen"))[1], ti = which(str_detect(s, "Tipo de institu"))[1])
}
ref <- leer_xlsx("estadisticas_carrera_2017_2018.xlsx")
ev  <- which(str_detect(ref$g, "Evoluci.n de ingresos"))
stopifnot(length(ev) == 10)
trayect <- lapply(seq_len(nrow(ref$d)), function(i) {
  v <- suppressWarnings(as.numeric(unlist(ref$d[i, ev])))
  if (all(!is.na(v)) && all(v > 0))
    tibble(carrera = str_squish(str_remove_all(as.character(ref$d[[ref$cg]][i]), "[*]")),
           tipo = as.character(ref$d[[ref$ti]][i]), v = list(v))
}) |> bind_rows()

# ---- 3. Fichas del sitio viejo de mifuturo (ediciones 2015-2016 y 2016-2017) ----
nums <- function(t, fn) {
  m <- str_match(t, paste0(fn, "[(]([0-9., ]+)[)]"))[, 2]
  if (is.na(m)) NULL else as.numeric(str_split(m, ",[ ]*")[[1]])
}
fichas <- lapply(list.files("data/raw/mifuturo_fichas_wayback", "^ficha_.*[.]html$", full.names = TRUE), function(f) {
  t  <- leer_txt(f)
  g1 <- nums(t, "grafica1"); g4 <- nums(t, "grafica4")
  cm <- str_match_all(t, "cohortes de titulados (20[0-9][0-9])")[[1]]
  tibble(archivo = basename(f), coh_max = if (nrow(cm)) max(as.integer(cm[, 2])) else NA_integer_,
         ing5 = g1[1], ing1 = g1[5], g4 = list(g4))
}) |> bind_rows() |>
  mutate(edicion = case_when(coh_max == 2011 ~ "2015-2016", coh_max == 2012 ~ "2016-2017", TRUE ~ NA_character_))
# coh_max: la regex toma el primer año de cada grupo de cohortes citado en las notas; el máximo
# corresponde al grupo del 1er año ("2011, 2012 y 2013" -> 2011; "2012, 2013 y 2014" -> 2012)
identificar <- function(g4) {
  if (length(g4) != 10 || anyNA(g4) || any(g4 <= 0)) return(tibble(carrera = NA, tipo = NA, cv = NA, cv2 = NA, factor = NA))
  cvs <- sapply(trayect$v, function(v) { r <- v / g4; sd(r) / mean(r) })
  o <- order(cvs)
  tibble(carrera = trayect$carrera[o[1]], tipo = trayect$tipo[o[1]], cv = cvs[o[1]], cv2 = cvs[o[2]],
         factor = mean(trayect$v[[o[1]]] / g4))
}
fichas <- bind_cols(fichas, bind_rows(lapply(fichas$g4, identificar))) |>
  mutate(identificada = !is.na(cv) & cv < 1e-4 & cv2 > 1e-3)
fid <- fichas |> filter(identificada, !is.na(edicion))
stopifnot(setequal(unique(fid$edicion), c("2015-2016", "2016-2017")))
chk_fact <- fid |> group_by(edicion) |> summarise(rango_factor = max(factor) - min(factor), .groups = "drop")
chk_dup  <- fid |> group_by(edicion, carrera, tipo) |> summarise(k = n_distinct(ing1, ing5), .groups = "drop")
stopifnot(all(chk_fact$rango_factor < 0.005), all(chk_dup$k == 1))
fpool <- fid |> filter(str_detect(tipo, "Universidad"), carrera %in% POOL) |>
  distinct(edicion, carrera, .keep_all = TRUE) |> select(edicion, carrera, ing1, ing5)

# ---- 4. JUSTO ANTES (2015-2016) y chequeo 2016-2017 ------------------------------
inf <- read.csv2("data/raw/sies_reportes/reportes_sies_2016_ingresos_universidades.csv", encoding = "UTF-8")
stopifnot(all(round(100 * (inf$ingreso_5to_anio / inf$ingreso_1er_anio - 1), 1) == inf$variacion_impresa_pct))
med_f <- fpool |> filter(edicion == "2015-2016", carrera == "Medicina")
med_i <- inf |> filter(carrera == "Medicina")
stopifnot(nrow(med_f) == 1, med_f$ing1 == med_i$ingreso_1er_anio, med_f$ing5 == med_i$ingreso_5to_anio)
previo <- bind_rows(
  inf |> transmute(carrera, ing1 = ingreso_1er_anio, ing5 = ingreso_5to_anio),
  fpool |> filter(edicion == "2015-2016", !carrera %in% inf$carrera) |> select(carrera, ing1, ing5)) |>
  mutate(edicion = "2015-2016", momento = "justo antes", mid1 = MID_PREVIO, mid5 = MID_PREVIO)
stopifnot(setequal(previo$carrera, POOL), !anyNA(previo$ing1), !anyNA(previo$ing5))
chequeo_1617 <- fpool |> filter(edicion == "2016-2017") |>
  mutate(momento = "chequeo 2016-2017", mid1 = 2014, mid5 = 2014)

# ---- 5. DESPUÉS: ediciones oficiales en xlsx ----------------------------------
VENT <- tribble(~archivo, ~edicion, ~mid, ~pandemia,
  "estadisticas_carrera_2017_2018.xlsx", "2017-2018", 2015, FALSE,
  "estadisticas_carrera_2019_2020.xlsx", "2019-2020", 2017, FALSE,
  "estadisticas_carrera_2020_2021.xlsx", "2020-2021", 2018, FALSE,
  "estadisticas_carrera_2021_2022.xlsx", "2021-2022", 2019, TRUE,
  "estadisticas_carrera_2022_2023.xlsx", "2022-2023", 2020, TRUE,
  "estadisticas_carrera_2023_2024.xlsx", "2023-2024", 2021, TRUE,
  "estadisticas_carrera_2025_2026.xlsx", "2025-2026", 2023, TRUE)
despues <- lapply(seq_len(nrow(VENT)), function(k) {
  z  <- leer_xlsx(VENT$archivo[k])
  ig <- str_detect(z$g, "Ingreso promedio bruto mensual")
  c1 <- which(ig & str_detect(z$s, "^1er"))[1]; c5 <- which(ig & str_detect(z$s, "^5"))[1]
  stopifnot(!is.na(c1), !is.na(c5))
  tibble(carrera = str_squish(str_remove_all(as.character(z$d[[z$cg]]), "[*]")),
         tipo = as.character(z$d[[z$ti]]),
         ing1 = suppressWarnings(as.numeric(z$d[[c1]])), ing5 = suppressWarnings(as.numeric(z$d[[c5]]))) |>
    filter(carrera %in% POOL, str_detect(str_replace_na(tipo, ""), "Universidad")) |>
    select(-tipo) |>
    mutate(edicion = VENT$edicion[k], momento = ifelse(VENT$pandemia[k], "después con pandemia", "después"),
           mid1 = VENT$mid[k], mid5 = VENT$mid[k])
}) |> bind_rows()
stopifnot(all(table(despues$edicion) == length(POOL)), !anyNA(despues$ing1), !anyNA(despues$ing5))

obs <- bind_rows(lejano, previo, chequeo_1617, despues)

cat("=== Cobertura por edición (carreras con dato) ===\n")
print(as.data.frame(obs |> group_by(momento, edicion) |>
  summarise(carreras = n(), sin_1er = sum(is.na(ing1)), sin_5to = sum(is.na(ing5)), .groups = "drop")))

# ---- 6. Razones contra la mediana (o el promedio) de las demás ---------------
razones <- function(o, var, estad = median, pool = NULL) {
  if (!is.null(pool)) o <- o |> filter(carrera %in% pool | edicion == "Futuro Laboral 2009")
  o |> group_by(edicion) |>
    mutate(r = { x <- .data[[var]]; sapply(seq_along(x), function(i) x[i] / estad(x[-i], na.rm = TRUE)) }) |>
    ungroup()
}

evaluar <- function(o, var = "ing1", estad = median, con_pandemia = FALSE, pool = NULL, verbose = TRUE) {
  midv <- if (var == "ing1") "mid1" else "mid5"
  rr <- razones(o, var, estad, pool)
  post_mom <- if (con_pandemia) c("después", "después con pandemia") else "después"
  q <- rr |> filter(carrera == QF)
  r_lej  <- q$r[q$momento == "antes lejano"]
  r_pre  <- q$r[q$momento == "justo antes"]
  qpost  <- q |> filter(momento %in% post_mom)
  r_post <- mean(qpost$r)
  mid_post <- mean(qpost[[midv]]); mid_lej <- q[[midv]][q$momento == "antes lejano"]
  cambio <- rr |> filter(momento %in% c("justo antes", post_mom)) |>
    mutate(b = ifelse(momento == "justo antes", "pre", "post")) |>
    group_by(carrera, b) |> summarise(m = mean(r), .groups = "drop") |>
    pivot_wider(names_from = b, values_from = m) |>
    mutate(cambio_log = log(post / pre)) |> arrange(desc(cambio_log))
  n <- nrow(cambio); rk <- which(cambio$carrera == QF); c_qf <- cambio$cambio_log[rk]
  cond_a <- r_post > r_pre && r_post > r_lej
  cond_b <- rk <= ceiling(n / 3)
  sube_antes <- r_pre > r_lej
  ritmo_pre  <- log(r_pre / r_lej) / (MID_PREVIO - mid_lej)
  ritmo_post <- log(r_post / r_pre) / (mid_post - MID_PREVIO)
  cond_c <- if (sube_antes) ritmo_post > ritmo_pre else TRUE
  veredicto <- if (c_qf <= 0) "NO SE SOSTIENE" else if (cond_a && cond_b && cond_c) "SE SOSTIENE" else "NO CONCLUYENTE"
  if (verbose) {
    cat(sprintf("  Razón de QF: antes lejano %.3f | justo antes %.3f | después %.3f (promedio de %d ediciones)\n",
                r_lej, r_pre, r_post, nrow(qpost)))
    cat(sprintf("  (a) después supera a ambos previos: %s\n", ifelse(cond_a, "SE CUMPLE", "NO SE CUMPLE")))
    cat(sprintf("  (b) cambio de QF %+.3f, rango %d de %d (tercio alto = rango <= %d): %s\n",
                c_qf, rk, n, ceiling(n / 3), ifelse(cond_b, "SE CUMPLE", "NO SE CUMPLE")))
    cat(sprintf("  (c) ¿venía subiendo? %s. Ritmo previo %+.4f/año, posterior %+.4f/año: %s\n",
                ifelse(sube_antes, "sí", "no"), ritmo_pre, ritmo_post, ifelse(cond_c, "SE CUMPLE", "NO SE CUMPLE")))
    cat(sprintf("  --> %s\n", veredicto))
  }
  invisible(list(razones = rr, cambio = cambio, r_lej = r_lej, r_pre = r_pre, r_post = r_post,
                 cambio_qf = c_qf, rango = rk, n = n, a = cond_a, b = cond_b, c = cond_c,
                 sube_antes = sube_antes, ritmo_pre = ritmo_pre, ritmo_post = ritmo_post,
                 veredicto = veredicto))
}

# ---- 7. Especificación principal y veredicto ----------------------------------
cat("\n=== ESPECIFICACIÓN PRINCIPAL: ingreso al 1er año, mediana, después sin pandemia ===\n")
princ <- evaluar(obs)
cat("\n  Cambio entre el justo antes y el después, por carrera (log de la razón):\n")
print(as.data.frame(princ$cambio |> mutate(across(where(is.numeric), ~ round(.x, 3)))))

# ---- 8. Chequeos (no cambian el veredicto) ------------------------------------
cat("\n=== CHEQUEO (i): promedio en vez de mediana ===\n");      ch_i   <- evaluar(obs, estad = mean)
cat("\n=== CHEQUEO (iii): ingreso al 5° año ===\n");             ch_iii <- evaluar(obs, var = "ing5")
cat("\n=== CHEQUEO (iv): después con ventanas de pandemia ===\n"); ch_iv  <- evaluar(obs, con_pandemia = TRUE)

cat("\n=== CHEQUEO (ii): sacar una carrera a la vez del pool (condición b) ===\n")
loo <- lapply(setdiff(POOL, QF), function(k) {
  e <- evaluar(obs |> filter(carrera != k), pool = setdiff(POOL, k), verbose = FALSE)
  tibble(sin = k, cambio_qf = e$cambio_qf, rango = e$rango, n = e$n, b = e$b)
}) |> bind_rows()
print(as.data.frame(loo |> mutate(cambio_qf = round(cambio_qf, 3))))
cat(sprintf("  cambio de QF entre %+.3f y %+.3f; rango entre %d y %d; (b) se cumple en %d de %d\n",
            min(loo$cambio_qf), max(loo$cambio_qf), min(loo$rango), max(loo$rango), sum(loo$b), nrow(loo)))

cat("\n=== CHEQUEO (v): trayectoria de QF con las carreras de la edición 2016-2017 ===\n")
comunes <- chequeo_1617$carrera
tray <- obs |> filter(edicion %in% c("2015-2016", "2016-2017", "2017-2018"), carrera %in% comunes) |>
  razones("ing1") |> filter(carrera == QF) |> select(edicion, ingresos = mid1, r)
tray$ingresos <- c("2015-2016" = "2012-2014", "2016-2017" = "2013-2015", "2017-2018" = "2014-2016")[tray$edicion]
cat(sprintf("  %d carreras comunes\n", length(comunes)))
print(as.data.frame(tray |> mutate(r = round(r, 3))))

# ---- 9. Resumen ----------------------------------------------------------------
resumen <- tibble(especificacion = c("principal", "(i) promedio", "(iii) 5° año", "(iv) con pandemia"),
                  a = c(princ$a, ch_i$a, ch_iii$a, ch_iv$a), b = c(princ$b, ch_i$b, ch_iii$b, ch_iv$b),
                  c = c(princ$c, ch_i$c, ch_iii$c, ch_iv$c),
                  cambio_qf = round(c(princ$cambio_qf, ch_i$cambio_qf, ch_iii$cambio_qf, ch_iv$cambio_qf), 3),
                  rango = c(princ$rango, ch_i$rango, ch_iii$rango, ch_iv$rango),
                  veredicto = c(princ$veredicto, ch_i$veredicto, ch_iii$veredicto, ch_iv$veredicto))
cat("\n=== RESUMEN ===\n"); print(as.data.frame(resumen))
cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", princ$veredicto))

# ---- 10. Figura ----------------------------------------------------------------
fig <- princ$razones |> filter(momento != "chequeo 2016-2017")
p <- ggplot(fig, aes(mid1, r, group = carrera)) +
  annotate("rect", xmin = 2018.5, xmax = 2023.5, ymin = -Inf, ymax = Inf, fill = "grey92") +
  geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2014, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, carrera != QF, momento != "antes lejano"), colour = "grey75", linewidth = 0.4) +
  geom_point(data = ~ filter(.x, carrera != QF), colour = "grey75", size = 0.7) +
  geom_line(data = ~ filter(.x, carrera == QF), colour = "#B22222", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, carrera == QF), colour = "#B22222", size = 1.8) +
  scale_x_continuous(breaks = c(2006.5, 2013, 2015, 2017, 2018, 2019, 2020, 2021, 2023),
                     labels = c("2006-07", "2012-14", "2014-16", "2016-18", "2017-19", "2018-20",
                                "2019-21", "2020-22", "2022-24")) +
  labs(x = "Años en que se percibe el ingreso (1er año de titulación); en gris, ventanas con pandemia",
       y = "Ingreso / mediana de las demás carreras") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/ingreso_1er_anio_qf_previo_2012_2014.png", p, width = 7.5, height = 4, dpi = 300)

saveRDS(list(obs = obs, principal = princ, chequeo_promedio = ch_i, chequeo_5to = ch_iii,
             chequeo_pandemia = ch_iv, chequeo_loo = loo, chequeo_1617 = tray, resumen = resumen),
        "data/processed/ingreso_1er_anio_previo_2012_2014.rds")
cat("\n[guardado] data/processed/ingreso_1er_anio_previo_2012_2014.rds\n")
cat("[guardado] output/figuras/ingreso_1er_anio_qf_previo_2012_2014.png\n")
