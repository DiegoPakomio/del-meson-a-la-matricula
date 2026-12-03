# ==============================================================================
# 91_mapeo_demre_genericas.R
# Paso de FACTIBILIDAD de la prueba C (el orden de la cadena sobre el universo de
# carreras del script 80): asigna cada programa del DEMRE 2007-2019 a su carrera
# genérica del MINEDUC y cuenta cobertura. NO calcula ninguna serie de resultados
# (ni "plan A", ni oferta, ni matrícula): solo cuántos programas se asignan y cuántas
# carreras del universo tienen universidades en el DEMRE los 13 años.
#
# Universo: el del script 80 (umbral 100, mismas exclusiones), leído de su caché.
# Asignación, en este orden (el paso 4 se agregó tras la primera corrida de cobertura):
#   (1) código del DEMRE del mismo año en la base de matrícula del MINEDUC, con la misma
#       universidad (nombre normalizado);
#   (2) el mismo código y universidad en otro año;
#   (3) universidad y nombre del programa (normalizados, parte antes de la primera coma)
#       en el mismo año;
#   (4) el mismo programa del DEMRE (universidad y nombre) asignado en otros años.
# Si un programa tiene más de una genérica posible, gana la que tiene más estudiantes.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr)})

anios <- 2007:2019
norm <- function(x){x <- toupper(iconv(x, to = "ASCII//TRANSLIT"))
                    gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x)))}
antes_coma <- function(x) norm(sub(",.*$", "", x))
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

# --- Universo del script 80 (umbral 100) --------------------------------------------
gen <- readRDS("data/processed/matricula_genericas_2007_2019.rds") %>%
  complete(generica, anio = anios, fill = list(n = 0L))
min_gen <- gen %>% group_by(generica) %>% summarise(min_n = min(n), .groups = "drop")
excl_educ   <- c("Programas de Formación Pedagógica", "Otros Profesionales de Educación")
excl_sust   <- c("Bioquímica", "Química, Licenciado en Química", "Analista Químico",
                 "Ingeniería Civil Química", "Ingeniería en Química", "Ingeniería Civil Bioquímica")
excl_resid  <- c("Ingeniería Civil, plan común y licenciatura en Ciencias de la Ingeniería",
                 "Otras Ingenierías", "Otras Ingenierías Civiles",
                 "Otros Profesionales de Tecnología", "Otros Profesionales de Ciencias Sociales")
g100 <- min_gen$generica[min_gen$min_n >= 100]
universo <- g100[!(startsWith(g100, "Pedagogía") | g100 %in% c(excl_educ, excl_sust, excl_resid))]
cat(sprintf("Universo (umbral 100, con QF): %d carreras\n", length(universo)))
stopifnot("Química y Farmacia" %in% universo)

# --- MINEDUC: programas con código del DEMRE y genérica (todos los años de estudio) ------
cols <- c("cat_periodo", "nivel_global", "nivel_carrera_1", "nomb_inst", "nomb_carrera",
          "codigo_demre", "area_carrera_generica")
leer <- function(y) {
  f <- list.files("data/raw/mineduc", pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN[.]csv$"), full.names = TRUE)
  stopifnot(length(f) == 1)
  hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
  stopifnot(all(cols %in% hdr))
  read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) %>%
    filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos) %>%
    count(anio = as.integer(cat_periodo), cod = suppressWarnings(as.integer(trimws(codigo_demre))),
          u = norm(nomb_inst), prog = antes_coma(nomb_carrera), generica = area_carrera_generica, name = "est")
}
cache <- "data/processed/mineduc_programas_genericas_2007_2019.rds"
if (file.exists(cache)) mi <- readRDS(cache) else {
  mi <- bind_rows(lapply(anios, function(y) { cat("leyendo MINEDUC", y, "\n"); leer(y) })); saveRDS(mi, cache) }

mejor <- function(d, ...) d %>% group_by(...) %>% arrange(desc(est), .by_group = TRUE) %>% slice(1) %>% ungroup()
m1 <- mi %>% filter(!is.na(cod), cod > 0) %>% group_by(anio, cod, u, generica) %>% summarise(est = sum(est), .groups = "drop") %>%
  mejor(anio, cod, u) %>% select(anio, cod, u, g1 = generica)
m2 <- mi %>% filter(!is.na(cod), cod > 0) %>% group_by(cod, u, generica) %>% summarise(est = sum(est), .groups = "drop") %>%
  mejor(cod, u) %>% select(cod, u, g2 = generica)
m3 <- mi %>% group_by(anio, u, prog, generica) %>% summarise(est = sum(est), .groups = "drop") %>%
  mejor(anio, u, prog) %>% select(anio, u, prog, g3 = generica)

# --- DEMRE: programas del panel (script 24) --------------------------------------------
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds") %>%
  transmute(anio, cod, u = norm(universidad), prog = antes_coma(carrera), carrera, post_primera)
map <- dp %>% left_join(m1, by = c("anio", "cod", "u")) %>% left_join(m2, by = c("cod", "u")) %>%
  left_join(m3, by = c("anio", "u", "prog")) %>%
  mutate(generica = coalesce(g1, g2, g3))
# (4) el mismo programa del DEMRE (universidad y nombre completo) asignado en otros años: la Universidad de
#     Chile cambia el formato de su código entre 2011 y 2012 y el MINEDUC no trae el código en 2007-2008.
m4 <- map %>% filter(!is.na(generica)) %>% count(u, carrera, generica, name = "k") %>%
  group_by(u, carrera) %>% arrange(desc(k), .by_group = TRUE) %>% slice(1) %>% ungroup() %>% select(u, carrera, g4 = generica)
map <- map %>% left_join(m4, by = c("u", "carrera")) %>%
  mutate(generica = coalesce(generica, g4),
         metodo = case_when(!is.na(g1) ~ "1 código mismo año", !is.na(g2) ~ "2 código otro año",
                            !is.na(g3) ~ "3 nombre", !is.na(g4) ~ "4 mismo programa otro año", TRUE ~ "sin asignar"))

cat("\n=== Cobertura de la asignación ===\n")
print(as.data.frame(map %>% count(metodo) %>% mutate(pct = round(100 * n / sum(n), 1))), row.names = FALSE)
cob <- map %>% group_by(anio) %>% summarise(programas = n(), pct_prog = round(100 * mean(!is.na(generica)), 1),
                                            pct_1as_pref = round(100 * sum(post_primera[!is.na(generica)]) / sum(post_primera), 1), .groups = "drop")
print(as.data.frame(cob), row.names = FALSE)
cat("\nProgramas sin asignar con más primeras preferencias (muestra):\n")
print(as.data.frame(map %>% filter(is.na(generica)) %>% group_by(u, carrera) %>% summarise(pp = sum(post_primera), .groups = "drop") %>%
                      arrange(desc(pp)) %>% head(15)), row.names = FALSE)

# --- Validación contra la clasificación por nombre de las 18 del pool (script 26) --------
reglas <- list(
  c("MEDICINA VETERINARIA","Medicina Veterinaria"), c("QUIMICA Y FARMACIA","Química y Farmacia"),
  c("INGENIERIA COMERCIAL","Ingeniería Comercial"), c("INGENIERIA CIVIL INDUSTRIAL","Ingeniería Civil Industrial"),
  c("INGENIERIA EN CONSTRUCCION","Ingeniería en Construcción"), c("TECNOLOGIA MEDICA","Tecnología Médica"),
  c("TERAPIA OCUPACIONAL","Terapia Ocupacional"), c("NUTRICION","Nutrición y Dietética"),
  c("OBSTETRICIA","Obstetricia y Puericultura"), c("CONTADOR","Contador Auditor"),
  c("MEDICINA","Medicina"), c("ODONTOLOGIA","Odontología"), c("DERECHO","Derecho"),
  c("FONOAUDIOLOGIA","Fonoaudiología"), c("ARQUITECTURA","Arquitectura"),
  c("ENFERMERIA","Enfermería"), c("KINESIOLOGIA","Kinesiología"), c("PSICOLOGIA","Psicología"))
map$regla <- vapply(norm(map$carrera), function(cn){
  for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_}, character(1))
val <- map %>% filter(!is.na(regla), !is.na(generica))
cat(sprintf("\nValidación: de %d programas que la regla de nombre asigna a una de las 18, la asignación genérica coincide en %.1f%%\n",
            nrow(val), 100 * mean(val$regla == val$generica)))
print(as.data.frame(val %>% filter(regla != generica) %>% count(regla, generica, sort = TRUE) %>% head(15)), row.names = FALSE)

# --- Cuántas carreras del universo tienen universidades en el DEMRE los 13 años ----------
bal <- map %>% filter(generica %in% universo) %>% distinct(generica, u, anio) %>%
  group_by(generica, u) %>% summarise(anios = n_distinct(anio), .groups = "drop") %>% filter(anios == 13) %>%
  count(generica, name = "univ_13")
cober <- tibble(generica = universo) %>% left_join(bal, by = "generica") %>% mutate(univ_13 = coalesce(univ_13, 0L))
cat("\n=== Carreras del universo según universidades en el DEMRE los 13 años ===\n")
cat(sprintf("Con al menos 1: %d | al menos 2: %d | al menos 3: %d | al menos 5: %d (de %d)\n",
            sum(cober$univ_13 >= 1), sum(cober$univ_13 >= 2), sum(cober$univ_13 >= 3), sum(cober$univ_13 >= 5), nrow(cober)))
print(as.data.frame(cober %>% arrange(desc(univ_13), generica)), row.names = FALSE)

saveRDS(list(mapeo = map %>% select(anio, cod, u, carrera, generica, metodo), universo = universo, cobertura = cober),
        "data/processed/mapeo_demre_genericas.rds")
cat("\n[guardado] data/processed/mapeo_demre_genericas.rds\n")
