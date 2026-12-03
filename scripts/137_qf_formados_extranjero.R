# 137_qf_formados_extranjero.R
# Tarea C1 del plan de mejora (2026-10-18): químicos farmacéuticos formados en el extranjero inscritos en el Registro
# Nacional de Prestadores Individuales de Salud (Superintendencia de Salud), para reemplazar en la nota de la Sección III
# y en el apéndice en línea las cifras del informe gremial (Morris Peralta, 2025: 636 en julio de 2018 y 2.072 en
# febrero de 2025), que Paola pidió no usar.
#
# Reproduce el conteo del script 31 del repo conjunto (code/31_registro_qf.do, Resultados/31_registro_qf.log): 598
# formados afuera inscritos al 31-07-2018 y 1.977 al 28-02-2025. Formado afuera: título de un país extranjero o
# reconocido por el Ministerio de Relaciones Exteriores (convenio) o por el Mineduc. El registro es una foto de junio de
# 2026 y no trae a quienes salieron de él antes, así que los conteos son un piso.
#
# Entrada: data/raw/superintendencia_salud/base.xlsx (hoja QM; trae datos personales, que no salen del script).
# Salida:  data/processed/qf_formados_extranjero.rds (solo conteos agregados).

suppressPackageStartupMessages({
  library(dplyr)
  library(readxl)
  library(stringr)
})

d <- read_excel("data/raw/superintendencia_salud/base.xlsx", sheet = "QM", guess_max = 20000)
stopifnot(ncol(d) == 20)
cat("Filas del registro:", nrow(d), "\n")

d <- d |>
  transmute(
    nacion    = `nacionalidad`,
    tipo_inst = `Tipo de institución`,
    fins      = as.Date(`Fecha Inscripción en el Registro`),
    pais      = str_to_title(str_trim(`Pais`))
  ) |>
  mutate(
    pais   = case_when(pais == "Peru" ~ "Perú", pais == "Mérida" ~ "Venezuela", TRUE ~ pais),
    pais   = if_else(is.na(pais) | pais %in% c("-", "0"), "", pais),
    afuera = pais != "" | tipo_inst %in% c("Minrel", "Mineduc"),
    chileno = toupper(nacion) == "CHILENA"
  )
stopifnot(!any(is.na(d$fins)))

fechas <- as.Date(c("2018-07-31", "2025-02-28"))
cuenta <- bind_rows(lapply(fechas, function(f) {
  x <- filter(d, fins <= f)
  tibble(fecha = f, inscritos = nrow(x), formados_afuera = sum(x$afuera),
         extranjeros_nacionalidad = sum(!x$chileno))
})) |>
  mutate(pct_afuera = 100 * formados_afuera / inscritos)
print(cuenta)

# Guardas: el conteo del script 31 del repo conjunto
stopifnot(cuenta$formados_afuera == c(598, 1977))
stopifnot(cuenta$extranjeros_nacionalidad == c(585, 1963))

saveRDS(cuenta, "data/processed/qf_formados_extranjero.rds")
cat("Guardado data/processed/qf_formados_extranjero.rds\n")
