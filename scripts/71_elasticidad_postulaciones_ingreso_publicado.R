# ==============================================================================
# 71_elasticidad_postulaciones_ingreso_publicado.R
# La misma pregunta del script 70, con postulaciones en vez de matrícula.
#
# POR QUÉ: el script 70 no encontró respuesta de la matrícula al ingreso publicado, pero la
# matrícula está limitada por los cupos: una carrera puede recibir más postulantes y no
# poder matricular a más. La decisión que el paper quiere medir es la postulación. Este
# script repite el ejercicio con las primeras preferencias del sistema centralizado, que no
# tienen ese techo.
#
# DATOS:
#   - DEMRE, Archivo D (postulación y selección) de cada proceso de admisión, en
#     `data/raw/demre/AAAA/ArchivoD_AAAA.csv`. Al 2026-09-20 el repositorio tiene 2007-2019;
#     los procesos 2020 en adelante hay que bajarlos del portal del DEMRE, que exige
#     reCAPTCHA y por lo tanto se bajan a mano.
#   - Crosswalk código DEMRE -> carrera genérica, construido del propio registro de
#     matrícula de MINEDUC del mismo año (`codigo_demre` y `area_carrera_generica`), que
#     cubre el 95,6% de las primeras preferencias en la prueba con 2019.
#   - Ingreso publicado por carrera genérica, de Estadísticas por Carrera, igual que en el
#     script 70 y con la misma correspondencia edición -> año de admisión.
#
# ESPECIFICACIÓN, idéntica a la del script 70 salvo el resultado:
#   log(primeras preferencias)_{c,t} = beta * log(ingreso publicado)_{c, edición previa}
#                                      + efectos fijos de carrera + de año
# con errores agrupados por carrera genérica, y su versión en primeras diferencias.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CALCULAR (2026-09-20), el mismo del script 70:
#   - HAY RESPUESTA si beta > 0 y su intervalo de 95% excluye el cero en las dos
#     especificaciones.
#   - NO HAY RESPUESTA si ninguna lo excluye.
#   - MIXTO en cualquier otro caso.
# Con cualquier veredicto se reporta: la magnitud implícita para QF y la comparación con el
# resultado de matrícula del script 70. Igual que allá, es una asociación entre carreras y
# no un efecto causal de la información, y así entra al paper si entra.
#
# CHEQUEOS: (i) sin los años de pandemia; (ii) carreras con al menos 200 postulaciones en su
# primer año; (iii) sin QF; (iv) postulaciones en cualquiera de las diez preferencias, no
# solo la primera.
#
# MODOS: --solo-lectura arma el panel y reporta cobertura del cruce; --falso permuta el
# ingreso publicado dentro de cada año.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(tidyr); library(readxl); library(sandwich); library(lmtest)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args

QF <- "Química y Farmacia"
MIN_ANIOS <- 3
EDICIONES <- c("estadisticas_carrera_2017_2018.xlsx" = 2018,
               "estadisticas_carrera_2019_2020.xlsx" = 2020,
               "estadisticas_carrera_2020_2021.xlsx" = 2021,
               "estadisticas_carrera_2021_2022.xlsx" = 2022,
               "estadisticas_carrera_2022_2023.xlsx" = 2023,
               "estadisticas_carrera_2023_2024.xlsx" = 2024,
               "estadisticas_carrera_2025_2026.xlsx" = 2026)

# ---- 1. Ingreso publicado (idéntico al script 70) --------------------------------
leer_edicion <- function(arch) {
  ruta <- file.path("data/raw/mifuturo_estadisticas_carrera", arch)
  if (!file.exists(ruta)) return(NULL)
  x <- suppressMessages(read_excel(ruta, sheet = 1, col_types = "text", col_names = FALSE))
  fila_h <- which(apply(x, 1, function(r) any(grepl("Carrera gen", r), na.rm = TRUE)))[1]
  h <- trimws(as.character(unlist(x[fila_h, ])))
  d <- x[(fila_h + 1):nrow(x), ]
  names(d) <- make.unique(ifelse(is.na(h) | h == "", paste0("v", seq_along(h)), h))
  tibble(generica = trimws(d[[grep("Carrera gen", names(d), value = TRUE)[1]]]),
         tipo = trimws(d[[grep("Tipo de instituci", names(d), value = TRUE)[1]]]),
         ingreso = suppressWarnings(as.numeric(d[[grep("^1er a", names(d), value = TRUE)[1]]])),
         anio_admision = EDICIONES[[arch]]) %>%
    filter(!is.na(generica), grepl("Universidad", tipo), !is.na(ingreso), ingreso > 0)
}
pub <- map_dfr(names(EDICIONES), leer_edicion)

# ---- 2. Primeras preferencias por carrera genérica --------------------------------
# crosswalk código DEMRE -> genérica, del registro de matrícula del mismo año
crosswalk <- function(anio) {
  f <- list.files("data/raw/mineduc", pattern = sprintf("Matr.cula_Ed_Superior_%d_PUBL_MRUN[.]csv$", anio),
                  full.names = TRUE)
  if (!length(f)) return(NULL)
  h <- strsplit(readLines(f[1], n = 1, encoding = "latin1"), ";")[[1]]
  usar <- c("codigo_demre", "area_carrera_generica", "nivel_global", "tipo_inst_1")
  read.csv2(f[1], colClasses = ifelse(h %in% usar, "character", "NULL"), encoding = "Latin1") %>%
    filter(nivel_global == "Pregrado", grepl("Universidad", tipo_inst_1),
           !is.na(codigo_demre), trimws(codigo_demre) != "") %>%
    count(codigo = trimws(codigo_demre), generica = trimws(area_carrera_generica)) %>%
    group_by(codigo) %>% slice_max(n, n = 1, with_ties = FALSE) %>% ungroup() %>%
    transmute(codigo, generica, anio_admision = anio)
}

# El Archivo D viene en dos formatos: hasta el proceso 2023, ancho (una fila por postulante
# y columnas COD_CARRERA_PREF_01 a _10); desde el 2024, largo (una fila por preferencia, con
# ORDEN_PREF y COD_CARRERA_PREF). Se detecta por los nombres de columna.
preferencias <- function(anio, todas = FALSE) {
  f <- list.files(sprintf("data/raw/demre/%d", anio), pattern = "ArchivoD.*[.]csv$", full.names = TRUE)
  if (!length(f)) return(NULL)
  d <- read.csv2(f[1], colClasses = "character")
  if (any(grepl("^ORDEN_PREF$", names(d)))) {            # formato largo
    col <- grep("^COD_CARRERA_PREF$", names(d), value = TRUE)[1]
    x <- d
    if (!todas) x <- x[trimws(x$ORDEN_PREF) %in% c("1", "01"), ]
    vals <- trimws(x[[col]])
  } else {                                                # formato ancho
    cols <- if (todas) grep("COD_CARRERA_PREF_[0-9]+", names(d), value = TRUE) else
      grep("COD_CARRERA_PREF_0*1$", names(d), value = TRUE)
    vals <- unlist(lapply(cols, function(cc) trimws(d[[cc]])))
  }
  tibble(codigo = vals) %>% filter(!is.na(codigo), codigo != "", codigo != "0") %>%
    count(codigo, name = "post") %>% mutate(anio_admision = anio)
}

anios <- sort(unname(EDICIONES))
pref <- map_dfr(anios, preferencias)
cw <- map_dfr(anios, crosswalk)
faltan <- setdiff(anios, unique(pref$anio_admision))
if (length(faltan))
  cat("FALTAN archivos del DEMRE para los procesos:", paste(faltan, collapse = ", "),
      "\n  -> bajar de portal-transparencia.demre.cl (Tipo: Postulación, Archivo D) a data/raw/demre/AAAA/\n")
if (!nrow(pref)) stop("No hay archivos del DEMRE para los años de las ediciones.")

post <- pref %>% left_join(cw, by = c("codigo", "anio_admision")) %>%
  group_by(anio_admision) %>%
  mutate(cobertura = sum(post[!is.na(generica)]) / sum(post)) %>% ungroup()
cat("\n=== Cobertura del cruce código DEMRE -> carrera genérica ===\n")
print(as.data.frame(post %>% distinct(anio_admision, cobertura) %>%
        mutate(cobertura = sprintf("%.1f%%", 100 * cobertura))), row.names = FALSE)

post_gen <- post %>% filter(!is.na(generica)) %>%
  group_by(generica, anio_admision) %>% summarise(post = sum(post), .groups = "drop")

# ---- 3. Panel ---------------------------------------------------------------------
panel <- pub %>% inner_join(post_gen, by = c("generica", "anio_admision")) %>%
  group_by(generica) %>% filter(n() >= MIN_ANIOS) %>% ungroup() %>%
  mutate(l_ing = log(ingreso), l_post = log(post),
         anio = factor(anio_admision), carrera = factor(generica))
cat(sprintf("\nPanel: %d filas, %d carreras, años %s | QF en %d años\n", nrow(panel),
            n_distinct(panel$generica), paste(sort(unique(panel$anio_admision)), collapse = ", "),
            sum(panel$generica == QF)))
if (SOLO_LECTURA) { cat("\n--solo-lectura: no se estima.\n"); quit(save = "no") }
if (nrow(panel) < 100) stop("Panel demasiado chico para estimar; faltan años del DEMRE.")

if (FALSO) {
  set.seed(71)
  panel <- panel %>% group_by(anio_admision) %>% mutate(l_ing = sample(l_ing)) %>% ungroup()
  cat("\n*** MODO FALSO: ingreso publicado permutado dentro de cada año. ***\n")
}

# ---- 4. Estimación -----------------------------------------------------------------
est <- function(d, etq) {
  m <- lm(l_post ~ l_ing + carrera + anio, data = d)
  ct <- coeftest(m, vcov = vcovCL, cluster = ~ carrera)
  b <- ct["l_ing", 1]; se <- ct["l_ing", 2]
  cat(sprintf("%-42s beta = %+.3f (ee %.3f) IC95 [%+.3f, %+.3f] n = %d\n",
              etq, b, se, b - 1.96 * se, b + 1.96 * se, nrow(d)))
  c(beta = b, se = se)
}
est_dif <- function(d, etq) {
  m <- lm(d_post ~ d_ing + anio, data = d)
  ct <- coeftest(m, vcov = vcovCL, cluster = ~ carrera)
  b <- ct["d_ing", 1]; se <- ct["d_ing", 2]
  cat(sprintf("%-42s beta = %+.3f (ee %.3f) IC95 [%+.3f, %+.3f] n = %d\n",
              etq, b, se, b - 1.96 * se, b + 1.96 * se, nrow(d)))
  c(beta = b, se = se)
}
dif <- panel %>% arrange(generica, anio_admision) %>% group_by(generica) %>%
  mutate(d_post = l_post - lag(l_post), d_ing = l_ing - lag(l_ing)) %>% ungroup() %>% filter(!is.na(d_post))

cat("\n=== Elasticidad de las primeras preferencias al ingreso publicado ===\n")
pri <- est(panel, "principal (FE carrera y año)")
dd <- est_dif(dif, "primeras diferencias")
cat("\n--- chequeos ---\n")
est(panel %>% filter(!anio_admision %in% c(2021, 2022)), "(i) sin pandemia")
est(panel %>% group_by(generica) %>% filter(min(post) >= 200) %>% ungroup(), "(ii) carreras con 200+ postulaciones")
sinqf <- est(panel %>% filter(generica != QF), "(iii) sin Química y Farmacia")

veredicto <- if (pri["beta"] - 1.96 * pri["se"] > 0 && dd["beta"] - 1.96 * dd["se"] > 0) "HAY RESPUESTA" else
  if (pri["beta"] - 1.96 * pri["se"] <= 0 && dd["beta"] - 1.96 * dd["se"] <= 0) "NO HAY RESPUESTA" else "MIXTO"
cat("\nVEREDICTO (criterio fijado antes):", veredicto, "\n")

q <- panel %>% filter(generica == QF) %>% arrange(anio_admision)
if (nrow(q) >= 2) {
  d_ing <- q$l_ing[nrow(q)] - q$l_ing[1]
  cat(sprintf("\nQF: ingreso publicado %+.3f en log entre %d y %d | postulaciones observadas %+.1f%% | predichas por la elasticidad sin QF %+.1f%%\n",
              d_ing, q$anio_admision[1], q$anio_admision[nrow(q)],
              100 * (exp(q$l_post[nrow(q)] - q$l_post[1]) - 1),
              100 * (exp(sinqf["beta"] * d_ing) - 1)))
}

if (!FALSO) {
  saveRDS(list(panel = panel, principal = pri, diferencias = dd, sin_qf = sinqf,
               veredicto = veredicto, qf = q),
          "data/processed/elasticidad_postulaciones_ingreso_publicado.rds")
  cat("\nGuardado data/processed/elasticidad_postulaciones_ingreso_publicado.rds\n")
}
