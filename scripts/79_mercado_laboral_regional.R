# ==============================================================================
# 79_mercado_laboral_regional.R
# ¿Creció más la fuerza laboral registrada de químicos farmacéuticos (QF), frente a
# otras profesiones de salud, en las regiones donde el mandato del Art. 129 A mordía
# más? Estima el PRIMER ESLABÓN de la cadena (el shock de demanda de trabajo), que
# hoy es una cuenta de techo, con quince regiones de intensidad distinta en vez de
# una sola unidad tratada.
#
# CRITERIO FIJADO ANTES DE CORRER (2026-09-30). Este encabezado se commitea sin código
# y sin haber mirado ningún resultado que cruce la exposición con el resultado. Lo
# único mirado antes de fijarlo es la ESTRUCTURA de los dos registros (columnas y
# cobertura agregada), cuyos números se anotan abajo. El código se escribe después y
# no puede cambiar nada de lo que sigue; si algo resulta inaplicable, se documenta
# como desviación con fecha, no se corrige en silencio.
#
# Qué identifica y qué no: un efecto DIFERENCIAL por intensidad de exposición entre
# regiones, neto de la trayectoria nacional de cada profesión. No identifica el
# efecto nacional del mandato (queda absorbido por profesión x año) ni el efecto
# sobre la matrícula, que sigue siendo el SDID de la Sección VI.
#
# ------------------------------------------------------------------------------
# 0. LO QUE SE SABE DE LOS DATOS ANTES DE FIJAR EL CRITERIO (diagnóstico 2026-09-30)
# ------------------------------------------------------------------------------
# Registro de prestadores individuales de la Superintendencia de Salud
# (data/raw/superintendencia_salud/base_control_2025.xlsx.xlsx, hoja "Títulos"):
#   - 1.034.076 filas, 20 columnas. Se usan cuatro: "Fecha Inscripción en el Registro",
#     "Grupo Habilitación", "Región de Trabajo" y "fecha antecedente" (fecha del título,
#     en serial de Excel). Las columnas con datos personales NO se leen.
#   - QF ("Farmaceuticos y Quimico Farmaceuticos"): 17.139 filas. "Región de Trabajo" =
#     "No Informada" en 11.226 (65,5%); región informativa en 5.913 (34,5%).
#   - Región informativa por año de inscripción, QF: 2009 26,7% | 2010 29,1% | 2011 45,7% |
#     2012 54,3% | 2013 49,5% | 2014 41,5% | 2015-2019 entre 54% y 62% | 2020 40,7% |
#     2021-2023 ~30% | 2024 18,6% | 2025 1,6%. Las profesiones de control siguen el mismo
#     patrón (72% en 2009, 61-71% en 2012-2019, 5,6% en 2025).
#   - QF inscritos por año: 4.075 en 2009 (volcado de creación del registro), 326 y 175 en
#     2010-2011 (rampa), 540 en 2012, 891 en 2013, 1.211 en 2014, 601-939 en 2015-2020.
#   - 1.997 QF con región informativa inscritos hasta 2013.
#   - Hechos institucionales ya registrados (hallazgo 3): la inscripción no es requisito
#     para ejercer; desde julio de 2013 las prestaciones individualizadas exigen prestador
#     inscrito; las instituciones inscriben en lote. La región se declara al inscribirse y
#     no se actualiza.
# Registro de establecimientos del ISP (data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx):
#   - Columnas usadas: "Tipo", "Región", "Comuna", "Dirección", "Fecha Res.", "Estado",
#     "Empresa Farmacéutica". 7.685 filas "FARMACIA PRIVADA". El estado es el actual:
#     no se sabe cuándo cerró un local (hallazgo 1au). Mayores empresas en farmacias
#     privadas: Cruz Verde 867, Salcobrand 629, Farmacias Ahumada 551, Dr. Simi 420.
#
# ------------------------------------------------------------------------------
# 1. UNIDADES
# ------------------------------------------------------------------------------
#   - Celda: profesión p x región r x año t.
#   - Regiones: las de "Región de Trabajo" con valor informativo. Ñuble (creada en 2018)
#     se suma a Biobío en todos los años, para que la unidad no cambie en la ventana.
#     Quedan 15 regiones. "No Informada" queda fuera de todas las cuentas.
#   - Tratada: QF. Controles, fijados ahora: Médicos Cirujanos, Enfermeros, Cirujanos
#     Dentistas, Kinesiólogos, Nutricionistas, Tecnólogos Médicos, Fonoaudiólogos,
#     Matrones, Terapeutas Ocupacionales y Psicólogos (diez profesiones universitarias
#     de salud del mismo registro). Fuera: Bioquímicos (sustituto cercano de QF, riesgo
#     de contagio), técnicos y auxiliares (otra mecánica de inscripción), "Otros
#     Profesionales" y "Enfermera/Matrona".
#   - Volcados administrativos: en los conteos del RESULTADO (2010-2019) se excluye toda
#     combinación profesión-día con 1.000 o más inscripciones a nivel nacional (regla
#     mecánica; atrapa el de Médicos del 2018-09-10, 11.323 en un día). El script informa
#     cuántas filas saca y de qué profesiones y días. La regla NO se aplica al
#     denominador de la exposición, que es el stock inscrito hasta 2013 con el volcado
#     de creación incluido.
#
# ------------------------------------------------------------------------------
# 2. RESULTADO
# ------------------------------------------------------------------------------
#   PRIMARIO: número de inscripciones nuevas con región informativa, por p x r x año de
#   inscripción, 2012-2019. Previos: 2012 y 2013 (2013 es la base, igual que en el
#   paper). 2009-2011 quedan fuera del primario por el volcado y la rampa. 2019 cierra
#   la ventana, como en el paper; además, desde 2020 la región informativa cae a menos
#   de la mitad.
#   SECUNDARIO A (entrada de recién titulados): lo mismo, contando solo inscripciones
#   hechas en el año del título o el siguiente (año de inscripción menos año de
#   "fecha antecedente" igual a 0 o 1). Mide dónde empiezan a trabajar los que entran.
#   SECUNDARIO B (período previo largo, descriptivo): el event-study del primario
#   extendido a 2010-2019. Los coeficientes de 2010 y 2011 se reportan como
#   descriptivos por la rampa; no entran a la regla de decisión.
#
# ------------------------------------------------------------------------------
# 3. EXPOSICIÓN (fija, medida antes de 2014)
# ------------------------------------------------------------------------------
#   PRIMARIA: E_r = farmacias privadas / QF, en cada región, donde
#     - farmacias privadas = filas "FARMACIA PRIVADA" del ISP con "Fecha Res." hasta el
#       31-12-2013, una por dirección (Dirección + Comuna, la resolución más antigua),
#       con cualquier estado actual;
#     - QF = inscritos con región informativa hasta el 31-12-2013 (total 1.997).
#     Es la mordida local del mandato: horas de QF exigidas por cada QF disponible.
#   SECUNDARIA 1 (horario largo): lo mismo con solo las farmacias de las tres cadenas
#     ("Empresa Farmacéutica" que empieza con CRUZ VERDE, SALCOBRAND o FARMACIAS
#     AHUMADA), que abren más horas y por eso concentran las horas nuevas exigidas.
#   SECUNDARIA 2 (sin el registro en el denominador): farmacias privadas hasta 2013 por
#     10.000 habitantes, con la población regional 2013 de las proyecciones del INE.
#     Se corre solo si se obtiene esa fuente, citada. Protege contra el error de
#     medición del denominador de la primaria, que usa el mismo registro que el
#     resultado.
#   Todas se estandarizan entre las 15 regiones (media 0, desviación 1): beta se lee
#   como el efecto de una desviación estándar de exposición.
#
# ------------------------------------------------------------------------------
# 4. ESPECIFICACIÓN
# ------------------------------------------------------------------------------
#   Poisson con efectos fijos (fixest::fepois), porque hay celdas en cero:
#     E[N_prt] = exp( a_pr + g_pt + d_rt + beta * QF_p * E_r * Post_t )
#   - a_pr: nivel de cada profesión en cada región (absorbe también la tasa de región
#     informativa de cada profesión-región, si es estable en el tiempo).
#   - g_pt: trayectoria nacional de cada profesión (absorbe el auge de salud, la regla
#     de julio de 2013 y el volcado de creación en lo que tengan de común a las regiones).
#   - d_rt: shocks de cada región comunes a las profesiones (economía local, gratuidad,
#     cambios regionales en el reporte de la región).
#   - Post_t = 1 desde 2014.
#   Event-study: se reemplaza QF_p * E_r * Post_t por QF_p * E_r * 1{t = k}, k distinto
#   de 2013.
#
# ------------------------------------------------------------------------------
# 5. INFERENCIA
# ------------------------------------------------------------------------------
#   PRIMARIA: aleatorización de la exposición entre regiones. Se permuta el vector E_r
#   entre las 15 regiones, 9.999 veces con semilla 20260930, se reestima beta en cada
#   una, y p = proporción de |beta permutado| >= |beta observado| (dos colas, contando
#   el observado). Válida con pocas unidades porque no depende de asintótica en el
#   número de clusters.
#   SECUNDARIA: errores agrupados por región (15 clusters), que se reportan sabiendo que
#   con 15 sobre-rechazan.
#   Especificidad: el mismo modelo con cada una de las diez profesiones de control como
#   "tratada" (QF fuera). Se reporta el rango de QF entre las once.
#
# ------------------------------------------------------------------------------
# 6. REGLA DE DECISIÓN (fijada ahora)
# ------------------------------------------------------------------------------
#   (a) EL DISEÑO FALLA si el coeficiente de 2012 del event-study primario tiene el
#       mismo signo que beta y p de aleatorización < 0,10. Se reporta como diseño
#       evaluado y descartado, igual que el registro de prestadores en 2026-08, y no se
#       usa como evidencia del primer eslabón.
#   (b) EVIDENCIA A FAVOR del primer eslabón: beta > 0 con p de aleatorización < 0,10, y
#       (a) no ocurre. Se califica de FUERTE si además QF queda primera o segunda de once
#       en el test de especificidad y el secundario A tiene el mismo signo.
#   (c) NULO: p >= 0,10 sin (a). Se reporta con su intervalo. Se lee como que el registro
#       no muestra una reasignación de QF hacia las regiones con más farmacias por QF, lo
#       que es compatible con cumplimiento por recorte de horario (artículos 41 y 42) o
#       con que los QF de farmacia no se inscriban. No se lee como que el mandato no
#       tuvo efecto.
#   (d) beta < 0 con p < 0,10 sin (a): se reporta tal cual.
#   Pase lo que pase, el resultado se reporta y entra a la Sección VII.A con su estatus.
#   Las secundarias se reportan todas, pasen o no, y ninguna reemplaza al primario.
#
# ------------------------------------------------------------------------------
# 7. AMENAZAS DECLARADAS DE ANTEMANO
# ------------------------------------------------------------------------------
#   1. Inscribirse no es trabajar en una farmacia, y la inscripción no es obligatoria: si
#      los QF de farmacia no se inscriben, el resultado mide QF de otros empleadores.
#      Chequeo que se reporta: QF inscritos por año frente a titulados de QF del MINEDUC.
#   2. Dos años previos limpios. El secundario B ayuda pero con la rampa.
#   3. El 65,5% sin región, y la tasa de región informativa cambia en el tiempo. Si el
#      cambio es común a las profesiones de una región o a las regiones de una profesión,
#      lo absorben los efectos fijos; si es propio de QF en ciertas regiones, sesga.
#      Chequeo que se reporta: tasa de región informativa por profesión, región y año.
#   4. La exposición primaria usa el mismo registro que el resultado: una región que
#      reporta poco tiene menos QF en el denominador y parece más expuesta. Por eso existe
#      la secundaria 2.
#   5. Convergencia: las regiones con pocos QF por farmacia pueden crecer más por
#      recuperación, con o sin ley. Lo detecta, en parte, el coeficiente de 2012.
#   6. Las farmacias municipales (desde fines de 2015) también contratan QF; son parte
#      del mismo canal de demanda y no se controlan.
#   7. Quince regiones con la Metropolitana muy grande: el resultado puede depender de una
#      o dos regiones. Se reporta la estimación sacando una región a la vez.
#
# ------------------------------------------------------------------------------
# 8. GUARDAS DE REPLICACIÓN (el script se detiene si no se cumplen)
# ------------------------------------------------------------------------------
#   - 17.139 filas de QF en el registro y 5.913 con región informativa.
#   - 1.997 QF con región informativa inscritos hasta 2013.
#   - 7.685 filas "FARMACIA PRIVADA" en el ISP.
#
# Privacidad: no se leen RUT, nombres, fecha de nacimiento ni sexo. Lo único que se
# guarda son conteos por profesión, región y año, en data/processed/.
# ==============================================================================

suppressMessages({
  library(readxl); library(dplyr); library(tidyr); library(lubridate)
  library(fixest); library(ggplot2)
})

REG_SS  <- "data/raw/superintendencia_salud/base_control_2025.xlsx.xlsx"
REG_ISP <- "data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx"
R_PERM  <- as.integer(Sys.getenv("R_PERM_79", "9999"))  # 9.999 según el criterio; la variable solo sirve para pruebas de código
SEMILLA <- 20260930
QF_G    <- "Farmaceuticos y Quimico Farmaceuticos"
PROF <- c("Farmaceuticos y Quimico Farmaceuticos" = "QF",
          "Medicos Cirujanos" = "Medicina", "Enfermeros" = "Enfermeria",
          "Cirujanos Dentistas" = "Odontologia", "Kinesiologos" = "Kinesiologia",
          "Nutricionistas" = "Nutricion", "Tecnologos Medicos" = "Tecnologia Medica",
          "Fonoaudiologos" = "Fonoaudiologia", "Matrones" = "Obstetricia",
          "Terapeutas Ocupacionales" = "Terapia Ocupacional", "Psicologos" = "Psicologia")

ascii <- function(x) iconv(x, "UTF-8", "ASCII//TRANSLIT")
nb    <- function(x) trimws(gsub(" ", " ", x))

# Región en 15 unidades: Ñuble se suma a Biobío; "No Informada" queda en NA.
norm_region <- function(x) {
  s <- gsub("[^A-Z ]", "", toupper(ascii(x)))
  case_when(
    is.na(s) | s == "" | grepl("NO INFORMADA", s) ~ NA_character_,
    grepl("ARICA", s)               ~ "Arica y Parinacota",
    grepl("TARAPACA", s)            ~ "Tarapaca",
    grepl("ANTOFAGASTA", s)         ~ "Antofagasta",
    grepl("ATACAMA", s)             ~ "Atacama",
    grepl("COQUIMBO", s)            ~ "Coquimbo",
    grepl("VALPARAISO", s)          ~ "Valparaiso",
    grepl("METROPOLITANA", s)       ~ "Metropolitana",
    grepl("HIGGINS", s)             ~ "OHiggins",
    grepl("MAULE", s)               ~ "Maule",
    grepl("NUBLE|BIO ?BIO", s)      ~ "Biobio y Nuble",
    grepl("ARAUCANIA", s)           ~ "Araucania",
    grepl("LOS RIOS", s)            ~ "Los Rios",
    grepl("LOS LAGOS", s)           ~ "Los Lagos",
    grepl("AYSEN|AISEN", s)         ~ "Aysen",
    grepl("MAGALLANES", s)          ~ "Magallanes",
    TRUE                            ~ "SIN_MAPEO")
}

# ------------------------------------------------------------------------------
# A. Registro de prestadores: solo cuatro columnas, sin datos personales
# ------------------------------------------------------------------------------
hdr  <- names(read_excel(REG_SS, sheet = "Títulos", n_max = 0))
cols <- c(ant = "fecha antecedente", fins = "Fecha Inscripción en el Registro",
          grupo = "Grupo Habilitación", region = "Región de Trabajo")
idx <- match(cols, hdr); stopifnot(!anyNA(idx))
ct <- rep("skip", length(hdr)); ct[idx] <- c("text", "date", "text", "text")
ss <- read_excel(REG_SS, sheet = "Títulos", col_types = ct)
names(ss) <- names(cols)[order(idx)]
ss <- ss %>% mutate(g = ascii(grupo), fins = as.Date(fins), anio = year(fins),
                    anio_ant = year(as.Date(suppressWarnings(as.numeric(ant)), origin = "1899-12-30")),
                    reg = norm_region(region))

cat("=== Guardas del registro de prestadores ===\n")
n_qf     <- sum(ss$g == QF_G)
n_qf_reg <- sum(ss$g == QF_G & !is.na(ss$reg))
n_qf_13  <- sum(ss$g == QF_G & !is.na(ss$reg) & ss$anio <= 2013)
cat(sprintf("  QF: %d filas (guarda 17.139); con región %d (guarda 5.913); con región hasta 2013 %d (guarda 1.997)\n",
            n_qf, n_qf_reg, n_qf_13))
stopifnot(n_qf == 17139, n_qf_reg == 5913, n_qf_13 == 1997)
stopifnot(!any(ss$reg == "SIN_MAPEO", na.rm = TRUE), all(names(PROF) %in% unique(ss$g)))
REGIONES <- sort(unique(na.omit(ss$reg)))
stopifnot(length(REGIONES) == 15)

ss_p <- ss %>% filter(g %in% names(PROF)) %>% mutate(prof = unname(PROF[g]))

# Volcados: profesión-día con 1.000 o más inscripciones (todas las regiones), 2010-2019.
dias <- ss_p %>% filter(anio >= 2010, anio <= 2019) %>% count(prof, fins, name = "n_dia")
volcados <- dias %>% filter(n_dia >= 1000)
cat("\n=== Volcados excluidos del resultado (profesión-día con >= 1.000 inscripciones) ===\n")
print(as.data.frame(volcados), row.names = FALSE)
res <- ss_p %>% filter(anio >= 2010, anio <= 2019) %>% anti_join(volcados, by = c("prof", "fins"))
cat(sprintf("  filas excluidas: %d\n", sum(volcados$n_dia)))

grid <- expand_grid(prof = unname(PROF), reg = REGIONES, anio = 2010:2019)
armar <- function(dat) grid %>%
  left_join(dat %>% filter(!is.na(reg)) %>% count(prof, reg, anio, name = "N"),
            by = c("prof", "reg", "anio")) %>% mutate(N = coalesce(N, 0L))
panel   <- armar(res)                                                    # primario
panel_A <- armar(res %>% filter(!is.na(anio_ant), (anio - anio_ant) %in% 0:1))  # secundario A
saveRDS(list(primario = panel, secundario_A = panel_A),
        "data/processed/panel_supersalud_region_2010_2019.rds")

# ------------------------------------------------------------------------------
# B. Exposición con el registro del ISP (medida hasta 2013)
# ------------------------------------------------------------------------------
isp <- suppressMessages(read_excel(REG_ISP, sheet = 1, col_types = "text"))
names(isp) <- nb(names(isp)); isp[] <- lapply(isp, nb)
n_priv <- sum(isp$Tipo == "FARMACIA PRIVADA", na.rm = TRUE)
cat(sprintf("\n=== Guarda del ISP: %d filas FARMACIA PRIVADA (guarda 7.685) ===\n", n_priv))
stopifnot(n_priv == 7685)

priv <- isp %>% filter(Tipo == "FARMACIA PRIVADA") %>%
  mutate(fecha = as.Date(`Fecha Res.`, format = "%d/%m/%Y"),
         anio  = as.integer(format(fecha, "%Y")),
         anio  = ifelse(!is.na(anio) & (anio < 1900 | anio > 2026), NA_integer_, anio),
         dir_key = paste(toupper(`Dirección`), toupper(Comuna)),
         reg = norm_region(`Región`),
         cadena = grepl("^(CRUZ VERDE|SALCOBRAND|FARMACIAS AHUMADA)", toupper(`Empresa Farmacéutica`)))
cat(sprintf("  sin fecha utilizable: %d; sin región: %d (quedan fuera)\n",
            sum(is.na(priv$anio)), sum(is.na(priv$reg))))
stopifnot(!any(priv$reg == "SIN_MAPEO", na.rm = TRUE))
f13 <- priv %>% filter(!is.na(anio), !is.na(reg)) %>%
  group_by(dir_key) %>% slice_min(fecha, n = 1, with_ties = FALSE) %>% ungroup() %>%
  filter(anio <= 2013)
qf13 <- ss %>% filter(g == QF_G, !is.na(reg), anio <= 2013) %>% count(reg, name = "qf_2013")
expo <- tibble(reg = REGIONES) %>%
  left_join(f13 %>% count(reg, name = "farmacias_2013"), by = "reg") %>%
  left_join(f13 %>% filter(cadena) %>% count(reg, name = "cadenas_2013"), by = "reg") %>%
  left_join(qf13, by = "reg") %>%
  mutate(across(c(farmacias_2013, cadenas_2013, qf_2013), ~ coalesce(.x, 0L)))
stopifnot(all(expo$qf_2013 > 0))
z <- function(x) (x - mean(x)) / sd(x)
expo <- expo %>% mutate(farm_por_qf = farmacias_2013 / qf_2013, cad_por_qf = cadenas_2013 / qf_2013,
                        e_prim = z(farm_por_qf), e_cad = z(cad_por_qf))
cat(sprintf("\n=== Exposición (farmacias privadas hasta 2013, una por dirección: %d; de cadena: %d) ===\n",
            sum(expo$farmacias_2013), sum(expo$cadenas_2013)))
print(as.data.frame(expo %>% arrange(desc(farm_por_qf)) %>%
        mutate(across(c(farm_por_qf, cad_por_qf, e_prim, e_cad), ~ round(.x, 2)))), row.names = FALSE)
cat("  Secundaria 2 (por habitante): NO corrida; falta la proyección de población 2013 del INE.\n")

# ------------------------------------------------------------------------------
# C. Estimación
# ------------------------------------------------------------------------------
preparar <- function(pan, ex, anios, tratada = "QF") {
  pan %>% filter(anio %in% anios) %>% left_join(ex, by = "reg") %>%
    mutate(tr = as.integer(prof == tratada), post = as.integer(anio >= 2014))
}
ajustar <- function(d, e, es = FALSE) {
  d$x <- d$tr * e * d$post
  if (!es) return(fepois(N ~ x | prof^reg + prof^anio + reg^anio, data = d, notes = FALSE, warn = FALSE))
  ks <- setdiff(sort(unique(d$anio)), 2013)
  for (k in ks) d[[paste0("k", k)]] <- d$tr * e * (d$anio == k)
  f <- as.formula(paste("N ~", paste0("k", ks, collapse = " + "), "| prof^reg + prof^anio + reg^anio"))
  fepois(f, data = d, notes = FALSE, warn = FALSE)
}
e_de <- function(d, col) d[[col]]

d_pri <- preparar(panel,   expo %>% select(reg, e = e_prim), 2012:2019)
d_A   <- preparar(panel_A, expo %>% select(reg, e = e_prim), 2012:2019)
d_cad <- preparar(panel,   expo %>% select(reg, e = e_cad),  2012:2019)
d_B   <- preparar(panel,   expo %>% select(reg, e = e_prim), 2010:2019)

m_pri <- ajustar(d_pri, d_pri$e); m_es <- ajustar(d_pri, d_pri$e, es = TRUE)
m_A   <- ajustar(d_A, d_A$e);     m_cad <- ajustar(d_cad, d_cad$e)
m_B   <- ajustar(d_B, d_B$e, es = TRUE)
b_obs <- c(pri = coef(m_pri)[["x"]], es2012 = coef(m_es)[["k2012"]],
           A = coef(m_A)[["x"]], cad = coef(m_cad)[["x"]])
cat(sprintf("\n  observaciones usadas / totales (primario): %d / %d\n", nobs(m_pri), nrow(d_pri)))

# Aleatorización: una misma permutación de la exposición entre regiones para todos.
set.seed(SEMILLA)
perm_e <- function(d, col_perm) col_perm[match(d$reg, REGIONES)]
pe_prim <- setNames(expo$e_prim, expo$reg)[REGIONES]
pe_cad  <- setNames(expo$e_cad,  expo$reg)[REGIONES]
es_ks <- names(coef(m_es))
B <- matrix(NA_real_, R_PERM, 3 + length(es_ks), dimnames = list(NULL, c("pri", "A", "cad", es_ks)))
t0 <- Sys.time()
for (i in seq_len(R_PERM)) {
  o <- sample(15)
  ep <- pe_prim[o]; ec <- pe_cad[o]
  B[i, "pri"] <- tryCatch(coef(ajustar(d_pri, perm_e(d_pri, ep)))[["x"]], error = function(e) NA)
  B[i, "A"]   <- tryCatch(coef(ajustar(d_A,   perm_e(d_A,   ep)))[["x"]], error = function(e) NA)
  B[i, "cad"] <- tryCatch(coef(ajustar(d_cad, perm_e(d_cad, ec)))[["x"]], error = function(e) NA)
  B[i, es_ks] <- tryCatch(coef(ajustar(d_pri, perm_e(d_pri, ep), es = TRUE))[es_ks], error = function(e) NA)
  if (i %% 1000 == 0) cat(sprintf("  permutación %d de %d (%.1f min)\n", i, R_PERM,
                                  as.numeric(difftime(Sys.time(), t0, units = "mins"))))
}
p_ri <- function(obs, sim) { sim <- sim[!is.na(sim)]; (1 + sum(abs(sim) >= abs(obs))) / (1 + length(sim)) }
p_pri <- p_ri(b_obs[["pri"]], B[, "pri"]); p_2012 <- p_ri(b_obs[["es2012"]], B[, "k2012"])
p_A   <- p_ri(b_obs[["A"]],   B[, "A"]);   p_cad  <- p_ri(b_obs[["cad"]],    B[, "cad"])
p_es  <- sapply(es_ks, function(k) p_ri(coef(m_es)[[k]], B[, k]))
cat(sprintf("  permutaciones fallidas: %d\n", sum(is.na(B[, "pri"]))))

se_cl <- function(m, k) se(summary(m, cluster = ~reg))[[k]]

# Especificidad: cada profesión de control como tratada, sin QF.
especif <- bind_rows(lapply(setdiff(unname(PROF), "QF"), function(pp) {
  d <- preparar(panel %>% filter(prof != "QF"), expo %>% select(reg, e = e_prim), 2012:2019, tratada = pp)
  tibble(prof = pp, beta = coef(ajustar(d, d$e))[["x"]])
})) %>% bind_rows(tibble(prof = "QF", beta = b_obs[["pri"]])) %>%
  arrange(desc(beta)) %>% mutate(rango = row_number())
rango_qf <- especif$rango[especif$prof == "QF"]

# Sacando una región a la vez (la exposición queda como se midió con las 15).
loro <- bind_rows(lapply(REGIONES, function(r) {
  d <- d_pri %>% filter(reg != r)
  tibble(region_fuera = r, beta = tryCatch(coef(ajustar(d, d$e))[["x"]], error = function(e) NA))
}))

# ------------------------------------------------------------------------------
# D. Chequeos declarados en las amenazas
# ------------------------------------------------------------------------------
tit <- readRDS("data/processed/panel_titulados_2007_2024.rds") %>%
  filter(nomb_carrera == "QUIMICA Y FARMACIA", anio >= 2010, anio <= 2019) %>% select(anio, titulados = n_titulados)
chk_cob <- ss_p %>% filter(prof == "QF", anio >= 2010, anio <= 2019) %>%
  count(anio, name = "qf_inscritos") %>% left_join(tit, by = "anio")
chk_reg <- ss_p %>% filter(anio >= 2010, anio <= 2019) %>%
  group_by(prof, anio) %>% summarise(pct_region = round(100 * mean(!is.na(reg)), 1), .groups = "drop") %>%
  pivot_wider(names_from = anio, values_from = pct_region)

# ------------------------------------------------------------------------------
# E. Reporte y regla de decisión
# ------------------------------------------------------------------------------
cat("\n=== RESULTADOS ===\n")
fila <- function(nom, b, p, m, k) cat(sprintf("  %-38s beta = %+.3f (x%.2f)  p aleat. = %.4f  EE cluster = %.3f\n",
                                         nom, b, exp(b), p, se_cl(m, k)))
fila("Primario (inscripciones, farm/QF)", b_obs[["pri"]], p_pri, m_pri, "x")
fila("Secundario A (recién titulados)",   b_obs[["A"]],   p_A,   m_A,   "x")
fila("Secundaria 1 (cadenas/QF)",         b_obs[["cad"]], p_cad, m_cad, "x")
cat("\n  Event-study primario (base 2013):\n")
print(data.frame(anio = sub("k", "", es_ks), coef = round(coef(m_es), 3),
                 ee_cluster = round(se(summary(m_es, cluster = ~reg)), 3), p_aleat = round(p_es, 4)), row.names = FALSE)
cat("\n  Secundario B, event-study 2010-2019 (descriptivo, EE cluster):\n")
print(data.frame(anio = sub("k", "", names(coef(m_B))), coef = round(coef(m_B), 3),
                 ee_cluster = round(se(summary(m_B, cluster = ~reg)), 3)), row.names = FALSE)
cat(sprintf("\n  Especificidad: QF queda %d de %d\n", rango_qf, nrow(especif)))
print(as.data.frame(especif %>% mutate(beta = round(beta, 3))), row.names = FALSE)
cat("\n  Sacando una región a la vez:\n")
print(as.data.frame(loro %>% mutate(beta = round(beta, 3))), row.names = FALSE)
cat("\n  Chequeo 1: QF inscritos (todas las regiones) frente a titulados de QF del MINEDUC:\n")
print(as.data.frame(chk_cob), row.names = FALSE)
cat("\n  Chequeo 3: % con región informativa por profesión y año (por región no se puede: la\n")
cat("  región falta justamente en los que no la informan; desviación del criterio anotada):\n")
print(as.data.frame(chk_reg), row.names = FALSE)

falla  <- sign(b_obs[["es2012"]]) == sign(b_obs[["pri"]]) && p_2012 < 0.10
if (falla) {
  veredicto <- "(a) EL DISEÑO FALLA: coeficiente de 2012 con el mismo signo y p < 0,10"
} else if (b_obs[["pri"]] > 0 && p_pri < 0.10) {
  fuerte <- rango_qf <= 2 && sign(b_obs[["A"]]) == sign(b_obs[["pri"]])
  veredicto <- paste0("(b) EVIDENCIA A FAVOR del primer eslabón", ifelse(fuerte, ", FUERTE", ", no fuerte"))
} else if (b_obs[["pri"]] < 0 && p_pri < 0.10) {
  veredicto <- "(d) beta negativo con p < 0,10"
} else {
  veredicto <- "(c) NULO"
}
cat(sprintf("\n=== VEREDICTO SEGÚN LA REGLA FIJADA: %s ===\n", veredicto))
cat(sprintf("  (coef. 2012 = %+.3f, p aleat. = %.4f; beta = %+.3f, p aleat. = %.4f)\n",
            b_obs[["es2012"]], p_2012, b_obs[["pri"]], p_pri))

# Figura del event-study primario
fig <- data.frame(anio = c(as.integer(sub("k", "", es_ks)), 2013L), coef = c(coef(m_es), 0),
                  ee = c(se(summary(m_es, cluster = ~reg)), 0))
g <- ggplot(fig, aes(anio, coef)) +
  geom_hline(yintercept = 0, colour = "grey50") + geom_vline(xintercept = 2013.5, linetype = "dashed", colour = "grey50") +
  geom_errorbar(aes(ymin = coef - 1.96 * ee, ymax = coef + 1.96 * ee), width = 0.15, colour = "#B22222") +
  geom_point(colour = "#B22222", size = 2.5) +
  scale_x_continuous(breaks = 2012:2019) +
  labs(x = NULL, y = "Efecto de 1 DE de exposición (log)",
       caption = "Poisson con EF profesión x región, profesión x año y región x año. Barras: EE agrupados por región (sobre-rechazan con 15).") +
  theme_minimal(base_size = 11)
ggsave("output/figuras/mercado_laboral_regional_es.png", g, width = 7, height = 4.2, dpi = 200)

saveRDS(list(criterio = "scripts/79 encabezado, fijado 2026-09-30", exposicion = expo, volcados = volcados,
             b_obs = b_obs, p = c(pri = p_pri, es2012 = p_2012, A = p_A, cad = p_cad), p_es = p_es,
             ee_cluster = c(pri = se_cl(m_pri, "x"), A = se_cl(m_A, "x"), cad = se_cl(m_cad, "x")),
             es = coef(m_es), es_B = coef(m_B), permutaciones = B, especificidad = especif,
             una_region_fuera = loro, chequeo_cobertura = chk_cob, chequeo_region = chk_reg,
             veredicto = veredicto),
        "data/processed/mercado_laboral_regional.rds")
cat("\nGuardado: data/processed/mercado_laboral_regional.rds y output/figuras/mercado_laboral_regional_es.png\n")

# Figura del secundario B (2010-2019). Agregada el 2026-09-30 después de la primera corrida,
# solo presentación: muestra el período previo largo que el criterio dejó como descriptivo.
figB <- data.frame(anio = c(as.integer(sub("k", "", names(coef(m_B)))), 2013L), coef = c(coef(m_B), 0),
                   ee = c(se(summary(m_B, cluster = ~reg)), 0))
gB <- ggplot(figB, aes(anio, coef)) +
  annotate("rect", xmin = 2009.5, xmax = 2011.5, ymin = -Inf, ymax = Inf, fill = "grey92") +
  geom_hline(yintercept = 0, colour = "grey50") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", colour = "grey50") +
  geom_errorbar(aes(ymin = coef - 1.96 * ee, ymax = coef + 1.96 * ee), width = 0.15, colour = "#B22222") +
  geom_point(colour = "#B22222", size = 2.5) +
  scale_x_continuous(breaks = 2010:2019) +
  labs(x = NULL, y = "Efecto de 1 DE de exposición (log)",
       caption = "Secundario B. Sombreado: 2010-2011, rampa de cobertura del registro. Barras: EE agrupados por región.") +
  theme_minimal(base_size = 11)
ggsave("output/figuras/mercado_laboral_regional_es_2010.png", gB, width = 7, height = 4.2, dpi = 200)
