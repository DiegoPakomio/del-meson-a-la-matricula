# ==============================================================================
# 67_aperturas_placebo_por_carrera.R
# Versión simétrica del contraste de aperturas del script 66: ¿es inusual que las
# universidades que abren Química y Farmacia concentren su expansión en ella?
#
# POR QUÉ: el referato simulado del 2026-09-20 (R1.2) objetó que el contraste del
# script 66 condiciona en el tratamiento. Las seis universidades se definen por haber
# abierto QF, así que QF tiene aperturas ahí por construcción y las otras diecisiete
# carreras no tienen por qué tenerlas. La objeción es correcta para ese estadístico.
#
# Dos aclaraciones que salen de mirar el script 66 y que cambian qué hay que correr:
#   (a) el "aporte en el sistema" de una carrera YA es simétrico: como todas las
#       aperturas de una carrera ocurren, por definición, en las universidades que la
#       abren, A_c(sistema) = A_c(en sus propias universidades). Para QF vale 0,561 en
#       las dos columnas del script 66. O sea, el estadístico no circular ya existe.
#   (b) lo que falta es el contraste que el referato pide de verdad: para CADA carrera
#       c, tomar las universidades que abren c entre 2014 y 2019 y medir qué fracción
#       de la expansión de ESAS universidades se lleva c. Eso se define igual para las
#       dieciocho y no condiciona en el tratamiento más de lo que condiciona en
#       cualquier otra carrera.
#
# DEFINICIONES: idénticas a las del script 66 (programa = carrera x institución x
# región; apertura = primer año con al menos 5 estudiantes de primer año y ninguno así
# desde 2007; aporte A_c = matrícula de 2019 en programas abiertos en 2014-2019 sobre
# matrícula de la carrera en 2013). Se reconstruye el panel con el mismo código y la
# misma verificación dura contra el panel carrera-año.
#
# ESTADÍSTICO. Para cada carrera c:
#   U_c   = instituciones con al menos una apertura de c en 2014-2019;
#   A_{c'}(U_c) = aporte de la carrera c' considerando solo las aperturas de U_c;
#   concentración_c = A_c(U_c) / suma sobre las dieciocho carreras de A_{c'}(U_c).
# Es la fracción de la expansión de esas universidades, medida en tamaño relativo de
# cada carrera, que se lleva la carrera que las define. Si una universidad abre "de
# todo", la concentración es baja aunque abra la carrera; si abre sobre todo esa
# carrera, es alta.
#
# LECTURA, FIJADA ANTES DE CALCULAR (2026-09-20). Se reporta el rango de QF entre las
# carreras con al menos una apertura en 2014-2019:
#   - rango 1: la concentración en QF es la mayor del pool;
#   - rango <= tercio superior: es alta pero no única, y se nombran las que la superan;
#   - más abajo: la concentración de QF es corriente y el texto debe decirlo.
# No hay veredicto que cambie ningún resultado del paper: este script informa cómo se
# presenta el contraste de aperturas, no si se sostiene.
#
# SE REPORTA ADEMÁS: número de carreras con aperturas, U_c de cada carrera, y la misma
# concentración midiendo en 2018 en vez de 2019.
#
# MODO: --falso asigna al azar la carrera de cada programa (semilla fija) para verificar
# que el rango de QF reacciona.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(tidyr)})

args <- commandArgs(trailingOnly = TRUE)
FALSO <- "--falso" %in% args

UMBRAL <- 5
APER <- 2014:2019
BASE <- 2013
FIN  <- 2019
QF <- "QUIMICA Y FARMACIA"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")

# ---- Panel de programas (idéntico al script 66) --------------------------------
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
archivos <- list.files("data/raw/mineduc",
  pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)
anio_arch <- as.integer(regmatches(archivos, regexpr("[0-9]{4}(?=_PUBL)", archivos, perl = TRUE)))
archivos <- archivos[anio_arch <= 2019]

leer <- function(path) {
  h <- strsplit(readLines(path, n = 1, encoding = "latin1"), ";")[[1]]
  usar <- c("cat_periodo", "anio_ing_carr_ori", "cod_inst", "nomb_inst", "region_sede",
            "nomb_carrera", "nivel_global", "nivel_carrera_1")
  cc <- ifelse(h %in% usar, "character", "NULL")
  read.csv2(path, colClasses = cc, encoding = "Latin1") %>%
    mutate(anio = as.integer(cat_periodo), anio_ing = as.integer(anio_ing_carr_ori)) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos, anio_ing == anio) %>%
    count(anio, cod_inst, nomb_inst, region_sede, nomb_carrera, name = "n")
}

cat("Leyendo", length(archivos), "archivos de matrícula...\n")
prog <- map_dfr(archivos, leer) %>%
  left_join(mapa, by = "nomb_carrera") %>%
  filter(!is.na(carrera), carrera %in% carreras_principal) %>%
  mutate(carrera = unname(carrera)) %>%
  group_by(carrera, cod_inst, region = region_sede, anio) %>%
  summarise(inst = nomb_inst[which.max(n)], n = sum(n), .groups = "drop")

ref <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") %>%
  mutate(carrera = unname(carrera)) %>%
  filter(anio <= 2019, carrera %in% carreras_principal) %>%
  select(carrera, anio, n_ref = n_matricula_nueva)
chk <- prog %>% group_by(carrera, anio) %>% summarise(n = sum(n), .groups = "drop") %>%
  full_join(ref, by = c("carrera", "anio"))
if (any(is.na(chk$n) | is.na(chk$n_ref) | chk$n != chk$n_ref))
  stop("El panel de programas no reproduce el panel carrera-año.")
cat("Verificación: el panel reproduce exacto el panel carrera-año.\n")

if (FALSO) {
  set.seed(67)
  ids <- prog %>% distinct(carrera, cod_inst, region)
  ids$carrera_falsa <- sample(ids$carrera)
  prog <- prog %>% left_join(ids, by = c("carrera", "cod_inst", "region")) %>%
    mutate(carrera = carrera_falsa) %>% select(-carrera_falsa)
  cat("\n*** MODO FALSO: carreras al azar. Nada de esto es un resultado. ***\n")
}

total_carrera <- prog %>% group_by(carrera, anio) %>% summarise(M = sum(n), .groups = "drop")

# ---- Aperturas -----------------------------------------------------------------
primer <- prog %>% filter(n >= UMBRAL) %>%
  group_by(carrera, cod_inst, region) %>%
  summarise(anio_apertura = min(anio), .groups = "drop") %>%
  filter(anio_apertura > 2007)
abiertos <- primer %>% filter(anio_apertura %in% APER)

# aporte de la carrera c' considerando solo las aperturas de un conjunto S de instituciones
aporte <- function(S, anio_fin = FIN) {
  prog %>% filter(anio == anio_fin, cod_inst %in% S) %>%
    semi_join(abiertos, by = c("carrera", "cod_inst", "region")) %>%
    group_by(carrera) %>% summarise(nuevos = sum(n), .groups = "drop") %>%
    right_join(total_carrera %>% filter(anio == BASE) %>% select(carrera, M), by = "carrera") %>%
    mutate(A = coalesce(nuevos, 0) / M) %>% select(carrera, A)
}

concentracion <- function(anio_fin = FIN) {
  carreras_con <- sort(unique(abiertos$carrera))
  map_dfr(carreras_con, function(cc) {
    U <- unique(abiertos$cod_inst[abiertos$carrera == cc])
    a <- aporte(U, anio_fin)
    tibble(carrera = cc, n_univ = length(U),
           A_propia = a$A[a$carrera == cc],
           A_total = sum(a$A),
           conc = a$A[a$carrera == cc] / sum(a$A))
  }) %>% arrange(desc(conc)) %>% mutate(rango = row_number())
}

res <- concentracion()
cat("\n=== Concentración de la expansión en la carrera que define el conjunto ===\n")
print(as.data.frame(res %>% transmute(carrera, n_univ, A_propia = round(A_propia, 3),
                                      A_total = round(A_total, 3), conc = round(conc, 3), rango)),
      row.names = FALSE)

rq <- res %>% filter(carrera == QF)
n_con <- nrow(res)
cat(sprintf("\nQF: concentración %.3f, rango %d de %d carreras con aperturas en 2014-2019.\n",
            rq$conc, rq$rango, n_con))
cat(sprintf("Tercio superior = rango <= %d. Lectura: %s\n", ceiling(n_con / 3),
            if (rq$rango == 1) "la concentración en QF es la mayor del pool" else
            if (rq$rango <= ceiling(n_con / 3)) "alta pero no única" else "corriente"))
if (rq$rango > 1) cat("La superan:", paste(res$carrera[res$rango < rq$rango], collapse = ", "), "\n")

res18 <- concentracion(2018)
cat("\n=== Chequeo: midiendo en 2018 ===\n")
print(as.data.frame(res18 %>% transmute(carrera, conc = round(conc, 3), rango) %>% head(6)),
      row.names = FALSE)
cat(sprintf("QF en 2018: rango %d de %d.\n", res18$rango[res18$carrera == QF], nrow(res18)))

if (!FALSO) {
  saveRDS(list(concentracion = res, concentracion_2018 = res18, umbral = UMBRAL),
          "data/processed/aperturas_concentracion.rds")
  cat("\nGuardado data/processed/aperturas_concentracion.rds\n")
}
