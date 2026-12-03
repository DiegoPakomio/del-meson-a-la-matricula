# ==============================================================================
# 30_titulados_pool18_event_study.R
# Panel de TITULADOS de 18 carreras + event-study, para migrar el outcome
# secundario de titulados del panel de 6 (scripts 01/04) al pool de 18 (el mismo
# del matrícula/SDID). Pedido por Diego 2026-08-23 al jubilar el ES de 6.
#
# Reglas de glosa -> carrera: IDÉNTICAS al script 10 (pool ampliado de matrícula),
# aplicadas a los microdatos de TITULADOS. Diferencia clave vs. matrícula: NO hay
# filtro de primer año (titularse no es "primer año"); se cuentan todos los
# titulados Pregrado profesional por carrera-año.
#
# DIAGNÓSTICO DE BALANCE: el ES con plm-within necesita panel balanceado sin
# log(0). Carreras cuya serie de titulados 2007-2024 tenga huecos o ceros (típico
# en programas de apertura tardía) NO pueden entrar. El script REPORTA cuáles
# entran y cuáles quedan fuera antes de estimar; no fuerza las 18.
# ==============================================================================

suppressMessages({library(dplyr); library(purrr); library(stringr); library(tidyr)
  library(plm); library(broom); library(ggplot2)})

ruta_datos <- "data/raw/mineduc"
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

# --- Reglas de asignación glosa -> carrera (verbatim del script 10) -----------
base_cola <- function(g, base) {
  g == base |
  startsWith(g, paste0(base, ", LICENCIATURA")) |
  startsWith(g, paste0(base, " LICENCIATURA"))
}
reglas <- list(
  "QUIMICA Y FARMACIA"          = function(g) base_cola(g, "QUIMICA Y FARMACIA"),
  "MEDICINA"                    = function(g) base_cola(g, "MEDICINA"),
  "ODONTOLOGIA"                 = function(g) base_cola(g, "ODONTOLOGIA"),
  "DERECHO"                     = function(g) base_cola(g, "DERECHO"),
  "INGENIERIA COMERCIAL"        = function(g) base_cola(g, "INGENIERIA COMERCIAL"),
  "INGENIERIA CIVIL INDUSTRIAL" = function(g) base_cola(g, "INGENIERIA CIVIL INDUSTRIAL"),
  "FONOAUDIOLOGIA"              = function(g) base_cola(g, "FONOAUDIOLOGIA"),
  "TERAPIA OCUPACIONAL"         = function(g) base_cola(g, "TERAPIA OCUPACIONAL"),
  "MEDICINA VETERINARIA"        = function(g) base_cola(g, "MEDICINA VETERINARIA"),
  "ARQUITECTURA"                = function(g) base_cola(g, "ARQUITECTURA"),
  "ENFERMERIA" = function(g) g %in% c(
    "ENFERMERIA", "ENFERMERIA, LICENCIATURA EN ENFERMERIA",
    "ENFERMERIA Y LICENCIATURA EN ENFERMERIA", "LICENCIATURA EN ENFERMERIA"),
  "KINESIOLOGIA" = function(g) g %in% c(
    "KINESIOLOGIA", "KINESIOLOGIA Y REHABILITACION",
    "KINESIOLOGIA, LICENCIATURA EN KINESIOLOGIA", "LICENCIATURA EN KINESIOLOGIA"),
  "NUTRICION Y DIETETICA" = function(g)
    g %in% c("NUTRICION Y DIETETICA", "NUTRICION DIETETICA", "NUTRICION Y DIETETICA CON MENCION") |
    startsWith(g, "NUTRICION Y DIETETICA, LICENCIATURA"),
  "TECNOLOGIA MEDICA" = function(g)
    startsWith(g, "TECNOLOGIA MEDICA") &
    !str_detect(g, "CONTINUIDAD|PROSECU|PLAN ESPECIAL|PCE|PET|P/E"),
  "OBSTETRICIA Y PUERICULTURA" = function(g)
    g %in% c("OBSTETRICIA Y PUERICULTURA", "OBSTETRICIA", "OBSTETRICIA Y NEONATOLOGIA") |
    startsWith(g, "OBSTETRICIA Y PUERICULTURA, LICENCIATURA"),
  "PSICOLOGIA" = function(g)
    g %in% c("PSICOLOGIA", "PSICOLOGIA / LICENCIATURA EN PSICOLOGIA") |
    startsWith(g, "PSICOLOGIA, LICENCIATURA"),
  "CONTADOR AUDITOR" = function(g) g %in% c(
    "CONTADOR AUDITOR", "AUDITORIA", "CONTADOR PUBLICO Y AUDITOR",
    "CONTADOR PUBLICO AUDITOR", "CONTADOR AUDITOR-CONTADOR PUBLICO",
    "CONTABILIDAD Y AUDITORIA", "CONTADOR PUBLICO Y CONTADOR AUDITOR",
    "CONTADOR AUDITOR/CONTADOR PUBLICO"),
  "INGENIERIA EN CONSTRUCCION" = function(g)
    g == "INGENIERIA EN CONSTRUCCION" |
    startsWith(g, "INGENIERIA EN CONSTRUCCION LICENCIADO") |
    startsWith(g, "INGENIERIA EN CONSTRUCCION, LICENCIA")
)
carrera_de <- function(g) {
  hits <- names(reglas)[vapply(reglas, function(f) isTRUE(f(g)), logical(1))]
  if (length(hits) == 0) return(NA_character_)
  if (length(hits) > 1)  return(paste0("**COLISION**:", paste(hits, collapse = "|")))
  hits
}
carreras_principal <- names(reglas)  # 18 (QF + 17); sin Trabajo Social
qf <- "QUIMICA Y FARMACIA"
stopifnot(length(carreras_principal) == 18)

# --- 1. Leer microdatos de TITULADOS (sin filtro de primer año) ---------------
archivos <- list.files(ruta_datos,
  pattern = "^20250718_Titulados_Ed_Superior_.*\\.csv$", full.names = TRUE)
cat("Archivos de titulados encontrados:", length(archivos), "\n")

leer_tit <- function(path) {
  d <- read.csv2(path, encoding = "Latin1", stringsAsFactors = FALSE)
  d %>%
    mutate(anio = as.integer(cat_periodo)) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos) %>%
    group_by(anio, nomb_carrera) %>%
    summarise(n = n(), .groups = "drop")
}
glosas <- map_dfr(archivos, leer_tit)

mapa <- glosas %>% distinct(nomb_carrera) %>%
  mutate(carrera = vapply(nomb_carrera, carrera_de, character(1)))
colisiones <- mapa %>% filter(str_detect(carrera, "COLISION"))
if (nrow(colisiones) > 0) { print(colisiones); stop("Glosas en 2+ carreras.") }

panel <- glosas %>% left_join(mapa, by = "nomb_carrera") %>%
  filter(!is.na(carrera), carrera %in% carreras_principal) %>%
  group_by(carrera, anio) %>%
  summarise(n_titulados = sum(n), .groups = "drop") %>%
  filter(anio >= 2007, anio <= 2024)

# --- 2. Diagnóstico de balance 2007-2024 --------------------------------------
anios_full <- 2007:2024
cobertura <- panel %>% filter(n_titulados > 0) %>%
  group_by(carrera) %>% summarise(anios = n_distinct(anio),
    primer = min(anio), .groups = "drop") %>% arrange(anios)
cat("\n=== Cobertura de titulados por carrera (de", length(anios_full), "años 2007-2024) ===\n")
print(as.data.frame(cobertura), row.names = FALSE)

completas <- cobertura %>% filter(anios == length(anios_full)) %>% pull(carrera)
incompletas <- setdiff(carreras_principal, completas)
cat("\nCarreras con serie COMPLETA 2007-2024:", length(completas), "\n")
cat("Carreras EXCLUIDAS por huecos/ceros:", if (length(incompletas)) paste(incompletas, collapse=", ") else "ninguna", "\n")
stopifnot(qf %in% completas)  # QF debe tener serie completa

pool_es <- completas  # el ES corre sobre las carreras con serie completa

# --- 3. Event-study sobre el pool balanceado ----------------------------------
panel_es <- panel %>%
  filter(carrera %in% pool_es) %>%
  mutate(log_titulados = log(n_titulados),
         tratamiento = as.integer(carrera == qf),
         anio_relativo = anio - 2014)
stopifnot(all(is.finite(panel_es$log_titulados)))
stopifnot(nrow(panel_es) == length(pool_es) * length(anios_full))

anios_rel <- setdiff(sort(unique(panel_es$anio_relativo)), -1)
for (ar in anios_rel) {
  nm <- paste0("trat_x_t", ifelse(ar < 0, paste0("m", abs(ar)), paste0("p", ar)))
  panel_es[[nm]] <- panel_es$tratamiento * as.integer(panel_es$anio_relativo == ar)
}
dummies <- paste0("trat_x_t", ifelse(anios_rel < 0, paste0("m", abs(anios_rel)), paste0("p", anios_rel)))

pdata <- pdata.frame(panel_es, index = c("carrera", "anio"))
form <- as.formula(paste("log_titulados ~", paste(dummies, collapse = " + "), "+ factor(anio)"))
modelo <- plm(form, data = pdata, model = "within", effect = "individual")
cat("\n=== Event-study titulados, pool", length(pool_es), "carreras ===\n")
print(summary(modelo))

coefs <- tidy(modelo, conf.int = TRUE) %>%
  filter(str_detect(term, "^trat_x_t")) %>%
  mutate(signo = if_else(str_detect(term, "_tm"), -1, 1),
         numero = as.integer(str_extract(term, "\\d+$")),
         anio_relativo = signo * numero, anio = anio_relativo + 2014) %>%
  select(-signo, -numero)
coefs <- bind_rows(coefs, tibble(term=NA_character_, estimate=0, std.error=0,
  statistic=NA_real_, p.value=NA_real_, conf.low=0, conf.high=0,
  anio_relativo=-1, anio=2013)) %>% arrange(anio)

cat("\n=== Coeficientes event-time titulados (relativos a 2013), pool", length(pool_es), "===\n")
print(as.data.frame(coefs %>% select(anio, anio_relativo, estimate, std.error, p.value)),
      row.names = FALSE, digits = 4)

# Ranking de QF por año (¿es la más baja?) sobre efectos año a año del pool
cat("\n=== Posición de QF entre", length(pool_es), "carreras, años post seleccionados ===\n")
rank_qf <- panel_es %>%
  group_by(carrera) %>%
  mutate(theta = log_titulados - mean(log_titulados[anio <= 2013])) %>%
  ungroup()
for (a in c(2019, 2021, 2023, 2024)) {
  ra <- rank_qf %>% filter(anio == a) %>% arrange(theta) %>%
    mutate(rk = row_number())
  pos <- ra %>% filter(carrera == qf)
  cat("  ", a, ": QF theta =", round(pos$theta,3), " rank", pos$rk, "/", nrow(ra),
      "(1 = más baja)\n")
}

saveRDS(list(panel=panel, pool_es=pool_es, excluidas=incompletas,
             modelo=modelo, coefs=coefs),
        "data/processed/titulados_pool18_event_study.rds")
cat("\n[guardado] data/processed/titulados_pool18_event_study.rds\n")
