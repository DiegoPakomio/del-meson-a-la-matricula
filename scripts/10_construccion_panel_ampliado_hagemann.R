# ==============================================================================
# 10_construccion_panel_ampliado_hagemann.R
# Panel de MATRÍCULA de primer año para el POOL AMPLIADO (test de Hagemann 2025).
#
# Pool pre-especificado ex ante en docs/pool_control_hagemann_preespecificado.md
# (commit baaf3df). QF = único tratado; 17 controles. Reglas de medición
# resueltas por el chat de diseño (sesión 2026-08-15):
#   D0: foldear la cola LICENCIATURA en TODAS las carreras (spec principal).
#   D5: Tec. Médica = paraguas + TODAS las menciones, misma regla todos los años.
#   D6: Contador Auditor = agregado de las ~8 glosas núcleo.
#   D9: SIN Ing. en Alimentos. Trabajo Social solo como robustez (q=18).
#
# Filtros base idénticos a QF (script 02): Pregrado; nivel_carrera_1 profesional;
# primer año (anio_ing_carr_ori == cat_periodo). Excluye continuidad/prosecución/
# plan especial/PCE/PET/executive/etc. vía reglas de asignación explícitas.
#
# ESTE SCRIPT SOLO CONSTRUYE Y VERIFICA EL PANEL. No corre el test.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(stringr); library(tidyr)})

ruta_datos <- "data/raw/mineduc"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

# ------------------------------------------------------------------------------
# 1. Reglas de asignación de glosa -> carrera (explícitas y auditables)
# ------------------------------------------------------------------------------
# Helper: glosa base + su cola LICENCIATURA (con o sin coma). Captura el fold-in
# (D0) sin arrastrar menciones ("BASE MENCION ...") ni "BASE EN ...".
base_cola <- function(g, base) {
  g == base |
  startsWith(g, paste0(base, ", LICENCIATURA")) |
  startsWith(g, paste0(base, " LICENCIATURA"))
}

reglas <- list(
  "QUIMICA Y FARMACIA"          = function(g) base_cola(g, "QUIMICA Y FARMACIA"),
  "MEDICINA"                    = function(g) base_cola(g, "MEDICINA"),
  "ODONTOLOGIA"                 = function(g) base_cola(g, "ODONTOLOGIA"),
  "DERECHO"                     = function(g) base_cola(g, "DERECHO"),
  "INGENIERIA COMERCIAL"        = function(g) base_cola(g, "INGENIERIA COMERCIAL"),
  "INGENIERIA CIVIL INDUSTRIAL" = function(g) base_cola(g, "INGENIERIA CIVIL INDUSTRIAL"),
  "FONOAUDIOLOGIA"              = function(g) base_cola(g, "FONOAUDIOLOGIA"),
  "TERAPIA OCUPACIONAL"         = function(g) base_cola(g, "TERAPIA OCUPACIONAL"),
  "MEDICINA VETERINARIA"        = function(g) base_cola(g, "MEDICINA VETERINARIA"),
  "ARQUITECTURA"                = function(g) base_cola(g, "ARQUITECTURA"),
  "ENFERMERIA" = function(g) g %in% c(
    "ENFERMERIA", "ENFERMERIA, LICENCIATURA EN ENFERMERIA",
    "ENFERMERIA Y LICENCIATURA EN ENFERMERIA", "LICENCIATURA EN ENFERMERIA"),
  "KINESIOLOGIA" = function(g) g %in% c(
    "KINESIOLOGIA", "KINESIOLOGIA Y REHABILITACION",
    "KINESIOLOGIA, LICENCIATURA EN KINESIOLOGIA", "LICENCIATURA EN KINESIOLOGIA"),
  "NUTRICION Y DIETETICA" = function(g)
    g %in% c("NUTRICION Y DIETETICA", "NUTRICION DIETETICA", "NUTRICION Y DIETETICA CON MENCION") |
    startsWith(g, "NUTRICION Y DIETETICA, LICENCIATURA"),
  # D5: paraguas + TODAS las menciones. Excluye variantes de otra población.
  "TECNOLOGIA MEDICA" = function(g)
    startsWith(g, "TECNOLOGIA MEDICA") &
    !str_detect(g, "CONTINUIDAD|PROSECU|PLAN ESPECIAL|PCE|PET|P/E"),
  "OBSTETRICIA Y PUERICULTURA" = function(g)
    g %in% c("OBSTETRICIA Y PUERICULTURA", "OBSTETRICIA", "OBSTETRICIA Y NEONATOLOGIA") |
    startsWith(g, "OBSTETRICIA Y PUERICULTURA, LICENCIATURA"),
  "PSICOLOGIA" = function(g)
    g %in% c("PSICOLOGIA", "PSICOLOGIA / LICENCIATURA EN PSICOLOGIA") |
    startsWith(g, "PSICOLOGIA, LICENCIATURA"),
  # D6: las 8 glosas núcleo de Contador Auditor.
  "CONTADOR AUDITOR" = function(g) g %in% c(
    "CONTADOR AUDITOR", "AUDITORIA", "CONTADOR PUBLICO Y AUDITOR",
    "CONTADOR PUBLICO AUDITOR", "CONTADOR AUDITOR-CONTADOR PUBLICO",
    "CONTABILIDAD Y AUDITORIA", "CONTADOR PUBLICO Y CONTADOR AUDITOR",
    "CONTADOR AUDITOR/CONTADOR PUBLICO"),
  "INGENIERIA EN CONSTRUCCION" = function(g)
    g == "INGENIERIA EN CONSTRUCCION" |
    startsWith(g, "INGENIERIA EN CONSTRUCCION LICENCIADO") |
    startsWith(g, "INGENIERIA EN CONSTRUCCION, LICENCIA"),
  # Robustez (no principal): Trabajo Social -> q=18.
  "TRABAJO SOCIAL" = function(g)
    g %in% c("TRABAJO SOCIAL", "SERVICIO SOCIAL") |
    startsWith(g, "LICENCIATURA EN TRABAJO SOCIAL")
)

carrera_de <- function(g) {
  hits <- names(reglas)[vapply(reglas, function(f) isTRUE(f(g)), logical(1))]
  if (length(hits) == 0) return(NA_character_)
  if (length(hits) > 1)  return(paste0("**COLISION**:", paste(hits, collapse = "|")))
  hits
}

# ------------------------------------------------------------------------------
# 2. Leer crudos con los filtros base y asignar carrera
# ------------------------------------------------------------------------------
archivos <- list.files(ruta_datos,
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN\\.csv$", full.names = TRUE)

leer <- function(path) {
  d <- read.csv2(path, encoding = "Latin1", stringsAsFactors = FALSE)
  d %>%
    mutate(anio = as.integer(cat_periodo),
           anio_ing_carr_ori = as.integer(anio_ing_carr_ori)) %>%
    filter(nivel_global == "Pregrado",
           nivel_carrera_1 %in% niveles_validos,
           anio_ing_carr_ori == anio) %>%
    group_by(anio, nomb_carrera) %>%
    summarise(n = n(), .groups = "drop")
}

glosas_todas <- map_dfr(archivos, leer)

# Mapa glosa -> carrera (una sola vez por glosa única)
mapa <- glosas_todas %>% distinct(nomb_carrera) %>%
  mutate(carrera = vapply(nomb_carrera, carrera_de, character(1)))

# Chequeo de colisiones (una glosa no puede caer en dos carreras)
colisiones <- mapa %>% filter(str_detect(carrera, "COLISION"))
cat("=== Chequeo de colisiones glosa->carrera ===\n")
if (nrow(colisiones) > 0) { print(colisiones); stop("Hay glosas en 2+ carreras.") }
cat("   OK: ninguna glosa asignada a más de una carrera.\n\n")

# ------------------------------------------------------------------------------
# 3. Construir panel agregado carrera-año
# ------------------------------------------------------------------------------
panel <- glosas_todas %>%
  left_join(mapa, by = "nomb_carrera") %>%
  filter(!is.na(carrera)) %>%
  group_by(carrera, anio) %>%
  summarise(n_matricula_nueva = sum(n), n_glosas = n_distinct(nomb_carrera), .groups = "drop")

# n de glosas contribuyentes por carrera-año (verificación D5/D6: agregación estable)
cat("=== Nº de glosas que agregan por carrera-año (2007-2019) ===\n")
tab_glosas <- panel %>% filter(anio <= 2019) %>%
  select(carrera, anio, n_glosas) %>%
  pivot_wider(names_from = anio, values_from = n_glosas, values_fill = 0)
print(as.data.frame(tab_glosas), row.names = FALSE)

# ------------------------------------------------------------------------------
# 4. Verificación: matrícula por carrera-año (2007-2019) + continuidad
# ------------------------------------------------------------------------------
carreras_principal <- setdiff(names(reglas), "TRABAJO SOCIAL")
q_controles <- length(setdiff(carreras_principal, "QUIMICA Y FARMACIA"))

cat("\n=== Matrícula de primer año por carrera-año (POOL PRINCIPAL, 2007-2019) ===\n")
cat("   q =", q_controles, "controles + QF (tratada) =", q_controles + 1, "clusters\n\n")
wide <- panel %>% filter(carrera %in% carreras_principal, anio <= 2019) %>%
  select(carrera, anio, n_matricula_nueva) %>%
  pivot_wider(names_from = anio, values_from = n_matricula_nueva, values_fill = 0) %>%
  arrange(desc(`2013`))
print(as.data.frame(wide), row.names = FALSE)

# Chequeo de continuidad: ¿alguna carrera-año 2007-2019 sin datos (rompe la serie)?
esperado <- expand.grid(carrera = carreras_principal, anio = 2007:2019,
                        stringsAsFactors = FALSE)
faltantes <- anti_join(esperado,
  panel %>% filter(n_matricula_nueva > 0) %>% select(carrera, anio),
  by = c("carrera", "anio"))
cat("\n=== Continuidad de series 2007-2019 (huecos = rompen normalidad por cluster) ===\n")
if (nrow(faltantes) == 0) cat("   OK: todas las carreras tienen dato en cada año 2007-2019.\n") else {
  cat("   ATENCIÓN: carrera-años sin dato:\n"); print(faltantes, row.names = FALSE)
}

# Resumen por carrera
resumen_carr <- panel %>% filter(carrera %in% names(reglas)) %>%
  group_by(carrera) %>%
  summarise(total_0725 = sum(n_matricula_nueva),
            prom_anual_0719 = round(mean(n_matricula_nueva[anio <= 2019]), 0),
            anio_min = min(anio), anio_max = max(anio), .groups = "drop") %>%
  arrange(desc(total_0725))
cat("\n=== Resumen por carrera (incluye Trabajo Social = robustez) ===\n")
print(as.data.frame(resumen_carr), row.names = FALSE)

# ------------------------------------------------------------------------------
# 5. Guardar
# ------------------------------------------------------------------------------
saveRDS(panel, "data/processed/panel_matricula_ampliado_2007_2025.rds")
saveRDS(mapa,  "data/processed/mapa_glosa_carrera_ampliado.rds")
cat("\n[guardado] data/processed/panel_matricula_ampliado_2007_2025.rds\n")
cat("[guardado] data/processed/mapa_glosa_carrera_ampliado.rds\n")
