# ==============================================================================
# 34_figura_v_corte.R
# Figura: la "V" del puntaje de corte de Química y Farmacia, 2007-2019.
#
# Muestra que el corte de QF venía A LA BAJA antes de la reforma y GIRA al alza
# después, con el fondo EN la reforma (2013-2014). Sirve doble: (i) descarta una
# pre-tendencia al alza que infle el efecto; (ii) el giro ocurre en el segmento
# SELECTIVO de capacidad fija, donde un subsidio como gratuidad no concentra a sus
# estudiantes marginales -> no es gratuidad.
#
# DOS SERIES:
#   - Capacidad fija (bold): 7 universidades tradicionales con QF presente TODOS
#     los años. Sin cambio de composición -> la V es real, no artefacto.
#   - Todos los programas (tenue, dashed): arrastrada hacia abajo al final por la
#     entrada de programas nuevos de baja selectividad (composición), se muestra
#     para dejar claro por qué la serie cruda engaña.
# ==============================================================================

suppressMessages({library(dplyr); library(ggplot2)})

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
qf <- panel %>% filter(es_qf, corte > 0, cupos > 0)

# --- Serie TODOS los programas: corte ponderado por cupos, por año ------------
serie_all <- qf %>% group_by(anio) %>%
  summarise(corte = weighted.mean(corte, cupos), .groups = "drop") %>%
  mutate(serie = "Todos los programas")

# --- Serie CAPACIDAD FIJA: universidades con QF en TODOS los años -------------
n_anios <- length(unique(qf$anio))
univ_fijas <- qf %>% distinct(anio, universidad) %>% count(universidad) %>%
  filter(n == n_anios) %>% pull(universidad)
serie_fija <- qf %>% filter(universidad %in% univ_fijas) %>%
  group_by(anio) %>%
  summarise(corte = weighted.mean(corte, cupos), .groups = "drop") %>%
  mutate(serie = "Capacidad fija (7 universidades tradicionales)")

cat("Universidades de capacidad fija:", length(univ_fijas), "\n")
cat("Mínimo de la serie fija en:", serie_fija$anio[which.min(serie_fija$corte)], "\n")

datos <- bind_rows(serie_fija, serie_all)
trough <- serie_fija %>% slice_min(corte, n = 1)

# --- Figura -------------------------------------------------------------------
rojo <- "#B22222"
p <- ggplot(datos, aes(anio, corte, group = serie)) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey55") +
  annotate("text", x = 2013.6, y = max(datos$corte), hjust = 0, vjust = 1,
           label = "Ley 20.724", size = 3.2, color = "grey45") +
  # todos los programas (tenue)
  geom_line(data = filter(datos, serie == "Todos los programas"),
            color = "grey70", linewidth = 0.7, linetype = "22") +
  geom_point(data = filter(datos, serie == "Todos los programas"),
             color = "grey70", size = 1.4) +
  # capacidad fija (bold, rojo)
  geom_line(data = serie_fija, color = rojo, linewidth = 1.3) +
  geom_point(data = serie_fija, color = rojo, size = 2.3) +
  # anotar el fondo de la V
  annotate("point", x = trough$anio, y = trough$corte, size = 4.6,
           shape = 21, color = rojo, fill = NA, stroke = 1) +
  annotate("text", x = trough$anio, y = trough$corte - 6,
           label = "fondo en la reforma", size = 3, color = rojo, vjust = 1) +
  annotate("text", x = 2008.4, y = 604,
           label = "Capacidad fija", color = rojo, fontface = "bold", size = 3.3) +
  annotate("text", x = 2016.6, y = 548,
           label = "Todos los programas\n(arrastrada por composición)",
           color = "grey55", size = 2.9, lineheight = 0.9) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(
    title = "La V del puntaje de corte de Química y Farmacia",
    subtitle = "Corte ponderado por cupos, admisión centralizada (DEMRE), 2007-2019.",
    x = NULL, y = "Puntaje de corte") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())

ggsave("output/figuras/v_corte_qf.png", p, width = 8, height = 5, dpi = 150)
cat("[figura] output/figuras/v_corte_qf.png\n")
