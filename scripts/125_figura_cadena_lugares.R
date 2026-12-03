# ==============================================================================
# 125_figura_cadena_lugares.R
# Figura 1 del manuscrito: la cadena en lugares. No estima nada; dibuja los lugares que ya calcularon los scripts 119
# (pool y universo: "plan A", programas y matrícula; ingreso al primer año del pool) y 124 (ingreso al primer año del
# universo, 34 carreras).
#
# Para cada eslabón, el lugar con signo de cada carrera entre las de su comparación (1 = el mayor efecto), en el pool
# (arriba) y en el universo (abajo), con la franja que exige la regla de la Sección V (primera o segunda en el pool; el 10%
# superior en el universo, tres de 34 en el ingreso) y el ajuste previo en el tercio peor como punto hueco. Llevan nombre
# las carreras que entran a la franja en algún eslabón; sus líneas van en gris claro como las demás (Diego, 2026-10-10:
# sin las líneas oscuras). Diseñada al ancho de página (6,5 pulgadas).
# Guarda: los lugares de QF son los del Cuadro 1.
# ==============================================================================

suppressMessages({library(dplyr); library(ggplot2); library(stringr)})

norm <- function(x) str_squish(gsub("[^A-Z0-9 ]", " ", toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))))
s <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- s$tablas_pool; tu <- s$tablas_universo
u1 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")$tabla_ingreso

ESL <- c("Ingreso al primer año\n(ingresos de 2014 a 2019)", "% en primera preferencia\n(admisiones 2015 a 2019)",
         "Programas\n(2018-2019)", "Matrícula\n(2018-2019)")
POOL <- "Pool de 18 carreras"; UNIV <- "Universo de 50 carreras"
CORTO <- c("ARTES Y LICENCIATURA EN ARTES" = "Artes",
           "INGENIERIA CIVIL EN COMPUTACION E INFORMATICA" = "Ing. Civil en Computación",
           "INGENIERIA CIVIL ELECTRICA" = "Ing. Civil Eléctrica",
           "INGENIERIA CIVIL ELECTRONICA" = "Ing. Civil Electrónica",
           "INGENIERIA EN CONTROL DE GESTION" = "Ing. en Control\nde Gestión",
           "INGENIERIA EN MATEMATICA Y ESTADISTICA" = "Ing. en Matemática\ny Estadística",
           "OBSTETRICIA Y PUERICULTURA" = "Obstetricia")

arma <- function(L, comp) bind_rows(lapply(seq_along(L), function(k)
  L[[k]] |> transmute(nombre = carrera, carrera = norm(carrera), r, n, fit, eslabon = k))) |> mutate(comp = comp)
D <- bind_rows(arma(list(tp$ingreso[["1t"]], tp$demanda[["b"]], tp$oferta[["programas 2018"]], tp$matricula[["2018"]]), POOL),
               arma(list(u1, tu$demanda[["b"]], tu$oferta[["programas 2018"]], tu$matricula[["2018"]]), UNIV)) |>
  mutate(comp = factor(comp, c(POOL, UNIV)),
         top = ifelse(comp == POOL, 2, floor(0.10 * n)),
         mal_ajuste = !is.na(fit) & fit > floor(2 * n / 3),
         pasa = r <= top & !mal_ajuste,
         qf = carrera == "QUIMICA Y FARMACIA")
# Un nombre por carrera, con tildes (las tablas del pool vienen en mayúsculas) y abreviado si es largo
nombres <- D |> distinct(carrera, nombre) |> group_by(carrera) |> arrange(!grepl("[a-z]", nombre), .by_group = TRUE) |>
  slice(1) |> ungroup() |>
  mutate(etiqueta = ifelse(carrera %in% names(CORTO), CORTO[carrera], nombre)) |> select(carrera, etiqueta)
D <- D |> select(-nombre) |> left_join(nombres, by = "carrera")

q <- D |> filter(qf)
cat("Química y Farmacia:\n"); print(as.data.frame(q |> select(comp, eslabon, r, n, fit, pasa)))
stopifnot(identical(as.integer(q$r[q$comp == POOL]), c(1L, 1L, 1L, 1L)),
          identical(as.integer(q$r[q$comp == UNIV]), c(3L, 2L, 2L, 2L)),
          identical(as.integer(q$n), c(17L, 18L, 18L, 18L, 34L, 50L, 50L, 50L)), all(q$pasa))

# Llevan nombre y línea oscura las que quedan dentro de la franja en algún eslabón; el nombre va donde quedan dentro
etq_nombres <- D |> filter(!qf, r <= top)
cat("Con nombre:\n"); print(as.data.frame(etq_nombres |> arrange(comp, eslabon, r) |>
                                            select(comp, eslabon, etiqueta, r, n, fit, mal_ajuste, pasa)))
cat("Otras carreras que completan la cadena:",
    nrow(D |> filter(!qf) |> group_by(comp, carrera) |> filter(n() == 4, all(pasa)) |> distinct(comp, carrera)), "\n")
zona <- D |> distinct(comp, eslabon, top)
q_nombre <- q |> filter(eslabon == 1) |> mutate(etiqueta = "Química y\nFarmacia")

g <- ggplot(D, aes(eslabon, r, group = carrera)) +
  geom_rect(data = zona, aes(xmin = eslabon - 0.3, xmax = eslabon + 0.3, ymin = 0.85, ymax = top + 0.4),
            inherit.aes = FALSE, fill = "#B22222", alpha = 0.12) +
  geom_line(data = filter(D, !qf), colour = "grey82", linewidth = 0.3) +
  geom_point(data = filter(D, !qf), aes(shape = mal_ajuste), colour = "grey45", fill = "white", size = 1.2, stroke = 0.4) +
  geom_line(data = q, colour = "#B22222", linewidth = 1.1) +
  geom_point(data = q, colour = "#B22222", size = 5) +
  geom_text(data = q, aes(label = r), colour = "white", size = 2.9, fontface = "bold") +
  geom_label(data = etq_nombres, aes(x = eslabon - 0.05, label = etiqueta), hjust = 1, colour = "grey15", size = 2.5,
             lineheight = 0.9, fill = scales::alpha("white", 0.85), border.colour = NA,
             label.padding = unit(0.08, "lines"), label.r = unit(0, "lines")) +
  geom_label(data = q_nombre, aes(x = eslabon - 0.1, label = etiqueta), hjust = 1, colour = "#B22222", size = 2.6,
             fontface = "bold", lineheight = 0.9, fill = scales::alpha("white", 0.85), border.colour = NA,
             label.padding = unit(0.08, "lines"), label.r = unit(0, "lines")) +
  scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 21),
                     labels = c("Ajuste previo aceptable", "Ajuste previo en el tercio peor (no cuenta)"), name = NULL) +
  scale_y_continuous(trans = scales::transform_compose(scales::transform_log10(), scales::transform_reverse()),
                     breaks = function(l) if (max(l) < 25) c(1, 2, 3, 5, 10, 18) else c(1, 2, 3, 5, 10, 20, 34, 50),
                     expand = expansion(mult = 0.025)) +
  scale_x_continuous(breaks = 1:4, labels = ESL, expand = expansion(add = c(0.75, 0.35))) +
  facet_wrap(~comp, ncol = 1, scales = "free_y") +
  labs(x = NULL, y = "Lugar entre las carreras (1 = el mayor efecto)") +
  theme_minimal(base_size = 9) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(colour = "grey92", linewidth = 0.3),
        legend.position = "bottom", legend.margin = margin(0, 0, 0, 0),
        strip.text = element_text(face = "bold", size = 9.5, hjust = 0), axis.text.x = element_text(colour = "grey15"))

# Alto de cada panel proporcional a su rango en logaritmo, para que un lugar mida lo mismo en los dos
pdf(NULL)  # ggplotGrob abre un dispositivo; así no deja un Rplots.pdf
gt <- ggplotGrob(g)
filas <- sort(unique(gt$layout$t[grepl("^panel", gt$layout$name)]))
gt$heights[filas] <- unit(log10(c(18, 50) / 0.85), "null")
ggsave("output/figuras/cadena_lugares_pool_universo.png", gt, width = 6.5, height = 6.4, dpi = 300, bg = "white")
cat("\n[figura] output/figuras/cadena_lugares_pool_universo.png\n")
