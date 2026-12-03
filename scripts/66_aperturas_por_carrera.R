# ==============================================================================
# 66_aperturas_por_carrera.R
# ¿Las aperturas de programas de 2014-2019 son propias de Química y Farmacia o parte de
# una expansión general de las universidades que abren la carrera?
#
# POR QUÉ: la separación de QF frente a los placebos viene de 2018-2019, cuando entran los
# programas nuevos (hallazgos 1ac y 1ae). El control con efectos fijos de universidad x año
# (script 39) excluye por construcción esos programas, y el SDID sobre incumbentes (script 23)
# los borra solo de QF. El referato simulado del 2026-09-18 (R1.1, comentario mayor 3) plantea
# el rival: si las universidades que abren QF abrieron a la vez muchas carreras del pool por
# una estrategia propia, el SDID atribuiría a la ley una expansión institucional. Lo que
# resolvería la objeción, según el propio referato: una tabla de aperturas por carrera del
# pool en las universidades que abren QF (y en el sistema) que muestre si QF abre más.
#
# DATOS: registros de matrícula del Ministerio de Educación 2007-2019 (data/raw/mineduc/),
# con los mismos filtros del script 38 (pregrado, carreras profesionales con o sin
# licenciatura, primer año: anio_ing_carr_ori == año) y el mismo mapa glosa -> carrera del
# script 10, sin re-derivarlo. Las dieciocho carreras del pool congelado.
#
# PROGRAMA = carrera x institución (cod_inst) x región de la sede. Se usa la región y no la
# comuna porque una sede que cambia de comuna dentro de la misma ciudad fabricaría una
# apertura falsa; el costo es no contar como apertura una segunda sede en una región donde la
# institución ya dictaba la carrera. Las regiones vienen con la división actual en todos los
# años (Ñuble ya figura en 2007), de modo que la creación de regiones no genera aperturas.
#
# APERTURA: un programa está activo en el año t si tiene al menos 5 estudiantes de primer año
# (el umbral descarta registros sueltos). Abre en t si está activo en t y en ningún año entre
# 2007 y t-1. Como 2007 es el primer año de datos, solo se detectan aperturas desde 2008.
#
# VENTANAS: antes = aperturas de 2008-2013 (base 2007, medida en 2013); después = aperturas
# de 2014-2019 (base 2013, medida en 2019). Seis años cada una.
#
# MEDIDA para cada carrera c, ventana w y conjunto de instituciones S:
#   A_c,w^S = matrícula de primer año en el último año de w de los programas de S abiertos
#             en w / matrícula de primer año de la carrera c en todo el sistema en el año base.
# Es el aporte de las aperturas al crecimiento de la carrera desde la base, en la misma escala
# relativa que el SDID. Si una expansión institucional repartiera sus aperturas en proporción
# al tamaño de cada carrera, A sería igual en todas y el SDID la netearía.
#   D_c^S = A_c,después^S - A_c,antes^S: aceleración de las aperturas frente al patrón previo
# de la misma carrera en las mismas instituciones (netea que una carrera chica, como QF, tenga
# siempre un A alto con aperturas de tamaño estándar).
#
# CONJUNTO U = instituciones con al menos una apertura de QF en 2014-2019 (se define con los
# datos, no con una lista).
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CALCULAR (2026-09-18). Tres estadísticos primarios, el
# rango de QF entre las 18 carreras (de mayor a menor) en:
#   (a) A_después^U: lo que pide el referato, si en las universidades que abren QF la carrera
#       abre más que las demás;
#   (b) D^U: lo mismo frente al patrón previo de esas universidades;
#   (c) D^sistema: la aceleración de las aperturas en todas las instituciones. Es el único de
#       los tres que no condiciona en que QF abra: como U se define por haber abierto QF, en
#       (a) y (b) QF tiene aperturas por construcción y las demás carreras no (la corrida con
#       --falso lo mostró: con carreras al azar, la falsa QF quedó primera en (a) y (b)).
#   - SE SOSTIENE (aperturas propias de QF): QF primera en (a) y (b) y entre las tres primeras
#     en (c).
#   - PARCIAL: QF entre las tres primeras en los tres, sin cumplir lo anterior. Se nombran las
#     carreras que la acompañan: la expansión alcanzó también a ellas.
#   - NO SE SOSTIENE: QF cuarta o más abajo en alguno de los tres. La separación de 2018-2019
#     puede reflejar una expansión institucional y el texto debe decirlo.
#
# SE REPORTAN Y NO CAMBIAN EL VEREDICTO:
#   (i)   A_después en todo el sistema (S = todas las instituciones);
#   (ii)  número de aperturas por carrera, ventana y conjunto;
#   (iii) la lista de aperturas de U en 2014-2019 (carrera, institución, región, año,
#         matrícula de primer año en 2019), y las de U en 2008-2013;
#   (iv)  umbral de actividad 1 y 10 en vez de 5;
#   (v)   programa definido por comuna de la sede en vez de región;
#   (vi)  aporte medido en 2018 en vez de 2019 (el año del salto).
#
# DECLARACIÓN DE HONESTIDAD: antes de commitear se miró solo la estructura de los datos (los
# nombres de región por año). Lo que ya se sabía de otros análisis: QF es la carrera más chica
# del pool; sus aperturas de 2016-2019 (La Frontera 2016, Bernardo O'Higgins 2017, Autónoma en
# tres regiones 2018, Andrés Bello en Concepción y San Sebastián en Puerto Montt 2018, Católica
# del Maule 2019; hallazgo 1ae); y que Bioquímica, fuera del pool, abrió en la U. de Talca en
# 2018 (hallazgo 1ad). No se sabe nada de las aperturas de las otras 17 carreras.
#
# MODOS: --solo-lectura arma el panel de programas, verifica que al agregar reproduce el panel
# carrera-año (script 10) y se detiene sin calcular aperturas. --falso asigna al azar (semilla
# fija) la carrera de cada programa dentro de cada año, para verificar la tubería y que el
# veredicto reacciona.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(tidyr); library(ggplot2)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args

UMBRAL <- 5
VENTANAS <- list(antes   = list(aper = 2008:2013, base = 2007, fin = 2013),
                 despues = list(aper = 2014:2019, base = 2013, fin = 2019))
QF <- "QUIMICA Y FARMACIA"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")

# ---- Panel de programas (carrera x institución x región x comuna x año) -------
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
archivos <- list.files("data/raw/mineduc",
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)
anio_arch <- as.integer(regmatches(archivos, regexpr("[0-9]{4}(?=_PUBL)", archivos, perl = TRUE)))
archivos <- archivos[anio_arch <= 2019]

leer <- function(path) {
  h <- strsplit(readLines(path, n = 1, encoding = "latin1"), ";")[[1]]
  usar <- c("cat_periodo", "anio_ing_carr_ori", "cod_inst", "nomb_inst", "region_sede",
            "comuna_sede", "nomb_carrera", "nivel_global", "nivel_carrera_1")
  cc <- ifelse(h %in% usar, "character", "NULL")
  read.csv2(path, colClasses = cc, encoding = "Latin1") %>%
    mutate(anio = as.integer(cat_periodo), anio_ing = as.integer(anio_ing_carr_ori)) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos,
           anio_ing == anio) %>%
    count(anio, cod_inst, nomb_inst, region_sede, comuna_sede, nomb_carrera, name = "n")
}

cat("Leyendo", length(archivos), "archivos de matrícula...\n")
crudo <- map_dfr(archivos, leer)

prog <- crudo %>%
  left_join(mapa, by = "nomb_carrera") %>%
  filter(!is.na(carrera), carrera %in% carreras_principal) %>%
  mutate(carrera = unname(carrera)) %>%
  group_by(carrera, cod_inst, region = region_sede, comuna = comuna_sede, anio) %>%
  summarise(nomb_inst = nomb_inst[which.max(n)], n = sum(n), .groups = "drop")

etiqueta <- prog %>% count(cod_inst, nomb_inst, wt = n) %>% group_by(cod_inst) %>%
  slice_max(n, n = 1, with_ties = FALSE) %>% ungroup() %>% select(cod_inst, inst = nomb_inst)
prog <- prog %>% select(-nomb_inst) %>% left_join(etiqueta, by = "cod_inst")

# ---- Verificación dura contra el panel carrera-año ----------------------------
ref <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") %>%
  mutate(carrera = unname(carrera)) %>%
  filter(anio <= 2019, carrera %in% carreras_principal) %>%   # el panel ampliado trae además Trabajo Social
  select(carrera, anio, n_ref = n_matricula_nueva)
chk <- prog %>% group_by(carrera, anio) %>% summarise(n = sum(n), .groups = "drop") %>%
  full_join(ref, by = c("carrera", "anio"))
dif <- chk %>% filter(is.na(n) | is.na(n_ref) | n != n_ref)
if (nrow(dif) > 0) { print(dif, n = 50); stop("El panel de programas no reproduce el panel carrera-año.") }
cat("Verificación: el panel de programas reproduce exacto el panel carrera-año (",
    nrow(chk), "celdas ).\n")

if (SOLO_LECTURA) {
  cat("\nProgramas carrera x institución x región por año (todas las carreras, sin separar):\n")
  print(prog %>% distinct(carrera, cod_inst, region, anio) %>% count(anio), n = 20)
  cat("\nInstituciones distintas:", n_distinct(prog$cod_inst), " regiones:",
      paste(sort(unique(prog$region)), collapse = ", "), "\n")
  cat("\n--solo-lectura: no se calculan aperturas.\n")
  quit(save = "no")
}

if (FALSO) {
  set.seed(66)
  ids <- prog %>% distinct(carrera, cod_inst, region, comuna)
  ids$carrera_falsa <- sample(ids$carrera)
  prog <- prog %>% left_join(ids, by = c("carrera", "cod_inst", "region", "comuna")) %>%
    mutate(carrera = carrera_falsa) %>% select(-carrera_falsa)
  cat("\n*** MODO FALSO: carreras asignadas al azar a los programas. Nada de esto es un resultado. ***\n")
}

total_carrera <- prog %>% group_by(carrera, anio) %>% summarise(M = sum(n), .groups = "drop")

# ---- Aperturas ----------------------------------------------------------------
# nivel = "region" (principal) o "comuna" (chequeo v)
aperturas <- function(umbral = UMBRAL, nivel = "region") {
  claves <- if (nivel == "region") c("carrera", "cod_inst", "inst", "region") else
    c("carrera", "cod_inst", "inst", "region", "comuna")
  p <- prog %>% group_by(across(all_of(c(claves, "anio")))) %>%
    summarise(n = sum(n), .groups = "drop")
  primer <- p %>% filter(n >= umbral) %>% group_by(across(all_of(claves))) %>%
    summarise(anio_apertura = min(anio), .groups = "drop") %>% filter(anio_apertura > 2007)
  list(panel = p, primer = primer, claves = claves)
}

medir <- function(ap, S = NULL, anio_fin = NULL) {
  map_dfr(names(VENTANAS), function(w) {
    v <- VENTANAS[[w]]
    fin <- if (is.null(anio_fin)) v$fin else anio_fin[[w]]
    abiertos <- ap$primer %>% filter(anio_apertura %in% v$aper)
    if (!is.null(S)) abiertos <- abiertos %>% filter(cod_inst %in% S)
    nuevos <- ap$panel %>% filter(anio == fin) %>%
      semi_join(abiertos, by = ap$claves) %>%
      group_by(carrera) %>% summarise(nuevos = sum(n), .groups = "drop")
    conteo <- abiertos %>% count(carrera, name = "aperturas")
    tibble(carrera = carreras_principal) %>%
      left_join(total_carrera %>% filter(anio == v$base) %>% select(carrera, M_base = M),
                by = "carrera") %>%
      left_join(nuevos, by = "carrera") %>% left_join(conteo, by = "carrera") %>%
      mutate(across(c(nuevos, aperturas), ~ coalesce(as.numeric(.x), 0)),
             A = nuevos / M_base, ventana = w)
  })
}

resumen <- function(m) {
  m %>% select(carrera, ventana, A, aperturas, nuevos) %>%
    pivot_wider(names_from = ventana, values_from = c(A, aperturas, nuevos)) %>%
    mutate(D = A_despues - A_antes,
           rango_A = rank(-A_despues, ties.method = "min"),
           rango_D = rank(-D, ties.method = "min")) %>%
    arrange(desc(A_despues))
}

ap <- aperturas()
U <- ap$primer %>% filter(carrera == QF, anio_apertura %in% VENTANAS$despues$aper) %>%
  distinct(cod_inst, inst)
cat("\n=== U: instituciones con apertura de QF en 2014-2019 ===\n"); print(U)

res_U   <- resumen(medir(ap, S = U$cod_inst))
res_sis <- resumen(medir(ap))

fmt <- function(r) as.data.frame(r %>% transmute(
  carrera, A_antes = round(A_antes, 3), A_despues = round(A_despues, 3), D = round(D, 3),
  rango_A, rango_D, aper_antes = aperturas_antes, aper_despues = aperturas_despues,
  nuevos_2019 = nuevos_despues))
cat("\n=== PRIMARIO: aperturas en U, por carrera ===\n"); print(fmt(res_U), row.names = FALSE)
cat("\n=== (i) Todo el sistema ===\n"); print(fmt(res_sis), row.names = FALSE)

rq <- res_U %>% filter(carrera == QF)
rs <- res_sis %>% filter(carrera == QF)
veredicto <- if (rq$rango_A == 1 && rq$rango_D == 1 && rs$rango_D <= 3) "SE SOSTIENE" else
  if (rq$rango_A <= 3 && rq$rango_D <= 3 && rs$rango_D <= 3) "PARCIAL" else "NO SE SOSTIENE"
acompanan <- unique(c(res_U %>% filter(carrera != QF, rango_A <= 3 | rango_D <= 3) %>% pull(carrera),
                      res_sis %>% filter(carrera != QF, rango_D <= 3) %>% pull(carrera)))
cat(sprintf("\nVEREDICTO: %s (QF rango %d en (a) A_después^U, %d en (b) D^U y %d en (c) D^sistema)\n",
            veredicto, rq$rango_A, rq$rango_D, rs$rango_D))
cat("  Carreras entre las tres primeras de algún estadístico, además de QF:",
    paste(acompanan, collapse = ", "), "\n")

# ---- (iii) Lista de aperturas de U ---------------------------------------------
lista <- ap$primer %>% filter(cod_inst %in% U$cod_inst) %>%
  left_join(ap$panel %>% filter(anio == 2019) %>% select(all_of(ap$claves), n_2019 = n),
            by = ap$claves) %>%
  mutate(n_2019 = coalesce(n_2019, 0L),
         ventana = if_else(anio_apertura <= 2013, "antes", "despues")) %>%
  arrange(ventana, inst, anio_apertura, carrera)
cat("\n=== (iii) Aperturas de las instituciones de U ===\n")
print(as.data.frame(lista %>% select(ventana, inst, carrera, region, anio_apertura, n_2019)),
      row.names = FALSE)

# ---- (iv)-(vi) Chequeos ---------------------------------------------------------
chequeo <- function(etq, ap_x, anio_fin = NULL) {
  Ux <- ap_x$primer %>% filter(carrera == QF, anio_apertura %in% VENTANAS$despues$aper) %>%
    pull(cod_inst) %>% unique()
  r <- resumen(medir(ap_x, S = Ux, anio_fin = anio_fin)) %>% filter(carrera == QF)
  s <- resumen(medir(ap_x, anio_fin = anio_fin)) %>% filter(carrera == QF)
  tibble(chequeo = etq, rango_A_U = r$rango_A, rango_D_U = r$rango_D,
         rango_A_sis = s$rango_A, rango_D_sis = s$rango_D, A_QF_U = round(r$A_despues, 3))
}
ch <- bind_rows(
  chequeo("principal (umbral 5, región, 2019)", ap),
  chequeo("(iv) umbral 1", aperturas(umbral = 1)),
  chequeo("(iv) umbral 10", aperturas(umbral = 10)),
  chequeo("(v) programa por comuna", aperturas(nivel = "comuna")),
  chequeo("(vi) medido en 2018", ap, anio_fin = list(antes = 2012, despues = 2018)))
cat("\n=== Chequeos (rango de QF entre 18) ===\n"); print(as.data.frame(ch), row.names = FALSE)

if (!FALSO) {
  saveRDS(list(U = U, res_U = res_U, res_sis = res_sis, lista = lista, chequeos = ch,
               veredicto = veredicto, umbral = UMBRAL),
          "data/processed/aperturas_por_carrera.rds")
  cat("\nGuardado data/processed/aperturas_por_carrera.rds\n")
}
