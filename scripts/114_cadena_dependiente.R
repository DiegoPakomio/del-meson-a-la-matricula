# ==============================================================================
# 114_cadena_dependiente.R
# La cadena con cada eslabón como dependiente del anterior (parte 2 del criterio).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_universo_programas.md (commit 13fa372).
# DECLARADO POSTERIOR a 1ce. Universo de 50 carreras, 2007-2019. D = "plan A" (pp); P = log del número de
# programas (carrera x institución x región de la sede, al menos cinco estudiantes; script 113); M = log de la
# matrícula de primer año.
#   Oferta:    P(c,t) = a(c) + g(t) + b1 D(t-1) + b2 D(t-2) + b3 D(t-3) + b4 D(t-4) + e,  t = 2011-2019
#   Matrícula: M(c,t) = a(c) + g(t) + d P(c,t) + h0 D(t) + h1 D(t-1) + h2 D(t-2) + e,     t = 2009-2019
# Estimadas con las 49 carreras sin QF, errores agrupados por carrera (HC1, t con G - 1 grados de libertad).
# Lecturas fijadas:
#  - Rezago: APOYA LA FECHA si b2 + b3 + b4 > 0 con p < 0,10 y b1 no es el mayor de los cuatro; CONTRADICE si b1
#    es el mayor y significativo al 10%; NO INFORMA si ningún coeficiente ni la suma es significativo.
#  - QF: residuo (cambio observado de P entre 2011-2014 y 2018-2019 menos el que predicen su demanda y los efectos
#    de año, con coeficientes estimados sin ella) entre los cinco mayores de 50 = abrió más de lo que su demanda
#    predice; entre los cinco menores = menos; en otro caso, sus programas son los que su demanda predice.
#  - Descriptivo: para las carreras sobre QF en programas (script 113), la fracción de su aumento que explica su
#    propia demanda.
# Sensibilidad: demanda como log de las primeras preferencias (universidades con la carrera los 13 años); rezagos
# de uno a tres años.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(sandwich)})

qf <- "Química y Farmacia"; anios <- 2007:2019
su <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
cp <- readRDS("data/processed/cadena_universo_programas.rds")
U <- sort(unique(su$carrera)); stopifnot(length(U) == 50)

# Primeras preferencias (sensibilidad): universidades con la carrera en el DEMRE los 13 años.
mp <- readRDS("data/processed/mapeo_demre_genericas.rds")$mapeo
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
bal <- mp |> filter(generica %in% U) |> distinct(generica, u, anio) |> group_by(generica, u) |> filter(n_distinct(anio) == 13) |>
  ungroup() |> distinct(generica, u)
pp <- mp |> semi_join(bal, by = c("generica", "u")) |> distinct(anio, cod, generica) |>
  inner_join(dp |> select(anio, cod, post_primera), by = c("anio", "cod")) |>
  group_by(carrera = generica, anio) |> summarise(PP = log(sum(post_primera)), .groups = "drop")
stopifnot(nrow(pp) == 650, all(is.finite(pp$PP)))

pan <- su |> pivot_wider(names_from = eslabon, values_from = valor) |> transmute(carrera, anio, D = demanda, M = matricula) |>
  left_join(cp$series_programas |> select(carrera, anio, P = valor), by = c("carrera", "anio")) |>
  left_join(pp, by = c("carrera", "anio")) |> arrange(carrera, anio)
stopifnot(nrow(pan) == 650, !anyNA(pan))
con_rezagos <- function(d, v) d |> group_by(carrera) |> mutate(across(all_of(v), list(l1 = ~ lag(.x, 1), l2 = ~ lag(.x, 2), l3 = ~ lag(.x, 3), l4 = ~ lag(.x, 4)))) |> ungroup()
pan <- con_rezagos(pan, c("D", "PP"))

ajusta <- function(dat, y, x, tmin) {
  d <- dat |> filter(anio >= tmin)
  m <- lm(as.formula(paste(y, "~", paste(x, collapse = " + "), "+ factor(carrera) + factor(anio)")), data = d)
  V <- vcovCL(m, cluster = ~carrera, type = "HC1"); G <- n_distinct(d$carrera)
  b <- coef(m)[x]; se <- sqrt(diag(V)[x]); p <- 2 * pt(-abs(b / se), df = G - 1)
  g <- c(0, coef(m)[grep("^factor\\(anio\\)", names(coef(m)))]); names(g) <- sort(unique(d$anio))
  list(m = m, V = V, b = b, se = se, p = p, g = g, G = G, tmin = tmin, x = x)
}
cambio <- function(v, anio, a, b) mean(v[anio %in% b]) - mean(v[anio %in% a])
A0 <- 2011:2014; A1 <- 2018:2019

# --- Ecuación de la oferta y su lectura --------------------------------------------------------------
oferta <- function(dmed = "D", lags = 1:4, sin = qf) {
  x <- paste0(dmed, "_l", lags); ajusta(pan |> filter(!carrera %in% sin), "P", x, 2007 + max(lags))
}
lee_rezago <- function(o) {
  b <- o$b; p <- o$p; w <- as.numeric(seq_along(b) >= 2)
  s <- sum(b * w); ses <- sqrt(as.numeric(t(w) %*% o$V[o$x, o$x] %*% w)); ps <- 2 * pt(-abs(s / ses), df = o$G - 1)
  b1_mayor <- which.max(b) == 1
  lect <- if (b1_mayor && p[1] < 0.10) "CONTRADICE LA FECHA" else if (s > 0 && ps < 0.10 && !b1_mayor) "APOYA LA FECHA" else
          if (all(p >= 0.10) && ps >= 0.10) "NO INFORMA" else "MIXTO (fuera de las tres categorías fijadas)"
  list(suma = s, se_suma = ses, p_suma = ps, lectura = lect,
       tabla = data.frame(rezago = seq_along(b), b = round(b, 4), ee = round(o$se, 4), p = round(p, 3)))
}
O <- oferta(); RO <- lee_rezago(O)
cat(sprintf("=== Ecuación de la oferta (49 carreras sin QF, %d-2019; G = %d) ===\n", O$tmin, O$G)); print(RO$tabla, row.names = FALSE)
cat(sprintf("b2 + b3 + b4 = %.4f (ee %.4f, p = %.3f). LECTURA DEL REZAGO: %s\n", RO$suma, RO$se_suma, RO$p_suma, RO$lectura))

# --- Residuo de cada carrera con coeficientes estimados sin ella (y sin QF) ---------------------------
residuo <- function(c, dmed = "D", lags = 1:4) {
  o <- oferta(dmed, lags, sin = unique(c(qf, c)))
  d <- pan |> filter(carrera == c)
  obs <- cambio(d$P, d$anio, A0, A1); dg <- cambio(o$g[as.character(d$anio)], d$anio, A0, A1)
  dem <- sum(sapply(seq_along(o$x), function(k) o$b[k] * cambio(d[[o$x[k]]], d$anio, A0, A1)))
  data.frame(carrera = c, obs = obs, anio_efecto = dg, demanda = dem, residuo = obs - dg - dem,
             fraccion_demanda = ifelse(abs(obs - dg) > 1e-9, dem / (obs - dg), NA))
}
R <- bind_rows(lapply(U, residuo)) |> mutate(lugar = rank(-residuo, ties.method = "max"))
rq <- R |> filter(carrera == qf)
lect_qf <- if (rq$lugar <= 5) "QF ABRIÓ MÁS DE LO QUE SU DEMANDA PREDICE" else if (rq$lugar >= 46) "QF ABRIÓ MENOS DE LO QUE SU DEMANDA PREDICE" else
           "LOS PROGRAMAS DE QF SON LOS QUE SU DEMANDA PREDICE"
cat(sprintf("\n=== QF fuera de la muestra: cambio de P entre 2011-2014 y 2018-2019 ===\nobservado %+.3f = años %+.3f + demanda %+.3f + residuo %+.3f; residuo %d de 50 -> %s\n",
            rq$obs, rq$anio_efecto, rq$demanda, rq$residuo, rq$lugar, lect_qf))
cat("Las diez carreras con mayor parte explicada por su demanda (demanda = suma de b_k por el cambio de D rezagada):\n")
print(R |> arrange(desc(demanda)) |> head(10) |> mutate(across(where(is.numeric) & !lugar, ~ round(.x, 3)), carrera = substr(carrera, 1, 34)), row.names = FALSE)
cat("Las diez con mayor residuo:\n")
print(R |> arrange(desc(residuo)) |> head(10) |> mutate(across(where(is.numeric) & !lugar, ~ round(.x, 3)), carrera = substr(carrera, 1, 34)), row.names = FALSE)

sobre <- names(sort(cp$EU$programas$ef, decreasing = TRUE)); sobre <- sobre[seq_len(which(sobre == qf))]
cat("\nCarreras sobre QF en programas (script 113) y QF: qué parte del aumento relativo explica su demanda\n")
print(R |> filter(carrera %in% sobre) |> mutate(across(where(is.numeric) & !lugar, ~ round(.x, 3))), row.names = FALSE)

# --- Ecuación de la matrícula ------------------------------------------------------------------------
Mq <- ajusta(pan |> filter(carrera != qf), "M", c("P", "D", "D_l1", "D_l2"), 2009)
cat(sprintf("\n=== Ecuación de la matrícula (49 carreras sin QF, 2009-2019) ===\n"))
print(data.frame(variable = Mq$x, coef = round(Mq$b, 4), ee = round(Mq$se, 4), p = round(Mq$p, 3)), row.names = FALSE)
dq <- pan |> filter(carrera == qf)
obsM <- cambio(dq$M, dq$anio, A0, A1); dgM <- cambio(Mq$g[as.character(dq$anio)], dq$anio, A0, A1)
partes <- sapply(Mq$x, function(v) Mq$b[[v]] * cambio(dq[[v]], dq$anio, A0, A1))
cat(sprintf("QF: cambio de M %+.3f = años %+.3f + programas %+.3f + demanda %+.3f + residuo %+.3f\n",
            obsM, dgM, partes[["P"]], sum(partes[-1]), obsM - dgM - sum(partes)))

# --- Sensibilidades ------------------------------------------------------------------------------------
sens <- bind_rows(lapply(list(c("PP", "1:4"), c("D", "1:3"), c("PP", "1:3")), function(s) {
  lags <- eval(parse(text = s[2])); o <- oferta(s[1], lags); r <- lee_rezago(o)
  rr <- bind_rows(lapply(U, residuo, dmed = s[1], lags = lags)) |> mutate(lugar = rank(-residuo, ties.method = "max"))
  data.frame(demanda = ifelse(s[1] == "D", "plan A", "log primeras preferencias"), rezagos = s[2],
             coeficientes = paste(sprintf("%.3f%s", o$b, ifelse(o$p < 0.10, "*", "")), collapse = " "), suma_b2_b4 = round(r$suma, 4),
             p_suma = round(r$p_suma, 3), lectura = r$lectura, residuo_QF = round(rr$residuo[rr$carrera == qf], 3),
             lugar_QF = rr$lugar[rr$carrera == qf])
}))
cat("\n=== Sensibilidades (* = p < 0,10) ===\n"); print(sens, row.names = FALSE)

saveRDS(list(oferta = O[c("b", "se", "p", "g", "G", "tmin")], rezago = RO, residuos = R, lectura_qf = lect_qf,
             matricula = Mq[c("b", "se", "p", "G")], qf_matricula = c(obs = obsM, anios = dgM, partes), sensibilidades = sens),
        "data/processed/cadena_dependiente.rds")
cat("\n[guardado] data/processed/cadena_dependiente.rds\n")
