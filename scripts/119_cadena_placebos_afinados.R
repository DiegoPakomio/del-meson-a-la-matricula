# ==============================================================================
# 119_cadena_placebos_afinados.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_cadena_placebos_afinados.md (2026-10-07).
# Responde al referato simulado del 2026-10-07: R1.1 (bloqueante), R1.3, R1.5, R1.2 y la descomposición de R2.2.
#
# Parte A. Inferencia con placebos afinados. Cada carrera, QF incluida, elige con la misma regla su mejor cadena
#   entre 63 especificaciones: fecha de programas y matrícula (2016, 2017, 2018) x medida de la oferta (log de
#   instituciones, programas o cupos del sistema centralizado) x medida de la demanda desde 2015 (las siete de 1bi).
#   En cada especificación, nivel de la cadena de c: q = máx_k lugar_k / n_k si su ajuste está fuera del tercio peor
#   en todos los eslabones; si no, 1. Q(c) = mín_s q. p afinado = #{c: Q(c) <= Q(QF)} / N, empates en contra de QF.
#   Resiste si a lo sumo dos carreras (QF incluida) tienen Q <= Q(QF) en el pool, y cinco en el universo.
#   Secundarios: fuerza afinada; con el ingreso (1t, 1q, 1r; 189 especificaciones, 17 carreras); curva de
#   especificaciones; la oferta en cupos en el pool (R1.3); el universo de 50.
# Parte B. Potencia de la ley fingida: la cadena real con las ventanas de cada ley fingida (R1.5).
# Parte C. El ingreso como residuo de la reversión, con QF fuera de las rectas de los placebos (R1.2).
# Parte D. Descriptivo: matrícula de QF de 2018-2019 en programas que no existían en 2017 (R2.2).
#
# Convenciones de 1cd, 1ch y 1cm: SDID por eslabón desde su fecha; el foco con todas las demás de donantes y cada
# placebo con las demás salvo el foco; orden con signo, empates en contra; ajuste aceptable si su lugar es
# floor(2n/3) o mejor (12 de 18, 33 de 50).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(synthdid); library(ggplot2)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; ANIOS <- 2007:2019; qf_g <- "Química y Farmacia"
FECHAS <- c(2016, 2017, 2018); OFERTAS <- c("instituciones", "programas", "cupos")
DEMANDAS <- c(b = "fracción en primera preferencia", a = "repite la carrera", d = "puntaje de la 1a preferencia",
              e = "seleccionados que la tenían 1a", e2 = "lista de espera por cupo",
              f = "no quedan y la vuelven a poner 1a", pp = "primeras preferencias (log)")
N_POS <- 8; SELEC <- 24; ESPERA <- 25
corto <- function(x) substr(x, 1, 26)
coma <- function(x) format(x, decimal.mark = ",")
normaliza <- function(x) {
  x <- toupper(trimws(x)); de <- c("Á", "É", "Í", "Ó", "Ú", "Ñ", "Ü"); a <- c("A", "E", "I", "O", "U", "N", "U")
  for (i in seq_along(de)) x <- gsub(de[i], a[i], x, fixed = TRUE)
  x
}

# --- SDID y tablas por eslabón -------------------------------------------------------------------------------
sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
sdid_seguro <- function(...) tryCatch(sdid(...), error = function(err) { cat("  [SDID falló:", conditionMessage(err), "]\n"); NULL })

# Efectos de todas las unidades: el foco con todas las demás de donantes; cada placebo con las demás salvo el foco.
efectos <- function(dat, unidades, foco, inicio) {
  dat <- dat |> filter(carrera %in% unidades)
  otras <- setdiff(unidades, foco)
  r <- c(setNames(list(sdid_seguro(dat, foco, otras, inicio)), foco),
         setNames(lapply(otras, function(d) sdid_seguro(dat, d, setdiff(otras, d), inicio)), otras))
  if (is.null(r[[foco]])) stop("Falló el SDID del foco")
  r <- r[!sapply(r, is.null)]
  list(ef = sapply(r, `[[`, "att"), pre = sapply(r, `[[`, "pre"), gap = lapply(r, `[[`, "gap"))
}
# Lugar con signo y ajuste de cada unidad dentro del eslabón (empates en contra de cada una) y efecto estandarizado.
tabla_eslabon <- function(E, foco) {
  ef <- E$ef; n <- length(ef)
  fit <- if (is.null(E$pre)) rep(NA_real_, n) else vapply(E$pre, function(v) sum(E$pre <= v), numeric(1))
  data.frame(carrera = names(ef), ef = unname(ef), r = vapply(ef, function(v) sum(ef >= v), numeric(1)),
             fit = unname(fit), n = n, z = unname(ef) / sd(ef[names(ef) != foco]), row.names = NULL)
}
lugar_de <- function(T, cc) T$r[T$carrera == cc]
ajuste_de <- function(T, cc) T$fit[T$carrera == cc]

# --- Afinado: cada carrera elige su mejor especificación con la misma regla ------------------------------------
largo_spec <- function(tablas) bind_rows(lapply(names(tablas), function(k) tablas[[k]] |> mutate(eslabon = k)))
resumen_spec <- function(lg, top) {
  k <- n_distinct(lg$eslabon)
  lg |> group_by(carrera) |> filter(n() == k) |>
    summarise(ajuste_ok = all(is.na(fit) | fit <= floor(2 * n / 3)), q = if (ajuste_ok) max(r / n) else 1,
              cumple = ajuste_ok && all(r <= top), fuerza = sum(z), .groups = "drop")
}
afinar <- function(specs, tablas_de, top, foco, unidades) {
  L <- lapply(seq_len(nrow(specs)), function(i) largo_spec(tablas_de(specs[i, , drop = FALSE])) |> mutate(spec = i))
  etiq <- do.call(paste, c(specs, sep = " · "))
  R <- bind_rows(lapply(L, function(lg) resumen_spec(lg, top) |> mutate(spec = lg$spec[1]))) |> mutate(etiqueta = etiq[spec])
  Q <- R |> arrange(q, desc(fuerza)) |> group_by(carrera) |>
    summarise(Q = first(q), mejor = first(etiqueta), n_cumple = sum(cumple), Fmax = max(fuerza), .groups = "drop")
  falta <- setdiff(unidades, Q$carrera)
  if (length(falta)) Q <- bind_rows(Q, data.frame(carrera = falta, Q = 1, mejor = NA_character_, n_cumple = 0L, Fmax = -Inf))
  Q <- Q |> filter(carrera %in% unidades) |> arrange(Q, desc(Fmax))
  qq <- Q$Q[Q$carrera == foco]; fq <- Q$Fmax[Q$carrera == foco]; cuenta <- sum(Q$Q <= qq + 1e-12)
  list(specs = specs |> mutate(spec = row_number(), etiqueta = etiq), R = R, largo = bind_rows(L), Q = Q,
       N = length(unidades), Q_foco = qq, cuenta = cuenta, p = cuenta / length(unidades), resiste = cuenta <= top,
       lugar_F = sum(Q$Fmax >= fq - 1e-12), pF = sum(Q$Fmax >= fq - 1e-12) / length(unidades), top = top)
}
imprime_afinado <- function(A, titulo, foco) {
  cat("\n===", titulo, "===\n")
  cat(sprintf("Especificaciones: %d. Q de QF = %.3f (mejor: %s).\n", nrow(A$specs), A$Q_foco, A$Q$mejor[A$Q$carrera == foco]))
  cat(sprintf("Carreras con Q <= Q(QF), QF incluida: %d de %d -> p afinado = %.3f. %s (regla: a lo sumo %d)\n",
              A$cuenta, A$N, A$p, ifelse(A$resiste, "RESISTE LA BÚSQUEDA DE ESPECIFICACIÓN", "NO RESISTE"), A$top))
  cat(sprintf("Fuerza afinada: QF lugar %d de %d (p = %.3f)\n", A$lugar_F, A$N, A$pF))
  print(as.data.frame(head(A$Q, 12) |> mutate(carrera = corto(carrera), Q = round(Q, 3), Fmax = round(Fmax, 2))), row.names = FALSE)
  fo <- A$Q |> arrange(desc(Fmax)); i <- which(fo$carrera == foco)
  cat(sprintf("Fuerza afinada, las primeras: %s\n", paste(sprintf("%s %.2f", corto(fo$carrera[1:5]), fo$Fmax[1:5]), collapse = "; ")))
  cat("Carreras de control con la cadena completa en alguna especificación (n_cumple > 0):\n")
  cc <- A$Q |> filter(carrera != foco, n_cumple > 0)
  if (nrow(cc)) print(as.data.frame(cc |> mutate(carrera = corto(carrera), Q = round(Q, 3), Fmax = round(Fmax, 2))), row.names = FALSE) else cat("  ninguna\n")
}

# ==============================================================================================================
# 1. Series
# ==============================================================================================================
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
serie88 <- function(esl, f = identity) s88 |> filter(eslabon == esl) |> transmute(carrera, anio, valor = f(valor))
matP <- serie88("matricula"); instP <- serie88("oferta", log)
progP <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool |> transmute(carrera, anio, valor = log(prog))
stopifnot(all(sapply(list(matP, instP, progP), function(d) nrow(d) == 18 * 13 && all(is.finite(d$valor)))))

su <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
U <- sort(unique(su$carrera)); stopifnot(length(U) == 50, qf_g %in% U)
serieU <- function(esl) su |> filter(eslabon == esl) |> select(carrera, anio, valor)
matU <- serieU("matricula"); instU <- serieU("oferta")
progU <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas |> select(carrera, anio, valor)

# Panel de programas del DEMRE, con las reglas de nombre del script 26 (pool) y el mapeo genérico (universo).
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
normtxt <- function(x) { x <- toupper(iconv(x, to = "ASCII//TRANSLIT")); gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x))) }
reglas <- list(
  c("MEDICINA VETERINARIA", "MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA", "QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL", "INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL", "INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION", "INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA", "TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL", "TERAPIA OCUPACIONAL"), c("NUTRICION", "NUTRICION Y DIETETICA"),
  c("OBSTETRICIA", "OBSTETRICIA Y PUERICULTURA"), c("CONTADOR", "CONTADOR AUDITOR"),
  c("MEDICINA", "MEDICINA"), c("ODONTOLOGIA", "ODONTOLOGIA"), c("DERECHO", "DERECHO"),
  c("FONOAUDIOLOGIA", "FONOAUDIOLOGIA"), c("ARQUITECTURA", "ARQUITECTURA"),
  c("ENFERMERIA", "ENFERMERIA"), c("KINESIOLOGIA", "KINESIOLOGIA"), c("PSICOLOGIA", "PSICOLOGIA"))
dp$grupo <- unname(vapply(normtxt(dp$carrera), function(cn) {
  for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_ }, character(1)))
balP <- dp |> filter(grupo %in% pool) |> distinct(grupo, universidad, anio) |> group_by(grupo, universidad) |>
  filter(n_distinct(anio) == 13) |> ungroup() |> distinct(grupo, universidad)
mapa_any_P <- dp |> filter(grupo %in% pool) |> distinct(anio, cod, g = grupo)
mapa_bal_P <- dp |> semi_join(balP, by = c("grupo", "universidad")) |> distinct(anio, cod, g = grupo)
mp <- readRDS("data/processed/mapeo_demre_genericas.rds")
balU <- mp$mapeo |> filter(generica %in% U) |> distinct(generica, u, anio) |> group_by(generica, u) |>
  filter(n_distinct(anio) == 13) |> ungroup() |> distinct(generica, u)
mapa_bal_U <- mp$mapeo |> semi_join(balU, by = c("generica", "u")) |> distinct(anio, cod, g = generica)
mapa_any_U <- mp$mapeo |> filter(generica %in% U) |> distinct(anio, cod, g = generica)
stopifnot(!anyDuplicated(mapa_bal_P[c("anio", "cod")]), !anyDuplicated(mapa_bal_U[c("anio", "cod")]),
          !anyDuplicated(mapa_any_P[c("anio", "cod")]))

# Oferta en cupos: todos los programas de la carrera en el sistema centralizado (como la sensibilidad de 1ch).
cupos_de <- function(mapa, unidades) dp |> select(anio, cod, cupos) |> inner_join(mapa, by = c("anio", "cod")) |>
  filter(g %in% unidades) |> group_by(carrera = g, anio) |> summarise(c = sum(cupos, na.rm = TRUE), .groups = "drop") |>
  complete(carrera = unidades, anio = ANIOS, fill = list(c = 0))
sin_ceros <- function(cup, nombre) {
  z <- unique(cup$carrera[cup$c == 0])
  if (length(z)) cat(sprintf("Cupos en cero en %s (se excluyen de esa medida): %s\n", nombre, paste(z, collapse = ", ")))
  cup |> filter(!carrera %in% z) |> transmute(carrera, anio, valor = log(c))
}
cupP <- sin_ceros(cupos_de(mapa_any_P, pool), "el pool")
cupU <- sin_ceros(cupos_de(mapa_any_U, U), "el universo")
stopifnot(qf %in% cupP$carrera, qf_g %in% cupU$carrera)

# --- La batería de demanda para el pool y el universo, desde el Archivo D -------------------------------------------
# Reglas de docs/criterio_bateria_demre.md: vía regular, ocho primeras posiciones, programas de universidades con la
# carrera en el sistema los trece años. Se calcula con un solo código para el pool y el universo; el del pool debe
# reproducir las series de los scripts 83, 84 y 85 (guarda).
leer_D <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*\\.csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cod <- cod[num(cod) <= N_POS]
  est <- grep("^ESTADO_PREF_?[0-9]+$", hdr, value = TRUE);      est <- est[num(est) <= N_POS]
  ptj1 <- grep("^PTJE_PREF_?0?1$", hdr, value = TRUE)
  stopifnot(length(cod) == N_POS, length(est) == N_POS, length(ptj1) == 1, "ID_aux" %in% hdr)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% c("ID_aux", cod, est, ptj1), NA, "NULL"), check.names = FALSE)
  d$id <- seq_len(nrow(d))
  p1 <- as.numeric(d[[ptj1]]); p1[p1 > 1000 & !is.na(p1)] <- p1[p1 > 1000 & !is.na(p1)] / 100; p1[p1 == 0] <- NA
  pick <- function(v, n) v[num(v) == n]
  long <- bind_rows(lapply(1:N_POS, function(n) data.frame(id = d$id, pos = n, cod = d[[pick(cod, n)]], estado = d[[pick(est, n)]])))
  list(long = long |> filter(!is.na(cod), cod != 0), pers = data.frame(id = d$id, ID_aux = d$ID_aux, ptje1 = p1))
}
medidas_anio <- function(x, y, mapa_any, mapa_bal) {
  L <- x$long; P <- x$pers
  LB <- L |> inner_join(mapa_bal |> filter(anio == y) |> select(cod, g), by = "cod")
  b <- LB |> group_by(id, g) |> summarise(primera = any(pos == 1), .groups = "drop") |>
    group_by(carrera = g) |> summarise(valor = 100 * mean(primera), .groups = "drop") |> mutate(medida = "b")
  F1 <- LB |> filter(pos == 1) |> select(id, g1 = g)
  a <- LB |> inner_join(F1, by = "id") |> filter(g == g1) |> group_by(id, g1) |> summarise(np = n_distinct(cod), .groups = "drop") |>
    group_by(carrera = g1) |> summarise(valor = 100 * mean(np >= 2), .groups = "drop") |> mutate(medida = "a")
  d <- F1 |> left_join(P, by = "id") |> group_by(carrera = g1) |> summarise(valor = mean(ptje1, na.rm = TRUE), .groups = "drop") |>
    mutate(medida = "d")
  S <- LB |> filter(estado == SELEC) |> distinct(id, g)
  P1 <- L |> filter(pos == 1) |> inner_join(mapa_any |> filter(anio == y) |> select(cod, g), by = "cod") |> distinct(id, g) |> mutate(tenia = TRUE)
  e <- S |> left_join(P1, by = c("id", "g")) |> group_by(carrera = g) |> summarise(valor = 100 * mean(coalesce(tenia, FALSE)), .groups = "drop") |>
    mutate(medida = "e")
  list(m = bind_rows(b, a, d, e) |> mutate(anio = y),
       espera = LB |> filter(estado == ESPERA) |> count(carrera = g, name = "espera") |> mutate(anio = y),
       F1 = F1 |> left_join(P |> select(id, ID_aux), by = "id") |> transmute(anio = y, id, ID_aux, g = g1),
       S = S |> mutate(anio = y))
}
cierra_bateria <- function(partes, mapa_bal, unidades) {
  m <- bind_rows(lapply(partes, `[[`, "m"))
  cupb <- dp |> select(anio, cod, cupos, post_primera) |> inner_join(mapa_bal, by = c("anio", "cod")) |> filter(g %in% unidades) |>
    group_by(carrera = g, anio) |> summarise(cupos = sum(cupos), p1 = sum(post_primera), .groups = "drop")
  e2 <- bind_rows(lapply(partes, `[[`, "espera")) |> right_join(cupb, by = c("carrera", "anio")) |>
    transmute(carrera, anio, valor = coalesce(espera, 0L) / cupos, medida = "e2")
  F1 <- bind_rows(lapply(partes, `[[`, "F1")); S <- bind_rows(lapply(partes, `[[`, "S"))
  base <- F1 |> anti_join(S, by = c("anio", "id", "g")) |> filter(anio <= 2018)
  sig <- F1 |> transmute(anio = anio - 1, ID_aux, g, vuelve = TRUE) |> distinct()
  f <- base |> left_join(sig, by = c("anio", "ID_aux", "g")) |> group_by(carrera = g, anio) |>
    summarise(valor = 100 * mean(coalesce(vuelve, FALSE)), .groups = "drop") |> mutate(medida = "f")
  pp <- cupb |> transmute(carrera, anio, valor = log(p1), medida = "pp")
  bind_rows(m, e2, f, pp) |> filter(carrera %in% unidades)
}
cache_bat <- "data/processed/demre_bateria_pool_universo.rds"
if (file.exists(cache_bat)) bat <- readRDS(cache_bat) else {
  partesP <- list(); partesU <- list()
  for (y in ANIOS) {
    x <- leer_D(y); cat("Archivo D", y, ":", nrow(x$pers), "postulantes\n")
    partesP[[as.character(y)]] <- medidas_anio(x, y, mapa_any_P, mapa_bal_P)
    partesU[[as.character(y)]] <- medidas_anio(x, y, mapa_any_U, mapa_bal_U)
    rm(x); invisible(gc())
  }
  bat <- list(pool = cierra_bateria(partesP, mapa_bal_P, pool), universo = cierra_bateria(partesU, mapa_bal_U, U))
  saveRDS(bat, cache_bat)
}

# Guarda: el pool reproduce las series de los scripts 84 (b, d, e, e2, f), 83 (a) y 85 (primeras preferencias).
ref84 <- readRDS("data/processed/demre_bateria.rds")$medidas |> select(medida, carrera, anio, valor)
ref83 <- readRDS("data/processed/demre_repite_carrera.rds")$serie |> transmute(medida = "a", carrera, anio, valor = frac2)
chk <- bind_rows(ref84, ref83) |> inner_join(bat$pool, by = c("medida", "carrera", "anio"), suffix = c("", "_119"))
stopifnot(nrow(chk) == nrow(ref84) + nrow(ref83), max(abs(chk$valor - chk$valor_119)) < 1e-8)
ppq <- bat$pool |> filter(medida == "pp", carrera == qf)
stopifnot(round(exp(ppq$valor[ppq$anio == 2013])) == 645, round(exp(ppq$valor[ppq$anio == 2019])) == 1092)
cat("Guarda: la batería del pool reproduce los scripts 83, 84 y 85 (", nrow(chk), "celdas; primeras preferencias de QF 645 y 1.092)\n")
gU <- bat$universo |> filter(medida == "b") |> inner_join(serieU("demanda"), by = c("carrera", "anio"), suffix = c("", "_92"))
stopifnot(nrow(gU) == 50 * 13, max(abs(gU$valor - gU$valor_92)) < 1e-8)
cat("Guarda: \"plan A\" del universo reproduce el script 92 (650 celdas)\n")

# Series de demanda por medida; en el universo, solo las carreras con la serie completa y finita.
serie_dem <- function(b, m, unidades) {
  anios_m <- if (m == "f") 2007:2018 else ANIOS
  s <- b |> filter(medida == m, anio %in% anios_m, is.finite(valor)) |> select(carrera, anio, valor)
  ok <- s |> count(carrera) |> filter(n == length(anios_m)) |> pull(carrera)
  falta <- setdiff(unidades, ok)
  if (length(falta)) cat(sprintf("  Medida %s: sin serie completa para %d carreras (%s)\n", m, length(falta), paste(corto(falta), collapse = "; ")))
  s |> filter(carrera %in% ok)
}

# ==============================================================================================================
# 2. Eslabones del pool
# ==============================================================================================================
cat("\nCorriendo los eslabones del pool...\n")
EdP <- lapply(setNames(names(DEMANDAS), names(DEMANDAS)), function(m) efectos(serie_dem(bat$pool, m, pool), pool, qf, 2015))
stopifnot(all(sapply(EdP, function(E) length(E$ef) == 18)))
r85 <- readRDS("data/processed/demre_bateria_sdid.rds")$resultados
dif85 <- sapply(names(DEMANDAS), function(m) abs(EdP[[m]]$ef[[qf]] - r85[[m]]$e$att))
stopifnot(max(dif85) < 1e-8)
cat("Guarda: los siete ATT de QF reproducen 1bi:", paste(sprintf("%s %+.3f", names(DEMANDAS), sapply(EdP, function(E) E$ef[[qf]])), collapse = "; "), "\n")
T_demP <- lapply(EdP, tabla_eslabon, foco = qf)

datos_ofeP <- list(instituciones = instP, programas = progP, cupos = cupP)
EoP <- list(); for (o in OFERTAS) for (f in FECHAS) EoP[[paste(o, f)]] <- efectos(datos_ofeP[[o]], intersect(pool, unique(datos_ofeP[[o]]$carrera)), qf, f)
EmP <- lapply(setNames(FECHAS, FECHAS), function(f) efectos(matP, pool, qf, f))
T_ofeP <- lapply(EoP, tabla_eslabon, foco = qf); T_matP <- lapply(EmP, tabla_eslabon, foco = qf)

# Ingreso: las tres mediciones fijadas en septiembre (1t, 1q, 1r), 17 carreras.
ing_1t <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base |> select(carrera, ingreso)
ing_1t <- setNames(ing_1t$ingreso, ing_1t$carrera)[pool]; ing_1t <- ing_1t[!is.na(ing_1t)]
q46 <- readRDS("data/processed/ingresos_cohorte_evolucion.rds")$did; ing_1q <- setNames(as.numeric(q46), normaliza(names(q46)))
r47 <- readRDS("data/processed/ingreso_4to_anio_horizonte_fijo.rds")$cambio; ing_1r <- setNames(r47$cambio_log, normaliza(r47$carrera))
T_ing <- lapply(list(`1t` = ing_1t, `1q` = ing_1q, `1r` = ing_1r), function(v) {
  stopifnot(length(v) == 17, all(names(v) %in% pool), !"DERECHO" %in% names(v)); tabla_eslabon(list(ef = v, pre = NULL), qf) })
stopifnot(round(ing_1t[[qf]], 3) == 0.174, lugar_de(T_ing$`1t`, qf) == 1, round(ing_1q[[qf]], 3) == 0.146, lugar_de(T_ing$`1q`, qf) == 1,
          round(ing_1r[[qf]], 3) == 0.088, lugar_de(T_ing$`1r`, qf) == 3)
cat("Guarda: ingreso 1t +0,174 (1 de 17), 1q +0,146 (1), 1r +0,088 (3)\n")

# Guardas de lugares y ajustes ya conocidos (1cd, 1ch, 1cm).
g_l <- function(T) lugar_de(T, qf); g_f <- function(T) ajuste_de(T, qf)
stopifnot(g_l(T_demP$b) == 1, g_f(T_demP$b) == 8, g_l(T_ofeP$`programas 2018`) == 1, g_f(T_ofeP$`programas 2018`) == 3,
          g_l(T_matP$`2018`) == 1, g_f(T_matP$`2018`) == 8, g_l(T_ofeP$`instituciones 2018`) == 2,
          g_l(T_ofeP$`programas 2017`) == 2, g_l(T_matP$`2017`) == 2, g_l(T_ofeP$`programas 2016`) == 2, g_l(T_matP$`2016`) == 1)
fz3 <- sum(sapply(list(T_demP$b, T_ofeP$`programas 2018`, T_matP$`2018`), function(T) T$z[T$carrera == qf]))
fz4 <- fz3 + T_ing$`1t`$z[T_ing$`1t`$carrera == qf]
stopifnot(round(fz3, 2) == 10.26, round(fz4, 2) == 12.46)
cat("Guarda: lugares y ajustes de 1cd, 1ch y 1cm; fuerza de QF 10,26 (tres eslabones) y 12,46 (cuatro)\n")

# ==============================================================================================================
# 3. Parte A en el pool
# ==============================================================================================================
specs3 <- expand.grid(fecha = FECHAS, oferta = OFERTAS, demanda = names(DEMANDAS), stringsAsFactors = FALSE)
tablas_pool <- function(s) {
  l <- list(demanda = T_demP[[s$demanda]], oferta = T_ofeP[[paste(s$oferta, s$fecha)]], matricula = T_matP[[as.character(s$fecha)]])
  if (!is.null(s$ingreso)) l <- c(list(ingreso = T_ing[[s$ingreso]]), l)
  l
}
A3 <- afinar(specs3, tablas_pool, top = 2, foco = qf, unidades = pool)
imprime_afinado(A3, "PARTE A (principal): pool de 18, tres eslabones, 63 especificaciones", qf)

specs4 <- tidyr::crossing(specs3, ingreso = names(T_ing)) |> as.data.frame()
A4 <- afinar(specs4, tablas_pool, top = 2, foco = qf, unidades = setdiff(pool, "DERECHO"))
imprime_afinado(A4, "Secundario 2: pool con el ingreso (1t, 1q, 1r), cuatro eslabones, 189 especificaciones, 17 carreras", qf)

# Secundario 3: curva de especificaciones de QF.
curva <- A3$largo |> filter(carrera == qf) |> select(spec, eslabon, r, fit, n) |>
  pivot_wider(names_from = eslabon, values_from = c(r, fit, n)) |>
  left_join(A3$R |> filter(carrera == qf) |> select(spec, q, cumple, fuerza), by = "spec") |>
  left_join(A3$specs, by = "spec") |> arrange(q, desc(fuerza)) |> mutate(x = row_number())
cat(sprintf("\n=== Secundario 3: curva de especificaciones de QF ===\nLa cadena de QF se cumple en %d de %d especificaciones\n",
            sum(curva$cumple), nrow(curva)))
print(as.data.frame(curva |> transmute(fecha, oferta, demanda, lugares = paste(r_demanda, r_oferta, r_matricula, sep = ","),
                                       ajustes = paste(fit_demanda, fit_oferta, fit_matricula, sep = ","), q = round(q, 3), cumple,
                                       fuerza = round(fuerza, 2))), row.names = FALSE)
cat("\nEn cuántas especificaciones se cumple la cadena de cada carrera:\n")
print(as.data.frame(A3$Q |> transmute(carrera = corto(carrera), n_cumple, Q = round(Q, 3), mejor)), row.names = FALSE)

# Secundario 4 (R1.3): la oferta en cupos con fecha 2018 y "plan A".
cup_spec <- list(ingreso = T_ing$`1t`, demanda = T_demP$b, oferta = T_ofeP$`cupos 2018`, matricula = T_matP$`2018`)
cup_res <- bind_rows(lapply(names(cup_spec), function(k) { T <- cup_spec[[k]]; o <- T |> arrange(desc(ef))
  data.frame(eslabon = k, efecto_QF = round(T$ef[T$carrera == qf], 3), lugar = paste0(lugar_de(T, qf), "/", T$n[1]),
             ajuste = ifelse(is.na(ajuste_de(T, qf)), "-", as.character(ajuste_de(T, qf))),
             pasa = lugar_de(T, qf) <= 2 && (is.na(ajuste_de(T, qf)) || ajuste_de(T, qf) <= floor(2 * T$n[1] / 3)),
             primeras = paste(sprintf("%s %.3f", corto(o$carrera[1:3]), o$ef[1:3]), collapse = "; ")) }))
cup_p <- max(sapply(cup_spec, function(T) lugar_de(T, qf) / T$n[1]))
cat("\n=== Secundario 4 (R1.3): pool con la oferta en cupos del sistema centralizado, fecha 2018, \"plan A\" ===\n")
print(cup_res, row.names = FALSE)
cat(sprintf("p de la cadena = %.3f. LA CADENA CON CUPOS %s\n", cup_p, ifelse(all(cup_res$pasa), "SE CUMPLE", "NO SE CUMPLE")))
cat("Brecha de cupos de QF:", paste(sprintf("%d %+.3f", ANIOS, EoP$`cupos 2018`$gap[[qf]]), collapse = " "), "\n")

# Figura: la curva de especificaciones de QF.
# Rótulos de la figura, más explícitos que los de DEMANDAS (2026-10-08, referato de la novena corrida, R3 c).
ROT_DEM <- c(b = "% en primera preferencia", a = "la ponen primera y la repiten", d = "puntaje de quienes la ponen primera",
             e = "seleccionados que la tenían primera", e2 = "lista de espera por cupo", f = "no quedan y la repiten primera",
             pp = "número de primeras preferencias (log)")
stopifnot(setequal(names(ROT_DEM), names(DEMANDAS)))
lab_dem <- setNames(paste0(names(DEMANDAS), ": ", ROT_DEM[names(DEMANDAS)]), names(DEMANDAS))
# Los valores de y van con signo menos para que la primera opción (y el lugar 1) queden arriba en cada panel.
dim_df <- bind_rows(
  curva |> transmute(x, panel = "Fecha", y = -match(as.character(fecha), as.character(FECHAS)), opcion = as.character(fecha)),
  curva |> transmute(x, panel = "Oferta", y = -match(oferta, OFERTAS), opcion = oferta),
  curva |> transmute(x, panel = "Demanda", y = -match(demanda, names(DEMANDAS)), opcion = lab_dem[demanda]))
# Solo los lugares que ocupa QF en alguna especificación, para no dejar filas vacías.
lugares <- sort(unique(c(curva$r_demanda, curva$r_oferta, curva$r_matricula))); stopifnot(all(1:3 %in% lugares))
etq <- bind_rows(data.frame(panel = "Lugar de QF", y = -seq_along(lugares), opcion = paste("lugar", lugares)),
                 data.frame(panel = "Fecha", y = -seq_along(FECHAS), opcion = as.character(FECHAS)),
                 data.frame(panel = "Oferta", y = -seq_along(OFERTAS), opcion = OFERTAS),
                 data.frame(panel = "Demanda", y = -seq_along(DEMANDAS), opcion = unname(lab_dem)))
lug_df <- curva |> select(x, cumple, demanda = r_demanda, oferta = r_oferta, matricula = r_matricula) |>
  pivot_longer(c(demanda, oferta, matricula), names_to = "eslabon", values_to = "y") |>
  mutate(y = -match(y, lugares), panel = "Lugar de QF", eslabon = factor(eslabon, c("demanda", "oferta", "matricula"), c("demanda", "oferta", "matrícula")))
# Los tres eslabones de una misma especificación se corren un poco en x para que no se tapen cuando comparten lugar.
lug_df <- lug_df |> mutate(x = x + c(demanda = -0.25, oferta = 0, matrícula = 0.25)[as.character(eslabon)])
paneles <- c("Lugar de QF", "Fecha", "Oferta", "Demanda")
lug_df$panel <- factor(lug_df$panel, paneles); dim_df$panel <- factor(dim_df$panel, paneles); etq$panel <- factor(etq$panel, paneles)
pc <- ggplot() +
  geom_hline(data = data.frame(panel = factor("Lugar de QF", paneles), y = -2.5), aes(yintercept = y), linetype = "dashed", color = "grey40") +
  geom_point(data = lug_df, aes(x, y, shape = eslabon, color = cumple), size = 1.6) +
  geom_point(data = dim_df, aes(x, y), color = "grey25", size = 1.3, shape = 15) +
  geom_text(data = etq, aes(x = 0, y = y, label = opcion), hjust = 1, size = 3) +
  scale_color_manual(values = c(`TRUE` = "#B22222", `FALSE` = "grey70"), labels = c(`TRUE` = "se cumple", `FALSE` = "no se cumple"), name = "Cadena de QF") +
  scale_shape_manual(values = c(demanda = 16, oferta = 17, `matrícula` = 15), name = "Eslabón") +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y") +
  scale_x_continuous(limits = c(-27, nrow(curva) + 1), breaks = NULL) +
  scale_y_continuous(breaks = NULL, expand = expansion(add = 0.6)) +
  labs(x = "Especificaciones, ordenadas por el nivel de la cadena de QF", y = NULL) +
  theme_minimal(base_size = 10) + theme(panel.grid = element_blank(), strip.text.y = element_text(angle = 0, face = "bold"),
                                        panel.spacing.y = unit(0.9, "lines"), panel.border = element_rect(fill = NA, color = "grey85"),
                                        legend.position = "top")
# La explicación de los paneles va en la leyenda del manuscrito (Figura A1) y en la consulta 40.
ggsave("output/figuras/cadena_curva_especificaciones.png", pc, width = 9, height = 6.5, dpi = 250)

# ==============================================================================================================
# 4. Parte A en el universo de 50
# ==============================================================================================================
cat("\nCorriendo los eslabones del universo (unos 950 SDID)...\n")
EdU <- lapply(setNames(names(DEMANDAS), names(DEMANDAS)), function(m) {
  s <- serie_dem(bat$universo, m, U); stopifnot(qf_g %in% s$carrera); cat("  demanda", m, "\n")
  efectos(s, intersect(U, unique(s$carrera)), qf_g, 2015) })
datos_ofeU <- list(instituciones = instU, programas = progU, cupos = cupU)
EoU <- list(); for (o in OFERTAS) for (f in FECHAS) { cat("  oferta", o, f, "\n")
  EoU[[paste(o, f)]] <- efectos(datos_ofeU[[o]], intersect(U, unique(datos_ofeU[[o]]$carrera)), qf_g, f) }
EmU <- lapply(setNames(FECHAS, FECHAS), function(f) { cat("  matrícula", f, "\n"); efectos(matU, U, qf_g, f) })
T_demU <- lapply(EdU, tabla_eslabon, foco = qf_g); T_ofeU <- lapply(EoU, tabla_eslabon, foco = qf_g); T_matU <- lapply(EmU, tabla_eslabon, foco = qf_g)
# Guardas: 1ch (2, 2 y 2 de 50; cupos 4 de 50) y 1ce (instituciones 7 de 50).
stopifnot(lugar_de(T_demU$b, qf_g) == 2, lugar_de(T_ofeU$`programas 2018`, qf_g) == 2, lugar_de(T_matU$`2018`, qf_g) == 2,
          lugar_de(T_ofeU$`instituciones 2018`, qf_g) == 7)
if (T_ofeU$`cupos 2018`$n[1] == 50) stopifnot(lugar_de(T_ofeU$`cupos 2018`, qf_g) == 4)
cat("Guarda: el universo reproduce 1ch y 1ce (plan A, programas y matrícula 2 de 50; instituciones 7; cupos",
    lugar_de(T_ofeU$`cupos 2018`, qf_g), "de", T_ofeU$`cupos 2018`$n[1], ")\n")
tablas_univ <- function(s) list(demanda = T_demU[[s$demanda]], oferta = T_ofeU[[paste(s$oferta, s$fecha)]], matricula = T_matU[[as.character(s$fecha)]])
AU <- afinar(specs3, tablas_univ, top = 5, foco = qf_g, unidades = U)
imprime_afinado(AU, "Secundario 5: universo de 50, tres eslabones, 63 especificaciones", qf_g)

# ==============================================================================================================
# 5. Parte B: la cadena real con las ventanas de la ley fingida
# ==============================================================================================================
demP_b <- serie_dem(bat$pool, "b", pool)
espejo <- function(nombre, anios) {
  T <- list(demanda = tabla_eslabon(efectos(demP_b |> filter(anio %in% anios), pool, qf, 2015), qf),
            programas = tabla_eslabon(efectos(progP |> filter(anio %in% anios), pool, qf, 2018), qf),
            matricula = tabla_eslabon(efectos(matP |> filter(anio %in% anios), pool, qf, 2018), qf))
  bind_rows(lapply(names(T), function(k) data.frame(espejo = nombre, eslabon = k, efecto_QF = round(T[[k]]$ef[T[[k]]$carrera == qf], 3),
                                                     lugar = lugar_de(T[[k]], qf), ajuste = ajuste_de(T[[k]], qf)))) |>
    mutate(pasa = lugar <= 2 & ajuste <= 12)
}
B <- bind_rows(espejo("Ley fingida en 2009 (2012-2019)", 2012:2019), espejo("Ley fingida en 2010 (2011-2018)", 2011:2018))
cat("\n=== PARTE B: la cadena real con las ventanas de cada ley fingida (pool, programas, \"plan A\") ===\n"); print(B, row.names = FALSE)
Bc <- B |> group_by(espejo) |> summarise(se_cumple = all(pasa), lugares = paste(lugar, collapse = ", "), .groups = "drop")
print(as.data.frame(Bc), row.names = FALSE)
cat("Lectura: con las ventanas de la ley fingida en que la cadena real SE CUMPLE, esa ley fingida tenía potencia y su fracaso informa.\n")

# ==============================================================================================================
# 6. Parte C: el ingreso como residuo de la reversión, con QF fuera de las rectas de los placebos
# ==============================================================================================================
rv <- readRDS("data/processed/reversion_ingreso_1er_anio.rds")$principal |> mutate(carrera = normaliza(carrera))
stopifnot(nrow(rv) == 17, qf %in% rv$carrera)
resC <- setNames(sapply(rv$carrera, function(cc) {
  d <- rv |> filter(!carrera %in% unique(c(cc, qf)))
  f <- lm(rebote ~ caida, data = d)
  rv$rebote[rv$carrera == cc] - unname(predict(f, rv[rv$carrera == cc, ]))
}), rv$carrera)
stopifnot(abs(resC[[qf]] - rv$resid[rv$carrera == qf]) < 1e-10, round(resC[[qf]], 3) == 0.162)
T_res <- tabla_eslabon(list(ef = resC, pre = NULL), qf)
o <- sort(resC, decreasing = TRUE)
pC <- max(lugar_de(T_res, qf) / 17, lugar_de(T_demP$b, qf) / 18, lugar_de(T_ofeP$`programas 2018`, qf) / 18, lugar_de(T_matP$`2018`, qf) / 18)
cat(sprintf("\n=== PARTE C: residuo de la reversión con QF fuera de las rectas de los placebos ===\nQF %+.3f, lugar %d de 17; siguen %s\n",
            resC[[qf]], lugar_de(T_res, qf), paste(sprintf("%s %+.3f", corto(names(o)[2:4]), o[2:4]), collapse = "; ")))
cat(sprintf("p de la cadena con ese estadístico en el ingreso (especificación del paper): %.3f\n", pC))

# ==============================================================================================================
# 7. Parte D: matrícula de QF de 2018-2019 en programas que no existían en 2017 (descriptivo)
# ==============================================================================================================
raw <- readRDS("data/processed/mineduc_primer_anio_programas_2007_2019.rds")
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
rq <- raw |> left_join(mapa, by = "nomb_carrera") |> filter(carrera == qf) |> group_by(anio, cod_inst, nomb_inst, region) |>
  summarise(n = sum(n), .groups = "drop")
act17 <- rq |> filter(anio == 2017, n >= 5) |> distinct(cod_inst, region)
gapm <- EmP$`2018`$gap[[qf]]
D <- bind_rows(lapply(2018:2019, function(t) {
  tot <- sum(rq$n[rq$anio == t]); nuevos <- rq |> filter(anio == t) |> anti_join(act17, by = c("cod_inst", "region"))
  extra <- tot * (1 - exp(-gapm[[as.character(t)]]))
  data.frame(anio = t, matricula = tot, contrafactual = round(tot - extra), sobre_contrafactual = round(extra),
             en_programas_nuevos = sum(nuevos$n), resto_sobre_contrafactual = round(extra) - sum(nuevos$n),
             programas_nuevos = paste(unique(substr(normaliza(nuevos$nomb_inst), 1, 24)), collapse = "; "))
}))
stopifnot(D$matricula == c(1338, 1539), D$sobre_contrafactual == c(319, 490))
cat("\n=== PARTE D: matrícula de QF en programas que no existían en 2017 (descriptivo) ===\n"); print(D, row.names = FALSE)
cat("Comparación: 1ae registra 244 matrículas de 2018 en programas que no existían el año anterior.\n")

saveRDS(list(A3 = A3[c("specs", "R", "Q", "N", "Q_foco", "cuenta", "p", "resiste", "lugar_F", "pF")],
             A4 = A4[c("specs", "R", "Q", "N", "Q_foco", "cuenta", "p", "resiste", "lugar_F", "pF")],
             AU = AU[c("specs", "R", "Q", "N", "Q_foco", "cuenta", "p", "resiste", "lugar_F", "pF")],
             curva = curva, cupos_pool = cup_res, cupos_pool_p = cup_p, parte_B = B, parte_B_cadena = Bc,
             parte_C = list(residuos = resC, lugar = lugar_de(T_res, qf), p_cadena = pC), parte_D = D,
             tablas_pool = list(demanda = T_demP, oferta = T_ofeP, matricula = T_matP, ingreso = T_ing),
             tablas_universo = list(demanda = T_demU, oferta = T_ofeU, matricula = T_matU)),
        "data/processed/cadena_placebos_afinados.rds")
cat("\n[figura] output/figuras/cadena_curva_especificaciones.png\n[guardado] data/processed/cadena_placebos_afinados.rds\n")
