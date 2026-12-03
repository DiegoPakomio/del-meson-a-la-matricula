# ==============================================================================
# 126_figura_qf_sintetico.R
# Química y Farmacia y su contrafactual en los cuatro eslabones de la cadena, frente al pool (Figura 2 del manuscrito) y
# frente al universo de 50. No estima nada nuevo: repite el SDID de QF de los scripts 118 (pool) y 119 (universo), con
# QF tratada y todas las demás carreras de la comparación como donantes, y la medida del ingreso de 1t (script 48) y 1cs
# (script 124).
#
# El sintético es omega' Y de los donantes más el desvío previo de QF ponderado por lambda (como en el 118), y la brecha
# promedio desde la fecha del eslabón es el efecto del Cuadro 1. Programas y matrícula se estiman en logaritmo y se
# dibujan en nivel. El ingreso no tiene sintético: su efecto es el cambio de la razón de QF frente a la mediana de las
# demás carreras entre la edición 2015-2016 y el promedio de las tres posteriores, y su contrafactual es la razón previa.
# Guardas: efectos y lugares de QF del Cuadro 1; matrícula de 2019 en el pool, 1.539 frente a 1.049.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2); library(synthdid)})

# --- Series --------------------------------------------------------------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
Pp <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool
su <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
Pu <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas
serie <- function(s, esl) s |> filter(eslabon == esl) |> select(carrera, anio, valor)
POOL <- list(qf = "QUIMICA Y FARMACIA",
             datos = list(demanda = serie(s88, "demanda"), programas = Pp |> transmute(carrera, anio, valor = log(prog)),
                          matricula = serie(s88, "matricula")))
UNIV <- list(qf = "Química y Farmacia",
             datos = list(demanda = serie(su, "demanda"), programas = Pu |> select(carrera, anio, valor),
                          matricula = serie(su, "matricula")))
stopifnot(all(sapply(POOL$datos, function(d) n_distinct(d$carrera) == 18 && nrow(d) == 18 * 13 && all(is.finite(d$valor)))),
          all(sapply(UNIV$datos, function(d) n_distinct(d$carrera) == 50 && nrow(d) == 50 * 13 && all(is.finite(d$valor)))))

# --- QF frente a su sintético ----------------------------------------------------------------------------------
sdid_qf <- function(dat, qf, inicio) {
  df <- dat |> mutate(treat = as.integer(carrera == qf & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y))
  stopifnot(rownames(Y)[tr] == qf, abs(mean((Y[tr, ] - cf)[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), d = data.frame(anio = aa, qf = Y[tr, ], cf = cf))
}

# --- Ingreso al primer año: razón de QF frente a la mediana de las demás, por edición (la medida de 1t y 1cs) ---------
ing <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")
obs <- bind_rows(ing$previo, ing$despues) |> filter(momento %in% c("antes", "después"))
ED <- c("2015-2016" = 2013, "2017-2018" = 2015, "2019-2020" = 2017, "2020-2021" = 2018)   # año central de la ventana
POOL17 <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología", "Fonoaudiología", "Terapia Ocupacional",
            "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
            "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología", "Medicina Veterinaria")
razon_qf <- function(unidades) {
  o <- obs |> filter(carrera %in% unidades)
  ok <- o |> count(carrera) |> filter(n == length(ED)) |> pull(carrera)
  o <- o |> filter(carrera %in% ok) |> group_by(edicion) |>
    mutate(r = sapply(seq_along(ing1), function(i) ing1[i] / median(ing1[-i]))) |> ungroup()
  q <- o |> filter(carrera == "Química y Farmacia") |> transmute(anio = unname(ED[edicion]), qf = r) |> arrange(anio)
  pre <- q$qf[q$anio == 2013]
  list(n = length(ok), att = log(mean(q$qf[q$anio > 2013]) / pre), d = q |> mutate(cf = pre))
}

# --- Efectos y lugares de QF del Cuadro 1 (tablas de los scripts 119 y 124) --------------------------------------------
tab <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- tab$tablas_pool; tu <- tab$tablas_universo
de_qf <- function(t, qf) t[t$carrera == qf, c("ef", "r", "n")]
arma <- function(C, tablas, ingreso) {
  E <- list(ingreso, sdid_qf(C$datos$demanda, C$qf, 2015), sdid_qf(C$datos$programas, C$qf, 2018), sdid_qf(C$datos$matricula, C$qf, 2018))
  T <- bind_rows(lapply(tablas, de_qf, qf = C$qf))
  stopifnot(max(abs(sapply(E, `[[`, "att") - T$ef)) < 1e-8)
  list(E = E, T = T)
}
FP <- arma(POOL, list(tp$ingreso[["1t"]], tp$demanda[["b"]], tp$oferta[["programas 2018"]], tp$matricula[["2018"]]),
           razon_qf(POOL17))
FU <- arma(UNIV, list(ing$tabla_ingreso, tu$demanda[["b"]], tu$oferta[["programas 2018"]], tu$matricula[["2018"]]),
           razon_qf(unique(ing$previo$carrera)))
stopifnot(identical(as.integer(FP$T$r), c(1L, 1L, 1L, 1L)), identical(as.integer(FP$T$n), c(17L, 18L, 18L, 18L)),
          identical(as.integer(FU$T$r), c(3L, 2L, 2L, 2L)), identical(as.integer(FU$T$n), c(34L, 50L, 50L, 50L)),
          identical(round(FP$T$ef[-2], 3), c(0.174, 0.319, 0.328)), round(FP$T$ef[2], 2) == 5.75,
          identical(round(FU$T$ef[-2], 3), c(0.093, 0.274, 0.296)),
          round(FU$T$ef[2], 2) == 5.52, round(FP$E[[1]]$d$qf[1], 3) == 1.282, round(FU$E[[1]]$d$qf[1], 3) == 1.516,
          round(exp(FP$E[[4]]$d$qf[FP$E[[4]]$d$anio == 2019])) == 1539, round(exp(FP$E[[4]]$d$cf[FP$E[[4]]$d$anio == 2019])) == 1049)
cat("Guardas: efectos y lugares del Cuadro 1 en el pool (1, 1, 1 y 1) y el universo (3, 2, 2 y 2); matrícula de 2019, 1.539 frente a 1.049.\n")
for (F in list(pool = FP, universo = FU)) {
  m <- F$E[[4]]$d; cat(sprintf("  matrícula de QF en 2019: %d; contrafactual: %d\n", round(exp(m$qf[m$anio == 2019])), round(exp(m$cf[m$anio == 2019]))))
}

# --- Figura -----------------------------------------------------------------------------------------------------
P <- c("Ingreso al primer año\n(razón frente a la mediana de las demás)", "% en primera preferencia\n(entre quienes la incluyen en su lista)",
       "Programas\n(número)", "Matrícula de primer año\n(estudiantes)")
coma <- function(x, d) formatC(x, format = "f", digits = d, decimal.mark = ",")
figura <- function(F, archivo) {
  E <- F$E
  D <- bind_rows(E[[1]]$d |> mutate(panel = P[1]), E[[2]]$d |> mutate(panel = P[2]),
                 E[[3]]$d |> mutate(qf = exp(qf), cf = exp(cf), panel = P[3]),
                 E[[4]]$d |> mutate(qf = exp(qf), cf = exp(cf), panel = P[4])) |> mutate(panel = factor(panel, P))
  L <- bind_rows(D |> transmute(panel, anio, valor = qf, serie = "Química y Farmacia"),
                 D |> transmute(panel, anio, valor = cf, serie = "Contrafactual")) |>
    mutate(serie = factor(serie, c("Química y Farmacia", "Contrafactual")))
  corte <- data.frame(panel = factor(P, P), x0 = c(2014, 2014.5, 2017.5, 2017.5), x1 = c(2018.4, 2019.4, 2019.4, 2019.4))
  ef <- data.frame(panel = factor(P, P), x = c(2013, 2007, 2007, 2007),
                   txt = paste0("+", c(coma(F$T$ef[1], 3), coma(F$T$ef[2], 2), coma(F$T$ef[3], 3), coma(F$T$ef[4], 3)),
                                c(" en log", " puntos", " en log", " en log"), "\n", F$T$r, " de ", F$T$n))
  ef$y <- sapply(P, function(p) max(L$valor[L$panel == p]))
  g <- ggplot(L, aes(anio, valor)) +
    geom_rect(data = corte, aes(xmin = x0, xmax = x1, ymin = -Inf, ymax = Inf), inherit.aes = FALSE, fill = "#B22222", alpha = 0.07) +
    geom_vline(data = corte, aes(xintercept = x0), linetype = "dotted", colour = "grey40", linewidth = 0.35) +
    geom_line(aes(colour = serie, linetype = serie), linewidth = 0.8) +
    geom_point(aes(colour = serie), size = 1.3) +
    geom_label(data = ef, aes(x, y, label = txt), hjust = 0, vjust = 1, size = 2.7, colour = "grey20", lineheight = 0.95,
               fill = "white", border.colour = NA, label.padding = unit(0.12, "lines"), label.r = unit(0, "lines")) +
    scale_colour_manual(values = c("Química y Farmacia" = "#B22222", "Contrafactual" = "grey35"), name = NULL) +
    scale_linetype_manual(values = c("Química y Farmacia" = "solid", "Contrafactual" = "22"), name = NULL) +
    scale_y_continuous(labels = scales::label_number(big.mark = ".", decimal.mark = ",")) +
    # En el ingreso, cada punto es una edición, en el año central de su ventana de ingresos, rotulada con la ventana
    scale_x_continuous(breaks = function(l) if (diff(l) < 8) unname(ED) else seq(2007, 2019, 3),
                       labels = function(b) if (identical(as.numeric(b), unname(ED))) c("2012-14", "2014-16", "2016-18", "2017-19") else b) +
    facet_wrap(~panel, ncol = 2, scales = "free") +
    labs(x = NULL, y = NULL) +
    theme_minimal(base_size = 9) +
    theme(panel.grid.minor = element_blank(), legend.position = "bottom", legend.margin = margin(0, 0, 0, 0),
          strip.text = element_text(face = "bold", size = 9, hjust = 0), panel.spacing = unit(1, "lines"))
  ggsave(archivo, g, width = 6.5, height = 5, dpi = 300, bg = "white")
  cat("[figura]", archivo, "\n")
}
pdf(NULL)
figura(FP, "output/figuras/cadena_qf_sintetico_pool.png")
figura(FU, "output/figuras/cadena_qf_sintetico_universo.png")
