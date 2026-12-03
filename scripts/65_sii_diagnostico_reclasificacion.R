# ==============================================================================
# 65_sii_diagnostico_reclasificacion.R
# Diagnóstico NO fijado de antemano del script 64: ¿los saltos de la serie de empleo de
# farmacias (actividad SII 477201) vienen de empresas grandes que cambian de código?
#
# POR QUÉ: el script 64 dio SOLO EMPLEO, con un exceso de trabajadores-año que implica unos
# 5.200 puestos adicionales (tres veces el cálculo del shock) y una serie anual que salta
# +-0,3 a 0,4 en logaritmo también antes de la ley. El SII clasifica cada empresa por su
# actividad principal declarada en cada año: si una cadena de farmacias (o su empleador
# formal) cambia de código, la serie de la actividad salta sin que cambie el empleo.
#
# QUÉ MIRA, año por año, 2005-2024: (a) trabajadores-año de 477201 en total y en el tramo de
# empresas con 250 o más trabajadores, y cuántas empresas hay en ese tramo; (b) lo mismo para
# 464907 (venta al por mayor de productos farmacéuticos), el código al que podría pertenecer
# una cadena integrada; (c) la suma de ambos.
#
# NO CAMBIA el veredicto del script 64. Sirve para decidir cómo se lee su magnitud.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr)})

x <- read.delim("data/raw/sii_empresas/PUB_ACT_TRTRAB.txt", skip = 4, colClasses = "character",
                check.names = FALSE, encoding = "UTF-8")
# en este archivo el punto es decimal (a diferencia de PUB_ACT.txt, donde separa miles)
num <- function(v) { v <- str_trim(v); v[v %in% c("*", "")] <- NA; as.numeric(v) }
d <- tibble(anio = as.integer(num(x[[1]])), act = str_sub(x[[2]], 1, 6), tramo = str_sub(x[[5]], 1, 1),
            empresas = num(x[[6]]), tp = num(x[[10]])) |>
  filter(act %in% c("477201", "464907"), !is.na(anio))
stopifnot(all(2005:2024 %in% d$anio))

tab <- d |> group_by(anio, act) |>
  summarise(tp_total = sum(tp, na.rm = TRUE), tp_250 = sum(tp[tramo == "4"], na.rm = TRUE),
            emp_250 = sum(empresas[tramo == "4"], na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = act, values_from = c(tp_total, tp_250, emp_250)) |>
  mutate(tp_suma = tp_total_477201 + tp_total_464907,
         dlog_477201 = c(NA, diff(log(tp_total_477201))), dlog_suma = c(NA, diff(log(tp_suma))))
print(as.data.frame(tab |> mutate(across(c(dlog_477201, dlog_suma), ~ round(.x, 3)))), row.names = FALSE)

cat("\nCorrelación de los cambios anuales entre 477201 y 464907 (negativa = traspasos entre códigos):",
    round(cor(diff(log(tab$tp_total_477201)), diff(log(tab$tp_total_464907))), 3), "\n")
saveRDS(tab, "data/processed/sii_diagnostico_reclasificacion.rds")
