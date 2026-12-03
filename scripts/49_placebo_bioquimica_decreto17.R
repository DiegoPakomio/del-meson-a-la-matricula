# ==============================================================================
# 49_placebo_bioquimica_decreto17.R
# ¿Explica el Decreto N°17 de 2017 el salto de matrícula de QF en 2018-2019?
# Placebo con Bioquímica: el decreto le creó especialidades (igual que a QF), pero la
# Ley 20.724 no la afecta.
#
# POR QUÉ IMPORTA: la brecha anual de matrícula de QF contra su sintético es +0,11 a +0,13
# en 2014-2017 y salta a +0,41 en 2018 y +0,54 en 2019 (consulta 07). En la misma ventana
# de postulación de la admisión 2018 caen dos eventos: la primera publicación de mifuturo
# que muestra la mejora del ingreso de entrada de QF (22-11-2017, hallazgo 1t) y el Decreto
# N°17 (Diario Oficial, 29-12-2017), que agregó al sistema de certificación cinco
# especialidades químico-farmacéuticas y tres bioquímicas. Por fechas no se separan.
#
# DATOS: matrícula de primer año de pregrado profesional, MINEDUC 2007-2019, con el mismo
# embudo del script 10 (nivel_global Pregrado; Profesional con o sin licenciatura; primer
# año = anio_ing_carr_ori == cat_periodo). Bioquímica agrega cuatro glosas: BIOQUIMICA,
# "BIOQUIMICA Y LICENCIATURA EN BIOQUIMICA", "BIOQUIMICA, LICENCIATURA EN BIOQUIMICA"
# (hasta 2013, la misma cola LICENCIATURA que obligó a corregir QF) y "LICENCIATURA EN
# BIOQUIMICA" (hasta 2014). Se excluye INGENIERIA CIVIL BIOQUIMICA (otra profesión). QF y
# los 17 controles salen del panel congelado (data/processed/panel_matricula_ampliado).
#
# ESTIMADOR (idéntico para toda unidad): SDID en log de matrícula, pre 2007-2017, post
# 2018-2019, donantes = los 17 controles del paper. El "salto" J es el ATT sobre 2018-2019:
# cuánto se aparta la unidad en 2018-2019 de lo que predice su propia trayectoria hasta
# 2017 frente a los donantes. Se estima para QF, para Bioquímica y, como placebo, para cada
# uno de los 17 controles (con los otros 16 como donantes).
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-16, acordado con Diego):
#   - EL DECRETO NO EXPLICA EL SALTO: J de Bioquímica < la mitad del J de QF, Y Bioquímica
#     NO queda en el tercio de mayores saltos entre las 18 unidades (Bioquímica y los 17
#     controles): rango > ceiling(18/3) = 6.
#   - EL DECRETO ES UN RIVAL SERIO: J de Bioquímica >= la mitad del J de QF, Y Bioquímica
#     queda en ese tercio (rango <= 6).
#   - NO CONCLUYENTE: cualquier otra combinación; o si el RMSPE previo (2007-2017) del ajuste
#     de Bioquímica supera la mitad del J de QF, porque entonces un salto de ese tamaño no
#     se distinguiría del ruido; o si QF no salta con este estimador (J de QF <= 0).
#   Se usa "la mitad" y no "igual" porque el decreto dio a los bioquímicos tres
#   especialidades y a los farmacéuticos cinco.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO: (i) post solo 2018; (ii) diferencia
# simple sin SDID: cambio del log entre 2014-2017 y 2018-2019 menos el mismo cambio del
# promedio de los donantes; (iii) Bioquímica sin la glosa LICENCIATURA EN BIOQUIMICA;
# (iv) contaminación salarial: razón del ingreso al 1er año de Bioquímica (y de QF) contra la
# mediana de las 12 carreras del pool presentes en la edición 2016-2017, comparando una
# edición anterior a la mejora publicada con la que vio la admisión 2018 (2017-2018).
# Bioquímica no quedó archivada en la edición 2016-2017, así que la edición previa es la
# 2015-2016 (admisión 2016; informes SIES y fichas). Para QF ambas ediciones previas dan la
# misma razón (1,22), por lo que la sustitución no cambia la comparación. Si el sueldo
# publicado de Bioquímica sube al menos la mitad que el de QF, un veredicto de RIVAL SERIO no
# puede atribuirse solo al decreto.
#
# ADVERTENCIA DE ANTEMANO: Bioquímica no está totalmente libre de la Ley 20.724; la
# bioequivalencia que introdujo se estudia en laboratorios donde trabajan bioquímicos.
#
# DECLARACIÓN DE HONESTIDAD: la brecha anual de QF se conocía (consulta 07). De Bioquímica
# solo se miró 2007-2013 antes de commitear (≈380 matriculados, 10 universidades, desv.
# estándar del log-cambio anual 0,057). El script se verificó con la lectura de datos
# (sin mostrar años posteriores a 2013) y con valores falsos al azar.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(synthdid);
                  library(readxl); library(ggplot2)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
QF <- "QUIMICA Y FARMACIA"; BQ <- "BIOQUIMICA"
controles <- setdiff(carreras_principal, QF)
stopifnot(length(controles) == 17)
ANIOS <- 2007:2019
GLOSAS_BQ <- c("BIOQUIMICA", "BIOQUIMICA Y LICENCIATURA EN BIOQUIMICA",
               "BIOQUIMICA, LICENCIATURA EN BIOQUIMICA", "LICENCIATURA EN BIOQUIMICA")

# ---- 1. Matrícula de primer año de Bioquímica desde los crudos -----------------
cols <- c("cat_periodo", "nivel_global", "nivel_carrera_1", "anio_ing_carr_ori", "nomb_carrera")
arch <- list.files("data/raw/mineduc", pattern = "Matr.cula_Ed_Superior_.*PUBL_MRUN[.]csv$", full.names = TRUE)
arch <- arch[as.integer(str_match(basename(arch), "Superior_(20[0-9]{2})_")[, 2]) %in% ANIOS]
stopifnot(length(arch) == length(ANIOS))
leer_bq <- function(p) {
  hdr <- gsub('^﻿|"', "", strsplit(readLines(p, n = 1, encoding = "latin1"), ";")[[1]])
  cc  <- ifelse(hdr %in% cols, "character", "NULL")
  d   <- read.csv2(p, colClasses = cc, encoding = "Latin1")
  names(d) <- hdr[hdr %in% cols]
  d |> filter(nomb_carrera %in% GLOSAS_BQ, nivel_global == "Pregrado",
              nivel_carrera_1 %in% c("Profesional Con Licenciatura", "Profesional Sin Licenciatura"),
              as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) |>
    count(anio = as.integer(cat_periodo), nomb_carrera)
}
bq_glosa <- bind_rows(lapply(arch, leer_bq))
bq_serie <- function(excluir = character(0)) {
  bq_glosa |> filter(!nomb_carrera %in% excluir) |> group_by(anio) |>
    summarise(n_matricula_nueva = sum(n), .groups = "drop") |> mutate(carrera = BQ)
}
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera %in% carreras_principal, anio %in% ANIOS) |>
  select(carrera, anio, n_matricula_nueva)
stopifnot(nrow(panel) == length(carreras_principal) * length(ANIOS), all(panel$n_matricula_nueva > 0))
serie_bq <- bq_serie()
stopifnot(setequal(serie_bq$anio, ANIOS), all(serie_bq$n_matricula_nueva > 0))
cat("Bioquímica: años", paste(range(serie_bq$anio), collapse = "-"), "| glosas:",
    n_distinct(bq_glosa$nomb_carrera), "| panel pool:", n_distinct(panel$carrera), "carreras\n")

# ---- 2. Estimación ----------------------------------------------------------------
salto <- function(datos, unidad, donantes, post = 2018:2019) {
  anios <- sort(unique(c(ANIOS[ANIOS < min(post)], post)))
  df <- datos |> filter(carrera %in% c(donantes, unidad), anio %in% anios) |>
    mutate(logm = log(n_matricula_nueva), treat = as.integer(carrera == unidad & anio %in% post))
  stopifnot(nrow(df) == (length(donantes) + 1) * length(anios))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio", outcome = "logm", treatment = "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(est, "weights"); Y <- S$Y; N0 <- S$N0; T0 <- S$T0
  sc <- as.numeric(w$omega %*% Y[1:N0, , drop = FALSE])
  cf <- sc + sum(w$lambda * (Y[N0 + 1, 1:T0] - sc[1:T0]))
  gap <- Y[N0 + 1, ] - cf
  names(gap) <- colnames(Y)
  list(J = as.numeric(est), pre_rmspe = sqrt(mean(gap[1:T0]^2)), gap = gap)
}
did_simple <- function(datos, unidad, donantes, post = 2018:2019) {
  m <- datos |> filter(carrera %in% c(donantes, unidad), anio %in% c(2014:2017, post)) |>
    mutate(b = ifelse(anio %in% post, "post", "pre"), logm = log(n_matricula_nueva)) |>
    group_by(carrera, b) |> summarise(v = mean(logm), .groups = "drop") |>
    pivot_wider(names_from = b, values_from = v) |> mutate(d = post - pre)
  m$d[m$carrera == unidad] - mean(m$d[m$carrera %in% donantes])
}

evaluar <- function(datos, fun = "sdid", post = 2018:2019, verbose = TRUE, etiqueta = "") {
  f <- function(u, don) if (fun == "sdid") salto(datos, u, don, post) else list(J = did_simple(datos, u, don, post), pre_rmspe = NA, gap = NULL)
  qf <- f(QF, controles); bq <- f(BQ, controles)
  plac <- lapply(controles, function(k) f(k, setdiff(controles, k)))
  Jp <- sapply(plac, `[[`, "J"); names(Jp) <- controles
  rk_bq <- as.integer(rank(-c(bq$J, Jp), ties.method = "min")[1])
  rk_qf <- as.integer(rank(-c(qf$J, Jp), ties.method = "min")[1])
  tercio_bq <- rk_bq <= ceiling(18 / 3)
  mitad <- bq$J >= 0.5 * qf$J
  ruido <- !is.na(bq$pre_rmspe) && bq$pre_rmspe > 0.5 * qf$J
  veredicto <- if (qf$J <= 0) "NO CONCLUYENTE (QF no salta con este estimador)" else
    if (ruido) "NO CONCLUYENTE (ajuste previo de Bioquímica insuficiente)" else
    if (!mitad && !tercio_bq) "EL DECRETO NO EXPLICA EL SALTO" else
    if (mitad && tercio_bq) "EL DECRETO ES UN RIVAL SERIO" else "NO CONCLUYENTE"
  if (verbose) {
    cat(sprintf("\n=== %s ===\n", etiqueta))
    cat(sprintf("  Salto de QF:         %+.3f (rango %d de 18 frente a los placebos)\n", qf$J, rk_qf))
    cat(sprintf("  Salto de Bioquímica: %+.3f (rango %d de 18; tercio superior = rango <= 6)\n", bq$J, rk_bq))
    cat(sprintf("  Mitad del salto de QF: %+.3f -> Bioquímica %s la mitad\n", 0.5 * qf$J, ifelse(mitad, "alcanza", "NO alcanza")))
    if (!is.na(bq$pre_rmspe)) cat(sprintf("  RMSPE previo de Bioquímica: %.3f (%s la mitad del salto de QF)\n",
                                          bq$pre_rmspe, ifelse(ruido, "SUPERA", "no supera")))
    cat(sprintf("  Placebos (17 controles): mediana %+.3f, rango [%+.3f; %+.3f]\n", median(Jp), min(Jp), max(Jp)))
    cat(sprintf("  --> %s\n", veredicto))
  }
  invisible(list(qf = qf, bq = bq, placebos = plac, J_placebos = Jp, rango_bq = rk_bq, rango_qf = rk_qf,
                 tercio_bq = tercio_bq, mitad = mitad, ruido = ruido, veredicto = veredicto))
}

# ---- 3. Especificación principal y chequeos ----------------------------------------
datos <- bind_rows(panel, serie_bq)
cat("\n=== Matrícula de primer año de Bioquímica, 2007-2019 ===\n")
print(as.data.frame(serie_bq |> select(anio, n_matricula_nueva)), row.names = FALSE)

princ  <- evaluar(datos, etiqueta = "PRINCIPAL: SDID, post 2018-2019")
ch_i   <- evaluar(datos, post = 2018, etiqueta = "CHEQUEO (i): SDID, post solo 2018")
ch_ii  <- evaluar(datos, fun = "did", etiqueta = "CHEQUEO (ii): diferencia simple, 2014-2017 contra 2018-2019")
datos_sin_lic <- bind_rows(panel, bq_serie(excluir = "LICENCIATURA EN BIOQUIMICA"))
ch_iii <- evaluar(datos_sin_lic, etiqueta = "CHEQUEO (iii): SDID sin la glosa LICENCIATURA EN BIOQUIMICA")

cat("\n=== Saltos placebo de los 17 controles (principal) ===\n")
print(data.frame(carrera = names(princ$J_placebos), salto = round(princ$J_placebos, 3))[order(-princ$J_placebos), ], row.names = FALSE)

# ---- 4. Chequeo (iv): contaminación salarial ------------------------------------
nums <- function(t, fn) {
  m <- str_match(t, paste0(fn, "[(]([0-9., ]+)[)]"))[, 2]
  if (is.na(m)) NULL else as.numeric(str_split(m, ",[ ]*")[[1]])
}
ref <- suppressMessages(read_excel("data/raw/mifuturo_estadisticas_carrera/estadisticas_carrera_2017_2018.xlsx",
                                   sheet = 1, col_names = FALSE, col_types = "text"))
nn <- apply(ref, 1, function(r) sum(!is.na(r) & r != "")); h <- which(nn >= 5)[1]
g <- as.character(unlist(ref[h, ])); for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]
g <- str_replace_na(g, ""); s <- str_squish(str_replace_na(as.character(unlist(ref[h + 1, ])), ""))
d <- ref[(h + 2):nrow(ref), ]
cg <- which(str_detect(s, "Carrera gen"))[1]; ti <- which(str_detect(s, "Tipo de institu"))[1]
ev <- which(str_detect(g, "Evoluci.n de ingresos")); c1 <- which(str_detect(g, "Ingreso promedio bruto mensual") & str_detect(s, "^1er"))[1]
x1718 <- tibble(carrera = str_squish(str_remove_all(as.character(d[[cg]]), "[*]")), tipo = as.character(d[[ti]]),
                ing1 = suppressWarnings(as.numeric(d[[c1]])),
                v = lapply(seq_len(nrow(d)), function(i) suppressWarnings(as.numeric(unlist(d[i, ev]))))) |>
  filter(str_detect(str_replace_na(tipo, ""), "Universidad"))
fichas <- lapply(list.files("data/raw/mifuturo_fichas_wayback", "^ficha_.*[.]html$", full.names = TRUE), function(f) {
  t <- paste(readLines(f, warn = FALSE, encoding = "latin1"), collapse = "\n")
  cm <- str_match_all(t, "cohortes de titulados (20[0-9][0-9])")[[1]]
  tibble(coh_max = if (nrow(cm)) max(as.integer(cm[, 2])) else NA_integer_,
         ing1 = nums(t, "grafica1")[5], g4 = list(nums(t, "grafica4")))
}) |> bind_rows() |> filter(coh_max == 2011)                      # edición 2015-2016
tray <- x1718 |> filter(sapply(v, function(z) length(z) == 10 && all(!is.na(z)) && all(z > 0)))
fichas$carrera <- sapply(fichas$g4, function(g4) {
  if (length(g4) != 10 || anyNA(g4) || any(g4 <= 0)) return(NA_character_)
  cvs <- sapply(tray$v, function(z) { r <- z / g4; sd(r) / mean(r) }); o <- order(cvs)
  if (cvs[o[1]] < 1e-4 && cvs[o[2]] > 1e-3) tray$carrera[o[1]] else NA_character_
})
inf <- read.csv2("data/raw/sies_reportes/reportes_sies_2016_ingresos_universidades.csv", encoding = "UTF-8") |>
  transmute(carrera, ing1 = ingreso_1er_anio)
f1516 <- bind_rows(inf, fichas |> filter(!is.na(carrera), !carrera %in% inf$carrera) |>
                     distinct(carrera, .keep_all = TRUE) |> select(carrera, ing1))
comunes <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología", "Fonoaudiología",
             "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura", "Ingeniería Comercial",
             "Contador Auditor", "Psicología")
razon_ed <- function(tab, carrera) {
  den <- tab |> filter(carrera %in% setdiff(comunes, !!carrera))
  num <- tab$ing1[tab$carrera == carrera]
  if (length(num) != 1 || nrow(den) != length(setdiff(comunes, carrera))) return(NA_real_)
  num / median(den$ing1)
}
cont <- tibble(carrera = c("Química y Farmacia", "Bioquímica"),
               r_previa = sapply(carrera, function(k) razon_ed(f1516, k)),
               r_1718 = sapply(carrera, function(k) razon_ed(x1718, k))) |>
  mutate(cambio_log = log(r_1718 / r_previa))
cat("\n=== CHEQUEO (iv): sueldo de entrada publicado, admisión 2016 (ed. 2015-2016) contra admisión 2018 (ed. 2017-2018) ===\n")
print(as.data.frame(cont |> mutate(across(where(is.numeric), ~ round(.x, 3)))))
contaminado <- if (anyNA(cont$cambio_log)) NA else cont$cambio_log[2] >= 0.5 * cont$cambio_log[1] && cont$cambio_log[1] > 0
cat(sprintf("  ¿Sueldo publicado de Bioquímica sube al menos la mitad que el de QF?: %s\n",
            ifelse(is.na(contaminado), "SIN DATO",
                   ifelse(contaminado, "SÍ: un RIVAL SERIO no se atribuye solo al decreto", "no"))))

# ---- 5. Resumen ------------------------------------------------------------------
resumen <- tibble(especificacion = c("principal (SDID 2018-2019)", "(i) SDID solo 2018", "(ii) diferencia simple", "(iii) sin glosa LICENCIATURA"),
                  salto_qf = round(c(princ$qf$J, ch_i$qf$J, ch_ii$qf$J, ch_iii$qf$J), 3),
                  salto_bq = round(c(princ$bq$J, ch_i$bq$J, ch_ii$bq$J, ch_iii$bq$J), 3),
                  rango_bq = c(princ$rango_bq, ch_i$rango_bq, ch_ii$rango_bq, ch_iii$rango_bq),
                  veredicto = c(princ$veredicto, ch_i$veredicto, ch_ii$veredicto, ch_iii$veredicto))
cat("\n=== RESUMEN ===\n"); print(as.data.frame(resumen))
cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", princ$veredicto))

# ---- 6. Figura ------------------------------------------------------------------
gaps <- bind_rows(
  lapply(seq_along(controles), function(i) tibble(unidad = controles[i], tipo = "control", anio = as.integer(names(princ$placebos[[i]]$gap)), gap = princ$placebos[[i]]$gap)),
  tibble(unidad = QF, tipo = "QF", anio = as.integer(names(princ$qf$gap)), gap = princ$qf$gap),
  tibble(unidad = BQ, tipo = "Bioquímica", anio = as.integer(names(princ$bq$gap)), gap = princ$bq$gap))
p <- ggplot(gaps, aes(anio, gap, group = unidad)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2017.5, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, tipo == "control"), colour = "grey70", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, tipo == "Bioquímica"), colour = "#1B7837", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, tipo == "Bioquímica"), colour = "#1B7837", size = 1.4) +
  geom_line(data = ~ filter(.x, tipo == "QF"), colour = "#B22222", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, tipo == "QF"), colour = "#B22222", size = 1.4) +
  scale_x_continuous(breaks = ANIOS) +
  labs(x = NULL, y = "Log matrícula de 1er año: real menos sintético",
       caption = "Rojo: Química y Farmacia. Verde: Bioquímica. Gris: cada control con los otros 16 como donantes. Sintético ajustado a 2007-2017.") +
  theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/placebo_bioquimica_decreto17.png", p, width = 7.5, height = 4, dpi = 300)

saveRDS(list(serie_bq = serie_bq, bq_glosa = bq_glosa, principal = princ, chequeo_2018 = ch_i, chequeo_did = ch_ii,
             chequeo_sin_lic = ch_iii, contaminacion = cont, contaminado = contaminado, resumen = resumen),
        "data/processed/placebo_bioquimica_decreto17.rds")
cat("\n[guardado] data/processed/placebo_bioquimica_decreto17.rds\n")
cat("[guardado] output/figuras/placebo_bioquimica_decreto17.png\n")
