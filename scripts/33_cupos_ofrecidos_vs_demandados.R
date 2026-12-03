# ==============================================================================
# 33_cupos_ofrecidos_vs_demandados.R
# (Diego, 2026-08-24) Cupos OFRECIDOS (vacantes de las universidades) vs.
# cupos DEMANDADOS (postulaciones de 1a preferencia a QF), en NIVELES ABSOLUTOS.
#
#  FIG 10 (mercado completo): todos los programas QF del DEMRE. Se marca 2018,
#    donde el salto de cupos es en parte incorporacion de programas al SUA
#    (11->18 programas DEMRE vs 12->13 instituciones MINEDUC), no solo asientos
#    nuevos reales. Vista literal de lo pedido, con el artefacto senalado.
#  FIG 11 (incumbentes, oferta limpia): 7 universidades presentes TODOS los años
#    2007-2019. Sin el artefacto de composicion: los cupos son de las mismas
#    universidades de principio a fin.
#
# Insumo: data/processed/demre_panel_programa_2007_2019.rds (script 24)
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

col_dem <- "#B22222"  # demanda (1a preferencia)
col_ofe <- "#2166AC"  # oferta (cupos)
theme_p <- theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "top", legend.title = element_blank())
norm <- function(x){ x<-toupper(iconv(x,to="ASCII//TRANSLIT")); gsub("[[:space:]]+"," ",trimws(gsub("[^A-Z ]"," ",x))) }

p  <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
qf <- p %>% filter(es_qf) %>% mutate(u = norm(universidad))

plot_niveles <- function(df, titulo, subt, archivo, nota = NULL) {
  ld <- df %>% select(anio, demandados, ofrecidos) %>%
    pivot_longer(-anio, names_to="serie", values_to="n") %>%
    mutate(serie = recode(serie,
      demandados = "Cupos demandados (1a preferencia a QF)",
      ofrecidos  = "Cupos ofrecidos (vacantes)"))
  g <- ggplot(ld, aes(anio, n, color=serie)) +
    geom_vline(xintercept=2013.5, linetype="dashed", color="grey50") +
    geom_line(linewidth=1.2) + geom_point(size=1.8) +
    scale_color_manual(values=c(col_dem, col_ofe)) +
    scale_x_continuous(breaks=seq(2007,2019,2)) +
    scale_y_continuous(limits=c(0, NA)) +
    labs(title=titulo, subtitle=subt, x=NULL, y="Número de cupos") +
    theme_p
  if (!is.null(nota))
    g <- g + annotate("text", x=2018, y=max(ld$n)*0.30, label=nota,
                      size=3, color="grey35", hjust=0.5, lineheight=0.9)
  ggsave(archivo, g, width=9, height=5.2, dpi=150)
  cat(sprintf("[figura] %s\n", archivo))
}

# ------------------------------------------------------------------------------
# FIG 10: mercado completo (todos los programas QF)
# ------------------------------------------------------------------------------
mkt <- qf %>% group_by(anio) %>%
  summarise(demandados = sum(post_primera, na.rm=TRUE),
            ofrecidos   = sum(cupos, na.rm=TRUE), .groups="drop") %>% arrange(anio)
cat("=== FIG 10: mercado completo QF (niveles) ===\n"); print(as.data.frame(mkt), row.names=FALSE)
plot_niveles(mkt,
  "Cupos ofrecidos vs. demandados en QF (mercado completo)",
  "Todos los programas QF del sistema centralizado (DEMRE), niveles absolutos",
  "output/figuras/demre_cupos_ofrecidos_vs_demandados_mercado.png",
  nota="salto 2018:\nprogramas que entran\nal SUA, no solo\nasientos nuevos")

# ------------------------------------------------------------------------------
# FIG 11: incumbentes (7 universidades presentes todos los años) = oferta limpia
# ------------------------------------------------------------------------------
n_anios <- n_distinct(qf$anio)
incumb <- qf %>% count(u) %>% filter(n == n_anios) %>% pull(u)
inc <- qf %>% filter(u %in% incumb) %>% group_by(anio) %>%
  summarise(demandados = sum(post_primera, na.rm=TRUE),
            ofrecidos   = sum(cupos, na.rm=TRUE), .groups="drop") %>% arrange(anio)
cat(sprintf("\n=== FIG 11: %d incumbentes (niveles) ===\n", length(incumb))); print(as.data.frame(inc), row.names=FALSE)
plot_niveles(inc,
  "Cupos ofrecidos vs. demandados en QF (universidades incumbentes)",
  sprintf("%d universidades que ofrecen QF de forma continua 2007-2019 (DEMRE), niveles absolutos", length(incumb)),
  "output/figuras/demre_cupos_ofrecidos_vs_demandados_incumbentes.png")

# ------------------------------------------------------------------------------
# FIG 12: barras, incumbentes, 2013 en adelante (efecto post-reforma)
# ------------------------------------------------------------------------------
bar <- inc %>% filter(anio >= 2013) %>%
  select(anio, demandados, ofrecidos) %>%
  pivot_longer(-anio, names_to="serie", values_to="n") %>%
  mutate(serie = recode(serie,
    demandados = "Cupos demandados (1a preferencia a QF)",
    ofrecidos  = "Cupos ofrecidos (vacantes)"))
gbar <- ggplot(bar, aes(factor(anio), n, fill=serie)) +
  geom_col(position=position_dodge(width=0.72), width=0.66) +
  geom_vline(xintercept=1.5, linetype="dashed", color="grey40") +
  annotate("text", x=1.55, y=max(bar$n)*0.98, label="Ley 20.724 (2014)",
           hjust=0, size=3.4, fontface="italic", color="grey30") +
  scale_fill_manual(values=c(col_dem, col_ofe)) +
  scale_y_continuous(limits=c(0, NA), expand=expansion(mult=c(0,0.05))) +
  labs(title="Cupos ofrecidos vs. demandados en QF, 2013 en adelante",
       subtitle="7 universidades incumbentes (DEMRE). Los asientos quedan fijos; la demanda de 1a preferencia sube.",
       x=NULL, y="Número de cupos") +
  theme_p
ggsave("output/figuras/demre_cupos_barras_incumbentes_2013.png", gbar, width=9, height=5.2, dpi=150)
cat("[figura] output/figuras/demre_cupos_barras_incumbentes_2013.png\n")

# ------------------------------------------------------------------------------
# FIG 13: barras, MERCADO COMPLETO, 2013+ (realidad de la oferta de QF)
# Muestra que la oferta tambien crecio (no fue fija): exceso de oferta pre-reforma
# y demanda que la alcanza y supera. El salto azul 2018 es en parte entrada al SUA.
# ------------------------------------------------------------------------------
barm <- mkt %>% filter(anio >= 2013) %>%
  select(anio, demandados, ofrecidos) %>%
  pivot_longer(-anio, names_to="serie", values_to="n") %>%
  mutate(serie = recode(serie,
    demandados = "Cupos demandados (1a preferencia a QF)",
    ofrecidos  = "Cupos ofrecidos (vacantes)"))
gbarm <- ggplot(barm, aes(factor(anio), n, fill=serie)) +
  geom_col(position=position_dodge(width=0.72), width=0.66) +
  geom_vline(xintercept=1.5, linetype="dashed", color="grey40") +
  annotate("text", x=1.55, y=max(barm$n)*0.98, label="Ley 20.724 (2014)",
           hjust=0, size=3.4, fontface="italic", color="grey30") +
  scale_fill_manual(values=c(col_dem, col_ofe)) +
  scale_y_continuous(limits=c(0, NA), expand=expansion(mult=c(0,0.05))) +
  labs(title="Cupos ofrecidos vs. demandados en QF, mercado completo, 2013 en adelante",
       subtitle="Todos los programas QF (DEMRE). La oferta también creció; la demanda la alcanza y la supera.",
       x=NULL, y="Número de cupos") +
  theme_p
ggsave("output/figuras/demre_cupos_barras_mercado_2013.png", gbarm, width=9.5, height=5.2, dpi=150)
cat("[figura] output/figuras/demre_cupos_barras_mercado_2013.png\n")

cat("\n[listo] 4 figuras en output/figuras/\n")
