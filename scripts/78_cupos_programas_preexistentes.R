# ==============================================================================
# 78_cupos_programas_preexistentes.R
# CORTE Y CUPOS DE LOS PROGRAMAS DE QF QUE YA ESTABAN EN EL SISTEMA CENTRALIZADO
#
# ------------------------------------------------------------------------------
# POR QUE EXISTE ESTE SCRIPT
# ------------------------------------------------------------------------------
# Corrige el hallazgo 1ba (2026-09-23), que se calculo sin script y agregando
# POR UNIVERSIDAD. Esa agregacion tenia dos problemas, detectados el 2026-09-24
# al releer el manuscrito:
#
#   1. Las "nueve" eran universidades, no programas. La Andres Bello tiene dos
#      programas en 2013 y tres en 2019.
#   2. El total de 2019 (1.089 cupos) incluia la sede nueva de la Andres Bello en
#      Concepcion (codigo 41167, 123 cupos), abierta en 2018. Era capacidad nueva
#      contada como capacidad instalada.
#
# ------------------------------------------------------------------------------
# DEFINICION
# ------------------------------------------------------------------------------
# Programa = codigo de carrera del DEMRE (carrera x universidad x sede). Se toman
# los programas de QF presentes en el proceso de admision 2013 y tambien en el de
# 2019. En 2013 el sistema tenia diez y los diez siguen en 2019, de modo que el
# conjunto es el sistema completo de 2013. Es el mismo conjunto balanceado sobre
# el que el manuscrito reporta el alza de 46 puntos del corte (Seccion VII.C).
#
# Es un conteo descriptivo, sin inferencia ni criterio de rechazo.
#
# Entrada: data/processed/demre_panel_programa_2007_2019.rds
# Salida:  data/processed/cupos_programas_preexistentes.rds
# ==============================================================================

suppressMessages(library(dplyr))

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds") %>%
  filter(es_qf)

base <- panel %>% filter(anio == 2013) %>%
  select(cod, universidad, corte_2013 = corte, cupos_2013 = cupos, pp_2013 = post_primera)
fin <- panel %>% filter(anio == 2019) %>%
  select(cod, corte_2019 = corte, cupos_2019 = cupos, pp_2019 = post_primera)

prog <- inner_join(base, fin, by = "cod") %>%
  mutate(d_corte = corte_2019 - corte_2013,
         d_cupos = cupos_2019 / cupos_2013 - 1) %>%
  arrange(corte_2013)

stopifnot(nrow(prog) == nrow(base))   # todos los programas de 2013 siguen en 2019

total_2019 <- sum(panel$cupos[panel$anio == 2019])

options(width = 200)
print(as.data.frame(prog), digits = 3)
cat("\nProgramas presentes en 2013 y 2019:", nrow(prog), "\n")
cat("Subieron el corte:", sum(prog$d_corte > 0), "de", nrow(prog), "\n")
cat("Mediana del alza del corte:", round(median(prog$d_corte), 1), "puntos\n")
cat("Cortes de 2013 bajo 510 puntos:", sum(prog$corte_2013 < 510),
    "(", paste(round(prog$corte_2013[prog$corte_2013 < 510]), collapse = ", "), ")\n")
cat("Cupos:", sum(prog$cupos_2013), "->", sum(prog$cupos_2019),
    sprintf("(%+.1f%%)", 100 * (sum(prog$cupos_2019) / sum(prog$cupos_2013) - 1)), "\n")
cat("Recortaron cupos:", sum(prog$d_cupos < 0), "de", nrow(prog), "\n")
cat("Mediana del cambio de cupos:", sprintf("%+.1f%%", 100 * median(prog$d_cupos)), "\n")
cat("Cupos del sistema en 2019:", total_2019,
    "| en programas que no estaban en 2013:", total_2019 - sum(prog$cupos_2019), "\n")

# ------------------------------------------------------------------------------
# El scatter de selectividad del hallazgo 1ba, rehecho por programa. La version
# por universidad (+0,11 y +0,03) tambien estaba contaminada por la sede nueva
# de la Andres Bello. Con diez puntos es descriptivo, sin inferencia.
# ------------------------------------------------------------------------------
cat("\nCorrelacion corte 2013 vs cambio de cupos (%):",
    round(cor(prog$corte_2013, prog$d_cupos), 2), "\n")
cat("Correlacion corte 2013 vs cambio de primeras preferencias (%):",
    round(cor(prog$corte_2013, prog$pp_2019 / prog$pp_2013 - 1), 2), "\n")

# ------------------------------------------------------------------------------
# Cupos por grupo y año. Baja selectividad = los cuatro programas con corte 2013
# bajo 510 puntos; nuevos = codigos que no estaban en el sistema en 2013.
# ------------------------------------------------------------------------------
baja <- prog$cod[prog$corte_2013 < 510]
grupos <- panel %>% filter(anio >= 2013) %>%
  mutate(grupo = case_when(!cod %in% prog$cod ~ "nuevos en el sistema",
                           cod %in% baja      ~ "preexistentes, baja selectividad",
                           TRUE               ~ "preexistentes, selectivos")) %>%
  group_by(grupo, anio) %>% summarise(cupos = sum(cupos), .groups = "drop") %>% arrange(anio) %>%
  tidyr::pivot_wider(names_from = anio, values_from = cupos)
cat("\nCupos por grupo:\n"); print(as.data.frame(grupos))

saveRDS(prog, "data/processed/cupos_programas_preexistentes.rds")
