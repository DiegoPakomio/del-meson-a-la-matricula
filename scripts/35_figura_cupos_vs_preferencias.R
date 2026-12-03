# ==============================================================================
# 35_figura_cupos_vs_preferencias.R
# Figura: oferta (cupos) vs demanda (1a preferencia) de QF, 2007-2019, con la
# matrícula de primer año.
#
# Extiende la Figura 6 (2013-2019) hacia atras para mostrar la V completa: antes
# de la reforma la oferta SUPERA a la demanda (exceso de oferta, corte hundido);
# tras 2014 la demanda alcanza y supera a la oferta (exceso de demanda, corte
# sube). El cruce ocurre justo en la reforma. Todos los programas del sistema
# centralizado (DEMRE), no solo incumbentes.
#
# Matrícula (pedido de P. Bordón, 2026-10-05): matrícula de primer año (MINEDUC,
# misma definición del script 02) de las universidades que tienen la carrera en
# el DEMRE ese año, para que las tres curvas cubran las mismas universidades.
# Quedan fuera los años en que una universidad admitía fuera del sistema
# centralizado (Andrés Bello hasta 2011, San Sebastián hasta 2017, Bernardo
# O'Higgins en 2017-2018): de ellas no se observan cupos ni postulaciones.
# El cruce es por universidad y año (nombre normalizado); el codigo_demre de la
# base del MINEDUC falta en varias universidades y años. Cuenta todas las vías
# de ingreso, porque la forma de ingreso solo se registra desde 2018.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

norm <- function(x){ x<-toupper(iconv(x,to="ASCII//TRANSLIT")); gsub("[[:space:]]+"," ",trimws(gsub("[^A-Z ]"," ",x))) }

p <- readRDS("data/processed/demre_panel_programa_2007_2019.rds") %>% filter(es_qf)
univ_demre <- p %>% distinct(anio, u = norm(universidad))

mat_inst <- readRDS("data/processed/panel_matricula_programa_pool18.rds") %>%
  filter(carrera == "QUIMICA Y FARMACIA", anio %in% 2007:2019) %>%
  mutate(u = norm(inst))
# Toda universidad del DEMRE debe encontrar su matrícula.
stopifnot(nrow(anti_join(univ_demre, mat_inst, by = c("anio", "u"))) == 0)
mat <- mat_inst %>% semi_join(univ_demre, by = c("anio", "u")) %>%
  group_by(anio) %>% summarise(`Matrícula de primer año` = sum(n_matricula_nueva), .groups = "drop")

s <- p %>% group_by(anio) %>%
  summarise(Cupos = sum(cupos, na.rm = TRUE),
            `1a preferencia` = sum(post_primera, na.rm = TRUE), .groups = "drop") %>%
  left_join(mat, by = "anio")
stopifnot(!anyNA(s), s$`Matrícula de primer año`[s$anio == 2019] == 1539)

largo <- s %>% pivot_longer(-anio, names_to = "serie", values_to = "n") %>%
  mutate(serie = factor(serie, levels = c("1a preferencia", "Cupos", "Matrícula de primer año")))

rojo <- "#B22222"; gris <- "#6b7280"; oscuro <- "grey15"
cols <- c("1a preferencia" = rojo, "Cupos" = gris, "Matrícula de primer año" = oscuro)
tipos <- c("1a preferencia" = "solid", "Cupos" = "solid", "Matrícula de primer año" = "22")

p1 <- ggplot() +
  # banda del gap entre oferta y demanda
  geom_ribbon(data = s, aes(x = anio, ymin = pmin(Cupos, `1a preferencia`),
                            ymax = pmax(Cupos, `1a preferencia`)),
              fill = "grey85", alpha = 0.6) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey45") +
  annotate("text", x = 2013.6, y = 2120, hjust = 0, vjust = 1,
           label = "Ley 20.724", size = 3.2, color = "grey40") +
  geom_line(data = largo, aes(anio, n, color = serie, linetype = serie), linewidth = 1.2) +
  geom_point(data = largo, aes(anio, n, color = serie), size = 2.1) +
  scale_color_manual(values = cols, name = NULL) +
  scale_linetype_manual(values = tipos, name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  scale_y_continuous(limits = c(500, 2200)) +
  annotate("text", x = 2012.65, y = 1120, label = "Exceso de oferta\n(corte hundido)",
           size = 2.9, color = gris, lineheight = 0.9, fontface = "italic") +
  annotate("text", x = 2015.9, y = 1480, label = "Exceso de demanda\n(corte sube)",
           size = 2.9, color = rojo, lineheight = 0.9, fontface = "italic") +
  labs(title = "Oferta y demanda de Química y Farmacia, 2007-2019",
       subtitle = "Cupos y 1a preferencia (DEMRE); matrícula de primer año de las mismas universidades.",
       x = NULL, y = "Personas") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank(),
        legend.position = "top", legend.justification = "left",
        legend.key.width = unit(1.6, "lines"))

ggsave("output/figuras/cupos_vs_preferencias_qf.png", p1, width = 8, height = 5, dpi = 150)
cat("[figura] output/figuras/cupos_vs_preferencias_qf.png\n")
print(as.data.frame(s), row.names = FALSE)
