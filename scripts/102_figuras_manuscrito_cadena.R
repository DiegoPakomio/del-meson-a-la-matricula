# ==============================================================================
# 102_figuras_manuscrito_cadena.R
# Figuras del manuscrito para los resultados de la cadena (hallazgos 1bi, 1bj, 1bp, 1bv y
# 1bw). No estima nada: lee los .rds de los scripts 85, 86, 93, 99 y 100 y rehace sus
# figuras con coma decimal y rótulos de paper, sin la jerga de trabajo ("plan A").
# Guardas: los números que se imprimen en los rótulos coinciden con los de los hallazgos.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

coma <- function(x, d = 1) formatC(x, format = "f", digits = d, decimal.mark = ",")
eje_coma <- scales::label_number(decimal.mark = ",", big.mark = ".")
tema <- theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"), legend.position = "top", legend.justification = "left",
        panel.grid.minor = element_blank(), plot.title.position = "plot")
rojo <- "#B22222"
ylab_primera <- "% de quienes incluyen la carrera en su lista\nque la ponen primera"

# --- Figura 8: la fracción que pone QF primera, frente a su control sintético (1bi) ------------
b <- readRDS("data/processed/demre_bateria_sdid.rds")$resultados$b
stopifnot(abs(b$e$att - 5.749) < 0.01, b$r_abs == 1)
d8 <- data.frame(anio = rep(as.integer(names(b$e$obs)), 2), valor = c(b$e$obs, b$e$cf),
                 serie = rep(c("Química y Farmacia", "Control sintético"), each = length(b$e$obs)))
g8 <- ggplot(d8, aes(anio, valor, color = serie, linetype = serie)) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey45") +
  geom_line(linewidth = 1) + geom_point(size = 1.8) +
  scale_color_manual(values = c("Química y Farmacia" = rojo, "Control sintético" = "grey40"), name = NULL) +
  scale_linetype_manual(values = c("Química y Farmacia" = "solid", "Control sintético" = "22"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = eje_coma) +
  labs(x = "Admisión", y = ylab_primera,
       title = "Química y Farmacia como primera opción, 2007-2019") + tema
ggsave("output/figuras/cadena_fraccion_primera_sdid.png", g8, width = 8, height = 5, dpi = 150)

# --- Figura A7: placebos en el tiempo de la matrícula (1bv) -----------------------------------
pt <- readRDS("data/processed/bateria_matricula.rds")$placebos_tiempo
stopifnot(isTRUE(all.equal(round(pt$att, 3), c(-0.155, -0.105, -0.061, 0.049, 0.103), tolerance = 1e-3)))
ga7 <- ggplot(pt, aes(factor(anio_fingido), att)) + geom_col(width = 0.5, fill = "grey60") +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_hline(yintercept = 0.2387, linetype = "dashed", color = rojo) +
  annotate("text", x = 0.6, y = 0.2387, label = "Efecto estimado en 2014-2019: 0,239", hjust = 0, vjust = -0.6,
           color = rojo, size = 3.6) +
  scale_y_continuous(labels = eje_coma, limits = c(-0.2, 0.28)) +
  labs(x = "Año en que se finge la ley (datos de 2007 a 2013)", y = "ATT del SDID sobre el log de la matrícula",
       title = "Placebos en el tiempo: la matrícula de Química y Farmacia antes de la ley") + tema
ggsave("output/figuras/cadena_placebos_tiempo_matricula.png", ga7, width = 8, height = 4.5, dpi = 150)

# --- Figura A8: descomposición del alza del corte (1bp) ----------------------------------------
dc <- readRDS("data/processed/descomposicion_corte.rds")
qf <- dc$qf
stopifnot(abs(mean(qf$demanda_parte) - 43.5) < 0.05, abs(mean(qf$cupos_parte) - 3.7) < 0.05)
corto <- c("41058" = "Andrés Bello, Santiago", "41097" = "Andrés Bello, Viña del Mar", "23047" = "Arturo Prat",
           "18063" = "Católica del Norte", "17034" = "Austral", "13049" = "Concepción", "19090" = "Valparaíso",
           "16039" = "Santiago de Chile", "11037" = "Chile", "12055" = "Pontificia Católica")
stopifnot(all(as.character(qf$cod) %in% names(corto)))
base <- qf |> arrange(corte0) |>
  mutate(et = sprintf("%s (corte 2013: %s)", corto[as.character(cod)], coma(corte0, 0)), et = factor(et, levels = et))
larga <- base |> select(et, `Parte de la demanda` = demanda_parte, `Parte de los cupos` = cupos_parte) |>
  pivot_longer(-et, names_to = "parte", values_to = "puntos")
ga8 <- ggplot(larga, aes(puntos, et)) + geom_col(aes(fill = parte), width = 0.65) +
  geom_vline(xintercept = 0, color = "grey40") +
  geom_point(data = base, aes(total, et, shape = "Alza total"), size = 2.6, color = "black") +
  scale_shape_manual(values = c("Alza total" = 18), name = NULL) +
  scale_fill_manual(values = c("Parte de la demanda" = rojo, "Parte de los cupos" = "grey70"), name = NULL) +
  scale_x_continuous(labels = eje_coma) +
  labs(x = "Puntos de corte, 2013 a 2019", y = NULL,
       title = "El alza del corte de Química y Farmacia: demanda y cupos") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/cadena_descomposicion_corte.png", ga8, width = 9, height = 5, dpi = 150)

# --- Figura A9: la fracción que pone QF primera, por ingreso familiar (1bw) --------------------
ing <- readRDS("data/processed/demanda_por_ingreso.rds")
s <- ing$salto
stopifnot(abs(s$salto_2015[s$grupo == "40% de mayores ingresos"] - 6.88) < 0.01,
          abs(s$salto_2015[s$grupo == "60% de menores ingresos"] - 3.76) < 0.01)
fa9 <- ing$serie_qf |> filter(grupo != "30% de mayores ingresos")
ga9 <- ggplot(fa9, aes(anio, valor, color = grupo)) +
  annotate("rect", xmin = 2014.5, xmax = 2015.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_vline(xintercept = 2015.5, linetype = "dotted", color = "grey50") +
  annotate("text", x = 2015.6, y = Inf, label = "gratuidad", hjust = 0, vjust = 1.5, size = 3.4, color = "grey35") +
  geom_line(linewidth = 0.9) + geom_point(size = 1.8) +
  scale_color_manual(values = c("60% de menores ingresos" = rojo, "40% de mayores ingresos" = "grey25", "Todos" = "grey65"),
                     name = NULL) +
  scale_x_continuous(breaks = 2008:2019) + scale_y_continuous(labels = eje_coma) +
  labs(x = "Admisión", y = ylab_primera,
       title = "Química y Farmacia como primera opción, por ingreso familiar del postulante") + tema
ggsave("output/figuras/cadena_fraccion_primera_ingreso.png", ga9, width = 8.5, height = 4.8, dpi = 150)

# --- Figura A10: QF frente a Bioquímica y Química (1bj) ----------------------------------------
cn <- readRDS("data/processed/plan_a_controles_diagnosticos.rds")
fa10 <- bind_rows(d8 |> filter(serie == "Química y Farmacia") |> transmute(carrera = serie, anio, valor),
                  cn$neg_b |> transmute(carrera = recode(carrera, BIOQUIMICA = "Bioquímica", QUIMICA = "Química"), anio, valor))
stopifnot(n_distinct(fa10$carrera) == 3, all(table(fa10$carrera) == 13))
ga10 <- ggplot(fa10, aes(anio, valor, color = carrera)) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey45") +
  geom_line(linewidth = 1) + geom_point(size = 1.8) +
  scale_color_manual(values = c("Química y Farmacia" = rojo, "Bioquímica" = "grey30", "Química" = "grey65"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = eje_coma) +
  labs(x = "Admisión", y = ylab_primera,
       title = "Química y Farmacia, Bioquímica y Química como primera opción") + tema
ggsave("output/figuras/cadena_fraccion_primera_sustitutos.png", ga10, width = 8, height = 5, dpi = 150)

cat("Figuras: cadena_fraccion_primera_sdid, cadena_placebos_tiempo_matricula, cadena_descomposicion_corte,",
    "cadena_fraccion_primera_ingreso, cadena_fraccion_primera_sustitutos (output/figuras)\n")
