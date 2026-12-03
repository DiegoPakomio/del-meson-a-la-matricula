# ==============================================================================
# 02_construccion_panel_matricula.R
# Construcción del panel de MATRÍCULA DE PRIMER AÑO 2007-2024
#
# A diferencia de titulados (rezago de 5-6 años entre decisión y observación),
# matrícula de primer año captura la decisión de entrar a la carrera de forma
# casi inmediata, lo que la hace el outcome más apropiado para el diseño DiD
# alrededor de la reforma de 2014 (Art. 129 A, Ley 20.724).
# ==============================================================================

library(dplyr)
library(purrr)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Carreras de interés (mismas 6 que en el panel de titulados, para consistencia)
# ------------------------------------------------------------------------------

ruta_datos <- "data/raw/mineduc"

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
# 2. Listar los archivos de Matrícula disponibles (2007-2025)
# ------------------------------------------------------------------------------

archivos_matricula <- list.files(
  ruta_datos,
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN\\.csv$",
  full.names = TRUE
)

cat("Archivos de matrícula encontrados:", length(archivos_matricula), "\n")

# ------------------------------------------------------------------------------
# 3. Función para leer y filtrar un archivo de un año
# ------------------------------------------------------------------------------

leer_y_filtrar_matricula <- function(path_archivo) {

  datos <- read.csv2(path_archivo, encoding = "Latin1", stringsAsFactors = FALSE)

  datos %>%
    mutate(
      anio               = as.integer(cat_periodo),
      anio_ing_carr_ori  = as.integer(anio_ing_carr_ori),
      # Normalización: Universidad de Chile usó un nombre distinto para la misma
      # carrera hasta 2013 ("QUIMICA Y FARMACIA, LICENCIATURA EN FARMACIA").
      # Sin esto, el filtro exacto de más abajo excluye silenciosamente esos años.
      nomb_carrera = if_else(
        nomb_carrera == "QUIMICA Y FARMACIA, LICENCIATURA EN FARMACIA",
        "QUIMICA Y FARMACIA",
        nomb_carrera
      )
    ) %>%
    filter(
      nivel_global == "Pregrado",
      nivel_carrera_1 %in% niveles_validos,
      nomb_carrera %in% carreras_interes,
      anio_ing_carr_ori == anio   # <- clave: solo matrícula de PRIMER año, no renovada
    ) %>%
    select(anio, nomb_carrera, nomb_inst, nivel_global, nivel_carrera_1, mrun)
    # select() acota a solo las columnas necesarias ANTES de unir los 19 años:
    # algunas columnas que no usamos (ej. costo_proceso_titulacion) vienen con
    # tipos de dato distintos entre archivos (texto en unos, número en otros),
    # lo que rompía bind_rows() si las manteníamos.
}

# ------------------------------------------------------------------------------
# 4. Leer todos los años y unirlos
# ------------------------------------------------------------------------------

matricula_completo <- map_dfr(archivos_matricula, leer_y_filtrar_matricula)

cat("\nAños cubiertos:\n")
print(range(matricula_completo$anio))

cat("\nCarreras encontradas:\n")
print(table(matricula_completo$nomb_carrera))

# ------------------------------------------------------------------------------
# 5. Construir el panel agregado: conteo de matrícula nueva por año-carrera
# ------------------------------------------------------------------------------

panel_matricula <- matricula_completo %>%
  group_by(anio, nomb_carrera) %>%
  summarise(n_matricula_nueva = n(), .groups = "drop") %>%
  arrange(nomb_carrera, anio)

balance_panel <- panel_matricula %>%
  count(nomb_carrera, name = "anios_con_datos")

cat("\nBalance del panel (máximo esperado, según años de archivos disponibles):\n")
print(balance_panel)

# ------------------------------------------------------------------------------
# 6. Marcar tratamiento y período para el diseño DiD / event-study
# ------------------------------------------------------------------------------

panel_matricula <- panel_matricula %>%
  mutate(
    tratamiento    = if_else(nomb_carrera == "QUIMICA Y FARMACIA", 1, 0),
    post_2014      = if_else(anio >= 2014, 1, 0),
    anio_relativo  = anio - 2014
  )

# ------------------------------------------------------------------------------
# 7. Guardar
# ------------------------------------------------------------------------------

saveRDS(panel_matricula, "data/processed/panel_matricula_2007_2024.rds")
# Guardamos también los microdatos filtrados (ya sin datos personales, solo
# año/carrera/institución/mrun) por si necesitamos desagregar por institución
# más adelante sin tener que releer los 19 CSV crudos de nuevo.
saveRDS(matricula_completo, "data/processed/matricula_microdatos_2007_2024.rds")

cat("\nPanel guardado en data/processed/panel_matricula_2007_2024.rds\n")
cat("Filas del panel final:", nrow(panel_matricula), "\n")
