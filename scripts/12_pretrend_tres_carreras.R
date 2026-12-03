# ==============================================================================
# 12_pretrend_tres_carreras.R
# Diagnóstico de pendientes PRE-2014 de las tres carreras que compiten por el
# rank 1 en el test de Hagemann: Química y Farmacia (tratamiento), Obstetricia
# y Puericultura, y Terapia Ocupacional (los dos controles que superan/rozan a
# QF con el pool ampliado).
#
# Objetivo: NO es un DiD (que agruparía controles), sino ver LADO A LADO la
# trayectoria de cada carrera y cuantificar su pendiente en el pre-período
# (2007-2013), para decidir si Obstetricia y TO son contrafactuales válidos o
# controles contaminados por su propia expansión previa a la reforma.
#
# Tres salidas:
#   (1) Pendiente pre-reforma de cada carrera (log-crecimiento anual), 2007-2013.
#   (2) Test formal de igualdad de pendientes pre-reforma vs. QF (interacción).
#   (3) Figura event-study: log(matrícula) normalizado a 2013 = 0, 2007-2019.
#
# Base = 2013 (último año pre-tratamiento), consistente con el resto del proyecto.
# Diagnóstico: NO toca el pool preespecificado ni reemplaza ningún resultado.
# ==============================================================================

library(dplyr)
library(tidyr)
library(ggplot2)
library(broom)

# ------------------------------------------------------------------------------
# 1. Datos: panel ampliado, tres carreras, log-matrícula normalizada a 2013
# ------------------------------------------------------------------------------

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

sel <- c("QUIMICA Y FARMACIA", "OBSTETRICIA Y PUERICULTURA", "TERAPIA OCUPACIONAL")

d <- panel %>%
  filter(carrera %in% sel, anio <= 2019) %>%          # ventana causal del proyecto
  select(carrera, anio, n_matricula_nueva) %>%
  mutate(log_m = log(n_matricula_nueva))

# valor log en 2013 por carrera, para normalizar (event-study "casero")
base_2013 <- d %>% filter(anio == 2013) %>% select(carrera, log_m_2013 = log_m)

d <- d %>%
  left_join(base_2013, by = "carrera") %>%
  mutate(log_m_norm = log_m - log_m_2013,             # 2013 = 0 por construcción
         etiqueta = recode(carrera,
           "QUIMICA Y FARMACIA"         = "Química y Farmacia (tratamiento)",
           "OBSTETRICIA Y PUERICULTURA" = "Obstetricia y Puericultura",
           "TERAPIA OCUPACIONAL"        = "Terapia Ocupacional"))

# ------------------------------------------------------------------------------
# 2. (1) Pendiente pre-reforma de cada carrera (2007-2013)
#    OLS de log(matrícula) sobre el año; la pendiente = crecimiento log anual
#    promedio antes de la reforma. n = 7 puntos por carrera.
# ------------------------------------------------------------------------------

pre <- d %>% filter(anio <= 2013) %>%
  mutate(t = anio - 2013)                             # t = 0 en 2013

pendientes <- pre %>%
  group_by(carrera) %>%
  do(tidy(lm(log_m ~ t, data = .))) %>%
  filter(term == "t") %>%
  transmute(carrera,
            pendiente_log_anual = round(estimate, 4),
            se = round(std.error, 4),
            pct_anual_aprox = round((exp(estimate) - 1) * 100, 1),
            p_value = round(p.value, 4)) %>%
  ungroup()

cat("=== (1) Pendiente PRE-reforma 2007-2013 (log-crecimiento anual) ===\n")
print(as.data.frame(pendientes), row.names = FALSE)

# ------------------------------------------------------------------------------
# 3. (2) Test formal: ¿difieren las pendientes pre-reforma de Obst y TO vs QF?
#    Modelo conjunto sobre 2007-2013 con QF como referencia:
#      log_m = a_carrera + b*t + g_Obst*(t x Obst) + g_TO*(t x TO)
#    Los coeficientes de interacción SON la diferencia de pendiente vs. QF.
# ------------------------------------------------------------------------------

pre <- pre %>%
  mutate(carrera = relevel(factor(carrera), ref = "QUIMICA Y FARMACIA"))

m_slopes <- lm(log_m ~ carrera + t + t:carrera, data = pre)

cat("\n=== (2) Test de igualdad de pendientes pre-reforma vs. QF ===\n")
cat("(coef 't' = pendiente de QF; 'carreraX:t' = cuánto MÁS empinada que QF)\n\n")
print(tidy(m_slopes) %>%
        filter(term == "t" | grepl(":t$|^t:", term) | grepl("carrera.*:t", term)) %>%
        mutate(across(where(is.numeric), ~round(., 4))) %>%
        as.data.frame(), row.names = FALSE)

# ------------------------------------------------------------------------------
# 4. (3) Figura event-study: log(matrícula) normalizado a 2013 = 0, 2007-2019
# ------------------------------------------------------------------------------

col_map <- c("Química y Farmacia (tratamiento)" = "#B22222",
             "Obstetricia y Puericultura"       = "#2166AC",
             "Terapia Ocupacional"              = "#E08214")

g <- ggplot(d, aes(anio, log_m_norm, color = etiqueta)) +
  geom_hline(yintercept = 0, color = "grey60") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "black") +
  geom_line(linewidth = 1) +
  geom_point(size = 2.2) +
  annotate("text", x = 2013.4, y = min(d$log_m_norm), hjust = 1, size = 3.2,
           label = "Reforma\nArt. 129 A") +
  scale_color_manual(values = col_map, name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(
    title = "Trayectoria de matrícula: QF vs. los dos controles que la superan en Hagemann",
    subtitle = "log(matrícula de primer año) normalizado a 2013 = 0. Las pendientes ANTES de 2013.5 son la pre-tendencia.",
    x = "Año", y = "log(matrícula) relativo a 2013",
    caption = "Panel ampliado MINEDUC. Ventana 2007-2019. QF plana pre-2014; Obstetricia y TO en expansión previa."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")

ggsave("output/figuras/pretrend_tres_carreras.png", g, width = 10, height = 6.5, dpi = 300)

cat("\nFigura guardada en output/figuras/pretrend_tres_carreras.png\n")
