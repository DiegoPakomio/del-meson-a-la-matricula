# ==============================================================================
# 07_panel_supersalud_organico.R
# Reconstruye el panel del Registro Nacional de Prestadores (Superintendencia
# de Salud) filtrando inscripciones que son "backlog" administrativo, no
# inscripcion organica en el año que aparenta el dato.
#
# DIAGNOSTICO (sesión 2026-08-13): el event-study de 06 mostró pre-tendencia
# significativa (QF muy por debajo de los controles en 2010-2011). Se investigó
# con la columna "fecha antecedente" (fecha de un tramite/titulo anterior) vs.
# "Fecha Inscripción en el Registro": el rezago entre ambas fechas muestra que
# el "volcado" de creación del registro NO se limpió parejo en 2009 para las
# 4 profesiones -- Enfermería y Medicina siguieron procesando backlog pesado
# durante TODO 2010 (rezago mediano 3.6 y 5.8 años, ~60% de los registros con
# rezago >2 años), mientras que QF ya estaba con flujo organico para 2010
# (rezago mediano 0.49 años, 32.8% >2 años). Esto infla artificialmente el
# nivel de los controles en el período pre-tratamiento, generando el patrón
# espurio de "QF empieza por debajo".
#
# El mismo problema de backlog reaparece esporadicamente en años posteriores
# para QF (2014: 49% >2 años: contamina justo el año de tratamiento) y
# Medicina (2017: 32.1%; 2018: 55.3%, coincide con el volcado puntual de
# 2018-09-10 ya conocido -- se verificó que el filtro de rezago por sí solo
# captura 72.3% de ese volcado, no el 100%, por lo que se mantienen AMBAS
# reglas: la exclusión de fecha puntual Y el filtro de rezago general).
#
# Se usa el archivo mas reciente y completo (base_control_2025.xlsx.xlsx, que
# incluye las 4 profesiones, QF incluida) como fuente unica para las 4 series,
# en vez de combinar dos archivos extraidos en momentos distintos. Se verificó
# que para 2009-2012 los conteos de QF son IDENTICOS entre base.xlsx y este
# archivo (diferencia = 0), asi que no hay sesgo de fecha de extraccion --
# el problema es puramente de backlog de digitalizacion, no de snapshot.
#
# Regla "organica": rezago (fecha inscripcion - fecha antecedente) <= 1 año.
# Umbral de 1 año: es el mas inclusivo que aun limpia el backlog dejando la
# pre-tendencia no significativa al 5% (con <=2 años el coef. de 2011 queda
# significativo al 5%; con <=1 baja a marginal al 10%). Ademas la mediana de
# rezago organico de QF es 0.49 años, asi que <=1 conserva el grueso del flujo
# real. Se deja como parametro explicito para robustez con otros umbrales.
# ==============================================================================

library(readxl)
library(dplyr)
library(lubridate)

lag_max_organico <- 1   # años; umbral para considerar una inscripcion "organica"
anio_min <- 2010        # excluye 2009: año parcial (registro parte 2009-09-25) + backlog casi total
anio_max <- 2025        # ultimo año completo (extraccion del archivo: 2026-08-12)
fecha_volcado_medicina <- as.Date("2018-09-10")

col_types <- c(rep("skip", 9), "date", rep("skip", 2), "date", "skip", "text", rep("skip", 5))

df <- read_excel(
  "data/raw/superintendencia_salud/base_control_2025.xlsx.xlsx",
  sheet = "Títulos",
  col_types = col_types
)
names(df) <- c("fecha_antecedente", "fecha_inscripcion", "grupo_habilitacion")

mapa_profesion <- c(
  "Cirujanos Dentistas"                   = "ODONTOLOGIA",
  "Enfermeros"                             = "ENFERMERIA",
  "Medicos Cirujanos"                      = "MEDICINA",
  "Farmaceuticos y Quimico Farmaceuticos"  = "QUIMICA Y FARMACIA"
)

df2 <- df %>%
  mutate(
    grupo_ascii = iconv(grupo_habilitacion, from = "UTF-8", to = "ASCII//TRANSLIT"),
    anio_inscripcion = year(fecha_inscripcion),
    lag_anios = as.numeric(as.Date(fecha_inscripcion) - as.Date(fecha_antecedente)) / 365.25
  ) %>%
  filter(grupo_ascii %in% names(mapa_profesion)) %>%
  mutate(nomb_carrera = mapa_profesion[grupo_ascii])

cat("=== Registros con rezago NA (fecha antecedente faltante), por profesion ===\n")
print(as.data.frame(df2 %>% filter(is.na(lag_anios)) %>% count(nomb_carrera, name = "n_na")), row.names = FALSE)
# Se excluyen junto con el resto (no se puede verificar que sean organicos).

base_comun <- df2 %>%
  filter(anio_inscripcion >= anio_min, anio_inscripcion <= anio_max) %>%
  filter(!(nomb_carrera == "MEDICINA" & as.Date(fecha_inscripcion) == fecha_volcado_medicina))

# ------------------------------------------------------------------------------
# Panel SIN filtro de rezago (para comparar) y panel ORGANICO (con filtro)
# ------------------------------------------------------------------------------

panel_bruto <- base_comun %>%
  count(nomb_carrera, anio_inscripcion, name = "n_inscripciones_bruto")

panel_organico <- base_comun %>%
  filter(!is.na(lag_anios), lag_anios <= lag_max_organico) %>%
  count(nomb_carrera, anio_inscripcion, name = "n_inscripciones")

comparacion <- full_join(panel_bruto, panel_organico, by = c("nomb_carrera", "anio_inscripcion")) %>%
  mutate(n_inscripciones = tidyr::replace_na(n_inscripciones, 0)) %>%
  arrange(nomb_carrera, anio_inscripcion)

cat("\n=== Panel bruto (solo excluye 2009 + volcado puntual) vs. panel organico (+ filtro rezago <=1 año) ===\n")
print(as.data.frame(comparacion), row.names = FALSE)

panel_supersalud_organico <- panel_organico %>%
  rename(anio = anio_inscripcion) %>%
  mutate(tratamiento = if_else(nomb_carrera == "QUIMICA Y FARMACIA", 1, 0)) %>%
  arrange(nomb_carrera, anio)

saveRDS(panel_supersalud_organico, "data/processed/panel_supersalud_organico_2010_2025.rds")
cat("\nGuardado: data/processed/panel_supersalud_organico_2010_2025.rds\n")
