# ==============================================================================
# 70_elasticidad_matricula_ingreso_publicado.R
# ¿Responde la matrícula al ingreso que el Estado publica por carrera?
#
# POR QUÉ: el eslabón más débil de la cadena es el paso del retorno a los postulantes. El
# paper muestra que el ingreso publicado de Química y Farmacia subió y que su matrícula
# subió después, pero con una sola carrera no puede decir que los postulantes respondan a
# ese número. Esto lo estima fuera del caso, sobre todas las carreras universitarias del
# sistema, y después ubica a QF en esa relación. Es el diseño que usan Hurwitz y Smith
# (2018) con el College Scorecard y los envíos de puntajes: una publicación con fecha
# conocida y una conducta medida después.
#
# DATOS, todos ya en el repositorio:
#   - Estadísticas por Carrera (mifuturo), ediciones 2017-2018, 2019-2020, 2020-2021,
#     2021-2022, 2022-2023, 2023-2024 y 2025-2026: ingreso promedio bruto al primer año de
#     titulación por carrera genérica y tipo de institución. Se usan las universitarias.
#   - Matrícula de primer año de MINEDUC por `area_carrera_generica`, que es la misma
#     etiqueta de carrera genérica que usa mifuturo (cruce directo por nombre; se reporta
#     cuántas no calzan).
#
# ESTRUCTURA: cada edición se publica hacia fines del año t y alcanza a la admisión t+1.
# La correspondencia edición -> año de matrícula se fija explícitamente en EDICIONES.
#
# ESPECIFICACIÓN PRINCIPAL:
#   log(matrícula primer año)_{c,t} = beta * log(ingreso publicado)_{c, edición previa}
#                                     + efectos fijos de carrera + efectos fijos de año
# con errores agrupados por carrera genérica. beta es la elasticidad de la matrícula al
# ingreso publicado. Se estima sobre carreras presentes en al menos tres años.
#
# LO QUE ESTO ES Y LO QUE NO ES: es una asociación dentro de carrera, no un efecto causal
# de la información. El número publicado refleja el mercado laboral real, que también mueve
# la matrícula por otras vías. Se declara así y por eso el resultado entra al paper como
# relación auxiliar, no como identificación.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CALCULAR (2026-09-20):
#   - HAY RESPUESTA si beta > 0 y su intervalo de 95% excluye el cero en la especificación
#     principal y en la de primeras diferencias.
#   - NO HAY RESPUESTA si beta no se distingue de cero en ambas. En ese caso el paper debe
#     decir que el número publicado no mueve la matrícula en promedio, lo que refuerza que
#     la respuesta de QF vino de otras señales del shock.
#   - MIXTO en cualquier otro caso: se reportan las dos y no se elige.
# MAGNITUD PARA EL PAPER (se reporta con cualquier veredicto): el cambio del ingreso
# publicado de QF entre la primera y la última edición comparable, la matrícula adicional
# que predice beta y su razón contra la brecha observada del SDID (+27%).
#
# CHEQUEOS QUE NO CAMBIAN EL VEREDICTO: (i) sin los años de pandemia (2020 y 2021);
# (ii) con la empleabilidad al primer año como señal alternativa, si la traen las ediciones;
# (iii) solo carreras con al menos 200 matriculados en el año base; (iv) elasticidad
# estimada sin QF, para que el caso no entre en su propia referencia.
#
# MODOS: --solo-lectura arma el panel, reporta cobertura del cruce y se detiene. --falso
# permuta el ingreso publicado entre carreras dentro de cada año (semilla fija) para
# verificar que beta se va a cero.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(tidyr); library(readxl); library(sandwich); library(lmtest)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args

QF <- "Química y Farmacia"
MIN_ANIOS <- 3

# edición -> año de matrícula alcanzado (la edición se publica a fines del año anterior)
EDICIONES <- c("estadisticas_carrera_2017_2018.xlsx" = 2018,
               "estadisticas_carrera_2019_2020.xlsx" = 2020,
               "estadisticas_carrera_2020_2021.xlsx" = 2021,
               "estadisticas_carrera_2021_2022.xlsx" = 2022,
               "estadisticas_carrera_2022_2023.xlsx" = 2023,
               "estadisticas_carrera_2023_2024.xlsx" = 2024,
               "estadisticas_carrera_2025_2026.xlsx" = 2026)

# ---- 1. Ingreso publicado por carrera genérica y edición -----------------------
leer_edicion <- function(arch) {
  x <- suppressMessages(read_excel(file.path("data/raw/mifuturo_estadisticas_carrera", arch),
                                   sheet = 1, col_types = "text", col_names = FALSE))
  fila_h <- which(apply(x, 1, function(r) any(grepl("Carrera gen", r, fixed = FALSE), na.rm = TRUE)))[1]
  stopifnot(!is.na(fila_h))
  h <- trimws(as.character(unlist(x[fila_h, ])))
  d <- x[(fila_h + 1):nrow(x), ]
  names(d) <- make.unique(ifelse(is.na(h) | h == "", paste0("v", seq_along(h)), h))
  col_gen <- grep("Carrera gen", names(d), value = TRUE)[1]
  col_tipo <- grep("Tipo de instituci", names(d), value = TRUE)[1]
  col_ing <- grep("^1er a", names(d), value = TRUE)[1]
  stopifnot(!is.na(col_gen), !is.na(col_tipo), !is.na(col_ing))
  tibble(generica = trimws(d[[col_gen]]), tipo = trimws(d[[col_tipo]]),
         ingreso = suppressWarnings(as.numeric(d[[col_ing]])),
         edicion = arch, anio_matricula = EDICIONES[[arch]]) %>%
    filter(!is.na(generica), grepl("Universidad", tipo), !is.na(ingreso), ingreso > 0)
}

pub <- map_dfr(names(EDICIONES), leer_edicion)
cat("=== Ingreso publicado ===\n")
print(as.data.frame(pub %>% count(edicion, anio_matricula, name = "carreras")), row.names = FALSE)

# ---- 2. Matrícula de primer año por carrera genérica ---------------------------
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
archivos <- list.files("data/raw/mineduc",
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)
anios_arch <- as.integer(regmatches(archivos, regexpr("[0-9]{4}(?=_PUBL)", archivos, perl = TRUE)))
archivos <- archivos[anios_arch %in% unname(EDICIONES)]

leer_mat <- function(path) {
  h <- strsplit(readLines(path, n = 1, encoding = "latin1"), ";")[[1]]
  usar <- c("cat_periodo", "anio_ing_carr_ori", "area_carrera_generica", "tipo_inst_1",
            "nivel_global", "nivel_carrera_1")
  cc <- ifelse(h %in% usar, "character", "NULL")
  read.csv2(path, colClasses = cc, encoding = "Latin1") %>%
    mutate(anio = as.integer(cat_periodo), anio_ing = as.integer(anio_ing_carr_ori)) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos,
           anio_ing == anio, grepl("Universidad", tipo_inst_1)) %>%
    count(anio, generica = trimws(area_carrera_generica), name = "matricula")
}
cat("\nLeyendo", length(archivos), "archivos de matrícula...\n")
mat <- map_dfr(archivos, leer_mat)

# ---- 3. Cruce ------------------------------------------------------------------
panel <- pub %>% inner_join(mat, by = c("generica", "anio_matricula" = "anio"))
sin_cruce_pub <- setdiff(unique(pub$generica), unique(mat$generica))
sin_cruce_mat <- setdiff(unique(mat$generica), unique(pub$generica))
cat(sprintf("\nCruce: %d filas | %d carreras | publicadas sin matrícula: %d | matrícula sin publicar: %d\n",
            nrow(panel), n_distinct(panel$generica), length(sin_cruce_pub), length(sin_cruce_mat)))
cat("Ejemplos publicadas sin matrícula:", paste(head(sin_cruce_pub, 5), collapse = " | "), "\n")
cat("QF en el panel:", sum(panel$generica == QF), "años\n")

panel <- panel %>% group_by(generica) %>% filter(n() >= MIN_ANIOS) %>% ungroup() %>%
  mutate(l_ing = log(ingreso), l_mat = log(matricula),
         anio = factor(anio_matricula), carrera = factor(generica))
cat(sprintf("Panel estimable: %d filas, %d carreras, años %s\n", nrow(panel),
            n_distinct(panel$generica), paste(sort(unique(panel$anio_matricula)), collapse = ", ")))

if (SOLO_LECTURA) { cat("\n--solo-lectura: no se estima.\n"); quit(save = "no") }

if (FALSO) {
  set.seed(70)
  panel <- panel %>% group_by(anio_matricula) %>% mutate(l_ing = sample(l_ing)) %>% ungroup()
  cat("\n*** MODO FALSO: ingreso publicado permutado dentro de cada año. ***\n")
}

# ---- 4. Estimación --------------------------------------------------------------
estimar <- function(d, etiqueta) {
  m <- lm(l_mat ~ l_ing + carrera + anio, data = d)
  ct <- coeftest(m, vcov = vcovCL, cluster = ~ carrera)
  b <- ct["l_ing", 1]; se <- ct["l_ing", 2]
  cat(sprintf("%-42s beta = %+.3f  (ee %.3f)  IC95 [%+.3f, %+.3f]  n = %d\n",
              etiqueta, b, se, b - 1.96 * se, b + 1.96 * se, nrow(d)))
  c(beta = b, se = se, n = nrow(d))
}
dif <- panel %>% arrange(generica, anio_matricula) %>% group_by(generica) %>%
  mutate(d_mat = l_mat - lag(l_mat), d_ing = l_ing - lag(l_ing)) %>% ungroup() %>% filter(!is.na(d_mat))
estimar_dif <- function(d, etiqueta) {
  m <- lm(d_mat ~ d_ing + anio, data = d)
  ct <- coeftest(m, vcov = vcovCL, cluster = ~ carrera)
  b <- ct["d_ing", 1]; se <- ct["d_ing", 2]
  cat(sprintf("%-42s beta = %+.3f  (ee %.3f)  IC95 [%+.3f, %+.3f]  n = %d\n",
              etiqueta, b, se, b - 1.96 * se, b + 1.96 * se, nrow(d)))
  c(beta = b, se = se, n = nrow(d))
}

cat("\n=== Elasticidad de la matrícula al ingreso publicado ===\n")
pri <- estimar(panel, "principal (FE carrera y año)")
dif1 <- estimar_dif(dif, "primeras diferencias")
cat("\n--- chequeos ---\n")
ch_pand <- estimar(panel %>% filter(!anio_matricula %in% c(2020, 2021)), "(i) sin 2020 y 2021")
ch_gr <- estimar(panel %>% group_by(generica) %>% filter(min(matricula) >= 200) %>% ungroup(),
                 "(iii) carreras con 200+ matriculados")
ch_sinqf <- estimar(panel %>% filter(generica != QF), "(iv) sin Química y Farmacia")

veredicto <- if (pri["beta"] - 1.96 * pri["se"] > 0 && dif1["beta"] - 1.96 * dif1["se"] > 0)
  "HAY RESPUESTA" else if (pri["beta"] - 1.96 * pri["se"] <= 0 && dif1["beta"] - 1.96 * dif1["se"] <= 0)
  "NO HAY RESPUESTA" else "MIXTO"
cat("\nVEREDICTO (criterio fijado antes):", veredicto, "\n")

# ---- 5. QF en esa relación -------------------------------------------------------
q <- panel %>% filter(generica == QF) %>% arrange(anio_matricula)
if (nrow(q) >= 2) {
  d_ing_qf <- q$l_ing[nrow(q)] - q$l_ing[1]
  cat(sprintf("\nQF: ingreso publicado %s a %s entre %d y %d (%+.3f en log)\n",
              format(round(q$ingreso[1]), big.mark = " "), format(round(q$ingreso[nrow(q)]), big.mark = " "),
              q$anio_matricula[1], q$anio_matricula[nrow(q)], d_ing_qf))
  cat(sprintf("Matrícula predicha por la elasticidad sin QF: %+.1f%% | observada: %+.1f%%\n",
              100 * (exp(ch_sinqf["beta"] * d_ing_qf) - 1),
              100 * (exp(q$l_mat[nrow(q)] - q$l_mat[1]) - 1)))
}

if (!FALSO) {
  saveRDS(list(panel = panel, principal = pri, diferencias = dif1, sin_pandemia = ch_pand,
               grandes = ch_gr, sin_qf = ch_sinqf, veredicto = veredicto, qf = q),
          "data/processed/elasticidad_ingreso_publicado.rds")
  cat("\nGuardado data/processed/elasticidad_ingreso_publicado.rds\n")
}
