# ==============================================================================
# 24_panel_demre_cortes.R
# Panel de PUNTAJE DE CORTE y COMPETENCIA POR CUPO (DEMRE), 2007-2019.
#
# Objetivo (gatillado por revisión Gemini #2): distinguir demanda estudiantil de
# oferta de cupos. El corte (puntaje del último admitido) y los postulantes por
# cupo son el termómetro de demanda que la matrícula sola no da.
#   - Si la carrera se vuelve más deseada -> el corte SUBE / más postulantes por cupo.
#   - Si solo se agregan cupos y no hay más demanda -> el corte BAJA (bajan la vara).
#
# Fuente: DEMRE Portal de Datos Abiertos (data/raw/demre/AAAA/), open data.
#   ArchivoD_AAAA.csv  = postulación + selección (microdato, formato ancho).
#   OfertaAcademica_AAAA.xlsx = vacantes y ponderaciones por carrera.
#
# ROBUSTEZ DE PARSEO (el esquema cambia entre años):
#   - ArchivoD: 8 preferencias hasta 2011, 10 desde 2012; nombre de columna del
#     puntaje varía (PTJE_PREF01 vs PTJE_PREF_01). Se detecta por patrón.
#   - Oferta: nombres de columna cambian (CODIGO vs CODIGO_CARRERA, etc.). Idem.
#   - ESCALA DEL PUNTAJE: hasta 2017 viene ×100 entero (66690 = 666,90); desde
#     2018 con decimales. Se normaliza a escala 0-850 (÷100 si > 2000).
#   - ESTADO 24 = "EN LISTA DE SELECCIONADOS" (define el corte). Validado por año:
#     seleccionados ~ cupos con r ~ 1.0 en todos.
#
# COBERTURA: DEMRE solo cubre el sistema centralizado (SUA). Las privadas se
# fueron incorporando en el tiempo, así que "aparecer en DEMRE" en un año tardío
# puede ser apertura real O incorporación al SUA. El conjunto interpretable es el
# de universidades presentes de forma CONSISTENTE (las tradicionales selectivas).
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(stringr); library(tidyr)})

anios <- 2007:2019
COD_SELECCIONADO <- 24

# --- Lector adaptativo del ArchivoD -------------------------------------------
leer_archivoD <- function(y) {
  csv <- sprintf("data/raw/demre/%d/ArchivoD_%d.csv", y, y)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE)  # $ excluye _BEA/_PACE
  est <- grep("^ESTADO_PREF_?[0-9]+$",      hdr, value = TRUE)
  ptj <- grep("^PTJE_PREF_?[0-9]+$",        hdr, value = TRUE)
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  prefs <- sort(Reduce(intersect, list(num(cod), num(est), num(ptj))))
  pick <- function(v, n) v[num(v) == n]
  keep <- c(sapply(prefs, pick, v = cod), sapply(prefs, pick, v = est), sapply(prefs, pick, v = ptj))
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% keep, NA, "NULL"), check.names = FALSE)
  long <- do.call(rbind, lapply(prefs, function(n) data.frame(
    pref = n, cod = d[[pick(cod,n)]], estado = d[[pick(est,n)]], ptje = d[[pick(ptj,n)]])))
  long <- long[!is.na(long$cod) & long$cod != 0, ]
  attr(long, "n_post") <- nrow(d); attr(long, "n_prefs") <- length(prefs)
  long
}

# --- Lector adaptativo de la Oferta -------------------------------------------
leer_oferta <- function(y) {
  f <- sprintf("data/raw/demre/%d/OfertaAcademica_%d.xlsx", y, y)
  hojas <- excel_sheets(f)
  hoja <- if (any(grepl("REGULAR", hojas))) hojas[grepl("REGULAR", hojas)][1] else hojas[1]
  o <- read_excel(f, sheet = hoja, .name_repair = "minimal"); nm <- names(o)
  get <- function(pats) { for (p in pats) { h <- grep(p, nm, ignore.case = TRUE); if (length(h)) return(nm[h[1]]) }; NA }
  data.frame(
    cod         = as.integer(o[[get(c("^CODIGO_CARRERA$", "^CODIGO$"))]]),
    universidad = o[[get(c("NOMBRE_UNIVERSIDAD", "^UNIVERSIDAD$"))]],
    carrera     = o[[get(c("NOMBRE_CARRERA", "^CARRERA$"))]],
    cupos       = as.integer(o[[get("^TOTAL_CUPOS$")]]),
    stringsAsFactors = FALSE)
}

# --- Procesar un año ----------------------------------------------------------
procesar <- function(y) {
  long <- leer_archivoD(y)
  res <- long %>% group_by(cod) %>% summarise(
    postulaciones = n(), post_primera = sum(pref == 1),
    seleccionados = sum(estado == COD_SELECCIONADO),
    corte = ifelse(any(estado == COD_SELECCIONADO),
                   min(ptje[estado == COD_SELECCIONADO & ptje > 0], na.rm = TRUE), NA_real_),
    .groups = "drop")
  r <- res %>% inner_join(leer_oferta(y), by = "cod") %>%
    mutate(anio = y,
           corte = ifelse(corte > 2000, corte / 100, corte),  # normaliza escala ×100
           post_x_cupo = round(postulaciones / cupos, 2))
  qf <- r %>% filter(grepl("QU.MICA Y FARMACIA", carrera, ignore.case = TRUE))
  cat(sprintf("%d: %d postulantes, %d prefs | match %d%% | QF %d progs (sel~cupos r=%.2f)\n",
              y, attr(long,"n_post"), attr(long,"n_prefs"),
              round(100*nrow(r)/nrow(res)), nrow(qf), cor(qf$seleccionados, qf$cupos)))
  r
}

cat("=== Panel programa-año DEMRE 2007-2019 ===\n")
panel <- bind_rows(lapply(anios, procesar))
panel$es_qf <- grepl("QU.MICA Y FARMACIA", panel$carrera, ignore.case = TRUE)
saveRDS(panel, "data/processed/demre_panel_programa_2007_2019.rds")
cat(sprintf("\n[guardado] demre_panel_programa_2007_2019.rds | %d filas programa-año\n", nrow(panel)))

# --- Diagnóstico de cobertura QF ----------------------------------------------
cob <- panel %>% filter(es_qf) %>% group_by(anio) %>%
  summarise(programas = n(), universidades = n_distinct(universidad), .groups = "drop")
cat("\n=== Cobertura QF en DEMRE por año (crece = privadas entran al SUA) ===\n")
print(as.data.frame(cob), row.names = FALSE)

# --- Serie de corte QF: universidades tradicionales selectivas (consistentes) --
tradic <- c("UNIVERSIDAD DE CHILE","PONTIFICIA UNIVERSIDAD CATOLICA DE CHILE",
            "UNIVERSIDAD DE CONCEPCION","UNIVERSIDAD DE SANTIAGO DE CHILE",
            "UNIVERSIDAD DE VALPARAISO","UNIVERSIDAD AUSTRAL DE CHILE",
            "UNIVERSIDAD CATOLICA DEL NORTE","UNIVERSIDAD ARTURO PRAT")
serie <- panel %>% filter(es_qf, universidad %in% tradic) %>%
  mutate(corte = round(corte, 1)) %>%
  select(anio, universidad, corte) %>%
  pivot_wider(names_from = anio, values_from = corte) %>%
  arrange(universidad)
cat("\n=== Corte QF (escala 0-850) por universidad tradicional selectiva ===\n")
print(as.data.frame(serie), row.names = FALSE)
