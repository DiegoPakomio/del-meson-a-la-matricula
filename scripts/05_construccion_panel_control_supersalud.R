library(readxl)
library(dplyr)
library(lubridate)
library(tidyr)

# Lee solo las columnas necesarias (fecha de inscripcion + grupo de
# habilitacion) de la hoja "Titulos" (~1.03M filas, ~758MB sin comprimir).
# Leer todas las 20 columnas satura memoria/tiempo innecesariamente: los
# datos personales (RUT, nombres, etc.) no se usan para el conteo agregado.
col_types <- c(rep("skip", 12), "date", "skip", "text", rep("skip", 5))

df <- read_excel(
  "data/raw/superintendencia_salud/base_control_2025.xlsx.xlsx",
  sheet = "Títulos",
  col_types = col_types
)
names(df) <- c("fecha_inscripcion", "grupo_habilitacion")

# Excluye 2009 (artefacto de creacion del registro, mismo patron que QF) y el
# ultimo anio si esta incompleto (fecha de extraccion del archivo: 2026-08-12).
anio_max_completo <- 2025

# Excluye volcado administrativo puntual: 11.323 de los 14.982 registros de
# Medicos Cirujanos en 2018 tienen la MISMA fecha exacta (2018-09-10), un
# volcado masivo de un solo dia (75% del ano), no titulacion organica.
# Verificado que no afecta a las otras profesiones control ese mismo dia
# (Enfermeros: 12, Odontologia: 0 ese dia).
fecha_volcado_medicina <- as.Date("2018-09-10")

mapa_profesion <- c(
  "Cirujanos Dentistas"                   = "Odontologia",
  "Enfermeros"                             = "Enfermeria",
  "Medicos Cirujanos"                      = "Medicina",
  "Farmaceuticos y Quimico Farmaceuticos"  = "Quimica y Farmacia"
)

df2 <- df %>%
  mutate(
    grupo_ascii = iconv(grupo_habilitacion, from = "UTF-8", to = "ASCII//TRANSLIT"),
    anio_inscripcion = year(fecha_inscripcion)
  ) %>%
  filter(grupo_ascii %in% names(mapa_profesion)) %>%
  mutate(profesion = mapa_profesion[grupo_ascii])

panel_control_supersalud <- df2 %>%
  filter(profesion != "Quimica y Farmacia") %>%
  filter(anio_inscripcion >= 2010, anio_inscripcion <= anio_max_completo) %>%
  filter(!(profesion == "Medicina" & as.Date(fecha_inscripcion) == fecha_volcado_medicina)) %>%
  count(profesion, anio_inscripcion, name = "n_inscripciones") %>%
  arrange(profesion, anio_inscripcion)

saveRDS(panel_control_supersalud, "data/processed/registro_control_supersalud_2010_2025.rds")

cat("=== Panel control guardado (data/processed/registro_control_supersalud_2010_2025.rds) ===\n")
print(panel_control_supersalud, n = 100)

# --- Validacion cruzada: QF dentro de este mismo archivo vs. panel QF original ---
qf_nuevo <- df2 %>%
  filter(profesion == "Quimica y Farmacia", anio_inscripcion >= 2010, anio_inscripcion <= 2024) %>%
  count(anio_inscripcion, name = "n_nuevo")

qf_original <- readRDS("data/processed/registro_qf_supersalud_2010_2024.rds") %>%
  rename(n_original = n_inscripciones)

comparacion_qf <- full_join(qf_original, qf_nuevo, by = "anio_inscripcion") %>%
  arrange(anio_inscripcion)

cat("\n=== Validacion cruzada QF: panel original vs. este archivo nuevo ===\n")
print(comparacion_qf, n = 20)
