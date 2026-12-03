# ==============================================================================
# 38_panel_programa_pool18.R
# Panel de MATRÍCULA de primer año a nivel PROGRAMA (carrera x institución x año)
# para el pool congelado de 18 carreras, 2007-2019.
#
# MOTIVO: la revisión externa 2026-09-09 (obs. general #2) pide efectos fijos
# UNIVERSIDAD x AÑO, es decir comparar QF contra otras carreras DENTRO de la
# misma universidad, para mantener constante la composición institucional. Eso
# exige el nivel programa, que hoy solo existe para las 6 carreras originales
# (matricula_microdatos_2007_2024.rds, script 02). Este script lo construye para
# las 18.
#
# REGLAS DE MEDICIÓN: idénticas al script 10 (se REUTILIZA su mapa glosa->carrera
# ya guardado, no se re-deriva) y a los filtros base del script 02.
# Identidad institucional = cod_inst (estable ante renombres), con nomb_inst modal
# como etiqueta.
#
# VERIFICACIÓN DURA: al agregar a carrera-año debe reproducir EXACTAMENTE
# panel_matricula_ampliado_2007_2025.rds. Si no, se detiene.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(tidyr)})

ruta_datos <- "data/raw/mineduc"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")

# Mapa glosa -> carrera del script 10 (NO se re-deriva: misma spec D0/D5/D6/D9)
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")

archivos <- list.files(ruta_datos,
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)

leer <- function(path) {
  d <- read.csv2(path, encoding = "Latin1", stringsAsFactors = FALSE)
  d %>%
    mutate(anio = as.integer(cat_periodo),
           anio_ing_carr_ori = as.integer(anio_ing_carr_ori)) %>%
    filter(nivel_global == "Pregrado",
           nivel_carrera_1 %in% niveles_validos,
           anio_ing_carr_ori == anio,
           anio <= 2019) %>%
    group_by(anio, cod_inst, nomb_inst, tipo_inst_1, nomb_carrera) %>%
    summarise(n = n(), .groups = "drop")
}

cat("Leyendo", length(archivos), "archivos de matrícula...\n")
crudo <- map_dfr(archivos, leer)
cat("  filas glosa-institución-año:", nrow(crudo), "\n\n")

panel_prog <- crudo %>%
  left_join(mapa, by = "nomb_carrera") %>%
  filter(!is.na(carrera), carrera %in% carreras_principal) %>%
  group_by(carrera, cod_inst, anio) %>%
  summarise(n_matricula_nueva = sum(n),
            nomb_inst  = nomb_inst[which.max(n)],
            tipo_inst  = tipo_inst_1[which.max(n)],
            .groups = "drop")

# ---- Etiqueta institucional estable (modal sobre todos los años) --------------
etiqueta <- panel_prog %>% count(cod_inst, nomb_inst, wt = n_matricula_nueva) %>%
  group_by(cod_inst) %>% slice_max(n, n = 1, with_ties = FALSE) %>%
  ungroup() %>% select(cod_inst, inst = nomb_inst)
panel_prog <- panel_prog %>% select(-nomb_inst) %>% left_join(etiqueta, by = "cod_inst")

# Diagnóstico: ¿algún cod_inst cambió de nombre en el período?
renombres <- crudo %>% distinct(cod_inst, nomb_inst) %>% count(cod_inst) %>% filter(n > 1)
cat("=== Instituciones con más de un nomb_inst (renombres) ===\n")
if (nrow(renombres) == 0) cat("   ninguna.\n") else {
  print(crudo %>% filter(cod_inst %in% renombres$cod_inst) %>%
        distinct(cod_inst, nomb_inst) %>% arrange(cod_inst), n = 40)
  cat("   -> se usa cod_inst como identidad; el nombre es solo etiqueta.\n")
}

# ---- VERIFICACIÓN DURA vs. panel agregado del script 10 ----------------------
ref <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") %>%
  filter(carrera %in% carreras_principal, anio <= 2019) %>%
  select(carrera, anio, n_ref = n_matricula_nueva)
chk <- panel_prog %>% group_by(carrera, anio) %>%
  summarise(n_new = sum(n_matricula_nueva), .groups = "drop") %>%
  full_join(ref, by = c("carrera","anio"))
malos <- chk %>% filter(is.na(n_ref) | is.na(n_new) | n_ref != n_new)
cat("\n=== Verificación: agregado programa-año == panel carrera-año (script 10) ===\n")
if (nrow(malos) > 0) { print(as.data.frame(malos)); stop("El panel de programa NO reproduce el agregado.") }
cat("   OK: reproduce exacto las", nrow(chk), "celdas carrera-año 2007-2019.\n")

# ---- Descriptivos -----------------------------------------------------------
cat("\n=== Tamaño del panel de programa (2007-2019) ===\n")
cat("  filas programa-año:", nrow(panel_prog), "\n")
cat("  programas únicos (carrera x inst):", nrow(distinct(panel_prog, carrera, cod_inst)), "\n")
cat("  instituciones:", n_distinct(panel_prog$cod_inst), "\n")

qf_inst <- panel_prog %>% filter(carrera == "QUIMICA Y FARMACIA") %>%
  group_by(cod_inst, inst) %>% summarise(primer = min(anio), ultimo = max(anio),
                                         m13 = sum(n_matricula_nueva[anio==2013]),
                                         m19 = sum(n_matricula_nueva[anio==2019]), .groups="drop") %>%
  arrange(primer)
cat("\n=== Instituciones con QF (2007-2019) ===\n")
print(as.data.frame(qf_inst), row.names = FALSE)

cat("\n=== Carreras del pool presentes en universidades con QF, por año ===\n")
univ_qf <- unique(panel_prog$cod_inst[panel_prog$carrera == "QUIMICA Y FARMACIA"])
print(panel_prog %>% filter(cod_inst %in% univ_qf) %>%
      group_by(anio) %>% summarise(n_univ = n_distinct(cod_inst),
                                   n_prog = n(), .groups="drop") %>% as.data.frame(), row.names = FALSE)

saveRDS(panel_prog, "data/processed/panel_matricula_programa_pool18.rds")
cat("\n[guardado] data/processed/panel_matricula_programa_pool18.rds\n")
