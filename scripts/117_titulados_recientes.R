# ==============================================================================
# 117_titulados_recientes.R
# Criterio fijado y subido antes de correr: docs/criterio_titulados_recientes.md (commit 8ef2c45).
#
# Los titulados observados de QF, sin proyectar nada (decisiones §16):
#  1. la serie 2007-2025, total y por institución;
#  2. el nivel previo a la ley, promedio 2013-2015 (497), y 2011-2015 como sensibilidad;
#  3. los titulados de 2023-2025 en los programas abiertos en 2016-2019 (programa = institución x región de la
#     sede; apertura = primer año con al menos cinco estudiantes de primer año, ninguno así antes; 1ak y 1ch);
#  4. los titulados de 2023-2025 por sobre el nivel previo y los de los programas nuevos, frente a los puestos de
#     jornada completa del mandato (techo de 1ck, script 116).
# Descriptivo, sin regla de "se cumple o no".
# Datos: titulados MINEDUC 20250718 para 2007-2023 y 20260817 para 2024-2025, en UTF-8; QF con las reglas de glosa
# del script 30. Guardas: la serie de la versión 20250718 reproduce el panel del script 30 en 2007-2024 y las cifras
# de 2d; 2024 y 2025 de la versión 20260817 reproducen el script 43; el promedio 2013-2015 da 497; los programas
# nuevos son los ocho de 1ae y 1ch.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr)})

# Reglas del script 30, leídas desde su fuente para no duplicarlas a mano (como en el script 43)
src <- readLines("scripts/30_titulados_pool18_event_study.R", encoding = "UTF-8")
eval(parse(text = src[21:77]))
ascii <- function(x) toupper(iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT"))

cols <- c("cat_periodo", "nivel_global", "nivel_carrera_1", "nomb_carrera", "cod_inst", "nomb_inst", "region_sede")
leer_qf <- function(f) {
  hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
  d <- read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) |>
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos)
  g <- unique(d$nomb_carrera); es_qf <- g[vapply(g, function(x) identical(carrera_de(x), qf), logical(1))]
  d |> filter(nomb_carrera %in% es_qf) |>
    count(anio = as.integer(cat_periodo), cod_inst, nomb_inst, region = region_sede, name = "n")
}
viejos <- sprintf("data/raw/mineduc/20250718_Titulados_Ed_Superior_%d_WEB.csv", 2007:2024)
nuevos <- sprintf("data/raw/mineduc/version_20260907/20260817_Titulados_Ed_Superior_%d_WEB.csv", 2024:2025)
tv <- bind_rows(lapply(viejos, function(f) { cat("Titulados", basename(f), "\n"); leer_qf(f) }))
tn <- bind_rows(lapply(nuevos, function(f) { cat("Titulados", basename(f), "\n"); leer_qf(f) }))

# --- Guardas de la serie ---------------------------------------------------------------------------
sv <- tv |> group_by(anio) |> summarise(n = sum(n), .groups = "drop")
p30 <- readRDS("data/processed/titulados_pool18_event_study.rds")$panel |> filter(carrera == qf) |> arrange(anio)
stopifnot(identical(as.integer(sv$n), as.integer(p30$n_titulados)))
stopifnot(all(sv$n[match(c(2019, 2022, 2023, 2024), sv$anio)] == c(491, 775, 955, 1048)))
s43 <- readRDS("data/processed/titulados_version_20260817.rds")
sn <- tn |> group_by(anio) |> summarise(n = sum(n), .groups = "drop")
stopifnot(sn$n[sn$anio == 2024] == s43$comparacion_2024$nuevo[s43$comparacion_2024$carrera == qf],
          sn$n[sn$anio == 2025] == s43$titulados_2025$n[s43$titulados_2025$carrera == qf])
cat("Guardas: la versión 20250718 reproduce el panel del script 30 (2007-2024) y 2d; 2024 y 2025 de la 20260817,",
    "el script 43.\n")

# --- 1. La serie 2007-2025 -----------------------------------------------------------------------------
tit <- bind_rows(tv |> filter(anio <= 2023), tn) |> mutate(cod_inst = as.character(as.integer(cod_inst)), reg = ascii(region))
serie <- tit |> group_by(anio) |> summarise(titulados = sum(n), .groups = "drop")
cat("\n=== 1. Titulados de QF por año (2007-2023 versión 20250718; 2024-2025 versión 20260817) ===\n")
print(as.data.frame(serie), row.names = FALSE)
cat(sprintf("2024 en la versión 20250718: %d (en la 20260817: %d)\n", sv$n[sv$anio == 2024], sn$n[sn$anio == 2024]))

nombre <- tit |> group_by(cod_inst) |> slice_max(anio, n = 1, with_ties = FALSE) |> ungroup() |> select(cod_inst, nomb_inst)
por_inst <- tit |> group_by(cod_inst, anio) |> summarise(n = sum(n), .groups = "drop") |> left_join(nombre, by = "cod_inst") |>
  mutate(institucion = substr(nomb_inst, 1, 38))
tab_inst <- por_inst |> filter(anio >= 2013) |> select(institucion, anio, n) |>
  pivot_wider(names_from = anio, values_from = n, values_fill = 0, names_sort = TRUE) |> arrange(desc(`2025`))
cat("\n=== 1. Titulados de QF por institución, 2013-2025 ===\n"); print(as.data.frame(tab_inst), row.names = FALSE)

# --- 2. El nivel previo a la ley -------------------------------------------------------------------------
previo <- c(p13_15 = mean(serie$titulados[serie$anio %in% 2013:2015]), p11_15 = mean(serie$titulados[serie$anio %in% 2011:2015]))
stopifnot(round(previo[["p13_15"]]) == 497)
cat(sprintf("\n=== 2. Nivel previo: promedio 2013-2015 %.1f; 2011-2015 %.1f ===\n", previo[["p13_15"]], previo[["p11_15"]]))

# --- 3. Los programas abiertos en 2016-2019 -----------------------------------------------------------------
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
mat <- readRDS("data/processed/mineduc_primer_anio_programas_2007_2019.rds") |> left_join(mapa, by = "nomb_carrera") |>
  filter(carrera == qf) |> mutate(cod_inst = as.character(as.integer(cod_inst)), reg = ascii(region)) |>
  group_by(anio, cod_inst, nomb_inst, reg) |> summarise(n = sum(n), .groups = "drop")
aperturas <- mat |> filter(n >= 5) |> group_by(cod_inst, reg) |> summarise(apertura = min(anio), .groups = "drop") |>
  left_join(mat |> distinct(cod_inst, nomb_inst) |> group_by(cod_inst) |> slice(1) |> ungroup(), by = "cod_inst")
nuevos_prog <- aperturas |> filter(apertura %in% 2016:2019) |> arrange(apertura, nomb_inst)
cat("\n=== 3. Programas de QF por año de apertura (institución x región de la sede) ===\n")
print(as.data.frame(aperturas |> mutate(nomb_inst = substr(nomb_inst, 1, 38)) |> arrange(apertura, nomb_inst)), row.names = FALSE)
ni <- ascii(nuevos_prog$nomb_inst); nr <- nuevos_prog$reg
esperados <- c(ufro = any(grepl("FRONTERA", ni)), ubo = any(grepl("BERNARDO O", ni)),
               aut_rm = any(grepl("AUTONOMA", ni) & grepl("METROPOLITANA", nr)), aut_maule = any(grepl("AUTONOMA", ni) & grepl("MAULE", nr)),
               aut_arauc = any(grepl("AUTONOMA", ni) & grepl("ARAUCANIA", nr)), unab_bio = any(grepl("ANDRES BELLO", ni) & grepl("BIO", nr)),
               uss_lagos = any(grepl("SAN SEBASTIAN", ni) & grepl("LAGOS", nr)), ucm = any(grepl("CATOLICA DEL MAULE", ni)))
stopifnot(all(esperados), nrow(nuevos_prog) == 8)
cat("Guarda: los programas abiertos en 2016-2019 son los ocho de 1ae y 1ch.\n")

# Regiones de las sedes en titulados frente a matrícula, para que el cruce no pierda programas en silencio
reg_tit <- tit |> filter(anio >= 2016) |> distinct(cod_inst, reg)
falta <- nuevos_prog |> anti_join(reg_tit, by = c("cod_inst", "reg"))
cat("Programas nuevos sin titulados en 2016-2025 con la misma institución y región:", nrow(falta), "\n")
if (nrow(falta) > 0) print(as.data.frame(falta))

tit_prog <- tit |> left_join(aperturas |> select(cod_inst, reg, apertura), by = c("cod_inst", "reg")) |>
  mutate(grupo = case_when(apertura %in% 2016:2019 ~ "abiertos en 2016-2019",
                           !is.na(apertura) & apertura <= 2015 ~ "abiertos hasta 2015",
                           TRUE ~ "sin programa activo en 2007-2019"))
por_grupo <- tit_prog |> filter(anio >= 2013) |> group_by(grupo, anio) |> summarise(n = sum(n), .groups = "drop") |>
  pivot_wider(names_from = anio, values_from = n, values_fill = 0, names_sort = TRUE)
cat("\n=== 3. Titulados de QF según el año de apertura de su programa, 2013-2025 ===\n"); print(as.data.frame(por_grupo), row.names = FALSE)
nuevos_tit <- tit_prog |> filter(grupo == "abiertos en 2016-2019") |> group_by(nomb_inst, reg, apertura, anio) |>
  summarise(n = sum(n), .groups = "drop") |> mutate(nomb_inst = substr(nomb_inst, 1, 34)) |>
  pivot_wider(names_from = anio, values_from = n, values_fill = 0, names_sort = TRUE) |> arrange(apertura, nomb_inst)
cat("\n=== 3. Titulados de cada programa abierto en 2016-2019 ===\n"); print(as.data.frame(nuevos_tit), row.names = FALSE)

# --- 4. Frente a los puestos del mandato -------------------------------------------------------------------
techo <- readRDS("data/processed/cobertura_matricula_desde_2018.rds")$techo |> group_by(horas) |>
  summarise(min = min(techo), max = max(techo), .groups = "drop")
t2325 <- serie |> filter(anio %in% 2023:2025)
sobre <- c(p13_15 = sum(t2325$titulados - previo[["p13_15"]]), p11_15 = sum(t2325$titulados - previo[["p11_15"]]))
nuevos_2325 <- sum(tit_prog$n[tit_prog$grupo == "abiertos en 2016-2019" & tit_prog$anio %in% 2023:2025])
cat("\n=== 4. Titulados de 2023-2025 frente a los puestos de jornada completa del mandato ===\n")
cat(sprintf("Titulados 2023-2025: %s (suma %d)\n", paste(t2325$anio, t2325$titulados, collapse = ", "), sum(t2325$titulados)))
cat(sprintf("Por sobre el nivel previo: %.0f con 2013-2015; %.0f con 2011-2015\n", sobre[["p13_15"]], sobre[["p11_15"]]))
cat(sprintf("En los programas abiertos en 2016-2019: %d\n", nuevos_2325))
comp <- techo |> mutate(sobre_previo_min = 100 * sobre[["p13_15"]] / max, sobre_previo_max = 100 * sobre[["p13_15"]] / min,
                        nuevos_min = 100 * nuevos_2325 / max, nuevos_max = 100 * nuevos_2325 / min)
print(as.data.frame(comp |> mutate(across(where(is.numeric), ~ round(.x, 1)))), row.names = FALSE)

# Lectura de la serie agregada después de verla (no prevista en el criterio): titulados por sobre el nivel previo
# en cada año desde la ley, y su suma en 2014-2022, antes de la ventana 2023-2025.
exceso <- serie |> filter(anio >= 2014) |> mutate(sobre_previo = round(titulados - previo[["p13_15"]]))
cat("\nTitulados por sobre el nivel previo (2013-2015) en cada año:", paste(exceso$anio, exceso$sobre_previo, collapse = " | "), "\n")
acum_14_22 <- sum(exceso$sobre_previo[exceso$anio %in% 2014:2022])
cat(sprintf("Suma 2014-2022: %+d (2014-2021: %+d)\n", acum_14_22, sum(exceso$sobre_previo[exceso$anio %in% 2014:2021])))

saveRDS(list(serie = serie, version_vieja_2024 = sv$n[sv$anio == 2024], por_institucion = por_inst, tabla_institucion = tab_inst,
             previo = previo, aperturas = aperturas, programas_nuevos = nuevos_prog, por_grupo = por_grupo,
             titulados_programas_nuevos = nuevos_tit, sobre_previo_2023_2025 = sobre, nuevos_2023_2025 = nuevos_2325,
             techo = techo, comparacion = comp, exceso_por_anio = exceso, exceso_2014_2022 = acum_14_22),
        "data/processed/titulados_recientes.rds")
cat("\n[guardado] data/processed/titulados_recientes.rds\n")
