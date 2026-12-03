# ==============================================================================
# 129_medidas_ingreso_y_demanda.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_medidas_ingreso_y_demanda.md (2026-10-10, 0a21a34).
# Responde a los cuatro análisis con prioridad de la décima corrida (R1.2, R2.2, R1.3, R2.1) y a la opción en pesos
# constantes del referato externo de Gemini.
#   Parte A: el ingreso al primer año con una sola fuente (las doce carreras de los informes del SIES).
#   Parte B: B1 frente a las diez carreras del informe de salud; B2 el cambio de la razón de QF separado en su ingreso y la
#            mediana de las demás, en pesos constantes (IPC del INE); B3 el lugar de QF por el cambio de su propio ingreso.
#   Parte C: el residuo de la reversión (1ag) en el universo, con el punto de 2009 de Futuro Laboral.
#   Parte D: la fracción en primera preferencia con el período posterior 2015-2017.
#
# PRECISIONES DE IMPLEMENTACIÓN, FIJADAS ANTES DE CALCULAR NINGUNA RAZÓN (2026-10-10):
#   - Bases de precios, de las metodologías y planillas de cada edición: 2015-2016 en pesos de octubre de 2015 (fichas y nota
#     metodológica del buscador); 2017-2018 de septiembre de 2017 (encabezado de la planilla); 2019-2020 de septiembre de 2019
#     y 2020-2021 de septiembre de 2020 (metodologías). IPC: serie histórica empalmada del INE, diciembre de 2009 a la fecha
#     (data/raw/ine_ipc/, descargada el 2026-10-10). Las cuatro ediciones están documentadas, así que B2 las usa todas.
#   - B2 usa la forma logarítmica exacta: con las tres ediciones posteriores, el promedio del log de la razón cambia en el
#     promedio del log del ingreso real de QF menos el promedio del log de la mediana real de las demás. Se informa junto al
#     cambio de 1t (log del promedio de las razones), que difiere en poco.
#   - Parte C, el punto de 2009: para las diecisiete del pool, el del script 57 (verificado con las páginas institucionales).
#     Para las demás, la ficha de Futuro Laboral con el mismo nombre, o con la tabla uno a uno: Antropología = "Antropología y
#     Arqueología" (Arqueología no es carrera del universo) y Biología Marina y Ecología Marina = "Biología y Ecología Marina".
#     Administración Pública queda fuera: su grupo de 2009 la junta con Ciencias Políticas, otra carrera del universo. Las
#     fichas no dicen el tipo de institución; las carreras fuera del pool con una sola ficha entran marcadas ("tipo no
#     verificado"). Las que tienen dos fichas y ninguna página institucional (Administración Turística y Hotelera, Diseño
#     Gráfico, Diseño Industrial, Trabajo Social) no se pueden asignar sin mirar los montos: quedan fuera de la versión
#     principal y se informan con cada una de sus dos fichas, una carrera a la vez. La versión sin las marcadas es el pool
#     de diecisiete, es decir, 1ag.
#   - Parte C, la recta: la de 1ag (para cada carrera, MCO del alza sobre la caída con todas las demás). Se informa además, sin
#     lectura, la variante de 1cn con QF fuera de las rectas de los placebos.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(synthdid)})

qf_g <- "Química y Farmacia"; qf <- "QUIMICA Y FARMACIA"
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50)
POOL17 <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología", "Fonoaudiología", "Terapia Ocupacional",
            "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
            "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología", "Medicina Veterinaria")
pool18 <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL", "INGENIERIA CIVIL INDUSTRIAL",
            "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA", "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA",
            "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA", "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR",
            "INGENIERIA EN CONSTRUCCION")
normaliza <- function(x) {
  x <- toupper(trimws(x)); de <- c("Á", "É", "Í", "Ó", "Ú", "Ñ", "Ü"); a <- c("A", "E", "I", "O", "U", "N", "U")
  for (i in seq_along(de)) x <- gsub(de[i], a[i], x, fixed = TRUE)
  x
}
stopifnot(setequal(normaliza(POOL17), setdiff(pool18, "DERECHO")))
corto <- function(x) substr(x, 1, 26)
lugar_en <- function(v, nombres, cc) sum(v >= v[nombres == cc])

# ==============================================================================================================
# 1. Insumos del ingreso: los del script 124 (antes = edición 2015-2016; después = 2017-2018, 2019-2020, 2020-2021)
# ==============================================================================================================
s124 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")
obs <- bind_rows(s124$previo, s124$despues) |> filter(momento %in% c("antes", "después"))
UI <- sort(s124$previo$carrera); stopifnot(length(UI) == 34)
inf <- read.csv2("data/raw/sies_reportes/reportes_sies_2016_ingresos_universidades.csv", encoding = "UTF-8")
stopifnot(nrow(inf) == 12, all(inf$carrera %in% UI))
INF12 <- inf$carrera; SALUD10 <- inf$carrera[str_detect(inf$fuente, "N5 Salud")]
stopifnot(length(SALUD10) == 10, qf_g %in% SALUD10, qf_g %in% INF12)
cat("Fuente del punto 2012-2014 de QF:", inf$fuente[inf$carrera == qf_g], "\n")
cat("Carreras de los informes (12):", paste(INF12, collapse = "; "), "\n")
cat("Las cinco del pool con ficha:", paste(setdiff(POOL17, INF12), collapse = "; "), "\n")
# Guarda: los montos del informe son los del script 48.
o48 <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")$obs |> filter(momento == "justo antes")
chk48 <- inner_join(inf |> select(carrera, ing1_inf = ingreso_1er_anio), o48 |> select(carrera, ing1), by = "carrera")
stopifnot(nrow(chk48) == 12, all(chk48$ing1 == chk48$ing1_inf))

cambio_de <- function(unidades, estad = median) {
  o <- obs |> filter(carrera %in% unidades)
  ok <- o |> count(carrera) |> filter(n == n_distinct(o$edicion)) |> pull(carrera)
  o <- o |> filter(carrera %in% ok) |> group_by(edicion) |>
    mutate(r = sapply(seq_along(ing1), function(i) ing1[i] / estad(ing1[-i]))) |> ungroup()
  o |> mutate(b = ifelse(momento == "antes", "pre", "post")) |> group_by(carrera, b) |> summarise(m = mean(r), .groups = "drop") |>
    pivot_wider(names_from = b, values_from = m) |> mutate(cambio = log(post / pre)) |> arrange(desc(cambio))
}
lugar_cb <- function(cb, cc) sum(cb$cambio >= cb$cambio[cb$carrera == cc])
fila_cb <- function(cb, cc) cb[cb$carrera == cc, ]

# Guardas: 1t con las diecisiete y 1cs con las 34.
g1t <- cambio_de(POOL17); q <- fila_cb(g1t, qf_g)
stopifnot(nrow(g1t) == 17, round(q$cambio, 3) == 0.174, lugar_cb(g1t, qf_g) == 1, round(q$pre, 3) == 1.282, round(q$post, 3) == 1.525)
gU <- cambio_de(UI); stopifnot(nrow(gU) == 34, round(fila_cb(gU, qf_g)$cambio, 3) == 0.093, lugar_cb(gU, qf_g) == 3)
cat("Guardas: 1t (QF +0,174, 1 de 17, razón 1,282 y 1,525) y 1cs (QF +0,093, 3 de 34); montos de los informes iguales al script 48\n")

# ==============================================================================================================
# 2. Parte A: una sola fuente
# ==============================================================================================================
cbA <- cambio_de(INF12); lA <- lugar_cb(cbA, qf_g)
cat(sprintf("\n=== PARTE A: las doce carreras de los informes del SIES ===\nQF %+.3f (razón %.3f antes, %.3f después), lugar %d de %d -> %s\n",
            fila_cb(cbA, qf_g)$cambio, fila_cb(cbA, qf_g)$pre, fila_cb(cbA, qf_g)$post, lA, nrow(cbA), ifelse(lA <= 2, "SE CUMPLE", "NO SE CUMPLE")))
print(as.data.frame(cbA |> mutate(carrera = corto(carrera), across(c(pre, post, cambio), ~ round(.x, 3)))), row.names = FALSE)

# ==============================================================================================================
# 3. Parte B
# ==============================================================================================================
cbB1 <- cambio_de(SALUD10); lB1 <- lugar_cb(cbB1, qf_g)
cat(sprintf("\n=== PARTE B1: las diez carreras del informe de salud ===\nQF %+.3f (razón %.3f antes, %.3f después), lugar %d de %d -> %s\n",
            fila_cb(cbB1, qf_g)$cambio, fila_cb(cbB1, qf_g)$pre, fila_cb(cbB1, qf_g)$post, lB1, nrow(cbB1), ifelse(lB1 <= 2, "SE CUMPLE", "NO SE CUMPLE")))
print(as.data.frame(cbB1 |> mutate(carrera = corto(carrera), across(c(pre, post, cambio), ~ round(.x, 3)))), row.names = FALSE)

# IPC del INE y base de cada edición.
ipc <- read.csv2("data/raw/ine_ipc/serie_historica_empalmada_ipc_dic2009_a_la_fecha.csv", fileEncoding = "latin1", check.names = FALSE)
names(ipc)[1:3] <- c("anio", "mes", "indice")
BASE <- tribble(~edicion, ~anio, ~mes, "2015-2016", 2015, 10, "2017-2018", 2017, 9, "2019-2020", 2019, 9, "2020-2021", 2020, 9) |>
  left_join(ipc |> select(anio, mes, indice), by = c("anio", "mes"))
stopifnot(nrow(BASE) == 4, !anyNA(BASE$indice))
cat("\nIPC (serie empalmada del INE) en la base de cada edición:\n"); print(as.data.frame(BASE), row.names = FALSE)
real <- obs |> inner_join(BASE |> select(edicion, P = indice), by = "edicion") |> mutate(y = ing1 / P)

# B2: la razón de QF frente a las demás del pool, separada.
med_otras <- function(d, unidades, cc) d |> filter(carrera %in% setdiff(unidades, cc)) |> group_by(edicion) |> summarise(m = median(y), .groups = "drop")
partes_de <- function(unidades, cc) {
  d <- real |> filter(carrera %in% unidades)
  x <- d |> filter(carrera == cc) |> select(edicion, momento, yq = y) |> inner_join(med_otras(d, unidades, cc), by = "edicion")
  x0 <- x |> filter(momento == "antes"); x1 <- x |> filter(momento == "después"); stopifnot(nrow(x0) == 1, nrow(x1) == 3)
  list(por_edicion = x1 |> transmute(edicion, qf = log(yq / x0$yq), mediana = log(m / x0$m), razon = qf - mediana),
       qf = mean(log(x1$yq / x0$yq)), mediana = mean(log(x1$m / x0$m)))
}
B2 <- partes_de(POOL17, qf_g)
cat(sprintf("\n=== PARTE B2: la razón de QF frente a la mediana de las otras dieciséis, en pesos constantes ===\n"))
cat(sprintf("Ingreso real de QF: %+.3f log (%+.1f%%). Mediana real de las demás: %+.3f log (%+.1f%%). Diferencia (promedio del log de la razón): %+.3f; cambio de 1t: %+.3f\n",
            B2$qf, 100 * (exp(B2$qf) - 1), B2$mediana, 100 * (exp(B2$mediana) - 1), B2$qf - B2$mediana, fila_cb(g1t, qf_g)$cambio))
print(as.data.frame(B2$por_edicion |> mutate(across(where(is.numeric), ~ round(.x, 3)))), row.names = FALSE)
cat("Lectura fijada:", ifelse(B2$mediana < 0, "la mediana de las demás baja: la razón sube también por eso.",
                              "la mediana de las demás no baja: el alza de la razón viene del ingreso de QF."), "\n")

# B3: el cambio del propio ingreso (real), pool y universo.
propio_de <- function(unidades) real |> filter(carrera %in% unidades) |> group_by(carrera) |>
  summarise(pre = y[momento == "antes"], post = mean(y[momento == "después"]), nom = log(mean(ing1[momento == "después"]) / ing1[momento == "antes"]),
            .groups = "drop") |> mutate(cambio = log(post / pre)) |> arrange(desc(cambio))
B3 <- propio_de(POOL17); B3U <- propio_de(UI)
lB3 <- lugar_cb(B3, qf_g); lB3n <- sum(B3$nom >= B3$nom[B3$carrera == qf_g])
cat(sprintf("\n=== PARTE B3: el cambio del propio ingreso real ===\nPool: QF %+.3f, lugar %d de %d (en pesos corrientes, lugar %d). Universo: QF lugar %d de %d\n",
            fila_cb(B3, qf_g)$cambio, lB3, nrow(B3), lB3n, lugar_cb(B3U, qf_g), nrow(B3U)))
print(as.data.frame(head(B3, 6) |> mutate(carrera = corto(carrera), across(c(cambio, nom), ~ round(.x, 3))) |> select(carrera, cambio, nom)), row.names = FALSE)

# ==============================================================================================================
# 4. Parte C: el residuo de la reversión en el universo
# ==============================================================================================================
DIR <- "data/raw/futurolaboral_wayback/edicion_dic2010"
ENT <- c("&aacute;" = "á", "&eacute;" = "é", "&iacute;" = "í", "&oacute;" = "ó", "&uacute;" = "ú", "&ntilde;" = "ñ",
         "&Aacute;" = "Á", "&Eacute;" = "É", "&Iacute;" = "Í", "&Oacute;" = "Ó", "&Uacute;" = "Ú", "&nbsp;" = " ")
decode <- function(x) { for (k in names(ENT)) x <- gsub(k, ENT[[k]], x, fixed = TRUE); x }
leer_txt <- function(f) paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
fichas <- lapply(list.files(file.path(DIR, "fichas_grafico1_2011"), "^g1_[0-9]+[.]html$", full.names = TRUE), function(f) {
  t <- leer_txt(f); nm <- str_squish(decode(str_match(t, "carrera:([^<]+)")[, 2])); v1 <- str_match(t, "g1_1er_ano:[^0-9]*([0-9]+)")[, 2]
  if (is.na(nm) || is.na(v1)) return(NULL)
  tibble(archivo = basename(f), carrera_fl = nm, ing1 = as.numeric(v1), oct2010 = str_detect(t, "pesos[+ ]a[+ ]Octubre[+ ]2010"))
}) |> bind_rows() |> distinct(carrera_fl, ing1, .keep_all = TRUE)
stopifnot(all(fichas$oct2010))
p57 <- readRDS("data/processed/ingreso_1er_anio_punto_2009.rds")$punto2009; stopifnot(setequal(p57$carrera, POOL17))
TABLA <- c("Antropología" = "Antropología y Arqueología", "Biología Marina y Ecología Marina" = "Biología y Ecología Marina")
stopifnot(!"Arqueología" %in% U, "Ciencias Políticas" %in% U)
DOS <- c("Administración Turística y Hotelera", "Diseño Gráfico", "Diseño Industrial", "Trabajo Social")
otras34 <- setdiff(UI, c(POOL17, "Administración Pública"))
asig <- bind_rows(lapply(otras34, function(cc) {
  nm <- if (cc %in% names(TABLA)) TABLA[[cc]] else cc; f <- fichas |> filter(carrera_fl == nm)
  tibble(carrera = cc, nombre_2009 = nm, n_fichas = nrow(f))
}))
cat("\n=== PARTE C: asignación del punto de 2009 (fuera del pool) ===\n"); print(as.data.frame(asig), row.names = FALSE)
stopifnot(setequal(asig$carrera[asig$n_fichas == 2], DOS), all(asig$n_fichas[!asig$carrera %in% DOS] %in% 0:1))
una <- asig |> filter(n_fichas == 1)
p2009 <- bind_rows(p57 |> transmute(carrera, ing1_2009 = ing1, marcada = FALSE),
                   una |> left_join(fichas, by = c("nombre_2009" = "carrera_fl")) |> transmute(carrera, ing1_2009 = ing1, marcada = TRUE))
sin2009 <- setdiff(UI, c(p2009$carrera, DOS))
cat(sprintf("Con el punto de 2009 en la versión principal: %d carreras (%d del pool, %d marcadas). Sin punto: %s. Con dos fichas: %s\n",
            nrow(p2009), sum(!p2009$marcada), sum(p2009$marcada), paste(sin2009, collapse = "; "), paste(DOS, collapse = "; ")))

residuos <- function(p9, qf_fuera = FALSE) {
  S <- p9$carrera
  r9 <- p9 |> mutate(r0 = sapply(seq_along(ing1_2009), function(i) ing1_2009[i] / median(ing1_2009[-i]))) |> select(carrera, r0)
  cb <- cambio_de(S) |> inner_join(r9, by = "carrera") |> mutate(caida = log(pre / r0), rebote = log(post / pre))
  stopifnot(nrow(cb) == length(S))
  cb$pred <- sapply(seq_len(nrow(cb)), function(j) {
    otras <- cb[-j, ]; if (qf_fuera && cb$carrera[j] != qf_g) otras <- otras |> filter(carrera != qf_g)
    sum(coef(lm(rebote ~ caida, data = otras)) * c(1, cb$caida[j])) })
  cb |> mutate(resid = rebote - pred, rango = vapply(resid, function(v) sum(resid >= v), numeric(1))) |> arrange(rango)
}
# Guarda: con las diecisiete del pool se reproduce 1ag.
g58 <- residuos(p2009 |> filter(!marcada)); qg <- g58[g58$carrera == qf_g, ]
stopifnot(nrow(g58) == 17, round(qg$resid, 3) == 0.162, qg$rango == 1, round(qg$caida, 3) == -0.127)
cat("Guarda: con el pool se reproduce 1ag (residuo de QF +0,162, 1 de 17; caída -0,127)\n")
if (nrow(p2009) < 20) {
  cat("\nMENOS DE VEINTE CARRERAS CON LOS DOS PUNTOS: la prueba no se informa (criterio).\n"); RC <- NULL
} else {
  RC <- residuos(p2009); nC <- nrow(RC); topC <- floor(0.10 * nC); lC <- RC$rango[RC$carrera == qf_g]
  cat(sprintf("\n=== PARTE C (principal): %d carreras ===\nQF residuo %+.3f, lugar %d de %d (regla: entre las %d primeras) -> %s\n", nC,
              RC$resid[RC$carrera == qf_g], lC, nC, topC, ifelse(lC <= topC, "SE CUMPLE", "NO SE CUMPLE")))
  print(as.data.frame(RC |> mutate(carrera = corto(carrera), across(c(r0, pre, post, caida, rebote, pred, resid), ~ round(.x, 3))) |>
                        select(carrera, r0, pre, post, caida, rebote, resid, rango) |> left_join(p2009 |> transmute(carrera = corto(carrera), marcada), by = "carrera")),
        row.names = FALSE)
  for (cc in c("Trabajo Social", "Artes y Licenciatura en Artes"))
    cat(sprintf("  %s: %s\n", cc, if (cc %in% RC$carrera) sprintf("residuo %+.3f, lugar %d", RC$resid[RC$carrera == cc], RC$rango[RC$carrera == cc]) else "no está en la versión principal"))
  RCq <- residuos(p2009, qf_fuera = TRUE)
  cat(sprintf("Variante de 1cn (QF fuera de las rectas de los placebos), sin lectura: QF lugar %d de %d\n", RCq$rango[RCq$carrera == qf_g], nC))
  # Las de dos fichas, una a la vez, con cada ficha.
  cotas <- bind_rows(lapply(DOS, function(cc) {
    nm <- if (cc %in% names(TABLA)) TABLA[[cc]] else cc; ff <- fichas |> filter(carrera_fl == nm)
    bind_rows(lapply(seq_len(nrow(ff)), function(i) {
      R <- residuos(bind_rows(p2009, tibble(carrera = cc, ing1_2009 = ff$ing1[i], marcada = TRUE)))
      tibble(carrera = cc, ficha = ff$archivo[i], n = nrow(R), lugar_carrera = R$rango[R$carrera == cc], resid_carrera = R$resid[R$carrera == cc],
             lugar_QF = R$rango[R$carrera == qf_g])
    }))
  }))
  cat("\nCarreras con dos fichas, agregadas una a la vez con cada ficha:\n"); print(as.data.frame(cotas |> mutate(resid_carrera = round(resid_carrera, 3))), row.names = FALSE)
  # Sin lectura: la cadena del universo con el residuo en el ingreso.
  tu <- readRDS("data/processed/cadena_placebos_afinados.rds")$tablas_universo
  lr <- function(T) T$r[T$carrera == qf_g] / T$n[T$carrera == qf_g]
  pC <- max(lC / nC, lr(tu$demanda$b), lr(tu$oferta$`programas 2018`), lr(tu$matricula$`2018`))
  cat(sprintf("Sin lectura: p de la cadena del universo con el residuo en el ingreso = %.3f\n", pC))
}

# ==============================================================================================================
# 5. Parte D: la demanda con el período posterior 2015-2017
# ==============================================================================================================
sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
efectos <- function(dat, unidades, foco, inicio) {
  dat <- dat |> filter(carrera %in% unidades); otras <- setdiff(unidades, foco)
  r <- c(setNames(list(sdid(dat, foco, otras, inicio)), foco), setNames(lapply(otras, function(d) sdid(dat, d, setdiff(otras, d), inicio)), otras))
  list(ef = sapply(r, `[[`, "att"), pre = sapply(r, `[[`, "pre"), gap = lapply(r, `[[`, "gap"))
}
tabla_eslabon <- function(E, foco) {
  ef <- E$ef; n <- length(ef)
  fit <- if (is.null(E$pre)) rep(NA_real_, n) else vapply(E$pre, function(v) sum(E$pre <= v), numeric(1))
  data.frame(carrera = names(ef), ef = unname(ef), r = vapply(ef, function(v) sum(ef >= v), numeric(1)),
             fit = unname(fit), n = n, z = unname(ef) / sd(ef[names(ef) != foco]), row.names = NULL)
}
bat <- readRDS("data/processed/demre_bateria_pool_universo.rds")
sP <- bat$pool |> filter(medida == "b") |> select(carrera, anio, valor); sU <- bat$universo |> filter(medida == "b") |> select(carrera, anio, valor)
stopifnot(nrow(sP) == 18 * 13, nrow(sU) == 50 * 13)
s119 <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- s119$tablas_pool; tu <- s119$tablas_universo
# Guarda: con el período completo se reproducen las tablas del 119 (Cuadro 2).
TP19 <- tabla_eslabon(efectos(sP, pool18, qf, 2015), qf); TU19 <- tabla_eslabon(efectos(sU, U, qf_g, 2015), qf_g)
cmp <- function(A, B) { m <- inner_join(A, B, by = "carrera"); nrow(m) == nrow(A) && max(abs(m$ef.x - m$ef.y)) < 1e-8 && all(m$fit.x == m$fit.y) }
stopifnot(cmp(TP19, tp$demanda$b), cmp(TU19, tu$demanda$b), TP19$r[TP19$carrera == qf] == 1, TU19$r[TU19$carrera == qf_g] == 2)
cat("\nGuarda: con 2015-2019 se reproducen las tablas de la demanda del 119 (QF 1 de 18 y 2 de 50)\n")
TP17 <- tabla_eslabon(efectos(sP |> filter(anio <= 2017), pool18, qf, 2015), qf)
TU17 <- tabla_eslabon(efectos(sU |> filter(anio <= 2017), U, qf_g, 2015), qf_g)
fq <- function(T, cc) T[T$carrera == cc, ]
dP <- fq(TP17, qf); dU <- fq(TU17, qf_g)
cumpleP <- dP$r <= 2 && dP$fit <= floor(2 * 18 / 3); cumpleU <- dU$r <= 5 && dU$fit <= floor(2 * 50 / 3)
cat(sprintf("\n=== PARTE D: fracción en primera preferencia, posterior 2015-2017 ===\nPool: QF %+.2f puntos, lugar %d de 18, ajuste %d -> %s\nUniverso: QF %+.2f, lugar %d de 50, ajuste %d -> %s\n",
            dP$ef, dP$r, dP$fit, ifelse(cumpleP, "SE CUMPLE", "NO SE CUMPLE"), dU$ef, dU$r, dU$fit, ifelse(cumpleU, "SE CUMPLE", "NO SE CUMPLE")))
cat("Pool, las primeras:\n"); print(as.data.frame(TP17 |> arrange(r) |> head(6) |> mutate(carrera = corto(carrera), ef = round(ef, 2), z = round(z, 2))), row.names = FALSE)
cat("Universo, las primeras:\n"); print(as.data.frame(TU17 |> arrange(r) |> head(8) |> mutate(carrera = corto(carrera), ef = round(ef, 2), z = round(z, 2))), row.names = FALSE)
lr2 <- function(T, cc) T$r[T$carrera == cc] / T$n[T$carrera == cc]
pD_pool <- max(lr2(tp$ingreso$`1t`, qf), dP$r / 18, lr2(tp$oferta$`programas 2018`, qf), lr2(tp$matricula$`2018`, qf))
pD_univ3 <- max(dU$r / 50, lr2(tu$oferta$`programas 2018`, qf_g), lr2(tu$matricula$`2018`, qf_g))
pD_univ4 <- max(pD_univ3, 3 / 34)
cat(sprintf("p de la cadena con esta demanda: pool %.3f; universo %.3f con tres eslabones y %.3f con cuatro\n", pD_pool, pD_univ3, pD_univ4))

saveRDS(list(base_precios = BASE, parteA = cbA, parteB1 = cbB1, parteB2 = B2, parteB3 = B3, parteB3_universo = B3U,
             asignacion_2009 = asig, punto2009 = p2009, parteC = RC, parteC_qf_fuera = if (exists("RCq")) RCq else NULL,
             parteC_cotas = if (exists("cotas")) cotas else NULL, parteC_p = if (exists("pC")) pC else NA,
             residuo_pool = g58, parteD_pool = TP17, parteD_universo = TU17, parteD_p = c(pool = pD_pool, universo3 = pD_univ3, universo4 = pD_univ4)),
        "data/processed/medidas_ingreso_y_demanda.rds")
cat("\n[guardado] data/processed/medidas_ingreso_y_demanda.rds\n")
