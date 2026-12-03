# ==============================================================================
# 59_figuras_precio.R
# Figuras del paper para el eslabón de precio con el punto de 2009 (scripts 57 y 58). No
# estima nada nuevo: grafica las razones y la recta que ya calcularon esos scripts.
#
# Figura 5 (texto): ingreso al 1er año de titulación relativo a la mediana de las demás
#   carreras, 2006-07 a 2022-24, ahora con el punto de 2009. Mismo formato que la figura
#   del script 48. Las carreras de control se unen desde 2009, que es cuando la composición
#   pasa a ser la de las 17; el punto de 2006-07 tiene otra agrupación y queda suelto.
# Figura A4 (apéndice): caída 2009 -> 2012-14 frente a rebote posterior, con la recta
#   estimada en las otras 16 carreras (script 58).
#
# CORRECCIÓN (2026-10-10, hallazgo 1cw): el punto llamado "de 2009" promedia el ingreso al primer año de las cohortes
# tituladas de 2005 a 2008, es decir, ingresos percibidos entre 2006 y 2009 (lo dicen las 165 fichas y la sección de 44
# carreras de la actualización de diciembre de 2010). Las razones no cambian; el punto se dibuja en el medio de su
# ventana (2007,5) con el rótulo 2006-09, y los ejes dicen 2006-2009.
# ==============================================================================

suppressMessages({library(dplyr); library(ggplot2)})

QF <- "Química y Farmacia"

# --- Figura 5 ---------------------------------------------------------------------------
r57 <- readRDS("data/processed/ingreso_1er_anio_punto_2009.rds")
fig <- r57$razones |> filter(momento != "chequeo 2016-2017") |> mutate(mid1 = ifelse(momento == "previo 2009", 2007.5, mid1))
stopifnot(sum(fig$momento == "previo 2009") == 17, sum(fig$carrera == QF) == 10)
f5 <- ggplot(fig, aes(mid1, r, group = carrera)) +
  annotate("rect", xmin = 2018.5, xmax = 2023.5, ymin = -Inf, ymax = Inf, fill = "grey92") +
  geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2014, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, carrera != QF, momento != "antes lejano"), colour = "grey75", linewidth = 0.4) +
  geom_point(data = ~ filter(.x, carrera != QF), colour = "grey75", size = 0.7) +
  geom_line(data = ~ filter(.x, carrera == QF), colour = "#B22222", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, carrera == QF), colour = "#B22222", size = 1.8) +
  scale_x_continuous(breaks = c(2006.5, 2007.5, 2013, 2015, 2017, 2018, 2019, 2020, 2021, 2023),
                     labels = c("2006-07", "2006-09", "2012-14", "2014-16", "2016-18", "2017-19", "2018-20",
                                "2019-21", "2020-22", "2022-24")) +
  labs(x = "Años en que se percibe el ingreso (1er año de titulación); en gris, ventanas con pandemia",
       y = "Ingreso / mediana de las demás carreras") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/ingreso_1er_anio_qf_con_2009.png", f5, width = 7.5, height = 4, dpi = 300)

# --- Figura A4 --------------------------------------------------------------------------
r58 <- readRDS("data/processed/reversion_ingreso_1er_anio.rds")
car <- r58$principal |> mutate(es_qf = carrera == QF)
stopifnot(nrow(car) == 17)
fa4 <- ggplot(car, aes(caida, rebote)) +
  geom_hline(yintercept = 0, colour = "grey75", linewidth = 0.3) +
  geom_abline(intercept = r58$recta[1], slope = r58$recta[2], linetype = "dashed", colour = "grey40") +
  geom_point(data = ~ filter(.x, !es_qf), colour = "grey60", size = 2) +
  geom_point(data = ~ filter(.x, es_qf), colour = "#B22222", size = 3.2) +
  geom_text(data = ~ filter(.x, es_qf), label = "Química y Farmacia", size = 4.4, vjust = -1,
            colour = "#B22222") +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.15))) +
  labs(x = "Caída del ingreso relativo, 2006-2009 a 2012-2014 (log)",
       y = "Alza, 2012-2014 a 2014-2019 (log)") +
  theme_minimal(base_size = 14) +
  theme(panel.grid.minor = element_blank())
ggsave("output/figuras/reversion_ingreso_1er_anio_apendice.png", fa4, width = 7, height = 4.6, dpi = 300)
cat("[guardado] output/figuras/ingreso_1er_anio_qf_con_2009.png y reversion_ingreso_1er_anio_apendice.png\n")
