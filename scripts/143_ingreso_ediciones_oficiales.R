# ==============================================================================
# 143_ingreso_ediciones_oficiales.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_ingreso_primer_anio_ediciones_oficiales.md
# (2026-11-04, e129583), con la precisión de implementación anotada en el mismo criterio antes de correr.
#
# El ingreso al primer año (y al cuarto) con las bases oficiales "Estadísticas por Carrera" de mifuturo, ediciones
# 2012-2013 a 2016-2017, que entregó el SIES el 2026-11-04 por el amparo C13336-26
# (data/raw/mifuturo_estadisticas_2013_2017/, descomprimidas de data/raw/AJ025T0003577.zip), más las ediciones
# posteriores ya en el repo (data/raw/mifuturo_estadisticas_carrera/). Universidades, carrera genérica.
# Variable: log de la razón contra la mediana de las demás carreras de la comparación en la misma edición (1t).
#   Parte A: SDID con las ventanas 2009-2011, 2010-2012 y 2011-2013 como previas y 2014-2016, 2016-2018 y 2017-2019
#            como posteriores (las que incluyen 2014 quedan fuera), en el pool y en el universo, con la regla del Cuadro 1.
#   Parte B: el cambio de QF entre 2009-2011 y 2011-2013 (si ya venía subiendo).
#   Parte C: la cadena con el eslabón nuevo (núcleo del 134 y universo del 135); la búsqueda de ventanas con el ingreso
#            (138); el menú afinado del apéndice (130) con las partes A y D como dos medidas más del ingreso.
#   Parte D: lo mismo con el ingreso promedio al cuarto año oficial, en lugar de la reconstrucción de 1cr.
#   Sensibilidades sin lectura y guardas: ver el criterio.
# Las ediciones se indexan por el primer año de su ventana de ingresos (2009 = 2009-2011).
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(synthdid); library(ggplot2)})
t0 <- Sys.time()
norm <- function(x) str_squish(gsub("[^A-Z0-9 ]", " ", toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))))
coma <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")
corto <- function(x) substr(x, 1, 26)

U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50)
a_U <- function(x) ifelse(norm(x) %in% norm(U), U[match(norm(x), norm(U))], NA_character_)
qf <- "QUIMICA Y FARMACIA"; qf_g <- "Química y Farmacia"
pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
pool_g <- U[match(pool, norm(U))]; stopifnot(!anyNA(pool_g), pool_g[1] == qf_g)
p17_g <- setdiff(pool_g, "Derecho")
PRE <- 2009:2011; POST <- c(2014, 2016, 2017); PRINC <- c(PRE, POST); MIXTAS <- 2012:2013

# ==============================================================================================================
# 0. Archivos
# ==============================================================================================================
ZIP <- "data/raw/AJ025T0003577.zip"
stopifnot(digest::digest(file = ZIP, algo = "sha256") == "11087048df8886bd75e8dbef1a47904586b0e8d2c54630ee061ba4d8a09e4aa9")
DN <- "data/raw/mifuturo_estadisticas_2013_2017"; DP <- "data/raw/mifuturo_estadisticas_carrera"
ED <- tribble(~ed, ~dir, ~archivo, ~ini, ~uso,
  "2012-2013", DN, "2013_buscador_estadisticas_por_carrera_2013_mifuturo.cl.xls", 2009, "previa",
  "2013-2014", DN, "2014_buscador_estadisticas_por_carrera_2014.xls", 2010, "previa",
  "2014-2015", DN, "2015_Buscador_estadisticas por carrera 2015_mifuturo.cl.xlsx", 2011, "previa",
  "2015-2016", DN, "2016_Buscador_estadisticas_por_carrera_2016_mifuturo.cl.xlsx", 2012, "incluye 2014",
  "2016-2017", DN, "2017_Estadisticas por carrera_2017.xlsx", 2013, "incluye 2014",
  "2017-2018", DP, "estadisticas_carrera_2017_2018.xlsx", 2014, "posterior",
  "2019-2020", DP, "estadisticas_carrera_2019_2020.xlsx", 2016, "posterior",
  "2020-2021", DP, "estadisticas_carrera_2020_2021.xlsx", 2017, "posterior",
  "2021-2022", DP, "estadisticas_carrera_2021_2022.xlsx", 2018, "pandemia",
  "2022-2023", DP, "estadisticas_carrera_2022_2023.xlsx", 2019, "pandemia",
  "2023-2024", DP, "estadisticas_carrera_2023_2024.xlsx", 2020, "pandemia",
  "2025-2026", DP, "estadisticas_carrera_2025_2026.xlsx", 2022, "pandemia")
stopifnot(all(file.exists(file.path(ED$dir, ED$archivo))))

# Lectura: fila de grupos (h) y de subtítulos (h + 1); columnas de carrera, tipo e ingreso promedio al 1er, 4° y 5° año.
leer <- function(path) {
  x <- suppressMessages(read_excel(path, sheet = 1, col_names = FALSE, col_types = "text"))
  nn <- apply(x, 1, function(r) sum(!is.na(r) & r != "")); h <- which(nn >= 5)[1]
  g <- as.character(unlist(x[h, ])); for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]; g <- str_replace_na(g, "")
  s <- str_squish(str_replace_na(as.character(unlist(x[h + 1, ])), ""))
  jc <- which(str_detect(s, "^Carrera [Gg]en"))[1]; if (is.na(jc)) jc <- which(s == "Carrera")[1]
  jt <- which(str_detect(s, "^Tipo de [Ii]nstituci"))[1]; ig <- str_detect(g, "^Ingreso [Pp]romedio")
  j1 <- which(ig & str_detect(s, "^1er"))[1]; j4 <- which(ig & str_detect(s, "^4"))[1]; j5 <- which(ig & str_detect(s, "^5"))[1]
  stopifnot(!is.na(jc), !is.na(jt), !is.na(j1), !is.na(j4))
  d <- x[(h + 2):nrow(x), ]
  num <- function(j) if (is.na(j)) NA_real_ else suppressWarnings(as.numeric(d[[j]]))
  out <- tibble(nombre = str_squish(as.character(d[[jc]])), tipo = as.character(d[[jt]]), ing1 = num(j1), ing4 = num(j4), ing5 = num(j5)) |>
    filter(!is.na(nombre), str_detect(str_replace_na(tipo, ""), "^Universidad")) |> mutate(carrera = a_U(nombre)) |> filter(!is.na(carrera))
  dup <- out |> group_by(carrera) |> filter(n() > 1)
  if (nrow(dup)) { print(as.data.frame(dup |> select(carrera, nombre))); stop("carrera repetida en ", path) }
  list(d = out, g = g, s = s)
}
L <- lapply(seq_len(nrow(ED)), function(k) leer(file.path(ED$dir[k], ED$archivo[k]))); names(L) <- ED$ed
Y <- bind_rows(lapply(seq_len(nrow(ED)), function(k) L[[k]]$d |> mutate(ed = ED$ed[k], ini = ED$ini[k]))) |>
  mutate(ing1 = ifelse(ing1 > 0, ing1, NA), ing4 = ifelse(ing4 > 0, ing4, NA))
cat("Carreras del universo con ingreso al primer año (universidades), por edición:\n")
print(as.data.frame(Y |> group_by(ed) |> summarise(primer = sum(!is.na(ing1)), cuarto = sum(!is.na(ing4)), .groups = "drop")), row.names = FALSE)

# ==============================================================================================================
# 1. Guardas
# ==============================================================================================================
# Ventanas: hoja de definiciones de la 2012-2013 y año de los titulados en los encabezados.
defs <- suppressMessages(read_excel(file.path(DN, ED$archivo[1]), sheet = 2, col_names = FALSE, col_types = "text"))
dtxt <- apply(defs, 1, function(r) paste(r[!is.na(r)], collapse = " | "))
stopifnot(any(str_detect(dtxt, "primer_ano.*cohortes de titulados 2008, 2009 y 2010")),
          any(str_detect(dtxt, "cuarto_ano.*cohortes de titulados 2005, 2006 y 2007")),
          any(str_detect(dtxt, "titulados total 2011")))
tit <- sapply(ED$ed[2:5], function(e) as.integer(str_match(L[[e]]$g[str_detect(L[[e]]$g, "^Titulados")][1], "Titulados (20[0-9]{2})")[, 2]))
stopifnot(identical(unname(tit), as.integer(ED$ini[2:5] + 2)))
cat("Guarda de ventanas: definiciones de la 2012-2013 (titulados 2008-2010 al primer año, 2005-2007 al cuarto; titulados 2011)",
    "y titulados de los encabezados", paste(tit, collapse = ", "), "\n")

# Cobertura del panel principal.
panel_de <- function(var, unidades, periodos)
  Y |> filter(carrera %in% unidades, ini %in% periodos, !is.na(.data[[var]])) |> count(carrera) |> filter(n == length(periodos)) |> pull(carrera)
P1 <- panel_de("ing1", pool_g, PRINC); U1 <- panel_de("ing1", U, PRINC)
cat("Panel del primer año: pool", length(P1), "de 18 | universo", length(U1), "de 50. Fuera del universo:", paste(setdiff(U, U1), collapse = "; "), "\n")
stopifnot(qf_g %in% P1, qf_g %in% U1, all(p17_g %in% P1))

# Reproducción de 1t (cambio con el punto reconstruido) y de 1cs, y de los otros tres eslabones (134 y 135).
s124 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds"); prev <- s124$previo
post <- Y |> filter(ini %in% POST, !is.na(ing1)) |> select(carrera, ing1, ed)
cambio_1t <- function(antes, unidades, estad = median) {
  o <- bind_rows(antes |> transmute(carrera, ing1, ed = "antes", b = "pre"), post |> mutate(b = "post")) |> filter(carrera %in% unidades)
  ok <- o |> count(carrera) |> filter(n == n_distinct(o$ed)) |> pull(carrera)
  o |> filter(carrera %in% ok) |> group_by(ed) |> mutate(r = sapply(seq_along(ing1), function(i) ing1[i] / estad(ing1[-i]))) |> ungroup() |>
    group_by(carrera, b) |> summarise(m = mean(r), .groups = "drop") |> pivot_wider(names_from = b, values_from = m) |> mutate(cambio = log(post / pre))
}
g1t <- cambio_1t(prev, p17_g)
stopifnot(nrow(g1t) == 17, round(g1t$cambio[g1t$carrera == qf_g], 3) == 0.174, sum(g1t$cambio >= g1t$cambio[g1t$carrera == qf_g]) == 1)
N134 <- readRDS("data/processed/cadena_fecha_unica_nucleo.rds")$E
R135 <- readRDS("data/processed/cadena_fecha_unica_robustez.rds")$universo
gcs <- cambio_1t(prev, prev$carrera)
stopifnot(nrow(gcs) == 34, abs(gcs$cambio[gcs$carrera == qf_g] - R135$ingreso$ef[[qf_g]]) < 1e-6,
          sum(gcs$cambio >= gcs$cambio[gcs$carrera == qf_g]) == R135$ingreso$lugar, R135$ingreso$lugar == 3)
stopifnot(all(as.vector(sapply(N134[c("demanda", "programas", "matricula")], function(e) c(e$lugar, e$fit))) == c(1, 8, 2, 4, 1, 11)),
          all(as.vector(sapply(R135[c("demanda", "programas", "matricula")], function(e) c(e$lugar, e$fit))) == c(2, 27, 4, 4, 4, 20)))
cat("Guarda de reproducción: 1t (+0,174, 1 de 17), el ingreso del universo del 135 (3 de 34), y los eslabones del 134 (1, 2 y 1 de 18) y del 135 (2, 4 y 4 de 50)\n")

# La reconstrucción contra la base oficial (sin imprimir valores).
of1516 <- Y |> filter(ed == "2015-2016") |> select(carrera, of = ing1)
cmp <- prev |> inner_join(of1516, by = "carrera")
cat(sprintf("Guarda de la reconstrucción, edición 2015-2016: %d de 34 carreras con par oficial; diferencia máxima %.2f pesos al primer año\n",
            nrow(cmp), max(abs(cmp$ing1 - cmp$of))))
stopifnot(nrow(cmp) == 34, max(abs(cmp$ing1 - cmp$of)) < 1)

# Edición 2016-2017 contra sus fichas del Internet Archive (identificadas por su trayectoria contra la 2017-2018, como en 124).
leer_txt <- function(f) paste(readLines(f, warn = FALSE, encoding = "latin1"), collapse = "\n")
x18 <- suppressMessages(read_excel(file.path(DP, "estadisticas_carrera_2017_2018.xlsx"), sheet = 1, col_names = FALSE, col_types = "text"))
nn <- apply(x18, 1, function(r) sum(!is.na(r) & r != "")); h <- which(nn >= 5)[1]
g18 <- as.character(unlist(x18[h, ])); for (j in 2:length(g18)) if (is.na(g18[j])) g18[j] <- g18[j - 1]; g18 <- str_replace_na(g18, "")
s18 <- str_squish(str_replace_na(as.character(unlist(x18[h + 1, ])), "")); d18 <- x18[(h + 2):nrow(x18), ]
ev <- which(str_detect(g18, "Evoluci.n de ingresos")); stopifnot(length(ev) == 10)
cg <- which(str_detect(s18, "Carrera gen"))[1]; ti <- which(str_detect(s18, "Tipo de institu"))[1]
trayect <- bind_rows(lapply(seq_len(nrow(d18)), function(i) {
  v <- suppressWarnings(as.numeric(unlist(d18[i, ev])))
  if (all(!is.na(v)) && all(v > 0)) tibble(carrera = str_squish(str_remove_all(as.character(d18[[cg]][i]), "[*]")), tipo = as.character(d18[[ti]][i]), v = list(v))
}))
nums <- function(t, fn) { m <- str_match(t, paste0(fn, "[(]([0-9., ]+)[)]"))[, 2]; if (is.na(m)) NULL else as.numeric(str_split(m, ",[ ]*")[[1]]) }
fichas <- bind_rows(lapply(list.files("data/raw/mifuturo_fichas_wayback", "^ficha_.*[.]html$", full.names = TRUE), function(f) {
  t <- leer_txt(f); g1 <- nums(t, "grafica1"); g4 <- nums(t, "grafica4"); cm <- str_match_all(t, "cohortes de titulados (20[0-9][0-9])")[[1]]
  tibble(coh_max = if (nrow(cm)) max(as.integer(cm[, 2])) else NA_integer_, ing1 = if (length(g1) >= 5) g1[5] else NA_real_, g4 = list(g4))
})) |> filter(coh_max == 2012)
ident <- bind_rows(lapply(fichas$g4, function(g4) {
  if (length(g4) != 10 || anyNA(g4) || any(g4 <= 0)) return(tibble(carrera = NA, tipo = NA, ok = FALSE))
  cvs <- sapply(trayect$v, function(v) { r <- v / g4; sd(r) / mean(r) }); o <- order(cvs)
  tibble(carrera = trayect$carrera[o[1]], tipo = trayect$tipo[o[1]], ok = cvs[o[1]] < 1e-4 & cvs[o[2]] > 1e-3)
}))
f1617 <- bind_cols(fichas |> select(ing1), ident) |> filter(ok, str_detect(tipo, "Universidad"), !is.na(ing1)) |>
  mutate(carrera = a_U(carrera)) |> filter(!is.na(carrera)) |> distinct(carrera, .keep_all = TRUE)
c1617 <- f1617 |> inner_join(Y |> filter(ed == "2016-2017") |> select(carrera, of = ing1), by = "carrera")
cat(sprintf("Guarda de la reconstrucción, edición 2016-2017: %d carreras con ficha y par oficial (%d del pool); diferencia máxima %.2f pesos\n",
            nrow(c1617), sum(c1617$carrera %in% pool_g), max(abs(c1617$ing1 - c1617$of))))
stopifnot(nrow(c1617) > 0, max(abs(c1617$ing1 - c1617$of)) < 1)

# El cuarto año de las ediciones posteriores reproduce la razón oficial de QF de la validación de 1cr.
s123 <- readRDS("data/processed/ingreso_4to_anio_ediciones_previas.rds")
r4 <- sapply(c(`2017-2018` = 2014, `2019-2020` = 2016, `2020-2021` = 2017), function(a) {
  d <- Y |> filter(ini == a, carrera %in% pool_g, !is.na(ing4)); d$ing4[d$carrera == qf_g] / median(d$ing4[d$carrera != qf_g]) })
cat("Guarda del cuarto año: razón oficial de QF", paste(sprintf("%.3f", r4), collapse = ", "), "frente a", paste(sprintf("%.3f", s123$validacion$qf_oficial), collapse = ", "), "(1cr)\n")
stopifnot(max(abs(r4 - s123$validacion$qf_oficial)) < 1e-6)

# ==============================================================================================================
# 2. El SDID por ediciones
# ==============================================================================================================
variable <- function(var, unidades, periodos, estad = median, balance = TRUE) {
  d <- Y |> transmute(carrera, anio = ini, y = .data[[var]]) |> filter(carrera %in% unidades, anio %in% periodos, !is.na(y))
  if (balance) { ok <- d |> count(carrera) |> filter(n == length(periodos)) |> pull(carrera); d <- d |> filter(carrera %in% ok) }
  d |> group_by(anio) |> mutate(valor = log(y / sapply(seq_along(y), function(k) estad(y[-k])))) |> ungroup() |> select(carrera, anio, valor)
}
est <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Ym <- S$Y; ct <- 1:S$N0; tr <- nrow(Ym)
  sc <- as.numeric(w$omega %*% Ym[ct, , drop = FALSE]); off <- sum(w$lambda * (Ym[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Ym)); gap <- setNames(Ym[tr, ] - (sc + off), aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), pre = sqrt(mean(gap[aa < inicio]^2)), gap = gap, off = off,
       omega = setNames(as.numeric(w$omega), rownames(Ym)[ct]), lambda = setNames(as.numeric(w$lambda), colnames(Ym)[1:S$T0]))
}
correr <- function(var, unidades, foco, periodos = PRINC, inicio = 2014, top_fun, estad = median, extra = MIXTAS) {
  v <- variable(var, unidades, periodos, estad); un <- sort(unique(v$carrera)); stopifnot(foco %in% un)
  r <- lapply(setNames(un, un), function(u) est(v, u, setdiff(un, unique(c(u, foco))), inicio))
  ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); n <- length(un)
  T <- data.frame(carrera = un, ef = unname(ef), r = sapply(ef, function(x) sum(ef >= x)), fit = sapply(pre, function(x) sum(pre <= x)),
                  n = n, z = unname(ef) / sd(ef[un != foco]), row.names = NULL)
  # Brechas de todas las ediciones (las que incluyen 2014, descriptivas, con los mismos pesos)
  ve <- variable(var, un, sort(unique(c(periodos, extra))), estad, balance = FALSE) |> pivot_wider(names_from = anio, values_from = valor)
  M <- as.matrix(ve[, -1]); rownames(M) <- ve$carrera; M <- M[, order(as.integer(colnames(M))), drop = FALSE]
  gaps <- t(sapply(un, function(u) { w <- r[[u]]$omega; M[u, ] - (colSums(w * M[names(w), , drop = FALSE]) + r[[u]]$off) }))
  stopifnot(max(abs(gaps[, as.character(periodos)] - t(sapply(r, function(x) x$gap[as.character(periodos)])))) < 1e-10)
  l <- T$r[T$carrera == foco]; a <- T$fit[T$carrera == foco]; top <- top_fun(n); tope <- floor(2 * n / 3)
  list(T = T, r = r, v = v, gaps = gaps, n = n, lugar = l, ajuste = a, top = top, tope = tope, pasa = l <= top && a <= tope,
       efecto = ef[[foco]], fuera = setdiff(unidades, un))
}
informa <- function(A, titulo) {
  cat(sprintf("\n=== %s: %d carreras ===\nQF: efecto %+.3f, lugar %d de %d (tope %d), ajuste %d (tope %d) -> %s\n", titulo, A$n, A$efecto, A$lugar, A$n, A$top,
              A$ajuste, A$tope, ifelse(A$pasa, "SE CUMPLE", ifelse(A$ajuste > A$tope, "NO SE CUMPLE (ajuste en el tercio peor)", "NO SE CUMPLE"))))
  g <- A$gaps[qf_g, ]; cat("Brechas de QF por ventana:", paste(sprintf("%d-%d %+.3f", as.integer(names(g)), as.integer(names(g)) + 2, g), collapse = "  "), "\n")
  o <- A$T |> arrange(r) |> head(6)
  cat("Primeras:", paste(sprintf("%s %+.3f (ajuste %d)", corto(o$carrera), o$ef, o$fit), collapse = "; "), "\n")
  w <- sort(A$r[[qf_g]]$omega, decreasing = TRUE); w <- w[w >= 0.05]
  cat("Donantes de QF con al menos 5%:", paste(sprintf("%s %.2f", corto(names(w)), w), collapse = "; "),
      "| pesos de tiempo:", paste(sprintf("%s %.2f", names(A$r[[qf_g]]$lambda), A$r[[qf_g]]$lambda), collapse = "; "), "\n")
  if (length(A$fuera)) cat("Fuera del panel:", paste(A$fuera, collapse = "; "), "\n")
  rz <- A$v |> filter(carrera == qf_g) |> arrange(anio)
  cat("Razón de QF contra la mediana de las demás:", paste(sprintf("%d-%d %.3f", rz$anio, rz$anio + 2, exp(rz$valor)), collapse = "  "), "\n")
}
top_pool <- function(n) 2; top_univ <- function(n) floor(0.10 * n)
A_pool <- correr("ing1", pool_g, qf_g, top_fun = top_pool); informa(A_pool, "PARTE A, POOL")
A_univ <- correr("ing1", U, qf_g, top_fun = top_univ); informa(A_univ, "PARTE A, UNIVERSO")

# ==============================================================================================================
# 3. Parte B: si QF ya venía subiendo
# ==============================================================================================================
parte_B <- function(A, etiqueta, regla = TRUE) {
  d <- A$v |> filter(anio %in% c(2009, 2011)) |> pivot_wider(names_from = anio, values_from = valor) |> mutate(cambio = `2011` - `2009`)
  c0 <- d$cambio[d$carrera == qf_g]; l <- sum(d$cambio >= c0); n <- nrow(d); tercio <- ceiling(n / 3)
  cat(sprintf("\n=== PARTE B, %s: cambio de QF entre 2009-2011 y 2011-2013 = %+.3f, lugar %d de %d (tercio de mayor alza: %d o mejor)%s\n", etiqueta, c0, l, n, tercio,
              if (regla) ifelse(l <= tercio, " -> QF YA VENÍA SUBIENDO: la rival sigue en pie", " -> QF no estaba entre las que más subían") else ""))
  data.frame(version = etiqueta, cambio_QF = round(c0, 3), lugar = l, n = n, tercio = tercio, ya_venia = l <= tercio)
}
B <- rbind(parte_B(A_pool, "primer año, pool"), parte_B(A_univ, "primer año, universo", FALSE))

# ==============================================================================================================
# 4. Parte D: el cuarto año con la base oficial
# ==============================================================================================================
D_pool <- correr("ing4", pool_g, qf_g, top_fun = top_pool); informa(D_pool, "PARTE D, CUARTO AÑO OFICIAL, POOL")
D_univ <- correr("ing4", U, qf_g, top_fun = top_univ); informa(D_univ, "PARTE D, CUARTO AÑO OFICIAL, UNIVERSO")
B <- rbind(B, parte_B(D_pool, "cuarto año, pool"), parte_B(D_univ, "cuarto año, universo", FALSE))
cat(sprintf("1cr con la reconstrucción, para comparar: pool %+.3f, %d de 18 (ajuste %d); universo %+.3f, %d de 45 (ajuste %d)\n",
            s123$A_pool$res$att_QF, s123$A_pool$res$lugar, s123$A_pool$res$ajuste, s123$A_univ$res$att_QF, s123$A_univ$res$lugar, s123$A_univ$res$ajuste))

# ==============================================================================================================
# 5. Sensibilidades, sin lectura
# ==============================================================================================================
fila <- function(A, version) data.frame(version = version, n = A$n, efecto = round(A$efecto, 3), lugar = A$lugar, ajuste = A$ajuste, cumple = A$pasa)
sens <- function(var, pand) {
  bind_rows(
    fila(correr(var, pool_g, qf_g, c(PRE, MIXTAS, POST), 2014, top_pool), "con 2014 como previas | pool"),
    fila(correr(var, U, qf_g, c(PRE, MIXTAS, POST), 2014, top_univ), "con 2014 como previas | universo"),
    fila(correr(var, pool_g, qf_g, c(PRE, MIXTAS, POST), 2012, top_pool), "con 2014 como posteriores | pool"),
    fila(correr(var, U, qf_g, c(PRE, MIXTAS, POST), 2012, top_univ), "con 2014 como posteriores | universo"),
    fila(correr(var, pool_g, qf_g, top_fun = top_pool, estad = mean), "promedio de las demás | pool"),
    fila(correr(var, U, qf_g, top_fun = top_univ, estad = mean), "promedio de las demás | universo"),
    fila(correr(var, pool_g, qf_g, c(PRINC, pand), 2014, top_pool), "con pandemia | pool"),
    fila(correr(var, U, qf_g, c(PRINC, pand), 2014, top_univ), "con pandemia | universo"),
    fila(correr(var, setdiff(pool_g, "Obstetricia y Puericultura"), qf_g, top_fun = top_pool), "sin Obstetricia | pool"),
    fila(correr(var, p17_g, qf_g, top_fun = top_pool), "sin Derecho (la comparación de 1t) | pool"))
}
S1 <- sens("ing1", c(2018, 2019, 2020, 2022)) |> mutate(medida = "primer año")
S4 <- sens("ing4", c(2018, 2019, 2020)) |> mutate(medida = "cuarto año")
cat("\n=== SENSIBILIDADES (sin lectura) ===\n"); print(bind_rows(S1, S4) |> select(medida, everything()), row.names = FALSE)

# Las carreras fuera del panel con alguna ventana previa y dato posterior: el cambio de 1t desde su última ventana previa,
# con la razón contra la mediana de las carreras del panel; descriptivo. Para comparar, la misma medida en las del panel.
fuera <- Y |> filter(!carrera %in% A_univ$T$carrera, !is.na(ing1))
cand <- fuera |> group_by(carrera) |> summarise(ult_pre = suppressWarnings(max(ini[ini %in% PRE])), n_post = sum(ini %in% POST), .groups = "drop") |>
  filter(is.finite(ult_pre), n_post > 0)
med_panel <- Y |> filter(carrera %in% A_univ$T$carrera, ini %in% c(PRE, POST)) |> select(carrera, ini, ing1)
razon_vs_panel <- function(cc, a) {
  y <- Y$ing1[Y$carrera == cc & Y$ini == a]; ref <- med_panel |> filter(ini == a, carrera != cc) |> pull(ing1); y / median(ref) }
camb <- function(cc, a0) log(mean(sapply(intersect(POST, Y$ini[Y$carrera == cc & !is.na(Y$ing1)]), function(a) razon_vs_panel(cc, a))) / razon_vs_panel(cc, a0))
ref_panel <- sapply(A_univ$T$carrera, function(cc) camb(cc, 2011))
desc_fuera <- bind_rows(lapply(seq_len(nrow(cand)), function(i) {
  ch <- camb(cand$carrera[i], cand$ult_pre[i])
  data.frame(carrera = cand$carrera[i], ultima_previa = paste0(cand$ult_pre[i], "-", cand$ult_pre[i] + 2), ediciones_post = cand$n_post[i],
             cambio = round(ch, 3), lugar_entre_panel = sum(ref_panel >= ch) + 1, n_panel = length(ref_panel) + 1)
}))
cat("\nFuera del panel, con alguna ventana previa (cambio de 1t desde su última ventana previa; QF con 2011-2013:",
    sprintf("%+.3f, lugar %d de %d):\n", ref_panel[[qf_g]], sum(ref_panel >= ref_panel[[qf_g]]), length(ref_panel)))
print(desc_fuera, row.names = FALSE)

# ==============================================================================================================
# 6. Parte C: la cadena con el eslabón nuevo
# ==============================================================================================================
lugar_v <- function(x, u) sum(x >= x[[u]], na.rm = TRUE)
ing_p <- setNames(A_pool$T$ef, norm(A_pool$T$carrera)); fit_p <- setNames(A_pool$T$fit, norm(A_pool$T$carrera))
Lp <- list(ingreso = list(ef = ing_p, lugar = lugar_v(ing_p, qf), n = A_pool$n, fit = A_pool$ajuste, pasa = A_pool$pasa))
for (k in c("demanda", "programas", "matricula")) Lp[[k]] <- N134[[k]][c("ef", "lugar", "n", "fit", "pasa")]
cadena_tab <- function(Lx) data.frame(eslabon = names(Lx), lugar = sapply(Lx, function(e) paste0(e$lugar, "/", e$n)),
                                      p = round(sapply(Lx, function(e) e$lugar / e$n), 3), ajuste = sapply(Lx, `[[`, "fit"), cumple = sapply(Lx, `[[`, "pasa"), row.names = NULL)
cad_p <- cadena_tab(Lp)
cat("\n=== PARTE C: LA CADENA DEL POOL CON EL INGRESO NUEVO ===\n"); print(cad_p, row.names = FALSE)
cat(sprintf("p de la cadena = %s. LA CADENA %s\n", coma(max(cad_p$p)), ifelse(all(cad_p$cumple), "SE CUMPLE", "NO SE CUMPLE")))
otras_p <- setdiff(pool, qf)[sapply(setdiff(pool, qf), function(cc) all(sapply(Lp, function(e) cc %in% names(e$ef) && lugar_v(e$ef, cc) <= 2)))]
cat("Carreras de control primeras o segundas en los cuatro eslabones:", ifelse(length(otras_p), paste(otras_p, collapse = ", "), "ninguna"), "\n")

ing_u <- setNames(A_univ$T$ef, A_univ$T$carrera)
Lu <- list(ingreso = list(ef = ing_u, lugar = lugar_v(ing_u, qf_g), n = A_univ$n, fit = A_univ$ajuste, pasa = A_univ$pasa, top = A_univ$top))
for (k in c("demanda", "programas", "matricula")) Lu[[k]] <- c(R135[[k]][c("ef", "lugar", "n", "fit", "pasa")], list(top = 5))
cad_u <- cadena_tab(Lu)
cat("\n=== PARTE C: LA CADENA DEL UNIVERSO CON EL INGRESO NUEVO ===\n"); print(cad_u, row.names = FALSE)
cat(sprintf("p de la cadena = %s. LA CADENA %s\n", coma(max(cad_u$p)), ifelse(all(cad_u$cumple), "SE CUMPLE", "NO SE CUMPLE")))
otras_u <- setdiff(U, qf_g)[sapply(setdiff(U, qf_g), function(cc) all(sapply(Lu, function(e) cc %in% names(e$ef) && lugar_v(e$ef, cc) <= e$top)))]
cat("Carreras del universo dentro del tope en los cuatro eslabones:", ifelse(length(otras_u), paste(otras_u, collapse = ", "), "ninguna"), "\n")

# La búsqueda de ventanas con el ingreso (138): el ingreso elige entre las ventanas de al menos dos ediciones posteriores seguidas.
BV <- readRDS("data/processed/busqueda_ventanas_fecha_unica.rds")
VI <- list(`2014-2016 y 2016-2018` = c(2014, 2016), `2016-2018 y 2017-2019` = c(2016, 2017), `las tres` = c(2014, 2016, 2017))
busqueda <- function(A, Q3, nombres, foco, top) {
  un <- A$T$carrera; n <- length(un); key <- nombres(un)
  rel <- sapply(VI, function(w) { e <- rowMeans(A$gaps[un, as.character(w), drop = FALSE]); sapply(un, function(u) sum(e >= e[[u]])) / n })
  rownames(rel) <- key; fit_ok <- setNames(A$T$fit <= floor(2 * n / 3), key)
  Q4 <- sapply(key, function(u) if (!fit_ok[[u]]) 1 else max(Q3[[u]], min(rel[u, ])))
  fq <- nombres(foco)
  list(Q4 = Q4, p4 = sum(Q4 <= Q4[[fq]] + 1e-12) / n, n = n, rel_qf = rel[fq, ] * n, fit_ok_qf = fit_ok[[fq]], top = top)
}
BP <- busqueda(A_pool, BV$pool$Q3, norm, qf_g, 2); BUq <- busqueda(A_univ, BV$universo$Q3, identity, qf_g, floor(0.10 * A_univ$n))
cmp_qf_p <- BV$pool$cumple_qf * sum(BP$rel_qf <= 2) * BP$fit_ok_qf
cat(sprintf("\n=== PARTE C: BÚSQUEDA DE VENTANAS CON EL INGRESO (3.000 especificaciones) ===\nPool: lugar de QF en el ingreso por ventana %s; p afinado con el ingreso = %d/%d = %s (antes, con 1t: %s). La cadena de QF se cumple en %d de 3.000\n",
            paste(sprintf("%s %d", names(VI), BP$rel_qf), collapse = "; "), round(BP$p4 * BP$n), BP$n, coma(BP$p4), coma(BV$pool$p4), cmp_qf_p))
cat(sprintf("Universo: lugar de QF por ventana %s; p afinado con el ingreso = %d/%d = %s (antes, con 1t entre 34: %s)\n",
            paste(sprintf("%s %d", names(VI), BUq$rel_qf), collapse = "; "), round(BUq$p4 * BUq$n), BUq$n, coma(BUq$p4), coma(BV$universo$p4)))
cerca <- sort(BP$Q4[names(BP$Q4) != qf])[1:3]
cat("Pool, las tres carreras de control con mejor cadena:", paste(sprintf("%s %s", corto(names(cerca)), coma(cerca)), collapse = "; "), "| QF", coma(BP$Q4[[qf]]), "\n")

# El menú afinado del apéndice (130), con las partes A y D como dos medidas más del ingreso.
M <- readRDS("data/processed/menu_afinado_completo.rds"); tp <- M$tablas_pool; tu <- M$tablas_universo; specs3 <- M$specs3
resumen_spec <- function(lg, top) {
  k <- n_distinct(lg$eslabon)
  lg |> group_by(carrera) |> filter(n() == k) |>
    summarise(ajuste_ok = all(is.na(fit) | fit <= floor(2 * n / 3)), q = if (ajuste_ok) max(r / n) else 1,
              cumple = ajuste_ok && all(r <= top), fuerza = sum(z), .groups = "drop")
}
afinar <- function(specs, tablas_de, top, foco, unidades) {
  R <- bind_rows(lapply(seq_len(nrow(specs)), function(i) {
    l <- tablas_de(specs[i, , drop = FALSE])
    resumen_spec(bind_rows(lapply(names(l), function(k) l[[k]] |> mutate(eslabon = k))), top) |> mutate(spec = i)
  }))
  Qf <- function(Rx) {
    Q <- Rx |> group_by(carrera) |> summarise(Q = min(q), n_cumple = sum(cumple), .groups = "drop")
    falta <- setdiff(unidades, Q$carrera); if (length(falta)) Q <- bind_rows(Q, data.frame(carrera = falta, Q = 1, n_cumple = 0L))
    Q <- Q |> filter(carrera %in% unidades) |> arrange(Q); qq <- Q$Q[Q$carrera == foco]; cuenta <- sum(Q$Q <= qq + 1e-12)
    list(Q = Q, cuenta = cuenta, p = cuenta / length(unidades), Q_foco = qq)
  }
  c(list(R = R, Qf = Qf), Qf(R))
}
tablas_de <- function(TT, ING) function(s) {
  l <- list(ingreso = ING[[s$ingreso]], demanda = TT$demanda[[paste(s$demanda, s$estimador, s$ventana)]],
            oferta = TT$oferta[[paste(s$oferta, s$fecha)]], matricula = TT$matricula[[paste(s$matricula, s$fecha)]])
  stopifnot(!any(sapply(l, is.null))); l
}
p17 <- setdiff(pool, "DERECHO")
A17 <- correr("ing1", p17_g, qf_g, top_fun = top_pool); D17 <- correr("ing4", p17_g, qf_g, top_fun = top_pool)
ING <- c(tp$ingreso, list(`1dh` = A17$T |> mutate(carrera = norm(carrera)), `1dh4` = D17$T |> mutate(carrera = norm(carrera))))
stopifnot(all(sapply(ING, function(T) setequal(T$carrera, p17))))
cat(sprintf("\nMenú: las medidas nuevas con las 17 del menú (sin Derecho, como 1t): primer año QF %d de 17 (ajuste %d); cuarto año %d de 17 (ajuste %d)\n",
            A17$lugar, A17$ajuste, D17$lugar, D17$ajuste))
specs8 <- tidyr::crossing(specs3, ingreso = names(ING)) |> as.data.frame(); stopifnot(nrow(specs8) == 14112)
MP <- afinar(specs8, tablas_de(tp, ING), 2, qf, p17)
viejo <- MP$Qf(MP$R |> filter(specs8$ingreso[spec] %in% names(tp$ingreso)))
chk <- inner_join(viejo$Q, M$P4$Q |> select(carrera, Q0 = Q), by = "carrera")
stopifnot(nrow(chk) == 17, max(abs(chk$Q - chk$Q0)) < 1e-12, viejo$cuenta == M$P4$cuenta)
cat(sprintf("Guarda: las 10.584 especificaciones de antes reproducen el p afinado del pool (%s)\n", coma(viejo$p)))
cat(sprintf("MENÚ AFINADO, POOL, 14.112 especificaciones, 17 carreras: Q de QF %s; carreras con Q <= Q(QF): %d -> p afinado %s. Primeras: %s\n",
            coma(MP$Q_foco), MP$cuenta, coma(MP$p), paste(sprintf("%s %s", corto(MP$Q$carrera[1:4]), coma(MP$Q$Q[1:4])), collapse = "; ")))
INGU <- c(tu$ingreso, list(`1dh` = A_univ$T, `1dh4` = D_univ$T))
unidU <- sort(unique(unlist(lapply(INGU, `[[`, "carrera")))); topU <- floor(0.10 * length(unidU))
specsU6 <- tidyr::crossing(specs3, ingreso = names(INGU)) |> as.data.frame(); stopifnot(nrow(specsU6) == 10584)
MU <- afinar(specsU6, tablas_de(tu, INGU), topU, qf_g, unidU)
unid46 <- sort(unique(unlist(lapply(tu$ingreso, `[[`, "carrera"))))
viejoU <- MU$Qf(MU$R |> filter(specsU6$ingreso[spec] %in% names(tu$ingreso), carrera %in% unid46))
chkU <- inner_join(viejoU$Q, M$V4$Q |> select(carrera, Q0 = Q), by = "carrera")
stopifnot(max(abs(chkU$Q - chkU$Q0)) < 1e-12)
cat(sprintf("Guarda: las 7.056 especificaciones de antes reproducen el Q de las %d carreras del universo\n", nrow(chkU)))
cat(sprintf("MENÚ AFINADO, UNIVERSO, 10.584 especificaciones, %d carreras (tope %d): Q de QF %s; carreras con Q <= Q(QF): %d -> p afinado %s. Primeras: %s\n",
            length(unidU), topU, coma(MU$Q_foco), MU$cuenta, coma(MU$p), paste(sprintf("%s %s", corto(MU$Q$carrera[1:4]), coma(MU$Q$Q[1:4])), collapse = "; ")))

# ==============================================================================================================
# 7. Figura y guardado
# ==============================================================================================================
fig <- bind_rows(lapply(list(`Ingreso al primer año` = A_pool, `Ingreso al cuarto año` = D_pool), function(A)
  as.data.frame(as.table(A$gaps)) |> setNames(c("carrera", "anio", "brecha")) |> mutate(anio = as.integer(as.character(anio)))), .id = "medida") |>
  filter(!is.na(brecha)) |> mutate(qf = carrera == qf_g, medida = factor(medida, levels = c("Ingreso al primer año", "Ingreso al cuarto año")))
cortes <- sort(unique(fig$anio))
g <- ggplot(fig, aes(anio, brecha, group = carrera)) +
  annotate("rect", xmin = 2011.5, xmax = 2013.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_hline(yintercept = 0, colour = "grey50", linewidth = 0.3) + geom_vline(xintercept = 2013.5, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
  geom_line(data = filter(fig, !qf), colour = "grey70", linewidth = 0.4) + geom_point(data = filter(fig, !qf), colour = "grey70", size = 0.7) +
  geom_line(data = filter(fig, qf), colour = "#B22222", linewidth = 1) + geom_point(data = filter(fig, qf), colour = "#B22222", size = 1.6) +
  facet_wrap(~medida, ncol = 2) + scale_x_continuous(breaks = cortes, labels = paste0(cortes, "-", cortes + 2)) +
  scale_y_continuous(labels = function(x) coma(x, 2)) +
  labs(x = "Años en que se percibe el ingreso", y = "Brecha frente al sintético (log)") + theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/ingreso_ediciones_oficiales_brechas.png", g, width = 8, height = 4.2, dpi = 300)

parte <- function(A) A[c("T", "v", "gaps", "n", "lugar", "ajuste", "top", "tope", "pasa", "efecto", "fuera")]
saveRDS(list(ediciones = ED, ingresos = Y |> select(ed, ini, carrera, ing1, ing4, ing5), guardas = list(reconstruccion_1516 = nrow(cmp), reconstruccion_1617 = nrow(c1617)),
             A_pool = parte(A_pool), A_univ = parte(A_univ), D_pool = parte(D_pool), D_univ = parte(D_univ), B = B,
             sensibilidades = bind_rows(S1, S4), fuera_del_panel = desc_fuera, pesos_qf = list(A_pool = A_pool$r[[qf_g]][c("omega", "lambda")]),
             cadena_pool = cad_p, cadena_universo = cad_u, otras_pool = otras_p, otras_universo = otras_u,
             busqueda = list(pool = BP, universo = BUq, cumple_qf_pool = cmp_qf_p),
             menu = list(pool = MP[c("Q", "cuenta", "p", "Q_foco")], universo = MU[c("Q", "cuenta", "p", "Q_foco")], A17 = parte(A17), D17 = parte(D17))),
        "data/processed/ingreso_ediciones_oficiales.rds")
cat(sprintf("\n[guardado] data/processed/ingreso_ediciones_oficiales.rds y output/figuras/ingreso_ediciones_oficiales_brechas.png (%.1f min)\n",
            as.numeric(difftime(Sys.time(), t0, units = "mins"))))
