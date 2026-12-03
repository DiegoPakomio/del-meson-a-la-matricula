# ==============================================================================
# 01_construccion_panel.R
# Construcción del panel de titulados 2007-2024 para el análisis de
# pisos de demanda regulatorios (Art. 129 A, Ley 20.724, reforma 2014)
#
# Outcome: número de titulados por año-carrera (2007-2024)
# Carreras: Química y Farmacia (tratamiento) vs. Ingeniería Comercial,
#           Medicina, Derecho, Ingeniería Civil Industrial, Odontología (control)
# ==============================================================================

library(dplyr)
library(purrr)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Definir carreras de interés y ruta de datos crudos
# ------------------------------------------------------------------------------

ruta_titulados <- "data/raw/mineduc"

carreras_interes <- c(
  "INGENIERIA COMERCIAL",
  "MEDICINA",
  "DERECHO",
  "INGENIERIA CIVIL INDUSTRIAL",
  "QUIMICA Y FARMACIA",
  "ODONTOLOGIA"
)

niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

# ------------------------------------------------------------------------------
# 2. Listar todos los archivos de Titulados 2007-2024
# ------------------------------------------------------------------------------

archivos_titulados <- list.files(
  ruta_titulados,
  pattern = "^20250718_Titulados_Ed_Superior_.*\\.csv$",
  full.names = TRUE
)

if (length(archivos_titulados) != 18) {
  warning(
    "Se esperaban 18 archivos de Titulados (2007-2024), se encontraron ",
    length(archivos_titulados), ". Revisa la ruta o los nombres de archivo."
  )
}

# ------------------------------------------------------------------------------
# 3. Función para leer y filtrar un archivo de un año
# ------------------------------------------------------------------------------

leer_y_filtrar_titulados <- function(path_archivo) {

  anio_archivo <- str_extract(basename(path_archivo), "(\\d{4})_WEB\\.csv$")
  anio_archivo <- str_extract(anio_archivo, "\\d{4}")

  datos <- read.csv2(path_archivo, encoding = "Latin1", stringsAsFactors = FALSE)

  datos <- datos %>%
    mutate(
      # Normalización: Universidad de Chile usó un nombre distinto para la misma
      # carrera hasta 2013 ("QUIMICA Y FARMACIA, LICENCIATURA EN FARMACIA").
      # Sin esto, el filtro exacto de más abajo excluye silenciosamente esos años.
      nomb_carrera = if_else(
        nomb_carrera == "QUIMICA Y FARMACIA, LICENCIATURA EN FARMACIA",
        "QUIMICA Y FARMACIA",
        nomb_carrera
      )
    )

  datos_filtrados <- datos %>%
    filter(
      nivel_global == "Pregrado",
      nivel_carrera_1 %in% niveles_validos,
      nomb_carrera %in% carreras_interes
    ) %>%
    mutate(anio = as.integer(cat_periodo)) %>%
    mutate(anio = if_else(is.na(anio), as.integer(anio_archivo), anio))

  datos_filtrados
}

# ------------------------------------------------------------------------------
# 4. Leer todos los años y unirlos
# ------------------------------------------------------------------------------

titulados_completo <- map_dfr(archivos_titulados, leer_y_filtrar_titulados)

cat("Años cubiertos:\n")
print(range(titulados_completo$anio))

cat("\nCarreras encontradas:\n")
print(table(titulados_completo$nomb_carrera))

cat("\nObservaciones por año (total, todas las carreras):\n")
print(table(titulados_completo$anio))

# ------------------------------------------------------------------------------
# 5. Construir el panel agregado: conteo de titulados por año-carrera
# ------------------------------------------------------------------------------

panel_titulados <- titulados_completo %>%
  group_by(anio, nomb_carrera) %>%
  summarise(n_titulados = n(), .groups = "drop") %>%
  arrange(nomb_carrera, anio)

balance_panel <- panel_titulados %>%
  count(nomb_carrera, name = "anios_con_datos")

cat("\nBalance del panel (máximo esperado = 18 años):\n")
print(balance_panel)

# ------------------------------------------------------------------------------
# 6. Marcar el período de tratamiento para el diseño DiD
# ------------------------------------------------------------------------------

panel_titulados <- panel_titulados %>%
  mutate(
    tratamiento = if_else(nomb_carrera == "QUIMICA Y FARMACIA", 1, 0),
    post_2014   = if_else(anio >= 2014, 1, 0),
    anio_relativo = anio - 2014
  )

# ------------------------------------------------------------------------------
# 7. Guardar el panel construido y los microdatos filtrados
# ------------------------------------------------------------------------------

saveRDS(panel_titulados, "data/processed/panel_titulados_2007_2024.rds")
saveRDS(titulados_completo, "data/processed/titulados_microdatos_2007_2024.rds")

cat("\nPanel guardado en data/processed/panel_titulados_2007_2024.rds\n")
cat("Filas del panel final:", nrow(panel_titulados), "\n")
