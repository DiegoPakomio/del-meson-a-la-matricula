# ==============================================================================
# 04_event_study_titulados.R
# Event-study formal: efecto de la reforma de 2014 (Art. 129 A, Ley 20.724)
# sobre TITULADOS de Química y Farmacia.
#
# A diferencia de matrícula (rezago corto, ventana truncada en 2019), aquí
# usamos el panel completo 2007-2024: como titularse toma ~5-6 años desde el
# ingreso, cualquier efecto de la reforma sobre matrícula (que vimos aparecer
# con fuerza recién en 2018-2019) debería reflejarse en titulados recién
# alrededor de 2022-2024.
#
# Año base (referencia): 2013, igual que en el event-study de matrícula.
# ==============================================================================

library(dplyr)
library(plm)
library(ggplot2)
library(broom)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Preparar los datos
# ------------------------------------------------------------------------------

panel_titulados <- readRDS("data/processed/panel_titulados_2007_2024.rds")

panel_es_tit <- panel_titulados %>%
  mutate(
    log_titulados = log(n_titulados),
    anio_relativo = anio - 2014
  )

# Construimos las dummies de interacción a mano (misma lógica que en
# 03_event_study_matricula.R), excluyendo 2013 (anio_relativo = -1) como base.
anios_relativos_usar <- setdiff(sort(unique(panel_es_tit$anio_relativo)), -1)

for (ar in anios_relativos_usar) {
  nombre_var <- paste0("trat_x_t", ifelse(ar < 0, paste0("m", abs(ar)), paste0("p", ar)))
  panel_es_tit[[nombre_var]] <- panel_es_tit$tratamiento * as.integer(panel_es_tit$anio_relativo == ar)
}

nombres_dummies <- paste0(
  "trat_x_t",
  ifelse(anios_relativos_usar < 0, paste0("m", abs(anios_relativos_usar)), paste0("p", anios_relativos_usar))
)

# ------------------------------------------------------------------------------
# 2. Modelo event-study (misma especificación que matrícula)
# ------------------------------------------------------------------------------

pdata_tit <- pdata.frame(panel_es_tit, index = c("nomb_carrera", "anio"))

formula_event_study_tit <- as.formula(
  paste("log_titulados ~", paste(nombres_dummies, collapse = " + "), "+ factor(anio)")
)

modelo_event_study_tit <- plm(
  formula_event_study_tit,
  data = pdata_tit,
  model = "within",
  effect = "individual"
)

summary(modelo_event_study_tit)

# ------------------------------------------------------------------------------
# 3. Extraer coeficientes
# ------------------------------------------------------------------------------

coeficientes_tit <- tidy(modelo_event_study_tit, conf.int = TRUE) %>%
  filter(str_detect(term, "^trat_x_t")) %>%
  mutate(
    signo = if_else(str_detect(term, "_tm"), -1, 1),
    numero = as.integer(str_extract(term, "\\d+$")),
    anio_relativo = signo * numero,
    anio = anio_relativo + 2014
  ) %>%
  select(-signo, -numero)

fila_base_tit <- tibble(
  term = NA_character_, estimate = 0, std.error = 0,
  statistic = NA_real_, p.value = NA_real_,
  conf.low = 0, conf.high = 0,
  anio_relativo = -1, anio = 2013
)

coeficientes_tit_completo <- bind_rows(coeficientes_tit, fila_base_tit) %>%
  arrange(anio)

print(coeficientes_tit_completo, n = Inf)

# ------------------------------------------------------------------------------
# 4. Gráfico
# ------------------------------------------------------------------------------

ggplot(coeficientes_tit_completo, aes(x = anio, y = estimate)) +
  annotate("rect", xmin = 2019.5, xmax = 2020.5, ymin = -Inf, ymax = Inf,
           fill = "grey85", alpha = 0.6) +
  geom_hline(yintercept = 0, linetype = "solid", color = "grey50") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "black") +
  geom_errorbar(aes(ymin = conf.low, ymax = conf.high), width = 0.2, color = "#2166AC") +
  geom_point(size = 2.5, color = "#2166AC") +
  geom_line(color = "#2166AC", alpha = 0.4) +
  annotate("text", x = 2013.7, y = max(coeficientes_tit_completo$conf.high, na.rm = TRUE) * 0.9,
           label = "Reforma\nArt. 129 A", hjust = 0, size = 3.3) +
  annotate("text", x = 2020, y = min(coeficientes_tit_completo$conf.low, na.rm = TRUE) * 0.9,
           label = "Pandemia", size = 3, color = "grey40") +
  scale_x_continuous(breaks = seq(2007, 2024, 2)) +
  labs(
    title = "Event-study: efecto de la reforma de 2014 sobre TITULADOS de Química y Farmacia",
    subtitle = "Coeficientes relativos a 2013 (año base), con intervalo de confianza al 95%",
    x = "Año", y = "Diferencia log(titulados) vs. carreras control\n(relativa a 2013)",
    caption = "Modelo: efectos fijos de carrera y de año. Ventana 2007-2024 (mayor rezago que matrícula)."
  ) +
  theme_minimal(base_size = 12)

ggsave("output/figuras/event_study_formal_titulados.png", width = 11, height = 6.5, dpi = 300)

# ------------------------------------------------------------------------------
# 5. Guardar
# ------------------------------------------------------------------------------

saveRDS(modelo_event_study_tit, "data/processed/modelo_event_study_titulados.rds")
saveRDS(coeficientes_tit_completo, "data/processed/coeficientes_event_study_titulados.rds")

cat("\nModelo y coeficientes guardados en data/processed/\n")
