# ==============================================================================
# 06_event_study_supersalud.R
# Event-study formal: efecto de la reforma de 2014 (Art. 129 A, Ley 20.724)
# sobre las INSCRIPCIONES en el Registro Nacional de Prestadores Individuales
# de Salud (Superintendencia de Salud) de Química y Farmacia.
#
# La inscripción ocurre cuando el profesional ya se tituló y se registra para
# ejercer -- conceptualmente más cercana a TITULADOS (04) que a MATRÍCULA (03).
# Si hay efecto, se espera con el mismo tipo de rezago que en titulados
# (~5-6 años desde 2014), no inmediato.
#
# Ventana: 2010-2025 (panel orgánico construido en 07, con las 4 profesiones
# desde la misma fuente y hasta el mismo año).
# Año base (referencia): 2013, igual que en 03 y 04.
#
# IMPORTANTE (revisión post-diagnóstico, sesión 2026-08-13): la primera
# versión de este script combinaba dos paneles brutos (conteo simple por
# fecha de inscripción) y mostró pre-tendencia significativa y espuria
# (QF muy por debajo de los controles en 2010-2011). Se diagnosticó como
# backlog de digitalización del registro, limpiado a ritmos distintos por
# profesión -- ver comentario largo en 07_panel_supersalud_organico.R. Este
# script ahora usa el panel ORGÁNICO (filtrado por rezago fecha
# inscripción-fecha antecedente <= 1 año), construido en ese script.
#
# Control: Odontología, Enfermería, Medicina (solo 3 carreras -- la
# Superintendencia únicamente envió estas categorías para el grupo control;
# limitación adicional a documentar sobre el ya conocido problema de pocos
# clusters).
# ==============================================================================

library(dplyr)
library(plm)
library(ggplot2)
library(broom)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Cargar panel orgánico (ya combina tratamiento y control, ver script 07)
# ------------------------------------------------------------------------------

panel_supersalud <- readRDS("data/processed/panel_supersalud_organico_2010_2025.rds") %>%
  mutate(
    log_inscripciones = log(n_inscripciones),
    anio_relativo = anio - 2014
  ) %>%
  arrange(nomb_carrera, anio)

cat("=== Panel combinado: n de años por carrera (debe ser 15 para las 4) ===\n")
print(as.data.frame(count(panel_supersalud, nomb_carrera, name = "anios_con_datos")), row.names = FALSE)

# ------------------------------------------------------------------------------
# 2. Dummies de interacción tratamiento x año (a mano, excluyendo 2013 = base)
# ------------------------------------------------------------------------------

anios_relativos_usar <- setdiff(sort(unique(panel_supersalud$anio_relativo)), -1)

for (ar in anios_relativos_usar) {
  nombre_var <- paste0("trat_x_t", ifelse(ar < 0, paste0("m", abs(ar)), paste0("p", ar)))
  panel_supersalud[[nombre_var]] <- panel_supersalud$tratamiento * as.integer(panel_supersalud$anio_relativo == ar)
}

nombres_dummies <- paste0(
  "trat_x_t",
  ifelse(anios_relativos_usar < 0, paste0("m", abs(anios_relativos_usar)), paste0("p", anios_relativos_usar))
)

# ------------------------------------------------------------------------------
# 3. Modelo event-study (misma especificación que 03 y 04)
# ------------------------------------------------------------------------------

pdata_ss <- pdata.frame(panel_supersalud, index = c("nomb_carrera", "anio"))

formula_event_study_ss <- as.formula(
  paste("log_inscripciones ~", paste(nombres_dummies, collapse = " + "), "+ factor(anio)")
)

modelo_event_study_ss <- plm(
  formula_event_study_ss,
  data = pdata_ss,
  model = "within",
  effect = "individual"
)

summary(modelo_event_study_ss)

# ------------------------------------------------------------------------------
# 4. Extraer coeficientes
# ------------------------------------------------------------------------------

coeficientes_ss <- tidy(modelo_event_study_ss, conf.int = TRUE) %>%
  filter(str_detect(term, "^trat_x_t")) %>%
  mutate(
    signo = if_else(str_detect(term, "_tm"), -1, 1),
    numero = as.integer(str_extract(term, "\\d+$")),
    anio_relativo = signo * numero,
    anio = anio_relativo + 2014
  ) %>%
  select(-signo, -numero)

fila_base_ss <- tibble(
  term = NA_character_, estimate = 0, std.error = 0,
  statistic = NA_real_, p.value = NA_real_,
  conf.low = 0, conf.high = 0,
  anio_relativo = -1, anio = 2013
)

coeficientes_ss_completo <- bind_rows(coeficientes_ss, fila_base_ss) %>%
  arrange(anio)

print(coeficientes_ss_completo, n = Inf)

# ------------------------------------------------------------------------------
# 5. Gráfico
# ------------------------------------------------------------------------------

ggplot(coeficientes_ss_completo, aes(x = anio, y = estimate)) +
  geom_hline(yintercept = 0, linetype = "solid", color = "grey50") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "black") +
  geom_errorbar(aes(ymin = conf.low, ymax = conf.high), width = 0.2, color = "#B22222") +
  geom_point(size = 2.5, color = "#B22222") +
  geom_line(color = "#B22222", alpha = 0.4) +
  annotate("text", x = 2013.7, y = max(coeficientes_ss_completo$conf.high, na.rm = TRUE) * 0.9,
           label = "Reforma\nArt. 129 A", hjust = 0, size = 3.3) +
  scale_x_continuous(breaks = seq(2010, 2025, 2)) +
  labs(
    title = "Event-study: efecto de la reforma de 2014 sobre inscripciones de QF\nen el Registro Nacional de Prestadores (Superintendencia de Salud)",
    subtitle = "Panel orgánico (excluye backlog de digitalización). Coeficientes relativos a 2013 (año base), IC 95%",
    x = "Año", y = "Diferencia log(inscripciones) vs. carreras control\n(relativa a 2013)",
    caption = "Modelo: efectos fijos de profesión y de año. Ventana 2010-2025. Panel orgánico: excluye inscripciones con rezago\n(fecha inscripción - fecha antecedente) > 1 año y el volcado administrativo de Medicina 2018-09-10.\nControl: Odontología, Enfermería, Medicina (3 carreras, según disponibilidad de datos de Superintendencia)."
  ) +
  theme_minimal(base_size = 12)

ggsave("output/figuras/event_study_formal_supersalud_organico.png", width = 11, height = 6.5, dpi = 300)

# ------------------------------------------------------------------------------
# 6. Guardar
# ------------------------------------------------------------------------------

saveRDS(modelo_event_study_ss, "data/processed/modelo_event_study_supersalud_organico.rds")
saveRDS(coeficientes_ss_completo, "data/processed/coeficientes_event_study_supersalud_organico.rds")

cat("\nModelo y coeficientes guardados en data/processed/\n")
