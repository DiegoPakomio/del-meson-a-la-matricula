# ==============================================================================
# 13_pretrend_pool_completo.R
# Extiende el diagnóstico de pre-tendencia (script 12) a TODO el pool de
# Hagemann: QF (tratada) + 17 controles + Trabajo Social (robustez q=18) = 19
# carreras del panel ampliado (fold-in D0/D5/D6/D9 ya aplicado en script 10).
#
# Pregunta: ¿la pre-tendencia empinada de Obstetricia y TO es un rasgo puntual,
# o es SISTÉMICO de las carreras de salud del pool? Y: ¿las carreras que superan
# o rozan a QF en el θ̂ de Hagemann son justamente las de mayor pre-tendencia?
#
# Salidas:
#   (1) Pendiente pre-reforma 2007-2013 de las 19 carreras, rankeada.
#   (2) Comparación de pendiente media: grupo salud vs. no-salud.
#   (3) Cruce pre-tendencia (2007-2013) vs. θ̂ Hagemann 2019 (base media 2010-13),
#       con rank de cada uno + figura de dispersión.
#
# Diagnóstico: NO toca el pool preespecificado ni ningún resultado del test.
# ==============================================================================

library(dplyr)
library(tidyr)
library(ggplot2)
library(broom)

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

# Clasificación salud / no-salud según los tiers preespecificados
# (Tier A + Medicina + Odontología + QF = salud; 5 originales no-salud + Tier B
#  + Trabajo Social = no-salud). Ver docs/pool_control_hagemann_preespecificado.md
salud <- c("QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","ENFERMERIA",
           "KINESIOLOGIA","NUTRICION Y DIETETICA","TECNOLOGIA MEDICA",
           "FONOAUDIOLOGIA","TERAPIA OCUPACIONAL","MEDICINA VETERINARIA",
           "OBSTETRICIA Y PUERICULTURA")

d <- panel %>%
  filter(anio <= 2019) %>%
  select(carrera, anio, m = n_matricula_nueva) %>%
  mutate(log_m = log(m),
         grupo = if_else(carrera %in% salud, "Salud", "No-salud"),
         es_qf = carrera == "QUIMICA Y FARMACIA")

# ------------------------------------------------------------------------------
# (1) Pendiente pre-reforma 2007-2013 por carrera
# ------------------------------------------------------------------------------
pre <- d %>% filter(anio <= 2013) %>% mutate(t = anio - 2013)

pendientes <- pre %>%
  group_by(carrera, grupo) %>%
  do(tidy(lm(log_m ~ t, data = .))) %>%
  filter(term == "t") %>%
  ungroup() %>%
  transmute(carrera, grupo,
            pend_log_anual = estimate,
            se = std.error,
            pct_anual = (exp(estimate) - 1) * 100,
            p_value = p.value) %>%
  arrange(desc(pend_log_anual)) %>%
  mutate(rank_pretrend = row_number())

cat("=== (1) Pendiente PRE-reforma 2007-2013, 19 carreras (ordenado desc) ===\n")
print(pendientes %>%
        mutate(across(c(pend_log_anual, se, pct_anual, p_value), ~round(., 3))) %>%
        as.data.frame(), row.names = FALSE)

# ------------------------------------------------------------------------------
# (2) Pendiente media: salud vs no-salud
# ------------------------------------------------------------------------------
cat("\n=== (2) Pendiente pre-reforma media por grupo ===\n")
resumen_grupo <- pendientes %>% group_by(grupo) %>%
  summarise(n = n(),
            pend_media = round(mean(pend_log_anual), 3),
            pct_anual_medio = round((exp(mean(pend_log_anual)) - 1) * 100, 1),
            .groups = "drop")
print(as.data.frame(resumen_grupo), row.names = FALSE)

qf_pend <- pendientes$pend_log_anual[pendientes$carrera == "QUIMICA Y FARMACIA"]
cat(sprintf("\nQF: pendiente %.3f (%.1f%%/año), rank %d de 19 en pre-tendencia.\n",
            qf_pend, (exp(qf_pend) - 1) * 100,
            pendientes$rank_pretrend[pendientes$carrera == "QUIMICA Y FARMACIA"]))

# ------------------------------------------------------------------------------
# (3) Cruce con θ̂ de Hagemann 2019 (base = media log 2010-2013)
# ------------------------------------------------------------------------------
base_mean <- d %>% filter(anio >= 2010, anio <= 2013) %>%
  group_by(carrera) %>% summarise(base = mean(log_m), .groups = "drop")

theta19 <- d %>% filter(anio == 2019) %>%
  select(carrera, log_m_2019 = log_m) %>%
  left_join(base_mean, by = "carrera") %>%
  mutate(theta_2019 = log_m_2019 - base) %>%
  arrange(desc(theta_2019)) %>%
  mutate(rank_theta = row_number())

cruce <- pendientes %>%
  select(carrera, grupo, pend_log_anual, rank_pretrend) %>%
  left_join(theta19 %>% select(carrera, theta_2019, rank_theta), by = "carrera") %>%
  arrange(rank_theta)

cat("\n=== (3) θ̂ Hagemann 2019 vs. pre-tendencia (ordenado por rank θ̂) ===\n")
print(cruce %>%
        mutate(pend_log_anual = round(pend_log_anual, 3),
               theta_2019 = round(theta_2019, 3)) %>%
        as.data.frame(), row.names = FALSE)

cat(sprintf("\nCorrelación (pendiente pre-2013, θ̂ 2019) = %.2f\n",
            cor(cruce$pend_log_anual, cruce$theta_2019)))

# ------------------------------------------------------------------------------
# Figura: dispersión pre-tendencia vs θ̂ 2019
# ------------------------------------------------------------------------------
cruce_fig <- cruce %>%
  mutate(etq = tools::toTitleCase(tolower(carrera)),
         resalta = if_else(carrera == "QUIMICA Y FARMACIA", "QF", grupo),
         es_qf = carrera == "QUIMICA Y FARMACIA")

g <- ggplot(cruce_fig, aes(pend_log_anual, theta_2019)) +
  geom_smooth(method = "lm", se = FALSE, color = "grey70", linewidth = 0.6) +
  geom_point(aes(color = resalta, size = es_qf)) +
  geom_text(aes(label = etq), size = 2.7, vjust = -0.8, check_overlap = TRUE) +
  scale_color_manual(values = c("QF" = "#B22222", "Salud" = "#2166AC",
                                "No-salud" = "grey55"), name = NULL) +
  scale_size_manual(values = c(`FALSE` = 2.2, `TRUE` = 4), guide = "none") +
  labs(
    title = "Pre-tendencia (2007-2013) vs. salto de matrícula θ̂ 2019 (Hagemann)",
    subtitle = "Cada punto es una carrera del pool. QF salta alto pese a partir de una pre-tendencia casi plana.",
    x = "Pendiente pre-reforma 2007-2013 (log-crecimiento anual)",
    y = "θ̂ 2019 (log matrícula vs. base media 2010-2013)",
    caption = "Panel ampliado MINEDUC, pool Hagemann q=18. Correlación positiva = θ̂ premia a las carreras ya en expansión."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")

ggsave("output/figuras/pretrend_vs_theta_pool.png", g, width = 10.5, height = 7, dpi = 300)
cat("\nFigura guardada en output/figuras/pretrend_vs_theta_pool.png\n")
