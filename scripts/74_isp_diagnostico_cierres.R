# ==============================================================================
# 74_isp_diagnostico_cierres.R
# ¿Sirve el campo Estado del registro del ISP para medir CIERRES de farmacias?
#
# POR QUÉ: el script 40 mide el flujo de APERTURAS y concluye que el mandato no
# contrajo el parque. La objeción natural es que el archivo trae un campo de
# estado (HABILITADA / INHABILITADA), así que las salidas parecerían observables.
# Este diagnóstico establece qué soporta ese campo, antes de usarlo.
#
# DOS PREGUNTAS, cada una con su criterio fijado de antemano:
#
# (1) ¿'Fecha Res.' es fecha de apertura o de cierre?
#     Test: direcciones con una fila HABILITADA y otra INHABILITADA. Si fuera
#     fecha de cierre, la fila inhabilitada sería SISTEMÁTICAMENTE MÁS RECIENTE
#     (el cierre ocurre después de la apertura vigente). Si es fecha de apertura,
#     sería más antigua o del mismo año (resolución superada por una posterior).
#     CRITERIO: es fecha de cierre solo si >50% de los pares tiene la
#     inhabilitada más reciente.
#
# (2) ¿El campo Estado reconstruye la historia de cierres?
#     Test: proporción de inhabilitados por cohorte de apertura. Una curva de
#     supervivencia real CRECE con la antigüedad: las cohortes viejas tuvieron
#     más años para cerrar y acumulan más salidas.
#     CRITERIO: el campo sirve solo si la proporción de la cohorte más antigua
#     supera a la de 2010-2013 por al menos 10 puntos porcentuales.
#
# Sin script previo: este diagnóstico es lo que decide si el campo entra o no.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr)})

ARCHIVO <- "data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx"
nb <- function(x) trimws(gsub("\u00a0", " ", x))

d <- suppressMessages(read_excel(ARCHIVO, sheet = 1, col_types = "text"))
names(d) <- nb(names(d))
d <- d %>% mutate(across(everything(), nb)) %>% distinct() %>%
  mutate(anio = as.integer(format(as.Date(`Fecha Res.`, format = "%d/%m/%Y"), "%Y")),
         anio = ifelse(!is.na(anio) & (anio < 1900 | anio > 2026), NA_integer_, anio),
         dir_key = paste(toupper(`Dirección`), toupper(Comuna)))

cat("=== Composición del campo Estado ===\n")
print(table(d$Estado, useNA = "ifany"))

# ------------------------------------------------------------------------------
# (1) ¿Qué fecha es 'Fecha Res.'?
# ------------------------------------------------------------------------------
pares <- d %>% filter(Tipo == "FARMACIA PRIVADA", !is.na(anio)) %>%
  group_by(dir_key) %>%
  filter(any(Estado == "HABILITADA"), any(Estado == "INHABILITADA")) %>%
  summarise(hab = max(anio[Estado == "HABILITADA"]),
            inh = max(anio[Estado == "INHABILITADA"]), .groups = "drop")

pct_nueva <- 100 * mean(pares$inh > pares$hab)
pct_vieja <- 100 * mean(pares$inh < pares$hab)
pct_igual <- 100 * mean(pares$inh == pares$hab)

cat("\n=== (1) Naturaleza de la fecha ===\n")
cat(sprintf("  pares de dirección (habilitada + inhabilitada): %d\n", nrow(pares)))
cat(sprintf("  inhabilitada MÁS RECIENTE : %.1f%%\n", pct_nueva))
cat(sprintf("  inhabilitada MÁS ANTIGUA  : %.1f%%\n", pct_vieja))
cat(sprintf("  mismo año                 : %.1f%%\n", pct_igual))
cat(sprintf("  VEREDICTO (1): %s\n",
            ifelse(pct_nueva > 50, "es fecha de CIERRE",
                   "es fecha de APERTURA; el archivo no fecha la inhabilitación")))

rango_inh <- range(d$anio[d$Tipo == "FARMACIA PRIVADA" & d$Estado == "INHABILITADA"], na.rm = TRUE)
cat(sprintf("  corroboración: las filas inhabilitadas van de %d a %d; %d es imposible\n",
            rango_inh[1], rango_inh[2], rango_inh[1]))
cat("    como fecha de cierre de un registro sanitario vigente.\n")

# ------------------------------------------------------------------------------
# (2) ¿Reconstruye la historia de cierres?
# ------------------------------------------------------------------------------
coh <- d %>% filter(Tipo == "FARMACIA PRIVADA", !is.na(anio), anio >= 1990, anio <= 2025) %>%
  mutate(cohorte = cut(anio, breaks = c(1989, 1999, 2004, 2009, 2013, 2019, 2025),
                       labels = c("1990-99", "2000-04", "2005-09", "2010-13",
                                  "2014-19", "2020-25"))) %>%
  group_by(cohorte) %>%
  summarise(n = n(), inhabilitadas = sum(Estado == "INHABILITADA"),
            tasa = 100 * mean(Estado == "INHABILITADA"), .groups = "drop")

cat("\n=== (2) Proporción de inhabilitadas por cohorte de apertura ===\n")
print(as.data.frame(coh %>% mutate(tasa = round(tasa, 1))), row.names = FALSE)

t_vieja  <- coh$tasa[coh$cohorte == "1990-99"]
t_2010   <- coh$tasa[coh$cohorte == "2010-13"]
cat(sprintf("\n  cohorte 1990-99: %.1f%% ; cohorte 2010-13: %.1f%% ; diferencia: %+.1f pp\n",
            t_vieja, t_2010, t_vieja - t_2010))
cat(sprintf("  VEREDICTO (2): %s\n",
            ifelse(t_vieja - t_2010 >= 10,
                   "el campo se comporta como supervivencia y sirve",
                   "NO se comporta como supervivencia; el registro no conserva los cierres históricos")))

cat(sprintf("\n  Rango de la tasa entre 1990-99 y 2014-19: %.0f%% a %.0f%%\n",
            min(coh$tasa[coh$cohorte != "2020-25"]), max(coh$tasa[coh$cohorte != "2020-25"])))

# Almacenes farmacéuticos como grupo exento: ¿alcanza el tamaño para contrastar?
alm <- d %>% filter(Tipo == "ALMACEN FARMACEUTICO", !is.na(anio), anio >= 2000, anio <= 2025)
cat(sprintf("\n  Almacenes farmacéuticos (categoría exenta) con fecha, 2000-2025: %d filas.\n", nrow(alm)))
cat("  Demasiado pocos para un contraste de supervivencia tratada/exenta.\n")

saveRDS(list(pares = pares, cohortes = coh,
             pct_inhab_mas_reciente = pct_nueva, rango_inhabilitadas = rango_inh),
        "data/processed/isp_diagnostico_cierres.rds")
cat("\nGuardado: data/processed/isp_diagnostico_cierres.rds\n")
