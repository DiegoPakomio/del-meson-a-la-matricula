# ==============================================================================
# 81_diagnostico_potencia_origen.R
# Diagnóstico de ESTRUCTURA y POTENCIA del diseño por origen del estudiante (consulta 24),
# corrido el 2026-09-30 ANTES de fijar su criterio. No estima el efecto de la ley.
#
# Qué mide:
#   1. Cobertura del cruce entre la matrícula de primer año 2008-2019 (filtros del script 10) y la
#      base pública "Notas y Egresados de Enseñanza Media" del MINEDUC (MRUN, comuna del colegio,
#      marca de egreso), descargada el 2026-09-30 en data/raw/mineduc_egresados_em/.
#   2. Dispersión de la exposición: farmacias privadas del ISP hasta 2013 (una por dirección) por
#      1.000 egresados anuales 2011-2013, por región y por provincia.
#   3. Tamaño de las celdas de QF en 2008-2013.
#   4. Efecto mínimo detectable con datos de 2008-2013 y un posterior ficticio 2011-2013: se
#      permuta la exposición entre áreas y se imprime SOLO la dispersión de esa distribución, nunca
#      el coeficiente con la exposición real.
#
# Regla de parada declarada antes en consultas_profe/24: si el efecto mínimo detectable supera lo
# plausible (la brecha nacional de 0,24 repartida entre zonas), se para antes de correr.
# Resultado y decisión: hallazgo 1be. Se paró.
#
# Privacidad: el MRUN es la máscara pública del MINEDUC; los cruces a nivel de persona quedan en
# data/raw/mineduc_derivados/ (gitignored). No se versiona nada a nivel de persona.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(readxl); library(fixest)})
set.seed(20260930)
RAW_EG <- "data/raw/mineduc_egresados_em"
DER    <- "data/raw/mineduc_derivados"; dir.create(DER, showWarnings = FALSE)
ascii  <- function(x) iconv(x, "UTF-8", "ASCII//TRANSLIT")
normc  <- function(x) gsub("[^A-Z]", "", toupper(ascii(x)))
nb     <- function(x) trimws(gsub("\u00a0", " ", x))  # espacio no separable del ISP

# ---------- 1. Egresados de enseñanza media (MARCA_EGRESO = 1) ----------
cache_eg <- file.path(DER, "egresados_em_2005_2018.rds")
if (!file.exists(cache_eg)) {
  keep <- c("AGNO", "COD_REG_RBD", "COD_PRO_RBD", "COD_COM_RBD", "NOM_COM_RBD", "COD_ENSE", "MRUN", "MARCA_EGRESO")
  eg <- bind_rows(lapply(2005:2018, function(y) {
    f <- list.files(RAW_EG, pattern = paste0("_", y, "_PUBL\\.csv$"), full.names = TRUE); stopifnot(length(f) == 1)
    hdr <- names(read.csv(f, nrows = 1, check.names = FALSE))
    d <- read.csv(f, colClasses = ifelse(hdr %in% keep, "character", "NULL"), encoding = "UTF-8", check.names = FALSE)
    stopifnot(all(d$AGNO == as.character(y)))
    d %>% filter(MARCA_EGRESO == "1", !is.na(MRUN), MRUN != "", MRUN != "NA") %>%
      transmute(anio_egreso = y, mrun = MRUN, cod_com = as.integer(COD_COM_RBD), nom_com = NOM_COM_RBD,
                cod_pro = as.integer(COD_PRO_RBD), cod_reg = as.integer(COD_REG_RBD), cod_ense = as.integer(COD_ENSE))
  }))
  saveRDS(eg, cache_eg)
} else eg <- readRDS(cache_eg)
cat("Egresados por año (MARCA_EGRESO = 1):\n"); print(table(eg$anio_egreso))
cat(sprintf("MRUN repetidos entre años de egreso: %d\n", sum(duplicated(eg$mrun))))

# Geografía de referencia: la de 2013 (Ñuble dentro de Biobío, 54 provincias)
geo <- eg %>% filter(anio_egreso == 2013) %>% distinct(cod_com, nom_com, cod_pro, cod_reg) %>%
  mutate(k = normc(nom_com)) %>% distinct(k, .keep_all = TRUE)
eg <- eg %>% mutate(k = normc(nom_com)) %>% select(-cod_com, -cod_pro, -cod_reg) %>%
  left_join(geo %>% select(k, cod_com, cod_pro, cod_reg), by = "k")
cat(sprintf("Egresados sin comuna de referencia 2013: %d (%.2f%%)\n", sum(is.na(eg$cod_com)), 100 * mean(is.na(eg$cod_com))))
eg <- eg %>% filter(!is.na(cod_com)) %>% group_by(mrun) %>% slice_min(anio_egreso, n = 1, with_ties = FALSE) %>% ungroup()

# ---------- 2. Matrícula de primer año con MRUN (filtros del script 10) ----------
cache_m <- file.path(DER, "primer_anio_mrun_2008_2019.rds")
if (!file.exists(cache_m)) {
  niveles <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")
  cols <- c("cat_periodo", "mrun", "anio_ing_carr_ori", "nivel_global", "nivel_carrera_1", "area_carrera_generica", "region_sede")
  mat <- bind_rows(lapply(2008:2019, function(y) {
    cat("matrícula", y, "\n")
    f <- list.files("data/raw/mineduc", pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN\\.csv$"), full.names = TRUE)
    hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
    d <- read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE)
    d %>% filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles,
                 as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) %>%
      transmute(anio = y, mrun, generica = area_carrera_generica, region_sede)
  }))
  saveRDS(mat, cache_m)
} else mat <- readRDS(cache_m)

# Guarda: el conteo de QF por año coincide con el del script 80
gen80 <- readRDS("data/processed/matricula_genericas_2007_2019.rds")
chk <- mat %>% count(generica, anio) %>% inner_join(gen80, by = c("generica", "anio"), suffix = c("", "_80"))
stopifnot(all(chk$n == chk$n_80))
cat("GUARDA OK: conteos por genérica y año idénticos a los del script 80.\n")

# ---------- 3. Cobertura del cruce ----------
m2 <- mat %>% left_join(eg %>% select(mrun, anio_egreso, cod_com, cod_pro, cod_reg), by = "mrun") %>%
  mutate(reciente = !is.na(anio_egreso) & anio_egreso == anio - 1,
         alguno  = !is.na(anio_egreso) & anio_egreso <= anio - 1)
cat("\nCobertura, todas las carreras (fracción de matriculados de primer año):\n")
print(m2 %>% group_by(anio) %>% summarise(n = n(), egreso_t_1 = round(mean(reciente), 3),
                                           egreso_2005_a_t_1 = round(mean(alguno), 3), sin_mrun = round(mean(is.na(mrun) | mrun == ""), 3)),
      n = Inf)
cat("\nCobertura QF, solo 2008-2013:\n")
print(m2 %>% filter(generica == "Química y Farmacia", anio <= 2013) %>% group_by(anio) %>%
        summarise(n = n(), egreso_t_1 = round(mean(reciente), 3), egreso_2005_a_t_1 = round(mean(alguno), 3)))

# ---------- 4. Exposición ----------
isp <- suppressMessages(read_excel("data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx", sheet = 1, col_types = "text"))
names(isp) <- nb(names(isp)); isp[] <- lapply(isp, nb)
priv <- isp %>% filter(Tipo == "FARMACIA PRIVADA") %>%
  mutate(fecha = as.Date(`Fecha Res.`, format = "%d/%m/%Y"), anio = as.integer(format(fecha, "%Y")),
         anio = ifelse(!is.na(anio) & (anio < 1900 | anio > 2026), NA_integer_, anio),
         dir_key = paste(toupper(`Dirección`), toupper(Comuna)), k = normc(Comuna),
         cadena = grepl("^(CRUZ VERDE|SALCOBRAND|FARMACIAS AHUMADA)", toupper(`Empresa Farmacéutica`)))
stopifnot(nrow(priv) == 7685)
f13 <- priv %>% filter(!is.na(anio)) %>% group_by(dir_key) %>% slice_min(fecha, n = 1, with_ties = FALSE) %>%
  ungroup() %>% filter(anio <= 2013)
sin <- setdiff(unique(f13$k), geo$k)
cat(sprintf("\nFarmacias privadas hasta 2013 (una por dirección): %d; comunas del ISP sin match en la geografía: %d\n",
            nrow(f13), length(sin)))
if (length(sin)) print(f13 %>% filter(k %in% sin) %>% count(Comuna, sort = TRUE), n = 40)
f13 <- f13 %>% inner_join(geo %>% select(k, cod_com, cod_pro, cod_reg), by = "k")
cat(sprintf("Farmacias con comuna asignada: %d\n", nrow(f13)))

egr_area <- function(nivel) eg %>% filter(anio_egreso %in% 2011:2013) %>% count(area = .data[[nivel]], name = "egr") %>% mutate(egr = egr / 3)
expo_area <- function(nivel) {
  egr_area(nivel) %>%
    left_join(f13 %>% count(area = .data[[nivel]], name = "farm"), by = "area") %>%
    left_join(f13 %>% filter(cadena) %>% count(area = .data[[nivel]], name = "cad"), by = "area") %>%
    mutate(across(c(farm, cad), ~ coalesce(.x, 0L)), farm_x1000 = 1000 * farm / egr, cad_x1000 = 1000 * cad / egr)
}
for (nv in c("cod_reg", "cod_pro")) {
  e <- expo_area(nv)
  cat(sprintf("\nExposición por %s (%d áreas): farmacias hasta 2013 por 1.000 egresados/año 2011-2013\n", nv, nrow(e)))
  print(summary(e$farm_x1000)); cat(sprintf("CV = %.2f; razón p90/p10 = %.2f\n", sd(e$farm_x1000) / mean(e$farm_x1000),
                                            quantile(e$farm_x1000, .9) / quantile(e$farm_x1000, .1)))
  cat("Cadenas por 1.000 egresados:\n"); print(summary(e$cad_x1000))
  cat(sprintf("Áreas sin farmacias: %d\n", sum(e$farm == 0)))
  if (nv == "cod_reg") print(as.data.frame(e %>% arrange(farm_x1000) %>% mutate(across(where(is.numeric), ~ round(.x, 1)))))
}

# ---------- 5. Celdas y efecto mínimo detectable (solo 2008-2013) ----------
u <- readRDS("data/processed/placebo_universo_carreras.rds")$universos$u100$tabla
carreras <- u$generica[u$motivo %in% c("(a) tratada", "donante (serie del panel)", "nueva")]
stopifnot(length(carreras) == 81)
pre <- m2 %>% filter(reciente, anio <= 2013, generica %in% carreras)
cat(sprintf("\nMatriculados recientes 2008-2013 en las 81 carreras: %d; de QF: %d (media anual %.0f)\n",
            nrow(pre), sum(pre$generica == "Química y Farmacia"), sum(pre$generica == "Química y Farmacia") / 6))
mde <- function(nv, R = 499) {
  e <- expo_area(nv) %>% mutate(z = (farm_x1000 - mean(farm_x1000)) / sd(farm_x1000))
  d <- pre %>% count(area = .data[[nv]], generica, anio) %>%
    complete(area = e$area, generica = carreras, anio = 2008:2013, fill = list(n = 0L)) %>%
    mutate(qf = generica == "Química y Farmacia", fpost = anio >= 2011)
  qfc <- d %>% filter(qf) %>% group_by(area) %>% summarise(m = mean(n))
  cat(sprintf("\n%s: QF reciente por área y año (2008-2013): mediana %.1f, mín %.1f, máx %.1f; áreas con media < 2: %d de %d\n",
              nv, median(qfc$m), min(qfc$m), max(qfc$m), sum(qfc$m < 2), nrow(qfc)))
  coefs <- replicate(R, {
    zz <- setNames(sample(e$z), e$area)
    dd <- d %>% mutate(x = as.numeric(qf & fpost) * zz[as.character(area)])
    m <- tryCatch(fepois(n ~ x | area^generica + generica^anio + area^anio, data = dd, notes = FALSE, warn = FALSE),
                  error = function(err) NULL)
    if (is.null(m)) NA_real_ else unname(coef(m)["x"])
  })
  s <- sd(coefs, na.rm = TRUE)
  cat(sprintf("%s: SD de la distribución de permutación (post ficticio 2011-2013) = %.3f; MDE (80%%, 5%% dos colas) ~ %.3f log-puntos por DE de exposición; fallidas %d de %d\n",
              nv, s, 2.8 * s, sum(is.na(coefs)), R))
}
mde("cod_reg"); mde("cod_pro")
