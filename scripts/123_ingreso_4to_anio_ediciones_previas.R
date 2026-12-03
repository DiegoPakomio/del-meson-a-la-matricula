# ==============================================================================
# 123_ingreso_4to_anio_ediciones_previas.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_ingreso_4to_anio_ediciones_previas.md (2026-10-07,
# con las precisiones de implementación aprobadas el mismo día, commit 7284604).
#
# El ingreso promedio al cuarto año de titulación con las ediciones 2012-2013 a 2016-2017 del Buscador de Empleabilidad e
# Ingresos de mifuturo, que envió Paola Bordón (data/raw/mifuturo_buscador_2013_2017/), más las ediciones posteriores ya
# descargadas (data/raw/mifuturo/). Medida principal: el promedio de la carrera, el que muestra el sitio, reconstruido como
# promedio entre universidades ponderado por sus titulados de la carrera en las cohortes de cada ventana (MINEDUC; solo
# conteos). Variable: log de la razón contra la mediana de las demás carreras de la comparación en la misma edición.
#   Parte A: SDID con las ventanas 2009-2011, 2010-2012 y 2011-2013 como previas y 2014-2016 a 2017-2019 como posteriores,
#            en el pool y en el universo, con la regla de la cadena.
#   Parte B: el cambio de QF entre 2009-2011 y 2011-2013 (si ya venía subiendo).
#   Parte C: la medida sumada al menú afinado (1.260 especificaciones con el ingreso en el pool; cadena de cuatro eslabones
#            en el universo como versión adicional).
#   Sensibilidades sin lectura y guardas: ver el criterio.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(synthdid); library(ggplot2)})

norm <- function(x) str_squish(gsub("[^A-Z0-9 ]", " ", toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))))
ALIAS <- c("UNIVERSIDAD NACIONAL ANDRES BELLO" = "UNIVERSIDAD ANDRES BELLO",
           "UNIVERSIDAD CATOLICA SILVA HENRIQUEZ" = "UNIVERSIDAD CATOLICA CARDENAL RAUL SILVA HENRIQUEZ",
           "UNIVERSIDAD CATOLICA CARDENAL SILVA HENRIQUEZ" = "UNIVERSIDAD CATOLICA CARDENAL RAUL SILVA HENRIQUEZ",
           "UNIVERSIDAD INTERNACIONAL SEK" = "UNIVERSIDAD SEK")
inst_norm <- function(x) { y <- norm(x); ifelse(y %in% names(ALIAS), ALIAS[y], y) }

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; qf_g <- "Química y Farmacia"
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50, qf_g %in% U)
corto <- function(x) substr(x, 1, 26)

# Ediciones: ventana de ingresos = ini a ini + 2 (cohortes ini - 4 a ini - 2).
NEW <- "data/raw/mifuturo_buscador_2013_2017"; OLD <- "data/raw/mifuturo"
ED <- tribble(~ed, ~dir, ~archivo, ~ini,
  "2012-2013", NEW, "2013_buscador_empleabilidad_e_ingresos.xls", 2009,
  "2013-2014", NEW, "2014_buscador_empleabilidad_e_ingresos.xls", 2010,
  "2014-2015", NEW, "2015_buscador_empleabilidad_e_ingresos.xlsx", 2011,
  "2015-2016", NEW, "2016_buscador de empleabilidad e ingresos.xlsx", 2012,
  "2016-2017", NEW, "2017_buscador de empleabilidad e ingresos.xlsx", 2013,
  "2017-2018", OLD, "buscador-empleabilidad-e-ingresos_2018.xlsx", 2014,
  "2018-2019", OLD, "2-buscador-empleabilidad-e-ingresos_2018-2019.xlsx", 2015,
  "2019-2020", OLD, "Buscador-empleabilidad-e-ingresos_mifuturo_2020.xlsx", 2016,
  "2020-2021", OLD, "Buscador-de-empleabilidad-e-ingresos_mifuturo_2021.xlsx", 2017,
  "2021-2022", OLD, "Buscador_Empleabilidad_e_Ingresos_2022.xlsx", 2018,
  "2022-2023", OLD, "Buscador_Empleabilidad_Ingresos_2022_2023_SIES.xlsx", 2019,
  "2023-2024", OLD, "Buscador_Empleabilidad_e_Ingresos_2023_2024_SIES-1.xlsx", 2020,
  "2024-2025", OLD, "Buscador_Empleabilidad_e_Ingresos_2024_2025_SIES.xlsx", 2021)
PRE <- 2009:2011; POST <- 2014:2017; PRINC <- c(PRE, POST)
cat("Ventanas de ingresos por edición (ini a ini + 2):\n"); print(as.data.frame(ED |> transmute(ed, ventana = paste0(ini, "-", ini + 2))), row.names = FALSE)

# ==============================================================================================================
# 1. Lectura del buscador
# ==============================================================================================================
leer_ed <- function(path) {
  best <- NULL
  for (sh in excel_sheets(path)) {
    top <- suppressMessages(read_excel(path, sheet = sh, col_names = FALSE, n_max = 10, col_types = "text"))
    if (!nrow(top)) next
    hdr <- which(apply(top, 1, function(r) any(grepl("carrera", r, ignore.case = TRUE)) && sum(!is.na(r)) >= 5))[1]
    if (is.na(hdr)) next
    d <- suppressMessages(read_excel(path, sheet = sh, skip = hdr - 1, col_types = "text"))
    if (is.null(best) || nrow(d) > nrow(best)) best <- d
  }
  col <- function(p) { x <- grep(p, names(best), value = TRUE, ignore.case = TRUE, perl = TRUE); if (length(x)) best[[x[1]]] else rep(NA_character_, nrow(best)) }
  tibble(tipo = col("^Tipo de instituci"), inst = col("^(Nombre de )?Instituci[oó]n$"),
         carrera = col("^(Nombre )?carrera( \\(del t.tulo\\))?$"), generica = str_squish(str_remove_all(col("gen.rica"), "\\*")),
         ingreso_txt = str_squish(col("Ingreso|Tramos")), empl = col("Empleabilidad (al )?1"))
}
monto <- function(s) {
  mill <- as.numeric(str_match(s, "([0-9]+) mill")[, 2]); mill[is.na(mill)] <- 0
  mil  <- as.numeric(str_match(s, "([0-9]+) mil(?!l)")[, 2]); mil[is.na(mil)] <- 0
  mill * 1e6 + mil * 1e3
}
parse_ingreso <- function(x) {
  cuerpo <- str_remove(x, "^(De|Desde|Sobre|Menos de|Menor a) ")
  partes <- str_split_fixed(cuerpo, " a ", 2)
  lo <- monto(partes[, 1]); hi <- ifelse(partes[, 2] == "", NA, monto(partes[, 2]))
  out <- ifelse(is.na(hi), lo, (lo + hi) / 2)               # "Sobre $X" -> X (piso); "Menos de $X" -> X (techo)
  out[is.na(x) | tolower(x) == "s/i" | lo == 0] <- NA
  out
}
B0 <- bind_rows(lapply(seq_len(nrow(ED)), function(k) leer_ed(file.path(ED$dir[k], ED$archivo[k])) |> mutate(ed = ED$ed[k], ini = ED$ini[k])))
vacias <- B0 |> group_by(ed) |> summarise(inst = all(is.na(inst)), carrera = all(is.na(carrera)), ingreso = all(is.na(ingreso_txt)), .groups = "drop")
stopifnot(!any(vacias$inst), !any(vacias$carrera), !any(vacias$ingreso))
B <- B0 |> filter(!is.na(inst), !is.na(carrera)) |>
  mutate(i = inst_norm(inst), c = norm(carrera), ingreso = parse_ingreso(ingreso_txt),
         sobre = str_detect(coalesce(ingreso_txt, ""), "^Sobre"), debajo = str_detect(coalesce(ingreso_txt, ""), "^(Menos de|Menor a)"))
noleidos <- B |> filter(!is.na(ingreso_txt), tolower(ingreso_txt) != "s/i", is.na(ingreso))
cat("\nTramos que no se pudieron leer:", nrow(noleidos), "\n"); stopifnot(nrow(noleidos) == 0)

# Universidades: tipo del archivo; en 2012-2013, el de la misma institución en 2013-2014 (si no está, por el nombre).
tipo1314 <- B |> filter(ed == "2013-2014", !is.na(tipo)) |> distinct(i, tipo) |> group_by(i) |> summarise(t2 = first(tipo), .groups = "drop")
B <- B |> left_join(tipo1314, by = "i") |>
  mutate(univ = case_when(!is.na(tipo) ~ grepl("^Universidad", tipo),
                          !is.na(t2) ~ grepl("^Universidad", t2),
                          TRUE ~ grepl("^(UNIVERSIDAD|PONTIFICIA)", i)))
cat("Instituciones de 2012-2013 sin tipo en 2013-2014 (tipo por el nombre):",
    paste(unique(B$i[B$ed == "2012-2013" & is.na(B$t2)]), collapse = "; "), "\n")

# Carrera genérica: del archivo desde 2015-2016; antes, par exacto (institución, nombre) en 2015-2016/2016-2017 y, si no
# hay, el nombre cuando pertenece a una sola genérica entre los programas universitarios de esas dos ediciones.
ref <- B |> filter(ed %in% c("2015-2016", "2016-2017"), !is.na(generica)) |> distinct(i, c, generica) |>
  group_by(i, c) |> summarise(g_exacta = if (n_distinct(generica) == 1) first(generica) else NA_character_, .groups = "drop")
dicc <- B |> filter(ed %in% c("2015-2016", "2016-2017"), !is.na(generica), univ) |> distinct(c, generica) |>
  group_by(c) |> summarise(g_nombre = if (n() == 1) first(generica) else NA_character_, .groups = "drop")
viejas <- c("2012-2013", "2013-2014", "2014-2015")
B <- B |> left_join(ref, by = c("i", "c")) |> left_join(dicc, by = "c") |>
  mutate(via = case_when(!ed %in% viejas ~ "archivo", !is.na(g_exacta) ~ "exacta", !is.na(g_nombre) ~ "nombre", TRUE ~ "sin"),
         gen = case_when(via == "archivo" ~ generica, via == "exacta" ~ g_exacta, via == "nombre" ~ g_nombre, TRUE ~ NA_character_))
es_qf <- function(c) grepl("QUIMICA", c) & grepl("FARMACIA", c) & !grepl("TECNIC", c)
chk_qf <- B |> filter(!ed %in% viejas, univ, !is.na(ingreso)) |> mutate(por_nombre = es_qf(c), por_gen = gen %in% qf_g)
cat("Química y Farmacia, nombre frente a genérica en las ediciones que la traen (universidades con dato): coinciden",
    sum(chk_qf$por_nombre == chk_qf$por_gen), "de", nrow(chk_qf), "\n")
print(as.data.frame(chk_qf |> filter(por_nombre != por_gen) |> distinct(ed, i, c, gen)))
B <- B |> mutate(gen = ifelse(es_qf(c), qf_g, ifelse(gen %in% qf_g, NA_character_, gen)),
                 gen = ifelse(norm(gen) %in% norm(U), U[match(norm(gen), norm(U))], gen))    # nombres del universo
U_DATO <- B |> filter(univ, !is.na(ingreso))

# --- Guarda de cobertura -------------------------------------------------------------------------------------
pool_g <- setNames(unique(U_DATO$gen[norm(U_DATO$gen) %in% pool]), norm(unique(U_DATO$gen[norm(U_DATO$gen) %in% pool])))
stopifnot(setequal(names(pool_g), pool))
cob <- U_DATO |> filter(ed %in% viejas) |> mutate(id_nombre = ifelse(es_qf(c), qf_g, g_nombre)) |> filter(id_nombre %in% pool_g) |>
  group_by(ed, carrera = id_nombre) |> summarise(n = n(), exacta = sum(via == "exacta"), nombre = sum(via == "nombre"),
                                                asignada = sum(gen == id_nombre, na.rm = TRUE), .groups = "drop") |> mutate(pct = 100 * asignada / n)
cat("\nGuarda de cobertura (programas universitarios con dato cuyo nombre identifica una carrera del pool):\n")
print(as.data.frame(cob |> group_by(ed) |> summarise(programas = sum(n), exacta = sum(exacta), por_nombre = sum(nombre), min_pct = round(min(pct), 1))), row.names = FALSE)
stopifnot(all(cob$pct >= 90))
for (e in viejas) cat(sprintf("  %s: programas universitarios con dato sin genérica por ninguna vía: %d de %d\n", e,
                              sum(U_DATO$ed == e & is.na(U_DATO$gen)), sum(U_DATO$ed == e)))

# ==============================================================================================================
# 2. Guarda de autenticidad: la copia del buscador del 31-12-2016 en el Internet Archive
# ==============================================================================================================
h <- paste(readLines("data/raw/futurolaboral_wayback/buscador_mifuturo_20161231_con_QF.html", warn = FALSE, encoding = "UTF-8"), collapse = " ")
filas <- regmatches(h, gregexpr("<tr[^>]*>.*?</tr>", h, perl = TRUE))[[1]]
celdas <- lapply(filas, function(r) { td <- regmatches(r, gregexpr("<td[^>]*>.*?</td>", r, perl = TRUE))[[1]]
  str_squish(gsub("&nbsp;", " ", gsub("<[^>]*>", " ", td))) })
celdas <- celdas[sapply(celdas, length) == 8]
pct <- function(x) { v <- suppressWarnings(as.numeric(str_replace(str_remove(x, "%"), ",", "."))); ifelse(!is.na(v) & v > 1, v / 100, v) }
snap <- tibble(i = inst_norm(sapply(celdas, `[`, 1)), c = norm(str_remove(sapply(celdas, `[`, 3), "\\s*([0-9]+,[0-9]+%|s/i)$")),
               empl = pct(sapply(celdas, `[`, 6)), ing = str_squish(sapply(celdas, `[`, 7)))
stopifnot(nrow(snap) >= 5)
coincide <- function(e) {
  f <- B |> filter(ed == e) |> transmute(i, c, empl_f = pct(empl), ing_f = coalesce(ingreso_txt, "s/i"))
  snap |> left_join(f, by = c("i", "c"), relationship = "many-to-many") |>
    mutate(ok = (is.na(empl) & is.na(empl_f) | abs(empl - empl_f) < 6e-4) & tolower(ing) == tolower(ing_f)) |>
    group_by(i, c) |> summarise(ok = any(ok, na.rm = TRUE), .groups = "drop")
}
a1617 <- coincide("2016-2017"); a1516 <- coincide("2015-2016")
cat(sprintf("\nGuarda de autenticidad: %d programas en la copia de 2016; coinciden en empleabilidad y tramo con la 2016-2017: %d; con la 2015-2016: %d\n",
            nrow(snap), sum(a1617$ok), sum(a1516$ok)))
stopifnot(all(a1617$ok) || all(a1516$ok))

# ==============================================================================================================
# 3. Titulados (MINEDUC, solo conteos): universidades, pregrado, por institución x carrera genérica x año
# ==============================================================================================================
CACHE_T <- "data/processed/titulados_univ_inst_generica_2007_2019.rds"
if (file.exists(CACHE_T)) TIT0 <- readRDS(CACHE_T) else {
  cols_t <- c("cat_periodo", "nomb_inst", "tipo_inst_1", "nivel_global", "area_generica")
  TIT0 <- bind_rows(lapply(2007:2019, function(a) {
    f <- sprintf("data/raw/mineduc/20250718_Titulados_Ed_Superior_%d_WEB.csv", a)
    hh <- names(read.csv2(f, nrows = 1, encoding = "UTF-8")); stopifnot(all(cols_t %in% hh))
    read.csv2(f, encoding = "UTF-8", colClasses = ifelse(hh %in% cols_t, "character", "NULL")) |>
      filter(tipo_inst_1 == "Universidades", nivel_global == "Pregrado") |>
      count(anio = as.integer(cat_periodo), nomb_inst, gen = area_generica, name = "tit")
  }))
  saveRDS(TIT0, CACHE_T)
}
TIT <- TIT0 |> mutate(i = inst_norm(nomb_inst), gen = ifelse(norm(gen) %in% norm(U), U[match(norm(gen), norm(U))], gen)) |>
  group_by(anio, i, gen) |> summarise(tit = sum(tit), .groups = "drop")
stopifnot(all(U %in% TIT$gen))
inst_tit <- unique(TIT$i)
mt <- U_DATO |> filter(ini %in% PRINC, norm(gen) %in% pool) |> mutate(par = i %in% inst_tit) |>
  group_by(ed, gen) |> summarise(n = n(), con_par = sum(par), .groups = "drop") |> mutate(pct = 100 * con_par / n)
cat("\nGuarda de titulados: universidades sin par en la base de titulados:", paste(setdiff(unique(U_DATO$i), inst_tit), collapse = "; "), "\n")
cat("  menor porcentaje de programas con par por carrera del pool y edición:", round(min(mt$pct), 1), "\n")
stopifnot(all(mt$pct >= 90))
peso <- function(i_, g_, ini) {
  coh <- intersect((ini - 4):(ini - 2), 2007:2019)
  TIT |> filter(anio %in% coh) |> group_by(i, gen) |> summarise(w = sum(tit), .groups = "drop")
}

# ==============================================================================================================
# 4. El ingreso de la carrera en cada edición
# ==============================================================================================================
# agregacion: "ponderado" (principal), "promedio" (sin ponderar), "mediana" (entre programas)
ingreso_carrera <- function(D, agregacion = "ponderado") {
  if (agregacion == "mediana") return(D |> group_by(ed, ini, gen) |> summarise(Y = median(ingreso), .groups = "drop"))
  if (agregacion == "promedio") return(D |> group_by(ed, ini, gen) |> summarise(Y = mean(ingreso), .groups = "drop"))
  I <- D |> group_by(ed, ini, gen, i) |> summarise(y = mean(ingreso), .groups = "drop")
  W <- bind_rows(lapply(unique(I$ini), function(a) peso(NULL, NULL, a) |> mutate(ini = a)))
  I |> left_join(W, by = c("ini", "i", "gen")) |> filter(!is.na(w), w > 0) |>
    group_by(ed, ini, gen) |> summarise(Y = sum(w * y) / sum(w), n_inst = n(), .groups = "drop")
}
# Variable: log de la razón contra la mediana de las DEMÁS carreras de la comparación, en la misma edición; panel balanceado.
variable <- function(Yc, unidades, periodos) {
  d <- Yc |> filter(gen %in% unidades, ini %in% periodos)
  ok <- d |> count(gen) |> filter(n == length(periodos)) |> pull(gen)
  d <- d |> filter(gen %in% ok)
  d |> group_by(ini) |> mutate(valor = log(Y / sapply(seq_along(Y), function(k) median(Y[-k])))) |> ungroup() |>
    transmute(carrera = gen, anio = ini, valor, Y)
}

# ==============================================================================================================
# 5. Guardas de reproducción y validación
# ==============================================================================================================
# Reproducción de 1o: todo tipo de institución, genérica del archivo, mediana entre programas, razón contra la mediana del pool
# de 18 incluida QF, ediciones 2017-2018 a 2020-2021.
o1 <- B |> filter(ed %in% c("2017-2018", "2018-2019", "2019-2020", "2020-2021"), norm(generica) %in% pool, !is.na(ingreso)) |>
  group_by(ed, gk = norm(generica)) |> summarise(m = median(ingreso), .groups = "drop") |> group_by(ed) |>
  mutate(razon = m / median(m), rango = rank(-m, ties.method = "min")) |> filter(gk == qf) |> arrange(ed)
cat("\nGuarda 1o: razón de QF", paste(sprintf("%.2f", o1$razon), collapse = ", "), "| lugares", paste(o1$rango, collapse = ", "), "\n")
stopifnot(all(round(o1$razon, 2) == c(1.16, 1.22, 1.24, 1.29)), all(o1$rango == c(4, 3, 3, 2)))

# Validación contra el promedio oficial de "Estadísticas por Carrera" (universidades), ediciones con las dos bases.
leer_est <- function(f) {
  x <- suppressMessages(read_excel(file.path("data/raw/mifuturo_estadisticas_carrera", f), sheet = 1, col_names = FALSE, col_types = "text"))
  hr <- which(apply(x[1:8, ], 1, function(r) any(grepl("^Carrera gen", r))))[1]; hd <- unlist(x[hr, ])
  jg <- which(grepl("^Carrera gen", hd))[1]; jt <- which(grepl("^Tipo de instituci", hd))[1]; j4 <- which(grepl("^4", hd))[1]
  tibble(gen = str_squish(unlist(x[-(1:hr), jg])), tipo = unlist(x[-(1:hr), jt]), of = suppressWarnings(as.numeric(unlist(x[-(1:hr), j4])))) |>
    filter(grepl("^Universidad", tipo), !is.na(of))
}
VAL <- tribble(~ed, ~f, "2017-2018", "estadisticas_carrera_2017_2018.xlsx", "2019-2020", "estadisticas_carrera_2019_2020.xlsx",
               "2020-2021", "estadisticas_carrera_2020_2021.xlsx")
Upool <- U_DATO |> filter(norm(gen) %in% pool)
val <- bind_rows(lapply(seq_len(nrow(VAL)), function(k) {
  of <- leer_est(VAL$f[k]) |> mutate(gk = norm(gen)) |> filter(gk %in% pool) |> select(gk, of)
  r <- lapply(c("ponderado", "promedio", "mediana"), function(a) ingreso_carrera(Upool |> filter(ed == VAL$ed[k]), a) |>
    transmute(gk = norm(gen), !!a := Y))
  d <- Reduce(function(x, y) inner_join(x, y, by = "gk"), c(list(of), r))
  lr <- function(v) log(v / sapply(seq_along(v), function(k) median(v[-k])))
  tibble(ed = VAL$ed[k], n = nrow(d), cor_ponderado = cor(lr(d$of), lr(d$ponderado)), cor_promedio = cor(lr(d$of), lr(d$promedio)),
         cor_mediana = cor(lr(d$of), lr(d$mediana)), qf_oficial = exp(lr(d$of))[d$gk == qf], qf_reconstruida = exp(lr(d$ponderado))[d$gk == qf])
}))
cat("\nValidación contra el promedio oficial (correlación del log de la razón entre las carreras del pool):\n"); print(as.data.frame(val |> mutate(across(where(is.numeric), ~ round(.x, 3)))), row.names = FALSE)
stopifnot(all(val$cor_ponderado >= 0.9))

# ==============================================================================================================
# 6. Parte A: SDID en el pool y en el universo
# ==============================================================================================================
est_sc <- function(dat, tratada, donantes, inicio, fun) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- fun(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); lam <- if (is.null(w$lambda)) rep(0, S$T0) else w$lambda
  cf <- sc + sum(lam * (Y[tr, 1:S$T0] - sc[1:S$T0])); aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), pre = sqrt(mean(gap[aa < inicio]^2)), gap = gap)
}
est_prom <- function(dat, tratada, donantes, inicio, fun) {
  s <- dat |> filter(carrera == tratada)
  list(att = mean(s$valor[s$anio >= inicio]) - mean(s$valor[s$anio < inicio]), pre = NA_real_)
}
efectos <- function(dat, unidades, foco, inicio, est = "SDID", gaps = FALSE) {
  dat <- dat |> filter(carrera %in% unidades); otras <- setdiff(unidades, foco)
  f <- switch(est, SDID = function(...) est_sc(..., fun = synthdid_estimate), SC = function(...) est_sc(..., fun = sc_estimate),
              promedios = est_prom)
  r <- c(setNames(list(f(dat, foco, otras, inicio)), foco), setNames(lapply(otras, function(d) f(dat, d, setdiff(otras, d), inicio)), otras))
  out <- list(ef = sapply(r, `[[`, "att"), pre = sapply(r, `[[`, "pre"))
  if (gaps) out$gap_foco <- r[[foco]]$gap
  out
}
tabla_eslabon <- function(E, foco) {
  ef <- E$ef; n <- length(ef)
  fit <- if (all(is.na(E$pre))) rep(NA_real_, n) else vapply(E$pre, function(v) sum(E$pre <= v), numeric(1))
  data.frame(carrera = names(ef), ef = unname(ef), r = vapply(ef, function(v) sum(ef >= v), numeric(1)),
             fit = unname(fit), n = n, z = unname(ef) / sd(ef[names(ef) != foco]), row.names = NULL)
}
lugar <- function(T, cc) T$r[T$carrera == cc]; ajuste <- function(T, cc) T$fit[T$carrera == cc]

parte_A <- function(Yc, unidades, foco, periodos = PRINC, inicio = 2014, top_fun, etiqueta, imprimir = TRUE) {
  v <- variable(Yc, unidades, periodos); un <- sort(unique(v$carrera)); stopifnot(foco %in% un)
  E <- efectos(v, un, foco, inicio, gaps = TRUE); T <- tabla_eslabon(E, foco); n <- nrow(T)
  top <- top_fun(n); tope_fit <- floor(2 * n / 3)
  l <- lugar(T, foco); a <- ajuste(T, foco); pasa <- l <= top && a <= tope_fit
  res <- data.frame(version = etiqueta, n = n, att_QF = round(E$ef[[foco]], 3), lugar = l, ajuste = a, tope_lugar = top, tope_ajuste = tope_fit,
                    p = round(l / n, 3), se_cumple = pasa, no_concluyente_por_ajuste = a > tope_fit)
  if (imprimir) {
    cat(sprintf("\n=== %s: %d carreras ===\nQF: ATT %+.3f, lugar %d de %d, ajuste %d (tope %d). %s\n", etiqueta, n, E$ef[[foco]], l, n, a, tope_fit,
                ifelse(pasa, "SE CUMPLE", ifelse(a > tope_fit, "NO CONCLUYENTE (ajuste en el tercio peor)", "NO SE CUMPLE"))))
    cat("Brechas de QF por ventana (inicio de la ventana):", paste(sprintf("%d %+.3f", as.integer(names(E$gap_foco)), E$gap_foco), collapse = "  "), "\n")
    o <- T |> arrange(r) |> head(6); cat("Primeras:", paste(sprintf("%s %+.3f (ajuste %d)", corto(o$carrera), o$ef, o$fit), collapse = "; "), "\n")
    if (!is.null(excl <- setdiff(unidades, un)) && length(excl)) cat("Fuera por no tener dato en todas las ventanas:", paste(excl, collapse = "; "), "\n")
  }
  list(res = res, T = T, v = v, gap = E$gap_foco)
}
Uuniv <- U_DATO |> filter(gen %in% U)
Y_pool <- ingreso_carrera(Upool, "ponderado"); Y_univ <- ingreso_carrera(Uuniv, "ponderado")
A_pool <- parte_A(Y_pool, pool_g, qf_g, top_fun = function(n) 2, etiqueta = "PARTE A, POOL")
A_univ <- parte_A(Y_univ, U, qf_g, top_fun = function(n) floor(0.10 * n), etiqueta = "PARTE A, UNIVERSO")

cat("\nRazón de QF contra la mediana de las demás del pool, por ventana (la medida principal):\n")
print(as.data.frame(A_pool$v |> filter(carrera == qf_g) |> transmute(ventana = paste0(anio, "-", anio + 2), razon = round(exp(valor), 3))), row.names = FALSE)

# Tope de $2 millones en las ediciones viejas: qué carreras tienen programas universitarios en "Sobre $X".
cens <- U_DATO |> filter(ini %in% PRE, gen %in% c(pool_g, U), sobre) |> count(ed, gen) |> arrange(ed, desc(n))
cat("\nProgramas universitarios en el tramo abierto de arriba, ventanas previas:\n"); print(as.data.frame(cens), row.names = FALSE)

# ==============================================================================================================
# 7. Parte B: si QF ya venía subiendo (cambio entre 2009-2011 y 2011-2013)
# ==============================================================================================================
parte_B <- function(v, foco, etiqueta) {
  d <- v |> filter(anio %in% c(2009, 2011)) |> select(carrera, anio, valor) |> pivot_wider(names_from = anio, values_from = valor) |>
    mutate(cambio = `2011` - `2009`)
  l <- sum(d$cambio >= d$cambio[d$carrera == foco]); n <- nrow(d); tercio <- floor(n / 3)
  cat(sprintf("\n=== PARTE B, %s: cambio de QF 2009-2011 -> 2011-2013 = %+.3f, lugar %d de %d (tercio de mayor alza: lugar <= %d) -> %s\n",
              etiqueta, d$cambio[d$carrera == foco], l, n, tercio, ifelse(l <= tercio, "QF YA VENÍA SUBIENDO (la rival sigue en pie)", "QF no venía entre las que más subían")))
  data.frame(version = etiqueta, cambio_QF = round(d$cambio[d$carrera == foco], 3), lugar = l, n = n, tercio = tercio, ya_venia = l <= tercio)
}
B_pool <- parte_B(A_pool$v, qf_g, "pool"); B_univ <- parte_B(A_univ$v, qf_g, "universo")

# ==============================================================================================================
# 8. Sensibilidades, sin lectura
# ==============================================================================================================
sens <- list()
sens[["ventanas mixtas como posteriores"]] <- list(Yp = Y_pool, Yu = Y_univ, per = c(PRE, 2012:2017), ini = 2012)
sens[["con pandemia (hasta 2021-2023)"]] <- list(Yp = Y_pool, Yu = Y_univ, per = c(PRE, 2014:2021), ini = 2014)
todo <- B |> filter(!is.na(ingreso), !is.na(gen))
sens[["todo tipo de institución, mediana (1o)"]] <- list(Yp = ingreso_carrera(todo |> filter(norm(gen) %in% pool), "mediana"),
                                                        Yu = ingreso_carrera(todo |> filter(gen %in% U), "mediana"), per = PRINC, ini = 2014)
sens[["promedio sin ponderar"]] <- list(Yp = ingreso_carrera(Upool, "promedio"), Yu = ingreso_carrera(Uuniv, "promedio"), per = PRINC, ini = 2014)
sens[["mediana entre programas"]] <- list(Yp = ingreso_carrera(Upool, "mediana"), Yu = ingreso_carrera(Uuniv, "mediana"), per = PRINC, ini = 2014)
bal <- U_DATO |> filter(ini %in% PRINC) |> distinct(i, c, ini) |> count(i, c) |> filter(n == length(PRINC)) |> select(i, c)
sens[["solo programas en las siete ediciones"]] <- list(Yp = ingreso_carrera(Upool |> semi_join(bal, by = c("i", "c")), "ponderado"),
                                                       Yu = ingreso_carrera(Uuniv |> semi_join(bal, by = c("i", "c")), "ponderado"), per = PRINC, ini = 2014)
S_tab <- bind_rows(lapply(names(sens), function(s) {
  z <- sens[[s]]
  bind_rows(parte_A(z$Yp, pool_g, qf_g, z$per, z$ini, function(n) 2, paste(s, "| pool"), imprimir = FALSE)$res,
            parte_A(z$Yu, U, qf_g, z$per, z$ini, function(n) floor(0.10 * n), paste(s, "| universo"), imprimir = FALSE)$res)
}))
cat("\n=== SENSIBILIDADES (sin lectura) ===\n"); print(S_tab |> select(version, n, att_QF, lugar, ajuste, se_cumple), row.names = FALSE)

# ==============================================================================================================
# 9. Parte C: la medida en el menú afinado
# ==============================================================================================================
resumen_spec <- function(lg, top) {
  k <- n_distinct(lg$eslabon)
  lg |> group_by(carrera) |> filter(n() == k) |>
    summarise(ajuste_ok = all(is.na(fit) | fit <= floor(2 * n / 3)), q = if (ajuste_ok) max(r / n) else 1,
              cumple = ajuste_ok && all(r <= top), fuerza = sum(z), .groups = "drop")
}
afinar <- function(specs, tablas_de, top, foco, unidades) {
  etiq <- do.call(paste, c(specs, sep = " · "))
  R <- bind_rows(lapply(seq_len(nrow(specs)), function(i) {
    l <- tablas_de(specs[i, , drop = FALSE])
    resumen_spec(bind_rows(lapply(names(l), function(k) l[[k]] |> mutate(eslabon = k))), top) |> mutate(spec = i)
  })) |> mutate(etiqueta = etiq[spec])
  Q <- R |> arrange(q, desc(fuerza)) |> group_by(carrera) |>
    summarise(Q = first(q), mejor = first(etiqueta), n_cumple = sum(cumple), Fmax = max(fuerza), .groups = "drop")
  falta <- setdiff(unidades, Q$carrera)
  if (length(falta)) Q <- bind_rows(Q, data.frame(carrera = falta, Q = 1, mejor = NA_character_, n_cumple = 0L, Fmax = -Inf))
  Q <- Q |> filter(carrera %in% unidades) |> arrange(Q, desc(Fmax))
  qq <- Q$Q[Q$carrera == foco]; cuenta <- sum(Q$Q <= qq + 1e-12)
  list(R = R, Q = Q, N = length(unidades), Q_foco = qq, cuenta = cuenta, p = cuenta / length(unidades), resiste = cuenta <= top, top = top,
       cumplen = R |> filter(cumple, carrera != foco) |> select(carrera, etiqueta, q))
}
imprime <- function(A, titulo, foco) {
  cat(sprintf("\n=== %s ===\nQ de QF = %.3f (mejor: %s). Carreras con Q <= Q(QF): %d de %d -> p afinado = %.3f. %s (regla: a lo sumo %d)\n",
              titulo, A$Q_foco, A$Q$mejor[A$Q$carrera == foco], A$cuenta, A$N, A$p, ifelse(A$resiste, "RESISTE", "NO RESISTE"), A$top))
  print(as.data.frame(head(A$Q, 8) |> mutate(carrera = corto(carrera), Q = round(Q, 3), Fmax = round(Fmax, 2))), row.names = FALSE)
  cc <- A$Q |> filter(carrera != foco, n_cumple > 0)
  cat("Carreras de control que completan su cadena en alguna especificación:", ifelse(nrow(cc), paste(corto(cc$carrera), collapse = "; "), "ninguna"), "\n")
}
s119 <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- s119$tablas_pool; tu <- s119$tablas_universo
s121 <- readRDS("data/processed/busqueda_afinada_estimador.rds"); specs <- s121$specs; stopifnot(nrow(specs) == 315)
T_dem <- s121$tablas_demanda; T_ofe <- s121$tablas_oferta; T_demU <- s121$tablas_demanda_universo; T_ofeU <- s121$tablas_oferta_universo

# La medida en el pool de 17 del menú con el ingreso (sin Derecho, como 1t, 1q y 1r), con nombres del pool.
p17 <- pool_g[names(pool_g) != "DERECHO"]
v17 <- variable(Y_pool, p17, PRINC)
T4 <- tabla_eslabon(efectos(v17, sort(unique(v17$carrera)), qf_g, 2014), qf_g) |> mutate(carrera = norm(carrera))
stopifnot(setequal(T4$carrera, setdiff(pool, "DERECHO")))
cat(sprintf("\nLa medida con las 17 carreras del menú: QF lugar %d de %d, ajuste %d\n", lugar(T4, qf), nrow(T4), ajuste(T4, qf)))
ING <- c(tp$ingreso, list(`4a` = T4))
tablas_pool <- function(s) list(ingreso = ING[[s$ingreso]], demanda = T_dem[[paste(s$demanda, s$estimador)]],
                                oferta = T_ofe[[paste(s$oferta, s$fecha)]], matricula = tp$matricula[[as.character(s$fecha)]])
specs945 <- tidyr::crossing(specs, ingreso = c("1t", "1q", "1r")) |> as.data.frame()
G4 <- afinar(specs945, tablas_pool, 2, qf, setdiff(pool, "DERECHO"))
ref4 <- s121$A4$Q |> select(carrera, Q0 = Q) |> inner_join(G4$Q |> select(carrera, Q), by = "carrera")
stopifnot(nrow(ref4) == 17, max(abs(ref4$Q - ref4$Q0)) < 1e-12, G4$cuenta == s121$A4$cuenta)
cat("Guarda: con 945 especificaciones se reproduce el menú con el ingreso de 1cp (p afinado", round(G4$p, 3), ")\n")
specs1260 <- tidyr::crossing(specs, ingreso = c("1t", "1q", "1r", "4a")) |> as.data.frame(); stopifnot(nrow(specs1260) == 1260)
C_pool <- afinar(specs1260, tablas_pool, 2, qf, setdiff(pool, "DERECHO"))
imprime(C_pool, "PARTE C, POOL: 17 carreras, cuatro eslabones, 1.260 especificaciones", qf)

# Universo: guarda con la cadena de tres eslabones de 1cp; versión adicional con el ingreso al cuarto año como cuarto eslabón.
tablas_univ3 <- function(s) list(demanda = T_demU[[paste(s$demanda, s$estimador)]], oferta = T_ofeU[[paste(s$oferta, s$fecha)]], matricula = tu$matricula[[as.character(s$fecha)]])
GU <- afinar(specs, tablas_univ3, 5, qf_g, U)
stopifnot(max(abs((GU$Q |> arrange(carrera))$Q - (s121$AU$Q |> arrange(carrera))$Q)) < 1e-12, GU$cuenta == s121$AU$cuenta)
cat("Guarda: el universo de tres eslabones reproduce 1cp (p afinado", round(GU$p, 3), ")\n")
T4U <- A_univ$T; U4 <- T4U$carrera
tablas_univ4 <- function(s) c(list(ingreso = T4U), tablas_univ3(s))
C_univ <- afinar(specs, tablas_univ4, floor(0.10 * length(U4)), qf_g, U4)
imprime(C_univ, sprintf("PARTE C, UNIVERSO (versión adicional): %d carreras con dato, cuatro eslabones, 315 especificaciones", length(U4)), qf_g)

# ==============================================================================================================
# 10. Figura y guardado
# ==============================================================================================================
fig <- A_pool$v |> mutate(qf = carrera == qf_g, x = anio + 1)
g <- ggplot(fig, aes(x, exp(valor), group = carrera)) +
  geom_line(data = filter(fig, !qf), colour = "grey70", linewidth = 0.4) + geom_point(data = filter(fig, !qf), colour = "grey70", size = 0.8) +
  geom_line(data = filter(fig, qf), colour = "#B22222", linewidth = 1) + geom_point(data = filter(fig, qf), colour = "#B22222", size = 1.8) +
  geom_vline(xintercept = 2013.5, linetype = "dashed") + geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
  scale_x_continuous(breaks = fig$x |> unique() |> sort(), labels = paste0(sort(unique(fig$anio)), "-", sort(unique(fig$anio)) + 2)) +
  labs(x = "Años en que se percibe el ingreso", y = "Razón contra la mediana de las demás carreras") + theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/ingreso_4to_anio_buscador_previas.png", g, width = 8, height = 5, dpi = 250)

saveRDS(list(ediciones = ED, cobertura = cob, autenticidad = list(a1617 = a1617, a1516 = a1516), validacion = val,
             A_pool = A_pool, A_univ = A_univ, B = rbind(B_pool, B_univ), sensibilidades = S_tab, censura_previa = cens,
             C_pool = C_pool[c("Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")], C_univ = C_univ[c("Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")],
             T4_17 = T4, Y_pool = Y_pool, Y_univ = Y_univ),
        "data/processed/ingreso_4to_anio_ediciones_previas.rds")
cat("\n[guardado] data/processed/ingreso_4to_anio_ediciones_previas.rds y output/figuras/ingreso_4to_anio_buscador_previas.png\n")
