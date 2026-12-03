# ==============================================================================
# 136_evolucion_carrera.R
# Química y Farmacia, 2007-2026: la evolución de la carrera, descriptiva (tarea D2 del plan de mejora).
#
# Criterio fijado y subido antes de correr: docs/criterio_evolucion_carrera.md (commit 3a3e1f0). Sin inferencia.
# Paneles: matrícula de primer año (total y por tipo de universidad), programas e instituciones, vacantes del SIES,
# fracción en primera preferencia (siete universidades del conjunto balanceado, ocho primeras opciones regulares),
# ingreso al primer año relativo a la mediana del pool por edición, y titulados. Las dos figuras (niveles de QF e índice
# 2013 = 100) las dibuja el 144. El índice va frente a la mediana y el rango intercuartil del pool.
#  - Matrícula y programas: microdatos del Mineduc con la regla de glosas del pool (2007-2019 del caché del 113;
#    2020-2025 de los crudos) y el archivo por programa de 2026 (otra base; se marca distinto).
#  - Tipo de universidad: la clasificación del Mineduc (tipo_inst_3) del último año en que aparece cada institución.
#  - Programa: carrera × institución × región de la sede, con al menos cinco estudiantes de primer año (1ch).
#  - Vacantes: la construcción del script 101 (Plan Regular, corrección de la falla de reporte), extendida a 2025.
#  - Demanda: 2007-2019 de la batería del 84 (medida b); 2020-2025 de los Archivos D, con los códigos asignados por la
#    columna codigo_demre de la matrícula del mismo año. Desde 2024 el archivo es largo y se usan las preferencias
#    REGULAR; las listas tienen 10 opciones hasta 2022 y 20 desde 2023.
#  - Ingreso: la razón de QF frente a la mediana de las demás del pool en cada edición con las 17 carreras.
# Guardas: matrícula de QF (687, 792, 1.338 y 1.539) y todo el panel del pool en 2020-2025 igual al del script 10;
# programas de QF 2013-2019; demanda de 2018 y 2019 recalculada con la asignación nueva igual a la serie de la cadena;
# vacantes 2010-2019 iguales al panel de 1bx; titulados 955, 1.051 y 1.007 y 497 al año en 2013-2015; razón del
# ingreso 1,46, 1,28 y 1,52.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]
niveles <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
ascii <- function(x) toupper(iconv(x, to = "ASCII//TRANSLIT"))
coma <- function(x, d = 0) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
ref <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> mutate(carrera = unname(carrera))

# --- A. Microdatos de matrícula 2019-2025 (caché) ---------------------------------------------------------------
cache_m <- "data/processed/mineduc_primer_anio_programas_2019_2025.rds"
cols <- c("cat_periodo", "anio_ing_carr_ori", "nivel_global", "nivel_carrera_1", "cod_inst", "nomb_inst", "region_sede",
          "nomb_carrera", "tipo_inst_3", "codigo_demre")
if (file.exists(cache_m)) raw2 <- readRDS(cache_m) else {
  raw2 <- bind_rows(lapply(2019:2025, function(y) {
    cat("Mineduc", y, "\n")
    f <- list.files("data/raw/mineduc", pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN[.]csv$"), full.names = TRUE)
    hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
    read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) |>
      filter(nivel_global == "Pregrado") |>
      mutate(primer = nivel_carrera_1 %in% niveles & as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) |>
      count(anio = as.integer(cat_periodo), nomb_carrera, cod_inst, nomb_inst, region = region_sede, tipo3 = tipo_inst_3,
            codigo_demre = trimws(codigo_demre), primer, name = "n")
  }))
  saveRDS(raw2, cache_m)
}
r2 <- raw2 |> filter(primer, anio >= 2020) |> left_join(mapa, by = "nomb_carrera") |> filter(carrera %in% pool) |>
  mutate(carrera = unname(carrera))
g <- r2 |> group_by(carrera, anio) |> summarise(n = sum(n), .groups = "drop") |>
  full_join(ref |> filter(carrera %in% pool, anio %in% 2020:2025), by = c("carrera", "anio"))
stopifnot(!anyNA(g$n), all(g$n == g$n_matricula_nueva))
cat("Guarda: la matrícula de primer año del pool en 2020-2025 reproduce el panel del script 10 (", nrow(g), "celdas).\n")

# --- B. Programas y matrícula, 2007-2026 ----------------------------------------------------------------------------
c1 <- readRDS("data/processed/mineduc_primer_anio_programas_2007_2019.rds") |> left_join(mapa, by = "nomb_carrera") |>
  filter(carrera %in% pool) |> transmute(carrera = unname(carrera), anio, cod_inst, region, n)
w26 <- read.csv2("data/raw/mineduc/Matricula_2026_WEB_10_07_2026.csv", fileEncoding = "latin1", check.names = FALSE,
                 colClasses = "character")
names(w26) <- ascii(names(w26))
w26 <- w26 |> filter(`NIVEL GLOBAL` == "Pregrado", `CARRERA CLASIFICACION NIVEL 1` %in% niveles) |>
  transmute(anio = 2026L, nomb_carrera = trimws(`NOMBRE CARRERA`), cod_inst = trimws(`CODIGO DE INSTITUCION`),
            nomb_inst = `NOMBRE INSTITUCION`, region = REGION, tipo3 = `CLASIFICACION INSTITUCION NIVEL 3`,
            n = suppressWarnings(as.numeric(`TOTAL MATRICULA PRIMER ANO`)))
w26 <- w26 |> mutate(n = coalesce(n, 0))
qf_sin_mapa <- w26 |> filter(grepl("QUIMICA Y FARMACIA", nomb_carrera), !nomb_carrera %in% mapa$nomb_carrera) |> distinct(nomb_carrera)
cat("Glosas de QF en 2026 que no están en el mapa:", ifelse(nrow(qf_sin_mapa) == 0, "ninguna", paste(qf_sin_mapa$nomb_carrera, collapse = "; ")), "\n")
w26p <- w26 |> left_join(mapa, by = "nomb_carrera") |> filter(carrera %in% pool) |> mutate(carrera = unname(carrera))
prog_all <- bind_rows(c1, r2 |> select(carrera, anio, cod_inst, region, n), w26p |> select(carrera, anio, cod_inst, region, n))
programas <- prog_all |> group_by(carrera, anio, cod_inst, region) |> summarise(n = sum(n), .groups = "drop") |>
  filter(n >= 5) |> group_by(carrera, anio) |> summarise(programas = n(), instituciones = n_distinct(cod_inst), .groups = "drop")
pq <- programas |> filter(carrera == qf, anio %in% 2013:2019) |> arrange(anio)
stopifnot(identical(as.integer(pq$programas), c(12L, 12L, 12L, 13L, 14L, 19L, 20L)))
matricula <- bind_rows(ref |> filter(carrera %in% pool, anio %in% 2007:2025) |> transmute(carrera, anio, n = n_matricula_nueva),
                       w26p |> group_by(carrera, anio) |> summarise(n = sum(n), .groups = "drop"))
mq <- matricula |> filter(carrera == qf)
stopifnot(mq$n[mq$anio == 2007] == 687, mq$n[mq$anio == 2013] == 792, mq$n[mq$anio == 2018] == 1338, mq$n[mq$anio == 2019] == 1539)
cat("Guardas: programas de QF 2013-2019 (12 a 20) y matrícula de QF 687, 792, 1.338 y 1.539.\n")
cobertura26 <- matricula |> filter(anio %in% 2025:2026) |> pivot_wider(names_from = anio, values_from = n, names_prefix = "a") |>
  mutate(razon_2026_2025 = round(a2026 / a2025, 2))
cat("\nMatrícula de primer año 2025 (microdatos) y 2026 (archivo por programa), por carrera:\n"); print(as.data.frame(cobertura26), row.names = FALSE)

# Tipo de universidad de QF: la clasificación del último año en que aparece cada institución
tipos <- bind_rows(raw2 |> filter(primer) |> select(anio, cod_inst, tipo3), w26 |> select(anio, cod_inst, tipo3)) |>
  mutate(tipo3 = ascii(tipo3)) |> group_by(cod_inst) |> filter(anio == max(anio)) |> summarise(tipo3 = first(tipo3), .groups = "drop")
qf_inst <- prog_all |> filter(carrera == qf) |> group_by(anio, cod_inst) |> summarise(n = sum(n), .groups = "drop") |>
  left_join(tipos, by = "cod_inst")
cat("\nClasificaciones de las universidades con QF:", paste(unique(qf_inst$tipo3), collapse = " | "), "\n")
stopifnot(!anyNA(qf_inst$tipo3))
qf_tipo <- qf_inst |> mutate(tipo = case_when(grepl("ESTATAL", tipo3) ~ "Estatales del CRUCH",
                                             grepl("CRUCH", tipo3) ~ "Privadas del CRUCH",
                                             TRUE ~ "Privadas fuera del CRUCH")) |>
  group_by(anio, tipo) |> summarise(n = sum(n), .groups = "drop")

# --- C. Vacantes del SIES, 2010-2025 (la construcción del script 101) ---------------------------------------------
POOL_A <- setNames(pool, ascii(c("Química y Farmacia", "Medicina", "Odontología", "Derecho", "Ingeniería Comercial",
  "Ingeniería Civil Industrial", "Fonoaudiología", "Terapia Ocupacional", "Medicina Veterinaria", "Arquitectura",
  "Enfermería", "Kinesiología", "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura", "Psicología",
  "Contador Auditor", "Ingeniería en Construcción")))
cache_v <- "data/processed/sies_oferta_profesional_2010_2025.rds"
if (file.exists(cache_v)) b <- readRDS(cache_v) else {
  d <- read.csv2("data/raw/sies_oferta/Oferta_Academica_2010_al_2025_SIES_02_06_2025_WEB_E.csv", fileEncoding = "latin1",
                 check.names = FALSE, colClasses = "character")
  stopifnot(ncol(d) == 67)
  names(d)[c(1, 2, 3, 12, 16, 25, 34, 35, 60, 61, 67)] <-
    c("anio", "codigo", "tipo1", "generica", "cod_ies", "tipo_carrera", "nivel_global", "nivel_carrera", "vac1", "vac2", "vigencia")
  b <- d |> select(anio, codigo, generica, cod_ies, tipo_carrera, nivel_global, nivel_carrera, vac1, vac2, vigencia) |>
    mutate(across(c(generica, tipo_carrera, nivel_global, nivel_carrera, vigencia), ~ iconv(.x, "UTF-8", "ASCII//TRANSLIT")),
           anio = as.integer(sub("OFE_", "", anio)), vac = as.numeric(vac1) + as.numeric(vac2)) |>
    filter(nivel_global == "Pregrado", nivel_carrera %in% niveles, vigencia == "Vigente con estudiantes nuevos") |>
    select(anio, codigo, generica, cod_ies, tipo_carrera, vac)
  saveRDS(b, cache_v)
}
vacantes_de <- function(anios) {
  x <- b |> filter(anio %in% anios, tipo_carrera == "Plan Regular") |> group_by(codigo) |> arrange(anio, .by_group = TRUE) |>
    mutate(rep = vac > 0,
           ant = sapply(seq_along(anio), function(i) { j <- which(rep & anio < anio[i]); if (length(j)) vac[max(j)] else NA_real_ }),
           sig = sapply(seq_along(anio), function(i) { j <- which(rep & anio > anio[i]); if (length(j)) vac[min(j)] else NA_real_ }),
           v = if_else(rep, vac, rowMeans(cbind(ant, sig), na.rm = TRUE)), nunca = !any(rep)) |> ungroup() |> filter(!nunca)
  x |> filter(toupper(generica) %in% names(POOL_A)) |> group_by(carrera = unname(POOL_A[toupper(generica)]), anio) |>
    summarise(V = sum(v), .groups = "drop")
}
v19 <- vacantes_de(2010:2019)
ref_v <- readRDS("data/processed/vacantes_oferta.rds")$panel |> transmute(carrera = toupper(chartr("áéíóúÁÉÍÓÚ", "aeiouAEIOU", carrera)), anio, V)
gv <- v19 |> full_join(ref_v, by = c("carrera", "anio"), suffix = c("", "_101"))
stopifnot(!anyNA(gv$V), all(abs(gv$V - gv$V_101) < 1e-6))
vacantes <- vacantes_de(2010:2025)
dif_v <- vacantes |> filter(anio <= 2019) |> inner_join(v19, by = c("carrera", "anio"), suffix = c("", "_19")) |> mutate(d = V - V_19)
cat(sprintf("\nGuarda: las vacantes 2010-2019 reproducen el panel de 1bx. Al extender a 2025 cambia la imputación de %d celdas de 2010-2019 (máx. %s vacantes).\n",
            sum(abs(dif_v$d) > 1e-6), coma(max(abs(dif_v$d)))))

# --- D. Demanda: fracción en primera preferencia de QF, 2007-2025 ----------------------------------------------------
dem19 <- readRDS("data/processed/demre_bateria.rds")$medidas |> filter(medida == "b", carrera == qf) |> select(anio, valor)
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series |> filter(eslabon == "demanda", carrera == qf) |> select(anio, valor)
stopifnot(isTRUE(all.equal(dem19 |> arrange(anio) |> pull(valor), s88 |> arrange(anio) |> pull(valor))))
bal <- c("PONTIFICIA UNIVERSIDAD CATOLICA DE CHILE", "UNIVERSIDAD ARTURO PRAT", "UNIVERSIDAD AUSTRAL DE CHILE",
         "UNIVERSIDAD CATOLICA DEL NORTE", "UNIVERSIDAD DE CHILE", "UNIVERSIDAD DE CONCEPCION", "UNIVERSIDAD DE VALPARAISO")
# Desde 2023 la U. de Chile registra estudiantes con codigo_demre "0" (sin código del DEMRE): no es un programa.
cod_qf <- raw2 |> left_join(mapa, by = "nomb_carrera") |>
  filter(carrera %in% qf, ascii(nomb_inst) %in% bal, grepl("^[1-9][0-9]{4}$", codigo_demre)) |> distinct(anio, codigo_demre, nomb_inst)
stopifnot(all(count(cod_qf, anio)$n == 7))
fraccion <- function(y) {
  f <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*[.]csv$", full.names = TRUE)
  hdr <- names(read.csv2(f, nrows = 1, check.names = FALSE))
  if ("ORDEN_PREF" %in% hdr) {
    d <- read.csv2(f, colClasses = ifelse(hdr %in% c("ID_aux", "ORDEN_PREF", "COD_CARRERA_PREF", "TIPO_PREF"), "character", "NULL"),
                   check.names = FALSE) |> filter(TIPO_PREF == "REGULAR") |>
      transmute(id = ID_aux, pos = as.integer(ORDEN_PREF), cod = trimws(COD_CARRERA_PREF))
  } else {
    pc <- grep("^COD_CARRERA_PREF_[0-9]+$", hdr, value = TRUE)
    d0 <- read.csv2(f, colClasses = ifelse(hdr %in% c("ID_aux", pc), "character", "NULL"), check.names = FALSE)
    d <- bind_rows(lapply(pc, function(p) data.frame(id = d0$ID_aux, pos = as.integer(sub(".*_", "", p)), cod = trimws(d0[[p]]))))
  }
  codes <- cod_qf$codigo_demre[cod_qf$anio == y]
  x <- d |> filter(pos <= 8, cod != "0", cod %in% codes) |> group_by(id) |> summarise(primera = any(pos == 1), .groups = "drop")
  data.frame(anio = y, valor = 100 * mean(x$primera), n = nrow(x), codigos = length(codes), largo = max(d$pos, na.rm = TRUE))
}
dem_n <- bind_rows(lapply(2019:2025, function(y) { cat("DEMRE", y, "\n"); fraccion(y) }))
g19 <- dem_n$valor[dem_n$anio == 2019] - s88$valor[s88$anio == 2019]
cat(sprintf("Guarda de la asignación nueva en 2019: %s frente a %s de la cadena (diferencia %s).\n",
            coma(dem_n$valor[dem_n$anio == 2019], 3), coma(s88$valor[s88$anio == 2019], 3), coma(g19, 4)))
stopifnot(abs(g19) < 0.05)
print(dem_n, row.names = FALSE)
demanda <- bind_rows(s88, dem_n |> filter(anio >= 2020) |> select(anio, valor))

# --- E. Titulados ------------------------------------------------------------------------------------------------------
tq <- readRDS("data/processed/titulados_recientes.rds")$serie
stopifnot(tq$titulados[tq$anio == 2023] == 955, tq$titulados[tq$anio == 2024] == 1051, tq$titulados[tq$anio == 2025] == 1007,
          round(mean(tq$titulados[tq$anio %in% 2013:2015])) == 497)
tp <- readRDS("data/processed/titulados_pool18_event_study.rds")$panel; tv <- readRDS("data/processed/titulados_version_20260817.rds")
names(tp)[names(tp) != "anio" & names(tp) != "carrera"] <- "n"
tit <- bind_rows(tp |> filter(anio <= 2023) |> transmute(carrera, anio, n),
                 tv$comparacion_2024 |> transmute(carrera, anio = 2024L, n = nuevo), tv$titulados_2025 |> transmute(carrera, anio, n))
stopifnot(identical(tit |> filter(carrera == qf) |> arrange(anio) |> pull(n) |> as.numeric(), as.numeric(tq$titulados)))
cat("Guardas: titulados de QF 955, 1.051 y 1.007 en 2023-2025, 497 al año en 2013-2015, y la serie del pool coincide en QF.\n")

# --- F. Ingreso relativo por edición -----------------------------------------------------------------------------------------
p09 <- readRDS("data/processed/ingreso_1er_anio_punto_2009.rds")$punto2009
r09 <- p09$ing1[p09$carrera == "Química y Farmacia"] / median(p09$ing1[p09$carrera != "Química y Farmacia"])
raz <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")$principal$razones
ed <- raz |> group_by(edicion) |> filter(n() == 17) |> ungroup() |> filter(carrera == "Química y Farmacia") |>
  transmute(edicion, anio = mid1, razon = r)
ingreso <- bind_rows(data.frame(edicion = "2009 (Futuro Laboral)", anio = 2006.5, razon = r09), ed) |> arrange(anio)
post3 <- mean(ed$razon[ed$edicion %in% c("2017-2018", "2019-2020", "2020-2021")])
stopifnot(round(r09, 2) == 1.46, round(ed$razon[ed$edicion == "2015-2016"], 2) == 1.28, round(post3, 2) == 1.52)
cat("Guarda: razón del ingreso de QF 1,46 (2006-2009), 1,28 (2012-2014) y 1,52 (promedio de 2014-2019).\n")
print(ingreso |> mutate(razon = round(razon, 3)), row.names = FALSE)

# --- Resumen ----------------------------------------------------------------------------------------------------------------
val <- function(df, a, col = "n") { x <- df[[col]][df$anio == a]; if (length(x)) x else NA }
res <- data.frame(
  panel = c("Matrícula de primer año", "Programas", "Instituciones", "Vacantes", "Fracción en primera preferencia (%)", "Titulados"),
  `2007` = c(val(mq, 2007), val(programas |> filter(carrera == qf), 2007, "programas"), val(programas |> filter(carrera == qf), 2007, "instituciones"),
             NA, val(demanda, 2007, "valor"), val(tq, 2007, "titulados")),
  `2013` = c(val(mq, 2013), val(programas |> filter(carrera == qf), 2013, "programas"), val(programas |> filter(carrera == qf), 2013, "instituciones"),
             val(vacantes |> filter(carrera == qf), 2013, "V"), val(demanda, 2013, "valor"), val(tq, 2013, "titulados")),
  `2019` = c(val(mq, 2019), val(programas |> filter(carrera == qf), 2019, "programas"), val(programas |> filter(carrera == qf), 2019, "instituciones"),
             val(vacantes |> filter(carrera == qf), 2019, "V"), val(demanda, 2019, "valor"), val(tq, 2019, "titulados")),
  `2025` = c(val(mq, 2025), val(programas |> filter(carrera == qf), 2025, "programas"), val(programas |> filter(carrera == qf), 2025, "instituciones"),
             val(vacantes |> filter(carrera == qf), 2025, "V"), val(demanda, 2025, "valor"), val(tq, 2025, "titulados")),
  `2026` = c(val(mq, 2026), val(programas |> filter(carrera == qf), 2026, "programas"), val(programas |> filter(carrera == qf), 2026, "instituciones"),
             NA, NA, NA), check.names = FALSE)
cat("\n=== Química y Farmacia en 2007, 2013, 2019, 2025 y 2026 ===\n"); print(res |> mutate(across(-panel, ~ round(.x, 1))), row.names = FALSE)
cat("\nMatrícula de primer año de QF por tipo de universidad:\n")
print(qf_tipo |> filter(anio %in% c(2007, 2013, 2016, 2019, 2021, 2023, 2025, 2026)) |> pivot_wider(names_from = tipo, values_from = n, values_fill = 0) |>
        as.data.frame(), row.names = FALSE)

# Las Figuras 1 y A1 las dibuja el 144 desde el 2026-12-01, con las series hasta su último dato.

# Índice 2013 = 100: QF frente a la mediana y el rango intercuartil del pool
ind <- bind_rows(matricula |> transmute(serie = "Matrícula de primer año", carrera, anio, y = n),
                 programas |> transmute(serie = "Programas", carrera, anio, y = programas),
                 vacantes |> transmute(serie = "Vacantes (SIES)", carrera, anio, y = V),
                 tit |> transmute(serie = "Titulados", carrera, anio, y = n)) |>
  group_by(serie, carrera) |> mutate(i = 100 * y / y[anio == 2013]) |> ungroup()
banda <- ind |> filter(carrera != qf) |> group_by(serie, anio) |>
  summarise(med = median(i), q1 = quantile(i, 0.25), q3 = quantile(i, 0.75), .groups = "drop")
cat("\nÍndice 2013 = 100 en el último año (QF; mediana del pool):\n")
print(ind |> group_by(serie) |> filter(anio == max(anio)) |> summarise(anio = first(anio), QF = round(i[carrera == qf]),
                                                                     mediana_pool = round(median(i[carrera != qf])), .groups = "drop") |> as.data.frame(), row.names = FALSE)

saveRDS(list(matricula = matricula, qf_tipo = qf_tipo, programas = programas, vacantes = vacantes, demanda = demanda, demanda_nueva = dem_n,
             ingreso = ingreso, titulados = tit, titulados_qf = tq, indice = ind, banda = banda, resumen = res, cobertura_2026 = cobertura26),
        "data/processed/evolucion_qf_2007_2026.rds")
cat("Guardado data/processed/evolucion_qf_2007_2026.rds\n")
