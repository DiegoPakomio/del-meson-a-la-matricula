# ==============================================================================
# 03_event_study_matricula.R
# Event-study formal: efecto de la reforma de 2014 (Art. 129 A, Ley 20.724)
# sobre la matrícula de primer año de Química y Farmacia.
#
# Ventana: 2007-2019 (excluye pandemia y segunda ola de aperturas 2020-2024,
# ver justificación en 02_construccion_panel_matricula.R y discusión previa).
#
# Año base (omitido, referencia): 2013, el año inmediatamente anterior a la
# reforma. Todos los coeficientes se interpretan como la diferencia entre
# Química y Farmacia y el grupo control, relativa a esa diferencia en 2013.
# ==============================================================================

library(dplyr)
library(plm)
library(ggplot2)
library(broom)
library(stringr)

# ------------------------------------------------------------------------------
# 1. Preparar los datos
# ------------------------------------------------------------------------------

panel_matricula <- readRDS("data/processed/panel_matricula_2007_2024.rds")

panel_es <- panel_matricula %>%
  filter(anio <= 2019) %>%
  mutate(
    log_matricula = log(n_matricula_nueva),
    anio_relativo = anio - 2014
  )

# Construimos manualmente una dummy de interacción (tratamiento x año) para
# cada año relativo EXCEPTO -1 (2013, año base). Hacerlo a mano, en vez de
# dejar que R genere las dummies de una fórmula con factor(), evita que R
# omita automáticamente un año distinto al que queremos como referencia
# (esto es lo que salió mal en la primera versión del script: R excluyó 2019
# en vez de 2013, dejando todos los años "sin normalizar" a cero).
anios_relativos_usar <- setdiff(sort(unique(panel_es$anio_relativo)), -1)

for (ar in anios_relativos_usar) {
  nombre_var <- paste0("trat_x_t", ifelse(ar < 0, paste0("m", abs(ar)), paste0("p", ar)))
  panel_es[[nombre_var]] <- panel_es$tratamiento * as.integer(panel_es$anio_relativo == ar)
}

nombres_dummies <- paste0(
  "trat_x_t",
  ifelse(anios_relativos_usar < 0, paste0("m", abs(anios_relativos_usar)), paste0("p", anios_relativos_usar))
)

# ------------------------------------------------------------------------------
# 2. Modelo event-study
#
# log(matrícula) = efecto fijo de carrera + efecto fijo de año +
#                  (tratamiento x año_relativo) + error
#
# Los efectos fijos de carrera absorben cualquier diferencia de nivel entre
# carreras (ej. que Derecho tenga más matrícula que Química y Farmacia).
# Los efectos fijos de año absorben shocks que afectan a todas las carreras
# por igual en un año dado (ej. cambios en el sistema de admisión general).
# Lo que queda identificado en las interacciones es específico de Química y
# Farmacia, año por año, relativo a 2013.
# ------------------------------------------------------------------------------

pdata <- pdata.frame(panel_es, index = c("nomb_carrera", "anio"))

formula_event_study <- as.formula(
  paste("log_matricula ~", paste(nombres_dummies, collapse = " + "), "+ factor(anio)")
)

modelo_event_study <- plm(
  formula_event_study,
  data = pdata,
  model = "within",
  effect = "individual"
)

summary(modelo_event_study)

# ------------------------------------------------------------------------------
# 3. Extraer los coeficientes de interés (las interacciones tratamiento x año)
#    con sus errores estándar, para graficar
# ------------------------------------------------------------------------------

coeficientes <- tidy(modelo_event_study, conf.int = TRUE) %>%
  filter(str_detect(term, "^trat_x_t")) %>%
  mutate(
    signo = if_else(str_detect(term, "_tm"), -1, 1),
    numero = as.integer(str_extract(term, "\\d+$")),
    anio_relativo = signo * numero,
    anio = anio_relativo + 2014
  ) %>%
  select(-signo, -numero)

# Agregamos el año base (2013) con coeficiente 0 y sin intervalo, por definición
fila_base <- tibble(
  term = NA_character_, estimate = 0, std.error = 0,
  statistic = NA_real_, p.value = NA_real_,
  conf.low = 0, conf.high = 0,
  anio_relativo = -1, anio = 2013
)

coeficientes_completo <- bind_rows(coeficientes, fila_base) %>%
  arrange(anio)

print(coeficientes_completo, n = Inf)

# ------------------------------------------------------------------------------
# 4. Gráfico diagnóstico: coeficientes del event-study (SIN IC i.i.d.)
#
# Se muestran los coeficientes puntuales sin intervalos i.i.d., porque estos
# sobre-rechazan con pocos clusters y un solo tratado (ver script 08). La figura
# del MANUSCRITO —el plot placebo de Abadie con la inferencia válida por
# permutación— se genera en el script 08, que dispone de la matriz de
# permutación, para no crear una dependencia 03<-08 al correr en orden.
# ------------------------------------------------------------------------------

ggplot(coeficientes_completo, aes(anio, estimate)) +
  geom_hline(yintercept = 0, color = "grey50") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "black") +
  geom_line(color = "#B22222", alpha = 0.5) +
  geom_point(size = 2.5, color = "#B22222") +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(title = "Event-study de matrícula de QF: coeficientes relativos a 2013",
       subtitle = "Coeficientes puntuales; inferencia válida (permutación) en el script 08 / manuscrito.",
       x = "Año", y = "Diferencia log(matrícula) vs. control (relativa a 2013)",
       caption = "Se omiten los IC i.i.d. porque sobre-rechazan con pocos clusters. Ventana 2007-2019.") +
  theme_minimal(base_size = 12)

ggsave("output/figuras/event_study_coeficientes_matricula.png", width = 10, height = 6.5, dpi = 300)

# ------------------------------------------------------------------------------
# 5. Guardar resultados
# ------------------------------------------------------------------------------

saveRDS(modelo_event_study, "data/processed/modelo_event_study_matricula.rds")
saveRDS(coeficientes_completo, "data/processed/coeficientes_event_study_matricula.rds")

cat("\nModelo y coeficientes guardados en data/processed/\n")
