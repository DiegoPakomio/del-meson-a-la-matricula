# ==============================================================================
# 69_costo_de_la_matricula_adicional.R
# ¿Cuánto cuesta la inversión educativa que atrajo la reforma?
#
# POR QUÉ: el referato simulado del 2026-09-20 (R3.2) objeta que el paper cuenta 1.510
# matrículas adicionales y las llama inversión educativa sin restar lo que esa inversión
# cuesta. Los aranceles están en los mismos registros de matrícula que usa el paper.
#
# QUÉ CALCULA: el arancel anual y la matrícula (el pago de inscripción) de los programas
# de Química y Farmacia, promediados sobre los estudiantes de primer año de cada año, y
# el costo de arancel de la matrícula adicional atribuible a la reforma:
#   costo = matrícula adicional acumulada 2014-2019 x arancel promedio x años cursados.
# Se reportan dos versiones de "años cursados", porque cerca de la mitad de los entrantes
# no se titula:
#   (a) cota alta: cinco años para todos, la duración formal;
#   (b) escenario con deserción: los que se titulan cursan cinco años y los que no,
#       dos, que es el supuesto explícito y grueso que se declara en el texto.
# No es un cálculo de retorno privado: falta el ingreso no percibido mientras se estudia
# y el valor del título. Es el orden de magnitud del costo que el paper no reportaba.
#
# ADVERTENCIA QUE SE REPORTA: desde 2016 la gratuidad cubre el arancel de parte de los
# estudiantes en las universidades adscritas, de modo que una fracción de este costo la
# paga el Estado y no el estudiante. El registro no dice quién paga cada matrícula, así
# que el cálculo es del costo total, sin repartirlo.
#
# DATOS: registros de matrícula de MINEDUC, campos valor_arancel y valor_matricula, ya
# expresados en pesos de cada año. Se informa también el promedio en pesos de 2019
# deflactado por el IPC, cuando el dato esté disponible; si no, se reporta en pesos
# corrientes y se declara.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr)})

QF <- "QUIMICA Y FARMACIA"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")

archivos <- list.files("data/raw/mineduc",
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)
anio_arch <- as.integer(regmatches(archivos, regexpr("[0-9]{4}(?=_PUBL)", archivos, perl = TRUE)))
archivos <- archivos[anio_arch >= 2013 & anio_arch <= 2019]

leer <- function(path) {
  h <- strsplit(readLines(path, n = 1, encoding = "latin1"), ";")[[1]]
  usar <- c("cat_periodo", "anio_ing_carr_ori", "cod_inst", "nomb_inst", "nomb_carrera",
            "nivel_global", "nivel_carrera_1", "valor_arancel", "valor_matricula",
            "dur_total_carr")
  cc <- ifelse(h %in% usar, "character", "NULL")
  read.csv2(path, colClasses = cc, encoding = "Latin1") %>%
    mutate(anio = as.integer(cat_periodo), anio_ing = as.integer(anio_ing_carr_ori)) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos, anio_ing == anio) %>%
    left_join(mapa, by = "nomb_carrera") %>%
    filter(!is.na(carrera), unname(carrera) == QF) %>%
    transmute(anio, cod_inst, inst = nomb_inst,
              arancel = suppressWarnings(as.numeric(valor_arancel)),
              matricula = suppressWarnings(as.numeric(valor_matricula)),
              dur = suppressWarnings(as.numeric(dur_total_carr)))
}

cat("Leyendo", length(archivos), "archivos...\n")
d <- map_dfr(archivos, leer)

resumen <- d %>% group_by(anio) %>%
  summarise(n = n(), sin_arancel = sum(is.na(arancel) | arancel <= 0),
            arancel_prom = mean(arancel[arancel > 0], na.rm = TRUE),
            arancel_med = median(arancel[arancel > 0], na.rm = TRUE),
            matricula_prom = mean(matricula[matricula > 0], na.rm = TRUE),
            dur_prom = mean(dur[dur > 0], na.rm = TRUE), .groups = "drop")
cat("\n=== Arancel y matrícula de los programas de QF, por año (pesos corrientes) ===\n")
print(as.data.frame(resumen %>% mutate(across(where(is.numeric), ~ round(.x)))), row.names = FALSE)

top <- d %>% filter(anio == 2019, arancel > 0) %>% group_by(inst) %>%
  summarise(n = n(), arancel = round(mean(arancel)), .groups = "drop") %>% arrange(desc(n))
cat("\n=== 2019: arancel por institución (ordenado por matriculados) ===\n")
print(as.data.frame(top), row.names = FALSE)

# --- Costo de la matrícula adicional -------------------------------------------
ADICIONAL <- 1514            # matrícula adicional acumulada 2014-2019 (script 55)
TIT_ALTA  <- 0.4244          # se titula dentro de 7 años (curva de todas)
TIT_BAJA  <- 0.3478          # ídem, universidades de baja selectividad
ar19 <- resumen$arancel_prom[resumen$anio == 2019]
ar_prom <- mean(resumen$arancel_prom[resumen$anio %in% 2014:2019])

costo <- function(arancel, anios_tit, anios_no, p_tit) {
  ADICIONAL * arancel * (p_tit * anios_tit + (1 - p_tit) * anios_no)
}
cat(sprintf("\nArancel promedio 2019: $%s | promedio 2014-2019: $%s (pesos corrientes de cada año)\n",
            format(round(ar19), big.mark = "."), format(round(ar_prom), big.mark = ".")))
cat(sprintf("(a) cota alta, cinco años todos: $%s millones\n",
            format(round(ADICIONAL * ar19 * 5 / 1e6), big.mark = ".")))
for (p in c(TIT_ALTA, TIT_BAJA)) {
  cat(sprintf("(b) con deserción (titula %.0f%%, cinco años; el resto dos): $%s millones\n",
              100 * p, format(round(costo(ar19, 5, 2, p) / 1e6), big.mark = ".")))
}
cat(sprintf("\nPor estudiante adicional, cota alta: $%s (cinco años de arancel de 2019)\n",
            format(round(ar19 * 5), big.mark = ".")))

saveRDS(list(por_anio = resumen, por_institucion_2019 = top,
             adicional = ADICIONAL, arancel_2019 = ar19),
        "data/processed/costo_matricula_adicional.rds")
cat("\nGuardado data/processed/costo_matricula_adicional.rds\n")
