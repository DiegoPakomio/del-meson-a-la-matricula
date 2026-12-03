# ==============================================================================
# 64_sii_empleo_farmacias.R
# Ruta A del shock: ¿se ve la exigencia del químico farmacéutico en el empleo y en la
# remuneración de las farmacias?
#
# POR QUÉ: el primer eslabón de la cadena es que la Ley 20.724 obligó a las farmacias a
# contratar químicos farmacéuticos. El paper lo cuantifica con un cálculo (1.310 a 1.840
# puestos a jornada completa) sobre el registro del ISP y un supuesto de horario; no hay un
# dato de contratación. Las estadísticas de empresas del SII traen, por actividad económica y
# año, los trabajadores dependientes y su renta, y permiten ver si las farmacias cambiaron
# frente al resto del comercio minorista después de 2014.
#
# QUÉ PUEDE MOSTRAR Y QUÉ NO: el SII no distingue químicos farmacéuticos del resto del
# personal (auxiliares, cajeros, bodega). Si la ley obligó a sumar QF, se espera (a) más
# trabajadores y (b) una remuneración promedio por trabajador más alta, porque el QF gana
# bastante más que el resto del personal de una farmacia. Si las farmacias cumplieron
# reemplazando personal, se vería (b) sin (a). Nada de esto separa la exigencia del resto
# de la ley (prohibición de la "canela", que convirtió incentivos en remuneración fija sin
# bajar el monto) ni de la expansión propia de las cadenas.
#
# DATOS: SII, Estadísticas de Empresas, archivo PUB_ACT.txt de EMPRESAS.zip (descargado el
# 2026-09-18, data/raw/sii_empresas/). Una fila por año comercial y actividad económica
# (clasificación del SII basada en CIIU4.CL, aplicada a toda la serie 2005-2024). Farmacias:
# actividad 477201 "Venta al por menor de productos farmacéuticos y medicinales en comercios
# especializados". El año comercial t es el año calendario t.
#
# VARIABLES: TP = trabajadores dependientes ponderados por meses trabajados (equivale a
# trabajadores-año, la medida más cercana a puestos a jornada completa); R = renta neta
# informada de trabajadores dependientes, en UF; R/TP = renta por trabajador-año.
#
# COMPARACIÓN: las actividades del comercio al por menor (subrubros 471 a 479, código de
# actividad que empieza con 47) con al menos 500 trabajadores-año en promedio en 2010-2013,
# sin la farmacia. Para la renta, además, sin celdas suprimidas ("*") en los años usados.
#
# PERÍODOS: antes = 2010-2013; después = 2015-2019 (2014 es el año de entrada en vigor, se
# excluye; se corta en 2019 como el resto del paper). Placebo = mismo cálculo entre 2006-2009
# y 2010-2013, sin reforma.
#
# MEDIDA para cada actividad j y variable V: cambio_j = log(prom V 2015-2019) - log(prom V
# 2010-2013); exceso de farmacias = cambio_farmacia - mediana(cambio_j de las comparaciones).
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CALCULAR (2026-09-18). Para cada variable (TP y R/TP)
# la condición se cumple si: el exceso de farmacias es > 0, su cambio queda en el tercio alto
# del conjunto (farmacias + comparaciones; rango <= ceiling(n/3)) y el exceso posterior supera
# al exceso del placebo 2006-2009 -> 2010-2013. Con eso:
#   - CONSISTENTE CON EL SHOCK: se cumple en TP y en R/TP.
#   - SOLO COMPOSICIÓN: se cumple en R/TP y no en TP (las farmacias no suman trabajadores más
#     que el comercio, pero sube la remuneración por trabajador: cumplimiento con reemplazo).
#   - SOLO EMPLEO: se cumple en TP y no en R/TP (crecen sin la firma salarial del QF).
#   - NO SE VE: no se cumple en ninguna.
#   No existe "parcialmente confirmado".
# MAGNITUD (se reporta con cualquier veredicto): trabajadores-año adicionales implícitos =
# TP de farmacias en 2010-2013 x (exp(exceso TP) - 1), frente al rango de 1.310 a 1.840. No
# decide el veredicto: el SII cuenta todo el personal y no solo QF.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO:
#   (i)   comparaciones solo del subrubro 477 (otros productos en comercios especializados);
#   (ii)  trabajadores informados (personas) en vez de trabajadores-año;
#   (iii) después = 2016-2019 (sin 2015);
#   (iv)  año por año: log V de farmacias menos la mediana de las comparaciones, respecto de
#         2013, de 2005 a 2024 (descriptivo; incluye pandemia);
#   (v)   número de empresas de farmacias: mismo exceso (entrada de locales y empresas);
#   (vi)  renta total (R), no por trabajador.
#
# DECLARACIÓN DE HONESTIDAD: antes de commitear este script se miró la estructura del archivo
# (columnas, años, códigos de actividad y cuántas celdas tienen "*"), pero ningún valor de
# farmacias ni de las demás actividades. Lo que ya se sabía por otras fuentes: el ISP prohibió
# funcionar a 150 de 655 farmacias fiscalizadas en la RM por no tener QF (2015), y hubo
# contratación de QF en farmacias comunales desde fines de 2015.
#
# MODOS: --solo-lectura imprime la cobertura (años, actividades que pasan el umbral, celdas
# suprimidas por actividad) y se detiene. --falso reemplaza los valores por números al azar
# (semilla fija) para verificar la tubería y que el veredicto reacciona.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args
FARM <- "477201"
ANTES <- 2010:2013; DESPUES <- 2015:2019; PLAC_A <- 2006:2009

# ---- 1. Lectura ------------------------------------------------------------------
x <- read.delim("data/raw/sii_empresas/PUB_ACT.txt", fileEncoding = "latin1", colClasses = "character",
                check.names = FALSE)
num <- function(v) { v <- str_trim(v); v[v %in% c("*", "")] <- NA; as.numeric(gsub("[.]", "", v)) }   # "." = miles, sin decimales; "*" = suprimida
d <- tibble(anio = as.integer(x[[1]]), act = str_sub(x[[2]], 1, 6), nombre = x[[2]], subrubro = str_sub(x[[3]], 1, 3),
            empresas = num(x[[5]]), trab = num(x[[7]]), renta = num(x[[8]]), tp = num(x[[9]])) |>
  filter(str_detect(act, "^[0-9]{6}$"))
stopifnot(FARM %in% d$act, all(2005:2024 %in% d$anio))

if (FALSO) {
  set.seed(20260918)
  d <- d |> mutate(tp = round(runif(n(), 100, 50000)), trab = round(tp * runif(n(), 1, 1.5)),
                   renta = round(tp * runif(n(), 150, 600)), empresas = round(runif(n(), 10, 5000)))
  cat("MODO FALSO: valores reemplazados por números al azar\n\n")
}

# ---- 2. Comparaciones -------------------------------------------------------------
retail <- d |> filter(str_detect(act, "^47"))
base <- retail |> filter(anio %in% ANTES) |> group_by(act) |> summarise(tp_antes = mean(tp), .groups = "drop")
comp <- base |> filter(tp_antes >= 500, act != FARM) |> pull(act)
nombres <- d |> distinct(act, nombre)
cat(sprintf("Actividades de comercio minorista: %d | con >= 500 trabajadores-año en 2010-2013: %d (sin farmacias)\n",
            n_distinct(retail$act), length(comp)))
supr <- retail |> filter(act %in% c(FARM, comp), anio %in% c(PLAC_A, ANTES, DESPUES)) |>
  group_by(act) |> summarise(anios_renta_suprimida = sum(is.na(renta)), .groups = "drop")
cat(sprintf("Farmacias con renta suprimida en algún año usado: %s\n",
            ifelse(supr$anios_renta_suprimida[supr$act == FARM] > 0, "SÍ", "no")))
cat(sprintf("Comparaciones con renta suprimida en algún año usado (salen de la renta): %d\n",
            sum(supr$anios_renta_suprimida[supr$act != FARM] > 0)))
if (SOLO_LECTURA) {
  print(as.data.frame(nombres |> filter(act %in% comp) |> mutate(nombre = substr(nombre, 1, 90))))
  cat("\n=== MODO SOLO LECTURA: no se calculan cambios ni veredicto ===\n")
  quit(save = "no")
}
comp_renta <- supr |> filter(act != FARM, anios_renta_suprimida == 0) |> pull(act)

# ---- 3. Cambios -------------------------------------------------------------------
cambio <- function(dd, var, a, b, acts) {
  dd |> filter(act %in% acts) |>
    mutate(v = if (var == "rpt") renta / tp else .data[[var]]) |>
    group_by(act) |>
    summarise(v_a = mean(v[anio %in% a]), v_b = mean(v[anio %in% b]), .groups = "drop") |>
    mutate(cambio = log(v_b / v_a)) |> filter(is.finite(cambio)) |>
    arrange(desc(cambio)) |> mutate(rango = row_number())
}
evalua <- function(var, acts, despues = DESPUES, etiqueta = var, verbose = TRUE) {
  post <- cambio(d, var, ANTES, despues, c(FARM, acts))
  plac <- cambio(d, var, PLAC_A, ANTES, c(FARM, acts))
  f <- post |> filter(act == FARM); fp <- plac |> filter(act == FARM)
  exceso <- f$cambio - median(post$cambio[post$act != FARM])
  exceso_plac <- fp$cambio - median(plac$cambio[plac$act != FARM])
  n <- nrow(post); tercio <- ceiling(n / 3)
  cumple <- exceso > 0 && f$rango <= tercio && exceso > exceso_plac
  if (verbose) cat(sprintf("  %-28s cambio farmacias %+.3f | exceso %+.3f | rango %d de %d (tercio <= %d) | placebo: exceso %+.3f, rango %d | %s\n",
                           etiqueta, f$cambio, exceso, f$rango, n, tercio, exceso_plac, fp$rango,
                           ifelse(cumple, "SE CUMPLE", "no se cumple")))
  list(post = post, exceso = exceso, exceso_plac = exceso_plac, rango = f$rango, n = n, cumple = cumple, v_a = f$v_a)
}

cat("\n=== PRUEBA PRINCIPAL (antes 2010-2013, después 2015-2019) ===\n")
E <- evalua("tp", comp, etiqueta = "Trabajadores-año (TP)")
W <- evalua("rpt", comp_renta, etiqueta = "Renta por trabajador-año")
veredicto <- if (E$cumple && W$cumple) "CONSISTENTE CON EL SHOCK" else if (W$cumple) "SOLO COMPOSICIÓN" else
  if (E$cumple) "SOLO EMPLEO" else "NO SE VE"
extra <- E$v_a * (exp(E$exceso) - 1)
cat(sprintf("\n  Trabajadores-año de farmacias en 2010-2013: %s\n", format(round(E$v_a), big.mark = ".", decimal.mark = ",")))
cat(sprintf("  Trabajadores-año adicionales implícitos por el exceso: %s (rango del cálculo del paper: 1.310 a 1.840)\n",
            format(round(extra), big.mark = ".", decimal.mark = ",")))

# ---- 4. Chequeos ------------------------------------------------------------------
cat("\n=== CHEQUEO (i): comparaciones solo del subrubro 477 ===\n")
c477 <- intersect(comp, d$act[d$subrubro == "477"]); r477 <- intersect(comp_renta, c477)
Ei <- evalua("tp", c477, etiqueta = "TP"); Wi <- evalua("rpt", r477, etiqueta = "Renta por trabajador-año")
cat("\n=== CHEQUEO (ii): trabajadores informados (personas) ===\n")
Eii <- evalua("trab", comp, etiqueta = "Trabajadores informados")
cat("\n=== CHEQUEO (iii): después = 2016-2019 ===\n")
Eiii <- evalua("tp", comp, DESPUES[-1], etiqueta = "TP"); Wiii <- evalua("rpt", comp_renta, DESPUES[-1], etiqueta = "Renta por trabajador-año")
cat("\n=== CHEQUEO (v): número de empresas ===\n")
Ev <- evalua("empresas", comp, etiqueta = "Empresas")
cat("\n=== CHEQUEO (vi): renta total ===\n")
Evi <- evalua("renta", comp_renta, etiqueta = "Renta total")

cat("\n=== CHEQUEO (iv): año por año, farmacias menos la mediana de las comparaciones (log, 2013 = 0) ===\n")
anual <- function(var, acts) {
  d |> filter(act %in% c(FARM, acts)) |> mutate(v = if (var == "rpt") renta / tp else .data[[var]]) |>
    group_by(act) |> mutate(g = log(v / v[anio == 2013])) |> ungroup() |>
    group_by(anio) |> summarise(farm = g[act == FARM], med = median(g[act != FARM], na.rm = TRUE), .groups = "drop") |>
    mutate(exceso = farm - med)
}
A_tp <- anual("tp", comp); A_rpt <- anual("rpt", comp_renta)
tab <- A_tp |> select(anio, exceso_tp = exceso) |> left_join(A_rpt |> select(anio, exceso_rpt = exceso), by = "anio")
print(as.data.frame(tab |> mutate(across(-anio, ~ round(.x, 3)))))

# ---- 5. Veredicto y guardado --------------------------------------------------------
cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", veredicto))
cat(sprintf("  TP: %s | renta por trabajador-año: %s\n", ifelse(E$cumple, "se cumple", "no se cumple"),
            ifelse(W$cumple, "se cumple", "no se cumple")))
if (!FALSO) {
  saveRDS(list(veredicto = veredicto, E = E, W = W, extra = extra, comp = comp, comp_renta = comp_renta,
               chequeos = list(i = list(Ei, Wi), ii = Eii, iii = list(Eiii, Wiii), v = Ev, vi = Evi), anual = tab),
          "data/processed/sii_empleo_farmacias.rds")
  fig <- bind_rows(A_tp |> mutate(var = "Trabajadores-año"), A_rpt |> mutate(var = "Renta por trabajador-año"))
  p <- ggplot(fig |> filter(anio <= 2019), aes(anio, exceso, colour = var)) +
    geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
    geom_vline(xintercept = 2014, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
    geom_line(linewidth = 0.9) + geom_point(size = 1.6) +
    scale_colour_manual(values = c("Trabajadores-año" = "#B22222", "Renta por trabajador-año" = "#2166AC")) +
    scale_x_continuous(breaks = 2005:2019) +
    labs(x = "Año comercial", y = "Farmacias menos mediana del comercio\n(log, 2013 = 0)", colour = NULL) +
    theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank(), legend.position = "bottom",
                                          axis.text.x = element_text(angle = 45, hjust = 1))
  ggsave("output/figuras/sii_farmacias_vs_comercio.png", p, width = 7, height = 4.2, dpi = 300)
}
