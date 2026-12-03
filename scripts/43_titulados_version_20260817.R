# ==============================================================================
# 43_titulados_version_20260817.R
# Compara la versión de titulados que usa el proyecto (MINEDUC 20250718, años
# 2007-2024) con la versión republicada el 2026-09-07 (MINEDUC 20260817), que
# agrega 2025 y revisa años anteriores.
#
# MOTIVO: antes de pegar el 2025 nuevo a la serie vieja hay que saber si MINEDUC
# corrigió los años previos. El CSV de 2024 nuevo tiene 1.997 filas más que el
# viejo (304.727 vs. 302.730), una columna menos (`codigo_unico`) y dos columnas
# renombradas. Si la revisión toca las 18 carreras del pool, mezclar versiones
# crearía un quiebre artificial justo en el año que interesa.
#
# MÉTODO: se aplican a ambas versiones las MISMAS reglas de glosa -> carrera del
# script 30 (evaluadas desde ese script, no copiadas) y los mismos filtros
# (Pregrado, nivel profesional), y se comparan los conteos carrera x año.
# Ninguna de las columnas renombradas o eliminadas interviene en esos filtros.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(stringr); library(tidyr)})

# Reglas del script 30, leídas desde su fuente para no duplicarlas a mano
src <- readLines("scripts/30_titulados_pool18_event_study.R", encoding = "UTF-8")
eval(parse(text = src[21:77]))

leer <- function(path) {
  read.csv2(path, encoding = "Latin1", stringsAsFactors = FALSE) %>%
    mutate(anio = as.integer(cat_periodo)) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos) %>%
    count(anio, nomb_carrera, name = "n")
}

a_carrera <- function(glosas) {
  mapa <- glosas %>% distinct(nomb_carrera) %>%
    mutate(carrera = vapply(nomb_carrera, carrera_de, character(1)))
  col <- mapa %>% filter(str_detect(carrera, "COLISION"))
  if (nrow(col) > 0) { print(col); stop("Glosas asignadas a más de una carrera.") }
  glosas %>% left_join(mapa, by = "nomb_carrera") %>%
    filter(!is.na(carrera), carrera %in% carreras_principal) %>%
    group_by(carrera, anio) %>% summarise(n = sum(n), .groups = "drop")
}

viejo24 <- a_carrera(leer("data/raw/mineduc/20250718_Titulados_Ed_Superior_2024_WEB.csv"))
nuevo24 <- a_carrera(leer("data/raw/mineduc/version_20260907/20260817_Titulados_Ed_Superior_2024_WEB.csv"))
glosas25 <- leer("data/raw/mineduc/version_20260907/20260817_Titulados_Ed_Superior_2025_WEB.csv")
nuevo25 <- a_carrera(glosas25)

cmp <- full_join(viejo24 %>% select(carrera, viejo = n), nuevo24 %>% select(carrera, nuevo = n),
                 by = "carrera") %>%
  mutate(dif = nuevo - viejo, dif_pct = round(100 * dif / viejo, 2)) %>% arrange(desc(abs(dif_pct)))
cat("=== Titulados 2024 por carrera: versión 20250718 vs. 20260817 ===\n")
print(as.data.frame(cmp), row.names = FALSE)
cat(sprintf("\n  total pool 18: %d -> %d (%+d)\n", sum(cmp$viejo), sum(cmp$nuevo), sum(cmp$dif)))

# Glosas del 2025 que NO existían en la serie: cualquier programa nuevo o renombrado
# que las reglas no capturen quedaría fuera en silencio.
mapa_hist <- readRDS("data/processed/titulados_pool18_event_study.rds")
p_hist <- mapa_hist$panel
cat("\n=== Titulados 2025 por carrera (versión nueva) junto a 2023-2024 de la serie ===\n")
tab <- p_hist %>% filter(anio %in% 2022:2024) %>%
  pivot_wider(names_from = anio, values_from = n_titulados) %>%
  left_join(nuevo25 %>% select(carrera, `2025` = n), by = "carrera")
print(as.data.frame(tab), row.names = FALSE)

qf_glosas25 <- glosas25 %>% filter(str_detect(nomb_carrera, "FARMAC")) %>%
  mutate(asignada_a = vapply(nomb_carrera, carrera_de, character(1))) %>% arrange(desc(n))
cat("\n=== Glosas con 'FARMAC' en 2025 y a qué carrera las asignan las reglas ===\n")
print(as.data.frame(qf_glosas25), row.names = FALSE)

saveRDS(list(comparacion_2024 = cmp, titulados_2025 = nuevo25, glosas_farmac_2025 = qf_glosas25),
        "data/processed/titulados_version_20260817.rds")
cat("\n[guardado] data/processed/titulados_version_20260817.rds\n")
