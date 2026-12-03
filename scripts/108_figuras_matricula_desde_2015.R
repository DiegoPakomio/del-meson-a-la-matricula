# ==============================================================================
# 108_figuras_matricula_desde_2015.R
# Figuras de comparación del SDID de matrícula con tratamiento desde 2014 (preregistrado) y desde 2015
# (criterio aaa3c84): QF y su contrafactual, y brechas de QF y de los 17 placebos. Lee el .rds del script
# 104; no estima nada.
# ==============================================================================
suppressMessages({library(dplyr); library(ggplot2)})
r <- readRDS("data/processed/matricula_desde_2015_nucleo.rds")
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera == "QUIMICA Y FARMACIA", anio %in% 2007:2019) |> arrange(anio)
obs <- log(panel$n_matricula_nueva); names(obs) <- panel$anio
g14 <- r$gaps_2014$QF; g15 <- r$gaps$QF
niv <- bind_rows(
  data.frame(version = "Antes: tratamiento desde 2014", anio = 2007:2019,
             QF = exp(obs), CF = exp(obs - g14[as.character(2007:2019)])),
  data.frame(version = "Después: tratamiento desde 2015", anio = 2007:2019,
             QF = exp(obs), CF = exp(obs - g15[as.character(2007:2019)]))) |>
  tidyr::pivot_longer(c(QF, CF), names_to = "serie", values_to = "m") |>
  mutate(serie = recode(serie, QF = "Química y Farmacia", CF = "Contrafactual sintético"))
corte <- data.frame(version = c("Antes: tratamiento desde 2014", "Después: tratamiento desde 2015"), x = c(2013.5, 2014.5))
coma <- function(x) format(x, decimal.mark = ",", big.mark = ".")
p1 <- ggplot(niv, aes(anio, m, color = serie, linetype = serie)) +
  geom_vline(data = corte, aes(xintercept = x), linetype = "dashed", color = "grey50") +
  geom_line(linewidth = 1) + geom_point(size = 1.4) + facet_wrap(~ version) +
  scale_color_manual(values = c("Química y Farmacia" = "#B22222", "Contrafactual sintético" = "grey45"), name = NULL) +
  scale_linetype_manual(values = c("Química y Farmacia" = "solid", "Contrafactual sintético" = "22"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = coma) +
  labs(x = NULL, y = "Matrícula de primer año") +
  theme_minimal(base_size = 11) + theme(legend.position = "top", legend.justification = "left",
                                        panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"))
gl <- function(lst, v) bind_rows(lapply(lst, function(g) data.frame(anio = as.integer(names(g)), gap = as.numeric(g))), .id = "unidad") |>
  mutate(version = v)
gaps <- bind_rows(gl(r$gaps_2014, "Antes: tratamiento desde 2014"), gl(r$gaps, "Después: tratamiento desde 2015"))
p2 <- ggplot() + geom_hline(yintercept = 0, color = "grey70") +
  geom_vline(data = corte, aes(xintercept = x), linetype = "dashed", color = "grey50") +
  geom_line(data = filter(gaps, unidad != "QF"), aes(anio, gap, group = unidad), color = "grey75", linewidth = 0.4) +
  geom_line(data = filter(gaps, unidad == "QF"), aes(anio, gap), color = "#B22222", linewidth = 1.1) +
  facet_wrap(~ version) + scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = coma) +
  labs(x = NULL, y = "Brecha frente al contrafactual (log)",
       caption = "Brecha de QF (rojo) y de los 17 placebos (gris). La línea cortada marca el inicio del tratamiento.") +
  theme_minimal(base_size = 11) + theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"))
ggsave("output/figuras/comparacion_sdid_niveles_2014_2015.png", p1, width = 11, height = 4.6, dpi = 150); ggsave("output/figuras/comparacion_sdid_placebos_2014_2015.png", p2, width = 11, height = 4.6, dpi = 150)
cat("ok\n")
