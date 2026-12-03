# ==============================================================================
# 142_demanda_todas_universidades.R
# La fracción en primera preferencia de las 18 carreras del pool con todas las universidades, admisiones 2007-2025.
#
# Pedido de Diego (2026-10-21) de extender hasta 2026 la serie de la demanda: un gráfico
# informativo de cómo siguió la carrera después de 2019, sin inferencia (registro en
# docs/criterio_demanda_todas_universidades.md). No entra al manuscrito ni a la cadena, que mide la demanda con la
# medida b del script 84 (las universidades que dictan la carrera en el DEMRE los 13 años).
#
# Medida: entre los postulantes que ponen la carrera, en cualquier universidad, en alguna de sus ocho primeras
# preferencias, la fracción que la pone primera. Ocho siempre: las listas admiten 10 opciones hasta 2022 y 20 desde 2023.
#  - Archivos D del DEMRE: ancho hasta 2023 (COD_CARRERA_PREF_nn) y largo desde 2024 (preferencias REGULAR).
#  - Código del DEMRE a carrera, con el nombre del programa en la oferta del propio DEMRE y las reglas de nombres del 84
#    en todos los años: 2007-2019, el panel de programas; 2020-2025, la hoja de oferta académica del libro de códigos
#    de cada proceso. Se excluyen los bachilleratos (U. de los Andes, Adolfo Ibáñez, del Desarrollo), que las reglas
#    asignan por el nombre de la carrera a la que dan continuidad; ninguno está en el conjunto balanceado.
#  - La columna codigo_demre de la matrícula del Mineduc, que usa el 136 para QF, no se usa: en 2019 deja fuera
#    programas enteros de otras carreras (por ejemplo, los de varias sedes de una universidad) y la serie saltaba en 2020.
# Guardas: con el conjunto balanceado, 2007-2019 reproduce la medida b del 84 en las 18 carreras; QF con sus siete
# universidades reproduce la serie del 136 en 2019-2025.
# Salida: data/processed/demanda_todas_universidades_2007_2025.rds
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(readxl)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]
N_POS <- 8
ascii <- function(x) toupper(iconv(x, to = "ASCII//TRANSLIT"))
norm <- function(x) { x <- ascii(x); gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x))) }
reglas <- list(
  c("MEDICINA VETERINARIA", "MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA", "QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL", "INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL", "INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION", "INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA", "TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL", "TERAPIA OCUPACIONAL"), c("NUTRICION", "NUTRICION Y DIETETICA"),
  c("OBSTETRICIA", "OBSTETRICIA Y PUERICULTURA"), c("CONTADOR", "CONTADOR AUDITOR"),
  c("MEDICINA", "MEDICINA"), c("ODONTOLOGIA", "ODONTOLOGIA"), c("DERECHO", "DERECHO"),
  c("FONOAUDIOLOGIA", "FONOAUDIOLOGIA"), c("ARQUITECTURA", "ARQUITECTURA"),
  c("ENFERMERIA", "ENFERMERIA"), c("KINESIOLOGIA", "KINESIOLOGIA"), c("PSICOLOGIA", "PSICOLOGIA"))
asigna <- function(nombre) vapply(norm(nombre), function(cn) {
  for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_ }, character(1), USE.NAMES = FALSE)

# --- Oferta del DEMRE: código, universidad y carrera del pool, 2007-2025 -------------------------------------------
# Algunos nombres del libro de 2020 vienen con las vocales con tilde en doble codificación ("TECNOLOGÍA MÃ‰DICA")
repara <- function(x) { for (p in list(c("Ã\u0081", "Á"), c("Ã‰", "É"), c("Ã\u008d", "Í"), c("Ã“", "Ó"), c("Ãš", "Ú"), c("Ã‘", "Ñ")))
  x <- gsub(p[1], p[2], x, fixed = TRUE); x }
panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
of19 <- panel |> transmute(anio, cod = as.character(cod), universidad, nombre = carrera)
of25 <- bind_rows(lapply(2020:2025, function(y) {
  f <- list.files(file.path("data/raw/demre", y), pattern = "^Libro_C.*[.]xlsx$", full.names = TRUE)
  x <- suppressMessages(read_excel(f, sheet = grep("Oferta", excel_sheets(f), value = TRUE)[1]))
  if ("CODIGO_CARRERA" %in% names(x)) x <- rename(x, CODIGO = CODIGO_CARRERA, CARRERA = NOMBRE_CARRERA, UNIVERSIDAD = NOMBRE_UNIVERSIDAD)
  x |> transmute(anio = y, cod = as.character(as.integer(CODIGO)), universidad = UNIVERSIDAD, nombre = repara(CARRERA))
}))
oferta <- bind_rows(of19, of25) |> mutate(carrera = asigna(nombre)) |>
  filter(carrera %in% pool, !grepl("^BACHILLERATO", norm(nombre)))
stopifnot(!anyNA(oferta$cod), nrow(count(oferta, anio, cod) |> filter(n > 1)) == 0, n_distinct(oferta$anio) == 19)
bal <- oferta |> filter(anio <= 2019) |> distinct(carrera, universidad, anio) |>
  group_by(carrera, universidad) |> filter(n_distinct(anio) == 13) |> ungroup() |> distinct(carrera, universidad)
bal_qf <- c("PONTIFICIA UNIVERSIDAD CATOLICA DE CHILE", "UNIVERSIDAD ARTURO PRAT", "UNIVERSIDAD AUSTRAL DE CHILE",
            "UNIVERSIDAD CATOLICA DEL NORTE", "UNIVERSIDAD DE CHILE", "UNIVERSIDAD DE CONCEPCION", "UNIVERSIDAD DE VALPARAISO")
oferta <- oferta |> left_join(bal |> mutate(en_bal = TRUE), by = c("carrera", "universidad")) |>
  mutate(en_bal = coalesce(en_bal, FALSE), qf7 = carrera == qf & ascii(universidad) %in% bal_qf)
stopifnot(setequal(ascii(bal$universidad[bal$carrera == qf]), bal_qf),
          all(count(filter(oferta, qf7), anio)$n == 7))
cat("Programas del pool en la oferta del DEMRE, por año:\n"); print(count(oferta, anio) |> as.data.frame(), row.names = FALSE)

# --- Lectura de los Archivos D: (postulante, posición, código) en las ocho primeras --------------------------------
leer <- function(y) {
  f <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*[.]csv$", full.names = TRUE)
  hdr <- names(read.csv2(f, nrows = 1, check.names = FALSE))
  if ("ORDEN_PREF" %in% hdr) {
    read.csv2(f, colClasses = ifelse(hdr %in% c("ID_aux", "ORDEN_PREF", "COD_CARRERA_PREF", "TIPO_PREF"), "character", "NULL"),
              check.names = FALSE) |> filter(TIPO_PREF == "REGULAR") |>
      transmute(id = ID_aux, pos = as.integer(ORDEN_PREF), cod = trimws(COD_CARRERA_PREF)) |> filter(pos <= N_POS)
  } else {
    pc <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); pc <- pc[as.integer(str_extract(pc, "[0-9]+$")) <= N_POS]
    stopifnot(length(pc) == N_POS)
    d0 <- read.csv2(f, colClasses = ifelse(hdr %in% pc, "character", "NULL"), check.names = FALSE)
    bind_rows(lapply(pc, function(p) data.frame(id = seq_len(nrow(d0)), pos = as.integer(str_extract(p, "[0-9]+$")),
                                                cod = trimws(d0[[p]]))))
  } |> filter(!is.na(cod), cod != "", cod != "0")
}
fraccion <- function(d, m) {
  d |> inner_join(m, by = "cod", relationship = "many-to-one") |>
    group_by(id, carrera) |> summarise(primera = any(pos == 1), .groups = "drop") |>
    group_by(carrera) |> summarise(valor = 100 * mean(primera), n = n(), .groups = "drop")
}

res <- list(); chk <- list()
for (y in 2007:2025) {
  cat("DEMRE", y, "\n")
  d <- leer(y); m <- oferta |> filter(anio == y)
  res[[as.character(y)]] <- fraccion(d, m |> select(cod, carrera)) |> mutate(anio = y)
  if (y <= 2019) chk[[paste0("bal_", y)]] <- fraccion(d, m |> filter(en_bal) |> select(cod, carrera)) |> mutate(anio = y)
  if (y >= 2019) chk[[paste0("qf7_", y)]] <- fraccion(d, m |> filter(qf7) |> select(cod, carrera)) |> mutate(anio = y)
  rm(d); invisible(gc())
}
serie <- bind_rows(res) |> select(carrera, anio, valor, n)

# --- Guardas -------------------------------------------------------------------------------------------------------
b84 <- readRDS("data/processed/demre_bateria.rds")$medidas |> filter(medida == "b", carrera %in% pool)
g1 <- bind_rows(chk[paste0("bal_", 2007:2019)]) |> inner_join(b84, by = c("carrera", "anio"))
stopifnot(nrow(g1) == 18 * 13, max(abs(g1$valor.x - g1$valor.y)) < 1e-8)
cat("Guarda 1: con el conjunto balanceado, 2007-2019 reproduce la medida b del 84 (234 celdas).\n")
n136 <- readRDS("data/processed/evolucion_qf_2007_2026.rds")$demanda_nueva
g2 <- bind_rows(chk[paste0("qf7_", 2019:2025)]) |> inner_join(n136, by = "anio")
stopifnot(nrow(g2) == 7, max(abs(g2$valor.x - g2$valor.y)) < 1e-8)
cat("Guarda 2: QF con sus siete universidades reproduce el 136 en 2019-2025.\n")
stopifnot(nrow(serie) == 18 * 19, !anyNA(serie$valor))

cat("\nFracción en primera preferencia con todas las universidades (%):\n")
ancho <- serie |> mutate(valor = round(valor, 1)) |> select(carrera, anio, valor) |>
  tidyr::pivot_wider(names_from = anio, values_from = valor)
print(as.data.frame(ancho[, c("carrera", "2013", "2019", "2020", "2022", "2023", "2025")]), row.names = FALSE)
saveRDS(list(serie = serie, oferta = oferta), "data/processed/demanda_todas_universidades_2007_2025.rds")
cat("\n[guardado] data/processed/demanda_todas_universidades_2007_2025.rds\n")
