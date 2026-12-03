# ==============================================================================
# 54_figuras_reversion.R
# Figuras del paper para la comparación de reversión a la media (scripts 51 y 53). No estima
# nada nuevo: grafica las mismas unidades y grupos de comparación de esos scripts.
#
# Figura 9 (texto): primera preferencia indexada a 2012-2014 = 100, 2007-2019. QF = suma de sus
#   siete universidades incumbentes. Referencias: banda del percentil 10 al 90 y mediana de los
#   440 programas no QF balanceados, y mediana de los que cayeron y se recuperaron al menos 0,20
#   en log (grupo de la prueba 2 del script 51).
# Figura A5 (apéndice; antes A3 y A4): caída frente a alza de las carreras completas con al menos cuatro
#   universidades (script 53), con la regla de reversión estimada en las 30 no QF.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(stringr)
  library(ggplot2)
})

ANIOS <- 2007:2019
panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
normalizar <- function(x) {
  x <- toupper(stringi::stri_trans_general(x, "Latin-ASCII"))
  str_squish(str_replace(x, ",.*$", ""))
}
base <- panel %>%
  mutate(carrera_n = normalizar(carrera)) %>%
  group_by(universidad, carrera_n, anio) %>%
  summarise(pp = sum(post_primera, na.rm = TRUE), es_qf = any(es_qf), .groups = "drop") %>%
  group_by(universidad, carrera_n) %>% mutate(es_qf = any(es_qf)) %>% ungroup()
balance <- base %>%
  group_by(universidad, carrera_n, es_qf) %>%
  summarise(n_anios = n_distinct(anio), media_A = mean(pp[anio %in% 2007:2008]), .groups = "drop") %>%
  filter(n_anios == length(ANIOS), media_A >= 30)
unidades <- base %>% semi_join(balance, by = c("universidad", "carrera_n"))

# --- Figura 9 ---------------------------------------------------------------------------
# Dos referencias, porque cuentan cosas distintas: la banda y la mediana de TODOS los programas
# balanceados no QF (440), que muestran el ciclo común del sistema, y la mediana de los que
# cayeron y se recuperaron al menos 0,20 (grupo de la prueba 2 del script 51), que está
# seleccionada para subir después de 2014.
indices <- unidades %>%
  group_by(universidad, carrera_n, es_qf) %>%
  mutate(A = mean(pp[anio %in% 2007:2008]), B = mean(pp[anio %in% 2012:2014]),
         C = mean(pp[anio %in% 2018:2019]), caida = log(B) - log(A), alza = log(C) - log(B),
         indice = 100 * pp / B) %>% ungroup() %>%
  filter(!es_qf, is.finite(caida), is.finite(alza))
todos <- indices %>% group_by(anio) %>%
  summarise(p10 = quantile(indice, 0.10), mediana = median(indice), p90 = quantile(indice, 0.90), .groups = "drop")
revierten <- indices %>% filter(caida <= -0.20, alza >= 0.20) %>% group_by(anio) %>%
  summarise(mediana = median(indice), .groups = "drop")
n_todos <- n_distinct(paste(indices$universidad, indices$carrera_n))
n_rev <- n_distinct(paste(indices$universidad, indices$carrera_n)[indices$caida <= -0.20 & indices$alza >= 0.20])
qf <- unidades %>% filter(es_qf) %>% group_by(anio) %>% summarise(pp = sum(pp), .groups = "drop") %>%
  mutate(indice = 100 * pp / mean(pp[anio %in% 2012:2014]))
cat(sprintf("Figura 9: %d programas en total, %d que cayeron y se recuperaron\n", n_todos, n_rev))
print(todos %>% left_join(revierten %>% rename(mediana_revierten = mediana), by = "anio") %>%
        left_join(qf %>% select(anio, qf = indice), by = "anio") %>% mutate(across(-anio, round)) %>% as.data.frame())

f9 <- ggplot() +
  geom_ribbon(data = todos, aes(anio, ymin = p10, ymax = p90), fill = "grey90") +
  geom_line(data = todos, aes(anio, mediana), colour = "grey40", linewidth = 0.8) +
  geom_line(data = revierten, aes(anio, mediana), colour = "grey40", linewidth = 0.7, linetype = "dashed") +
  geom_hline(yintercept = 100, colour = "grey75", linewidth = 0.3) +
  geom_vline(xintercept = 2014.5, linetype = "dotted", colour = "grey20", linewidth = 0.5) +
  geom_line(data = qf, aes(anio, indice), colour = "#B22222", linewidth = 1.1) +
  geom_point(data = qf, aes(anio, indice), colour = "#B22222", size = 1.8) +
  annotate("text", x = 2019.2, y = qf$indice[qf$anio == 2019], label = "Química y\nFarmacia",
           colour = "#B22222", size = 4.6, hjust = 0, lineheight = 0.9) +
  annotate("text", x = 2019.2, y = todos$mediana[todos$anio == 2019], label = sprintf("Mediana de\n%d programas", n_todos),
           colour = "grey30", size = 4, hjust = 0, lineheight = 0.9) +
  annotate("text", x = 2019.2, y = revierten$mediana[revierten$anio == 2019] - 4,
           label = sprintf("Mediana de %d que\ncayeron y se\nrecuperaron", n_rev),
           colour = "grey30", size = 4, hjust = 0, lineheight = 0.9) +
  scale_x_continuous(breaks = ANIOS, expand = expansion(mult = c(0.02, 0.26))) +
  labs(x = "Año de admisión", y = "Primera preferencia (2012-2014 = 100)") +
  theme_minimal(base_size = 14) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/reversion_momento_qf_vs_programas.png", f9, width = 8.5, height = 5, dpi = 300)

# --- Figura A5 --------------------------------------------------------------------------
r53 <- readRDS("data/processed/reversion_carreras_completas.rds")
car <- r53$stats %>% filter(n_univ >= 4)
a <- r53$principal$a; r <- r53$principal$r
etiquetas <- car %>% filter(es_qf | carrera_n == "OBSTETRICIA Y PUERICULTURA") %>%
  mutate(etiqueta = if_else(es_qf, "Química y Farmacia", "Obstetricia y Puericultura"))
# IC95 de la regla de reversión. La regla se estima en las 30 carreras de
# referencia (QF excluida), así que la banda se construye sobre ESE ajuste y no
# sobre la nube completa. El refit reproduce exacto la a y la r guardadas.
mod_rev <- lm(alza ~ caida, data = r53$principal$ref)
rej_rev <- data.frame(caida = seq(min(car$caida), max(car$caida), length.out = 100))
banda_rev <- cbind(rej_rev, as.data.frame(
  predict(mod_rev, newdata = rej_rev, interval = "confidence", level = 0.95)))

fa3 <- ggplot(car, aes(caida, alza)) +
  geom_ribbon(data = banda_rev, aes(caida, ymin = lwr, ymax = upr),
              fill = "grey87", inherit.aes = FALSE) +
  geom_abline(intercept = a, slope = r, linetype = "dashed", colour = "grey40") +
  geom_point(data = filter(car, !es_qf), colour = "grey60", size = 2) +
  geom_point(data = filter(car, es_qf), colour = "#B22222", size = 3.2) +
  geom_text(data = etiquetas, aes(label = etiqueta), size = 4.4, vjust = -1,
            colour = if_else(etiquetas$es_qf, "#B22222", "grey25")) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.15))) +
  labs(x = "Caída de la primera preferencia, 2007-2008 a 2012-2014 (log)",
       y = "Alza, 2012-2014 a 2018-2019 (log)") +
  theme_minimal(base_size = 14) +
  theme(panel.grid.minor = element_blank())
ggsave("output/figuras/reversion_magnitud_carreras.png", fa3, width = 7, height = 4.6, dpi = 300)
cat("[guardado] output/figuras/reversion_momento_qf_vs_programas.png y reversion_magnitud_carreras.png\n")
