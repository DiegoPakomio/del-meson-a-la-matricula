# ==============================================================================
# 42_titulados_covid_desfase.R
# ¿El coeficiente negativo de titulados en 2021 (β = −0,845, script 30) es un
# efecto de la pandemia sobre QF?
#
# MOTIVO: la revisión de Gemini (2026-08-24, to-do #2) propuso explicarlo por la
# suspensión de internados y prácticas de laboratorio en 2020-2021. Pero el β es
# QF RELATIVO al pool: un atraso general de egresos pega a todas las carreras y se
# cancela en la comparación. Para que la pandemia explique el coeficiente, QF
# tiene que haber sido afectada de forma DISTINTA que el resto. Esto lo mira.
#
# MÉTODO: descriptivo, sin modelo. Para cada carrera del pool de 18,
# log(titulados_t) − media de log(titulados) en 2017-2019, para 2019-2024.
# Grupos salud / no salud según CINE-F 13 (la misma partición del script 41).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr)})

p <- readRDS("data/processed/titulados_pool18_event_study.rds")$panel
salud <- readRDS("data/processed/sdid_pool_salud.rds")$salud
grupo <- function(c) ifelse(c == "QUIMICA Y FARMACIA", "QF", ifelse(c %in% salud, "salud", "no salud"))

base <- p %>% filter(anio %in% 2017:2019) %>% group_by(carrera) %>%
  summarise(b = mean(log(n_titulados)), .groups = "drop")
d <- p %>% filter(anio %in% 2019:2024) %>% left_join(base, by = "carrera") %>%
  mutate(dlog = log(n_titulados) - b, grupo = grupo(carrera))

cat("=== log(titulados_t) − media log 2017-2019, por carrera ===\n")
print(as.data.frame(d %>% select(grupo, carrera, anio, dlog) %>% mutate(dlog = round(dlog, 2)) %>%
  pivot_wider(names_from = anio, values_from = dlog) %>% arrange(grupo, carrera)), row.names = FALSE)

prom <- d %>% group_by(grupo, anio) %>% summarise(m = mean(dlog), .groups = "drop")
cat("\n=== Promedio por grupo ===\n")
print(as.data.frame(prom %>% mutate(m = round(m, 3)) %>% pivot_wider(names_from = anio, values_from = m)),
      row.names = FALSE)

rk <- d %>% filter(grupo != "no salud") %>% group_by(anio) %>%
  mutate(rank_en_salud = rank(dlog)) %>% filter(grupo == "QF") %>% select(anio, rank_en_salud)
cat("\n=== Rank de QF entre las 10 de salud (1 = la más negativa) ===\n")
print(as.data.frame(rk), row.names = FALSE)

saveRDS(list(desvios = d, promedios = prom, rank_qf_salud = rk),
        "data/processed/titulados_covid_desfase.rds")
cat("\n[guardado] data/processed/titulados_covid_desfase.rds\n")
