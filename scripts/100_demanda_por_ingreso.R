# ==============================================================================
# 100_demanda_por_ingreso.R
# "De plan B a plan A" por ingreso familiar (Archivo B del DEMRE, 2008-2019): ¿el alza
# de la demanda por QF depende de la gratuidad (2016)? Punto 1 de Bordón (las
# postulaciones del 60% más pobre); mapa de rivales, prueba 6.
#
# Criterio fijado y subido antes de correr: docs/criterio_demanda_por_ingreso.md
# (commit aff6eb5).
#
# Grupos dentro de cada año: un tramo de ingreso es "bajo" si la proporción acumulada de
# inscritos hasta la mitad del tramo es como mucho 0,60. "Plan A" como en el script 84
# (conjunto balanceado, primeras 8 posiciones). SDID de 1bi (tratamiento 2015, pool de
# 18, placebo in-space) por grupo. QF se distingue en un grupo si queda 1 o 2 de 18 por
# |ATT| con ajuste previo fuera del tercio peor.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(synthdid); library(ggplot2)})

carreras <- c("QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
              "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL","MEDICINA VETERINARIA",
              "ARQUITECTURA","ENFERMERIA","KINESIOLOGIA","NUTRICION Y DIETETICA","TECNOLOGIA MEDICA",
              "OBSTETRICIA Y PUERICULTURA","PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- carreras[1]; anios <- 2008:2019; N_POS <- 8; T_TRAT <- 2015

# --- Clasificación y conjunto balanceado (script 84, sin cambios) -----------------------
panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
norm <- function(x){x <- toupper(iconv(x, to = "ASCII//TRANSLIT")); gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x)))}
panel$cn <- norm(panel$carrera)
reglas <- list(
  c("MEDICINA VETERINARIA","MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA","QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL","INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL","INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION","INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA","TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL","TERAPIA OCUPACIONAL"), c("NUTRICION","NUTRICION Y DIETETICA"),
  c("OBSTETRICIA","OBSTETRICIA Y PUERICULTURA"), c("CONTADOR","CONTADOR AUDITOR"),
  c("MEDICINA","MEDICINA"), c("ODONTOLOGIA","ODONTOLOGIA"), c("DERECHO","DERECHO"),
  c("FONOAUDIOLOGIA","FONOAUDIOLOGIA"), c("ARQUITECTURA","ARQUITECTURA"),
  c("ENFERMERIA","ENFERMERIA"), c("KINESIOLOGIA","KINESIOLOGIA"), c("PSICOLOGIA","PSICOLOGIA"))
panel$grupo <- vapply(panel$cn, function(cn){ for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_}, character(1))
bal <- panel |> filter(grupo %in% carreras) |> distinct(grupo, universidad, anio) |>
  group_by(grupo, universidad) |> filter(n_distinct(anio) == 13) |> ungroup() |> distinct(grupo, universidad)
mapa <- panel |> semi_join(bal, by = c("grupo", "universidad")) |> select(anio, cod, grupo)

# --- Lectura por año: Archivo D (listas) y Archivo B (ingreso, dependencia) ---------------------
leer <- function(y) {
  csv <- sprintf("data/raw/demre/%d/ArchivoD_%d.csv", y, y)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cc <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cc <- cc[num(cc) <= N_POS]; stopifnot(length(cc) == N_POS)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% c("ID_aux", cc), "character", "NULL"), check.names = FALSE)
  d$id <- seq_len(nrow(d))   # la persona es la fila, como en el script 84 (hay unos pocos ID_aux repetidos)
  long <- bind_rows(lapply(cc, function(x) data.frame(id = d$id, ID_aux = d$ID_aux, pos = num(x), cod = suppressWarnings(as.integer(d[[x]]))))) |>
    filter(!is.na(cod), cod != 0) |> mutate(anio = y) |> inner_join(mapa, by = c("anio", "cod"))
  csvb <- sprintf("data/raw/demre/%d/ArchivoB_%d.csv", y, y)
  hb <- names(read.csv2(csvb, nrows = 1, check.names = FALSE))
  b <- read.csv2(csvb, colClasses = ifelse(hb %in% c("ID_aux", "INGRESO_BRUTO_FAM", "GRUPO_DEPENDENCIA"), "character", "NULL"), check.names = FALSE) |>
    distinct(ID_aux, .keep_all = TRUE) |>
    mutate(ing = suppressWarnings(as.integer(INGRESO_BRUTO_FAM)), dep = suppressWarnings(as.integer(GRUPO_DEPENDENCIA)))
  # Tramos "bajos": proporción acumulada hasta la mitad del tramo <= 0,60 (y "alto 30%": > 0,70)
  tr <- b |> filter(!is.na(ing), ing >= 1, ing <= 12) |> count(ing) |> arrange(ing) |>
    mutate(s = n / sum(n), mid = cumsum(s) - s / 2, bajo = mid <= 0.60, alto30 = mid > 0.70)
  b <- b |> left_join(tr |> select(ing, bajo, alto30), by = "ing") |>
    mutate(g_ing = case_when(is.na(bajo) ~ NA_character_, bajo ~ "bajo", TRUE ~ "alto"),
           g_alto30 = ifelse(!is.na(alto30) & alto30, "alto30", NA_character_),
           g_dep = case_when(dep == 1 ~ "pagado", dep %in% 2:4 ~ "no pagado", TRUE ~ NA_character_))
  cat(sprintf("%d: postulantes con la carrera %d | grupo bajo = %.1f%% de inscritos con ingreso | alto30 = %.1f%% | D sin B %.2f%%\n",
              y, n_distinct(long$id), 100 * sum(tr$s[tr$bajo]), 100 * sum(tr$s[tr$alto30]), 100 * mean(!unique(long$ID_aux) %in% b$ID_aux)))
  list(long = long, b = b |> select(ID_aux, g_ing, g_alto30, g_dep) |> mutate(anio = y),
       tramos = tr |> mutate(anio = y))
}
datos <- lapply(anios, leer)
long <- bind_rows(lapply(datos, `[[`, "long")); per <- bind_rows(lapply(datos, `[[`, "b")); tramos <- bind_rows(lapply(datos, `[[`, "tramos"))
rm(datos); invisible(gc())

# --- "Plan A" por persona y carrera, con su grupo ------------------------------------------------
pc <- long |> group_by(anio, id, ID_aux, carrera = grupo) |> summarise(primera = any(pos == 1), .groups = "drop") |>
  left_join(per, by = c("anio", "ID_aux"))
plan <- function(var, nivel) pc |> filter(.data[[var]] == nivel) |> group_by(carrera, anio) |>
  summarise(valor = 100 * mean(primera), n = n(), .groups = "drop")
total <- pc |> group_by(carrera, anio) |> summarise(valor = 100 * mean(primera), n = n(), .groups = "drop")

# Guarda: el total reproduce la serie (b) del script 84 en 2008-2019
ref <- readRDS("data/processed/demre_bateria.rds")$medidas |> filter(medida == "b", anio %in% anios)
g <- total |> inner_join(ref |> select(carrera, anio, ref = valor), by = c("carrera", "anio"))
cat(sprintf("\nGuarda: %d celdas, diferencia máxima con el script 84 = %.2e\n", nrow(g), max(abs(g$valor - g$ref))))
stopifnot(nrow(g) == 18 * length(anios), max(abs(g$valor - g$ref)) < 1e-8)

# --- SDID de 1bi por grupo -----------------------------------------------------------------------
sdid_unidad <- function(dat, unidad) {
  df <- dat |> mutate(treat = as.integer(carrera == unidad & anio >= T_TRAT))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio", outcome = "valor", treatment = "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- Y[tr, ] - cf
  list(att = as.numeric(e), rmspe = sqrt(mean(gap[aa < T_TRAT]^2)))
}
inferencia <- function(dat, etiqueta) {
  stopifnot(n_distinct(dat$carrera) == 18, !anyNA(dat$valor), nrow(dat) == 18 * length(anios))
  e <- sdid_unidad(dat, qf); don <- setdiff(carreras, qf)
  pl <- t(vapply(don, function(d) { r <- sdid_unidad(dat |> filter(carrera != qf), d); c(r$att, r$rmspe) }, numeric(2)))
  att <- c(QF = e$att, pl[, 1]); rms <- c(QF = e$rmspe, pl[, 2])
  r_abs <- which(order(-abs(att)) == 1); r_fit <- which(order(rms) == 1); r_rat <- which(order(-abs(att) / rms) == 1)
  estado <- if (r_fit >= 13) "NO CONCLUYENTE (ajuste)" else if (r_abs <= 2) "SE DISTINGUE" else "NO SE DISTINGUE"
  cat(sprintf("%-38s ATT QF %+.2f pp | |ATT| %d de 18 | ajuste %d de 18 | cociente %d de 18 | %s\n", etiqueta, e$att, r_abs, r_fit, r_rat, estado))
  list(att = att, rms = rms, r_abs = r_abs, r_fit = r_fit, r_rat = r_rat, estado = estado, distingue = estado == "SE DISTINGUE")
}

cat("\n=== Primario: SDID de 'plan A' por grupo de ingreso (2008-2019, tratamiento 2015) ===\n")
R_tot <- inferencia(total |> select(carrera, anio, valor), "Todos (referencia, ventana 2008-2019)")
R_bajo <- inferencia(plan("g_ing", "bajo") |> select(carrera, anio, valor), "60% de menores ingresos")
R_alto <- inferencia(plan("g_ing", "alto") |> select(carrera, anio, valor), "40% de mayores ingresos")

# Calendario del grupo bajo (para la regla): primer año post con brecha
serie_qf <- bind_rows(plan("g_ing", "bajo") |> mutate(grupo = "60% de menores ingresos"),
                      plan("g_ing", "alto") |> mutate(grupo = "40% de mayores ingresos"),
                      plan("g_alto30", "alto30") |> mutate(grupo = "30% de mayores ingresos"),
                      total |> mutate(grupo = "Todos")) |> filter(carrera == qf)
salto <- serie_qf |> group_by(grupo) |>
  summarise(pre_2012_2014 = mean(valor[anio %in% 2012:2014]), a2015 = valor[anio == 2015], a2016 = valor[anio == 2016],
            post_2015_2019 = mean(valor[anio %in% 2015:2019]), salto_2015 = a2015 - pre_2012_2014,
            salto_2016 = a2016 - pre_2012_2014, n_2015 = n[anio == 2015], .groups = "drop")
cat("\nQF por grupo (pp):\n"); print(as.data.frame(salto |> mutate(across(where(is.double), ~ round(.x, 2)))), row.names = FALSE)

lectura <- if (R_alto$distingue) "NO DEPENDE DE LA GRATUIDAD: APOYA AL MANDATO" else if (R_bajo$distingue) {
  s <- salto |> filter(grupo == "60% de menores ingresos")
  if (s$salto_2015 > 0.5 * s$salto_2016) "SOLO EN EL GRUPO BAJO, DESDE 2015: MIXTO" else "SOLO EN EL GRUPO BAJO, DESDE 2016: APOYA AL RIVAL"
} else "NO CONCLUYENTE"
cat(sprintf("\nLECTURA: %s\n", lectura))

# --- Secundarios ---------------------------------------------------------------------------------
cat("\n=== Secundarios ===\n")
R_alto30 <- inferencia(plan("g_alto30", "alto30") |> select(carrera, anio, valor), "(2) 30% de mayores ingresos")
R_nopag <- inferencia(plan("g_dep", "no pagado") |> select(carrera, anio, valor), "(4) Colegio municipal o subvencionado")
R_pag <- inferencia(plan("g_dep", "pagado") |> select(carrera, anio, valor), "(4) Colegio particular pagado")
comp <- long |> filter(pos == 1, grupo == qf) |> distinct(anio, id, ID_aux) |> left_join(per, by = c("anio", "ID_aux")) |>
  group_by(anio) |> summarise(bajo = 100 * mean(g_ing == "bajo", na.rm = TRUE), pagado = 100 * mean(g_dep == "pagado", na.rm = TRUE),
                              n = n(), .groups = "drop")
cat("\n(3) Quienes ponen QF primera: % del grupo bajo y % de colegio pagado, por año\n"); print(as.data.frame(comp |> mutate(across(c(bajo, pagado), ~ round(.x, 1)))), row.names = FALSE)

# --- Figura -------------------------------------------------------------------------------------
fig <- serie_qf |> filter(grupo != "30% de mayores ingresos")
gp <- ggplot(fig, aes(anio, valor, color = grupo)) +
  annotate("rect", xmin = 2014.5, xmax = 2015.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_vline(xintercept = 2015.5, linetype = "dotted", color = "grey50") +
  annotate("text", x = 2015.6, y = Inf, label = "gratuidad", hjust = 0, vjust = 1.5, size = 3.2, color = "grey40") +
  geom_line(linewidth = 0.9) + geom_point(size = 1.8) +
  scale_color_manual(values = c("60% de menores ingresos" = "#B22222", "40% de mayores ingresos" = "grey25", "Todos" = "grey65"), name = NULL) +
  scale_x_continuous(breaks = anios) +
  labs(x = "Admisión", y = "Entre quienes listan QF, % que la pone primera",
       title = "\"De plan B a plan A\" en QF, por ingreso familiar",
       subtitle = "Sombreado: admisión 2015, la primera después de la ley; la gratuidad parte en la admisión 2016") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank(), plot.title.position = "plot")
ggsave("output/figuras/plan_a_por_ingreso.png", gp, width = 8.5, height = 4.8, dpi = 150)
cat("\n[figura] output/figuras/plan_a_por_ingreso.png\n")

saveRDS(list(tramos = tramos, serie_qf = serie_qf, salto = salto, composicion = comp, lectura = lectura,
             res = list(total = R_tot, bajo = R_bajo, alto = R_alto, alto30 = R_alto30, no_pagado = R_nopag, pagado = R_pag)),
        "data/processed/demanda_por_ingreso.rds")
cat("[guardado] data/processed/demanda_por_ingreso.rds\n")
