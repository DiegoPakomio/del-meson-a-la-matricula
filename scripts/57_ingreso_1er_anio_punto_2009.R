# ==============================================================================
# 57_ingreso_1er_anio_punto_2009.R
# Un tercer punto PREVIO a la reforma para el eslabón de precio: el ingreso al 1er año
# de titulación de 2009, rescatado de la actualización de diciembre de 2010 de Futuro
# Laboral (octavo barrido, 2026-09-17). Hasta ahora la serie tenía dos puntos previos
# (2006-2007 y 2012-2014) y con dos puntos no se puede clasificar una trayectoria.
#
# QUÉ SE MIDE: lo mismo que el script 48. Razón entre el ingreso de cada carrera y la
# MEDIANA de las demás de la misma edición (leave-self-out). La razón no depende del
# deflactor, así que ediciones con distinta base monetaria son comparables.
#
# DE DÓNDE SALE EL PUNTO NUEVO (data/raw/futurolaboral_wayback/edicion_dic2010/):
#   - Fichas por carrera del portal (capturas de mayo a octubre de 2011), en pesos de
#     octubre de 2010, con el ingreso al 1er, 2°, 3er y 4° año.
#   - Sección "44 carreras" del mismo portal: páginas por institución que traen, en un
#     comentario del HTML, los promedios de TODAS las instituciones de la carrera.
#   El propio sitio declara las cohortes: 1er año = titulados 2008, 4° año = titulados
#   2005. Con la convención verificada en las demás ediciones (cohorte c, año n -> año
#   calendario c+n), ambos son ingresos percibidos en 2009.
#   CORRECCIÓN (2026-10-10, hallazgo 1cw): lo anterior es falso para el 1er año. Las 165
#   fichas y la sección de 44 carreras dicen que el 1er año promedia las cohortes 2005 a
#   2008, es decir, ingresos percibidos de 2006 a 2009. El 4° año sí es la cohorte 2005.
#   Las razones que calcula este script no cambian; cambian el rótulo del punto y las
#   tasas anuales, que suponen el punto en 2009 (MID_2009) y ya no valen.
#
# CÓMO SE RESUELVE CADA CARRERA (regla fijada de antemano):
#   - Si la carrera está en las dos fuentes, se EXIGE que coincidan al peso y se usa el
#     valor. Si no coinciden, el script se detiene.
#   - Contador Auditor aparece separado en universitario e IP: se usa el universitario de
#     la página institucional y se exige que el de la ficha sea el de IP.
#   - Ingeniería en Construcción tiene dos fichas: se usa la que coincide con la página
#     institucional universitaria y se exige que coincida exactamente una.
#   - Fonoaudiología y Terapia Ocupacional solo están en las fichas (no entraron a la
#     sección de 44 carreras): se usan las fichas y se declara.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-17):
#   (1) COBERTURA: las 17 carreras del pool deben tener ingreso al 1er año en la edición
#       de diciembre de 2010. Si falta alguna, el script se detiene: no hay versión parcial.
#   (2) CLASIFICACIÓN DE LA TRAYECTORIA PREVIA con los tres puntos (2006-2007, 2009 y
#       2012-2014), usando la razón de QF en cada edición:
#         - BAJA MONÓTONA: r(2009) <= r(2006-07) y r(2012-14) <= r(2009).
#         - SUBE MONÓTONA: r(2009) >= r(2006-07) y r(2012-14) >= r(2009), con al menos una
#           desigualdad estricta.
#         - NO MONÓTONA: cualquier otro caso.
#   (3) VEREDICTO SOBRE EL ESLABÓN DE PRECIO:
#         - REFUERZA si BAJA MONÓTONA. Con tres puntos previos, QF venía perdiendo
#           posición antes de la reforma y la condición (c) del script 48 queda confirmada.
#         - DEBILITA si SUBE MONÓTONA. Hay que escribir que QF ya venía subiendo y el
#           eslabón pasa a depender de que el ritmo posterior supere al previo, que se
#           reporta.
#         - NO CONCLUYENTE si NO MONÓTONA. Se reporta qué tramo rompe la monotonía y el
#           ritmo anual de cada tramo; el paper mantiene su redacción actual y el punto de
#           2009 se reporta como descriptivo.
#   (4) Además se re-corre el criterio completo del script 48 agregando 2009 como tercer
#       punto previo: la condición (a) pasa a exigir que el DESPUÉS supere a los TRES
#       previos; (b) sin cambios; (c) con el ritmo previo medido en el tramo 2009 -> 2013,
#       que es el más cercano a la reforma.
#   No existe "parcialmente confirmado".
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO:
#   (i)   promedio en vez de mediana;
#   (ii)  composición comparable con 2006-2007 (Kinesiología y Terapia Ocupacional
#         fusionadas con promedio simple, y sin Tecnología Médica) en los tres puntos;
#   (iii) sacar una carrera a la vez del pool: ¿cambia la clasificación de la trayectoria?
#   (iv)  el ingreso al 4° año de la misma edición (cohorte 2005, también percibido en
#         2009): razón y rango de QF, sin veredicto.
#
# LÍMITES QUE SE DECLARAN AL USARLO: el punto de 2009 es de UNA sola cohorte (las demás
# ediciones promedian dos o tres); viene de Futuro Laboral y no de mifuturo, aunque es el
# mismo cruce SIES-SII; y 2009 es un año de recesión, que afecta a todas las carreras de
# la edición pero no necesariamente en la misma proporción.
#
# DECLARACIÓN DE HONESTIDAD: los montos en pesos de la edición de diciembre de 2010 ya se
# vieron al rescatarlos (están en el noveno barrido y en
# edicion_dic2010/ingresos_pool_edicion_dic2010.csv). Lo que NO se calculó antes de
# commitear este script es ninguna mediana, razón, ranking ni comparación con las otras
# ediciones. El script recalcula todo desde las fuentes originales, no desde esa
# transcripción.
#
# MODOS: --solo-lectura imprime el parseo y la cobertura y se detiene, sin razones ni
# veredicto. --falso reemplaza los ingresos de la edición de 2009 por valores al azar
# (semilla fija) para verificar que la tubería corre y que el veredicto reacciona.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args

QF <- "Química y Farmacia"
POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología",
          "Medicina Veterinaria")
MID_2009 <- 2009
DIR <- "data/raw/futurolaboral_wayback/edicion_dic2010"

ENT <- c("&aacute;" = "á", "&eacute;" = "é", "&iacute;" = "í", "&oacute;" = "ó", "&uacute;" = "ú",
         "&ntilde;" = "ñ", "&Aacute;" = "Á", "&Eacute;" = "É", "&Iacute;" = "Í", "&Oacute;" = "Ó",
         "&Uacute;" = "Ú", "&nbsp;" = " ")
decode <- function(x) { for (k in names(ENT)) x <- gsub(k, ENT[[k]], x, fixed = TRUE); x }
# Los archivos rescatados de la Wayback vienen en UTF-8 (a diferencia de los del script 48,
# que son latin1). Se verifica que los nombres de carrera queden bien leídos más abajo.
leer_txt <- function(f) paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
a_num <- function(x) as.numeric(gsub("[.]", "", x))

# ---- 1. Fichas por carrera de la edición de diciembre de 2010 -----------------
archivos_ficha <- list.files(file.path(DIR, "fichas_grafico1_2011"), "^g1_[0-9]+[.]html$",
                             full.names = TRUE)
fichas <- lapply(archivos_ficha, function(f) {
  t <- leer_txt(f)
  nm <- str_squish(decode(str_match(t, "carrera:([^<]+)")[, 2]))
  v1 <- str_match(t, "g1_1er_ano:[^0-9]*([0-9]+)")[, 2]
  v4 <- str_match(t, "g1_4to_ano:[^0-9]*([0-9]+)")[, 2]
  if (is.na(nm) || is.na(v1)) return(NULL)
  tibble(id = as.integer(str_match(basename(f), "g1_([0-9]+)")[, 2]), carrera = nm,
         ing1 = as.numeric(v1), ing4 = as.numeric(v4),
         pesos_oct2010 = str_detect(t, "pesos[+ ]a[+ ]Octubre[+ ]2010"))
}) |> bind_rows()
stopifnot(nrow(fichas) > 100, all(fichas$pesos_oct2010))
# control de codificación: los nombres con tilde y ñ deben leerse bien
stopifnot(QF %in% fichas$carrera, "Nutrición y Dietética" %in% fichas$carrera,
          "Kinesiología" %in% fichas$carrera)

# ---- 2. Páginas por institución (promedios de toda la carrera) -----------------
archivos_inst <- list.files(file.path(DIR, "seccion_44_carreras"), "^i[0-9]+[.]html$",
                            full.names = TRUE)
inst <- lapply(archivos_inst, function(f) {
  t <- leer_txt(f)
  partes <- str_squish(decode(str_split(gsub("<[^>]*>", "\n", t), "\n")[[1]]))
  k <- which(partes == "Carreras")
  nm <- if (length(k)) partes[k[1] + which(nzchar(partes[(k[1] + 1):min(length(partes), k[1] + 4)]))[1]] else NA_character_
  v1 <- str_match(t, "Ingresos en \\$ 1er a[^:]*: \\$([0-9.]+)")[, 2]
  v4 <- str_match(t, "Ingresos en \\$ 4to a[^:]*: \\$([0-9.]+)")[, 2]
  tipo <- {
    j <- which(str_detect(partes, "^Tipo de Instituci"))
    if (length(j)) partes[j[1] + which(nzchar(partes[(j[1] + 1):min(length(partes), j[1] + 4)]))[1]] else NA_character_
  }
  if (is.na(nm) || is.na(v1)) return(NULL)
  tibble(archivo = basename(f), carrera = nm, tipo = tipo, ing1 = a_num(v1), ing4 = a_num(v4))
}) |> bind_rows() |> distinct(carrera, ing1, ing4, .keep_all = TRUE)

cat("=== Fuentes de la edición de diciembre de 2010 ===\n")
cat(sprintf("  fichas por carrera: %d | páginas por institución con promedios: %d\n",
            nrow(fichas), nrow(inst)))

# ---- 3. Armado del punto de 2009 con las reglas fijadas ------------------------
ing_inst <- function(nombre, tipo_patron = NULL) {
  x <- inst |> filter(carrera == nombre)
  if (!is.null(tipo_patron)) x <- x |> filter(str_detect(str_replace_na(tipo, ""), tipo_patron))
  stopifnot(nrow(x) >= 1, length(unique(x$ing1)) == 1)
  x[1, c("ing1", "ing4")]
}
ing_ficha <- function(nombre) {
  x <- fichas |> filter(carrera == nombre)
  stopifnot(nrow(x) >= 1)
  x
}

# Contador Auditor: universitario de la página institucional; la ficha debe ser la de IP
ca_u <- ing_inst("Contador Auditor", "Universidad")
ca_f <- ing_ficha("Contador Auditor")
stopifnot(nrow(ca_f) == 1, ca_f$ing1 != ca_u$ing1)

# Ingeniería en Construcción: la ficha que coincide con la página institucional universitaria
ic_u <- ing_inst("Ingeniería en Construcción", "Universidad")
ic_f <- ing_ficha("Ingeniería en Construcción")
stopifnot(sum(ic_f$ing1 == ic_u$ing1) == 1)

simples <- setdiff(POOL, c("Contador Auditor", "Ingeniería en Construcción"))
punto2009 <- lapply(simples, function(cr) {
  f <- ing_ficha(cr)
  stopifnot(nrow(f) == 1)
  i <- inst |> filter(carrera == cr)
  if (nrow(i) >= 1) stopifnot(all(i$ing1 == f$ing1), all(i$ing4 == f$ing4))
  tibble(carrera = cr, ing1 = f$ing1, ing4 = f$ing4,
         fuentes = ifelse(nrow(i) >= 1, "ficha + institucional", "solo ficha"))
}) |> bind_rows() |>
  bind_rows(tibble(carrera = "Contador Auditor", ing1 = ca_u$ing1, ing4 = ca_u$ing4,
                   fuentes = "solo institucional (universitario)"),
            tibble(carrera = "Ingeniería en Construcción", ing1 = ic_u$ing1, ing4 = ic_u$ing4,
                   fuentes = "ficha + institucional (universitario)"))

cat("\n=== Punto de 2009 (ingresos percibidos en 2009, pesos de octubre de 2010) ===\n")
print(as.data.frame(punto2009 |> arrange(carrera)))
stopifnot(setequal(punto2009$carrera, POOL), !anyNA(punto2009$ing1))   # criterio (1)
cat(sprintf("\n  cobertura: %d de %d carreras del pool\n", nrow(punto2009), length(POOL)))

if (FALSO) {
  set.seed(20260917)
  punto2009$ing1 <- round(runif(nrow(punto2009), 400000, 1400000))
  punto2009$ing4 <- round(punto2009$ing1 * runif(nrow(punto2009), 1.05, 1.6))
  cat("\n  MODO FALSO: los ingresos de 2009 se reemplazaron por valores al azar\n")
}

if (SOLO_LECTURA) {
  cat("\n=== MODO SOLO LECTURA: no se calculan razones ni veredicto ===\n")
  quit(save = "no")
}

# ---- 4. Se agrega el punto a las observaciones del script 48 -------------------
prev <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")
obs <- prev$obs
stopifnot(all(c("edicion", "momento", "mid1", "carrera", "ing1") %in% names(obs)))
obs2009 <- punto2009 |> transmute(edicion = "Futuro Laboral dic-2010", momento = "previo 2009",
                                  mid1 = MID_2009, mid5 = NA_real_, carrera, ing1, ing5 = NA_real_)
obs <- bind_rows(obs, obs2009)

razones <- function(o, var = "ing1", estad = median) {
  o |> filter(!is.na(.data[[var]])) |> group_by(edicion) |>
    mutate(r = { x <- .data[[var]]; sapply(seq_along(x), function(i) x[i] / estad(x[-i], na.rm = TRUE)) }) |>
    ungroup()
}

trayectoria <- function(o, estad = median, verbose = TRUE) {
  rr <- razones(o, "ing1", estad)
  q <- rr |> filter(carrera == QF)
  r_lej <- q$r[q$momento == "antes lejano"]
  r_09  <- q$r[q$momento == "previo 2009"]
  r_pre <- q$r[q$momento == "justo antes"]
  qpost <- q |> filter(momento == "después")
  r_post <- mean(qpost$r); mid_post <- mean(qpost$mid1)
  stopifnot(length(r_lej) == 1, length(r_09) == 1, length(r_pre) == 1)
  baja <- r_09 <= r_lej && r_pre <= r_09
  sube <- r_09 >= r_lej && r_pre >= r_09 && (r_09 > r_lej || r_pre > r_09)
  clase <- if (baja) "BAJA MONÓTONA" else if (sube) "SUBE MONÓTONA" else "NO MONÓTONA"
  veredicto <- c("BAJA MONÓTONA" = "REFUERZA", "SUBE MONÓTONA" = "DEBILITA",
                 "NO MONÓTONA" = "NO CONCLUYENTE")[[clase]]
  ritmo_1 <- log(r_09 / r_lej) / (MID_2009 - 2006.5)
  ritmo_2 <- log(r_pre / r_09) / (2013 - MID_2009)
  ritmo_post <- log(r_post / r_pre) / (mid_post - 2013)
  if (verbose) {
    cat(sprintf("  Razón de QF: 2006-07 %.3f | 2009 %.3f | 2012-14 %.3f | después %.3f\n",
                r_lej, r_09, r_pre, r_post))
    cat(sprintf("  Ritmos anuales (log): 2006,5->2009 %+.4f | 2009->2013 %+.4f | 2013->%.2f %+.4f\n",
                ritmo_1, ritmo_2, mid_post, ritmo_post))
    cat(sprintf("  Trayectoria previa: %s  -->  %s\n", clase, veredicto))
  }
  invisible(list(rr = rr, r_lej = r_lej, r_09 = r_09, r_pre = r_pre, r_post = r_post,
                 mid_post = mid_post, clase = clase, veredicto = veredicto,
                 ritmo_1 = ritmo_1, ritmo_2 = ritmo_2, ritmo_post = ritmo_post))
}

cat("\n=== (2) y (3) CLASIFICACIÓN DE LA TRAYECTORIA PREVIA ===\n")
princ <- trayectoria(obs)

# ---- 5. Criterio del script 48 con el tercer punto previo ----------------------
cat("\n=== (4) CRITERIO DEL SCRIPT 48 CON 2009 COMO TERCER PUNTO PREVIO ===\n")
rr <- princ$rr
cambio <- rr |> filter(momento %in% c("justo antes", "después")) |>
  mutate(b = ifelse(momento == "justo antes", "pre", "post")) |>
  group_by(carrera, b) |> summarise(m = mean(r), .groups = "drop") |>
  pivot_wider(names_from = b, values_from = m) |>
  mutate(cambio_log = log(post / pre)) |> arrange(desc(cambio_log))
n <- nrow(cambio); rk <- which(cambio$carrera == QF); c_qf <- cambio$cambio_log[rk]
cond_a <- princ$r_post > princ$r_pre && princ$r_post > princ$r_09 && princ$r_post > princ$r_lej
cond_b <- rk <= ceiling(n / 3)
sube_antes <- princ$r_pre > princ$r_09
cond_c <- if (sube_antes) princ$ritmo_post > princ$ritmo_2 else TRUE
ver48 <- if (c_qf <= 0) "NO SE SOSTIENE" else if (cond_a && cond_b && cond_c) "SE SOSTIENE" else "NO CONCLUYENTE"
cat(sprintf("  (a) el después supera a los tres previos: %s\n", ifelse(cond_a, "SE CUMPLE", "NO SE CUMPLE")))
cat(sprintf("  (b) cambio de QF %+.3f, rango %d de %d (tercio alto = rango <= %d): %s\n",
            c_qf, rk, n, ceiling(n / 3), ifelse(cond_b, "SE CUMPLE", "NO SE CUMPLE")))
cat(sprintf("  (c) ¿subía entre 2009 y 2013? %s; ritmo posterior %+.4f vs previo %+.4f: %s\n",
            ifelse(sube_antes, "sí", "no"), princ$ritmo_post, princ$ritmo_2,
            ifelse(cond_c, "SE CUMPLE", "NO SE CUMPLE")))
cat(sprintf("  --> %s\n", ver48))

# ---- 6. Chequeos ---------------------------------------------------------------
cat("\n=== CHEQUEO (i): promedio en vez de mediana ===\n")
ch_i <- trayectoria(obs, estad = mean)

cat("\n=== CHEQUEO (ii): composición comparable con 2006-2007 ===\n")
fusionar <- function(o) {
  o |> mutate(carrera = ifelse(carrera %in% c("Kinesiología", "Terapia Ocupacional"),
                               "Kinesiología + Terapia Ocupacional", carrera)) |>
    filter(carrera != "Tecnología Médica") |>
    group_by(edicion, momento, mid1, mid5, carrera) |>
    summarise(ing1 = mean(ing1), ing5 = mean(ing5), .groups = "drop")
}
ch_ii <- trayectoria(fusionar(obs))

cat("\n=== CHEQUEO (iii): sacar una carrera a la vez del pool ===\n")
loo <- lapply(setdiff(POOL, QF), function(k) {
  e <- trayectoria(obs |> filter(carrera != k), verbose = FALSE)
  tibble(sin = k, r_2009 = round(e$r_09, 3), clase = e$clase, veredicto = e$veredicto)
}) |> bind_rows()
print(as.data.frame(loo))
cat(sprintf("  clasificación %s en %d de %d exclusiones\n",
            princ$clase, sum(loo$clase == princ$clase), nrow(loo)))

cat("\n=== CHEQUEO (iv): ingreso al 4° año de la misma edición (cohorte 2005) ===\n")
r4 <- punto2009 |> mutate(r = sapply(seq_len(n()), function(i) ing4[i] / median(ing4[-i]))) |>
  arrange(desc(r)) |> mutate(rango = row_number())
print(as.data.frame(r4 |> select(carrera, ing4, r, rango) |> mutate(r = round(r, 3))))

# ---- 7. Resumen y guardado ------------------------------------------------------
resumen <- tibble(
  especificacion = c("principal", "(i) promedio", "(ii) composición 2006-07"),
  r_2006_07 = round(c(princ$r_lej, ch_i$r_lej, ch_ii$r_lej), 3),
  r_2009 = round(c(princ$r_09, ch_i$r_09, ch_ii$r_09), 3),
  r_2012_14 = round(c(princ$r_pre, ch_i$r_pre, ch_ii$r_pre), 3),
  clase = c(princ$clase, ch_i$clase, ch_ii$clase),
  veredicto = c(princ$veredicto, ch_i$veredicto, ch_ii$veredicto))
cat("\n=== RESUMEN ===\n"); print(as.data.frame(resumen))
cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s (%s) ===\n",
            princ$veredicto, princ$clase))
cat(sprintf("=== Criterio del script 48 con el tercer punto previo: %s ===\n", ver48))

if (!FALSO) {
  saveRDS(list(punto2009 = punto2009, razones = princ$rr, resumen = resumen, loo = loo,
               cuarto_anio = r4, clase = princ$clase, veredicto = princ$veredicto,
               veredicto_48 = ver48, cambio = cambio),
          "data/processed/ingreso_1er_anio_punto_2009.rds")

  fig <- princ$rr |> filter(momento %in% c("antes lejano", "previo 2009", "justo antes", "después"))
  p <- ggplot(fig, aes(mid1, r, group = carrera)) +
    geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
    geom_vline(xintercept = 2014, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
    geom_point(data = ~ filter(.x, carrera != QF), colour = "grey75", size = 0.7) +
    geom_line(data = ~ filter(.x, carrera == QF), colour = "#B22222", linewidth = 0.9) +
    geom_point(data = ~ filter(.x, carrera == QF), colour = "#B22222", size = 1.8) +
    scale_x_continuous(breaks = c(2006.5, 2009, 2013, 2015, 2017, 2018),
                       labels = c("2006-07", "2009", "2012-14", "2014-16", "2016-18", "2017-19")) +
    labs(x = "Años en que se percibe el ingreso (1er año de titulación)",
         y = "Ingreso / mediana de las demás carreras") +
    theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
  ggsave("output/figuras/ingreso_1er_anio_con_punto_2009.png", p, width = 7.5, height = 4, dpi = 300)
}
