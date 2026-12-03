# ==============================================================================
# 130_menu_afinado_completo.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_menu_afinado_completo.md (2026-10-10, 0a21a34).
# Opción 1: el menú completo es la inferencia del paper, resista o no.
#
# La búsqueda afinada (1cn, 1cp, 1cr, 1cs) con todas las medidas de cada eslabón:
#   fecha de programas y matrícula: 2016, 2017, 2018;
#   oferta: instituciones; programas (región, al menos 5); programas (región, al menos 1); programas (comuna, al menos 5);
#           cupos; aperturas sin logaritmo (cola binomial de 1co, posterior desde la fecha); capacidad de las aperturas
#           (SDID desde la fecha, 1co);
#   demanda: siete medidas x tres estimadores (SDID, control sintético clásico, promedios) x dos ventanas (2015-2019 y
#            2015-2017);
#   matrícula: logaritmo (la del paper) y en número de estudiantes relativo a su nivel previo;
#   ingreso (pool): 1t, 1q, 1r, 4a, residuo de la reversión (1ag) y cambio del propio ingreso real (B3 del 129);
#   ingreso (universo): 1t, 4a, residuo de la reversión (Parte C del 129) y cambio del propio ingreso real.
# Pool: 1.764 especificaciones con tres eslabones (18 carreras) y 10.584 con cuatro (17). Universo: 1.764 (50) y 7.056 (las
# carreras con alguna medida del ingreso). Estadístico, reglas y umbrales de 1cn, 1cp y 1cs.
#
# PRECISIÓN DE IMPLEMENTACIÓN, FIJADA ANTES DE CALCULAR: la matrícula en número de estudiantes se estima con la serie de
# cada carrera dividida por su matrícula media de los tres años anteriores a la fecha. El efecto queda en la unidad que fija
# el criterio (fracción de la matrícula previa) y el ajuste previo, que la regla usa, queda comparable entre carreras de
# distinto tamaño; con la serie en número sin dividir, el ajuste de las carreras grandes sería siempre peor por escala.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid)})
t0 <- Sys.time()

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL", "INGENIERIA CIVIL INDUSTRIAL",
          "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA", "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA",
          "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA", "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR",
          "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; qf_g <- "Química y Farmacia"; ANIOS <- 2007:2019; FECHAS <- c(2016, 2017, 2018)
DEMANDAS <- c("b", "a", "d", "e", "e2", "f", "pp"); ESTIM <- c("SDID", "SC", "promedios")
corto <- function(x) substr(x, 1, 26)
normaliza <- function(x) {
  x <- toupper(trimws(x)); de <- c("Á", "É", "Í", "Ó", "Ú", "Ñ", "Ü"); a <- c("A", "E", "I", "O", "U", "N", "U")
  for (i in seq_along(de)) x <- gsub(de[i], a[i], x, fixed = TRUE)
  x
}

# --- Estimadores y tablas (los de 121) --------------------------------------------------------------------------
est_sc <- function(dat, tratada, donantes, inicio, fun) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- fun(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); lam <- if (is.null(w$lambda)) rep(0, S$T0) else w$lambda
  cf <- sc + sum(lam * (Y[tr, 1:S$T0] - sc[1:S$T0])); aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), pre = sqrt(mean(gap[aa < inicio]^2)))
}
est_prom <- function(dat, tratada, donantes, inicio, fun) {
  s <- dat |> filter(carrera == tratada)
  list(att = mean(s$valor[s$anio >= inicio]) - mean(s$valor[s$anio < inicio]), pre = NA_real_)
}
efectos <- function(dat, unidades, foco, inicio, est = "SDID") {
  dat <- dat |> filter(carrera %in% unidades); otras <- setdiff(unidades, foco)
  f <- switch(est, SDID = function(...) est_sc(..., fun = synthdid_estimate), SC = function(...) est_sc(..., fun = sc_estimate),
              promedios = est_prom)
  r <- c(setNames(list(f(dat, foco, otras, inicio)), foco), setNames(lapply(otras, function(d) f(dat, d, setdiff(otras, d), inicio)), otras))
  list(ef = sapply(r, `[[`, "att"), pre = sapply(r, `[[`, "pre"))
}
tabla_eslabon <- function(E, foco) {
  ef <- E$ef; n <- length(ef)
  fit <- if (all(is.na(E$pre))) rep(NA_real_, n) else vapply(E$pre, function(v) sum(E$pre <= v), numeric(1))
  data.frame(carrera = names(ef), ef = unname(ef), r = vapply(ef, function(v) sum(ef >= v), numeric(1)),
             fit = unname(fit), n = n, z = unname(ef) / sd(ef[names(ef) != foco]), row.names = NULL)
}
tabla_simple <- function(car, ef, foco) tabla_eslabon(list(ef = setNames(ef, car), pre = rep(NA_real_, length(ef))), foco)
lugar <- function(T, cc) T$r[T$carrera == cc]; ajuste <- function(T, cc) T$fit[T$carrera == cc]

# --- Búsqueda afinada (la de 121, 123 y 124), con los lugares de QF por eslabón para la figura ---------------------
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
    summarise(Q = first(q), mejor = first(etiqueta), n_cumple = sum(cumple), n_specs = n(), Fmax = max(fuerza), .groups = "drop")
  falta <- setdiff(unidades, Q$carrera)
  if (length(falta)) Q <- bind_rows(Q, data.frame(carrera = falta, Q = 1, mejor = NA_character_, n_cumple = 0L, n_specs = 0L, Fmax = -Inf))
  Q <- Q |> filter(carrera %in% unidades) |> arrange(Q, desc(Fmax))
  qq <- Q$Q[Q$carrera == foco]; cuenta <- sum(Q$Q <= qq + 1e-12)
  list(R = R, Q = Q, N = length(unidades), Q_foco = qq, cuenta = cuenta, p = cuenta / length(unidades), resiste = cuenta <= top, top = top,
       cumplen = R |> filter(cumple, carrera != foco) |> select(carrera, etiqueta, q))
}
imprime <- function(A, titulo, foco) {
  cat(sprintf("\n=== %s ===\nQ de QF = %.3f (mejor: %s). Carreras con Q <= Q(QF): %d de %d -> p afinado = %.3f. %s (regla: a lo sumo %d)\n",
              titulo, A$Q_foco, A$Q$mejor[A$Q$carrera == foco], A$cuenta, A$N, A$p, ifelse(A$resiste, "RESISTE", "NO RESISTE"), A$top))
  print(as.data.frame(head(A$Q, 10) |> mutate(carrera = corto(carrera), Q = round(Q, 3), Fmax = round(Fmax, 2))), row.names = FALSE)
  cat(sprintf("Cadena de QF: se cumple en %d de %d especificaciones\n", A$Q$n_cumple[A$Q$carrera == foco], A$Q$n_specs[A$Q$carrera == foco]))
  cc <- A$Q |> filter(carrera != foco, n_cumple > 0)
  cat("Carreras de control que completan su cadena en alguna especificación:", ifelse(nrow(cc), paste(sprintf("%s (%d)", corto(cc$carrera), cc$n_cumple), collapse = "; "), "ninguna"), "\n")
  if (nrow(A$cumplen)) print(as.data.frame(head(A$cumplen |> mutate(carrera = corto(carrera), q = round(q, 3)), 20)), row.names = FALSE)
}

# ==============================================================================================================
# 1. Lo que ya existe
# ==============================================================================================================
s119 <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- s119$tablas_pool; tu <- s119$tablas_universo
s121 <- readRDS("data/processed/busqueda_afinada_estimador.rds"); specs315 <- s121$specs; stopifnot(nrow(specs315) == 315)
s123 <- readRDS("data/processed/ingreso_4to_anio_ediciones_previas.rds")
s124 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")
s129 <- readRDS("data/processed/medidas_ingreso_y_demanda.rds")
s120 <- readRDS("data/processed/oferta_aperturas_capacidad.rds")
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50)

T_dem <- list(); T_demU <- list()
for (k in names(s121$tablas_demanda)) { T_dem[[paste(k, "2015-2019")]] <- s121$tablas_demanda[[k]]; T_demU[[paste(k, "2015-2019")]] <- s121$tablas_demanda_universo[[k]] }
T_ofe <- s121$tablas_oferta; T_ofeU <- s121$tablas_oferta_universo
T_mat <- list(); T_matU <- list()
for (f in FECHAS) { T_mat[[paste("log", f)]] <- tp$matricula[[as.character(f)]]; T_matU[[paste("log", f)]] <- tu$matricula[[as.character(f)]] }

# Ingreso, pool (nombres del pool) y universo.
ING <- c(tp$ingreso, list(`4a` = s123$T4_17))
p17 <- setdiff(pool, "DERECHO")
res_pool <- s129$residuo_pool |> mutate(carrera = normaliza(carrera)); stopifnot(setequal(res_pool$carrera, p17))
ING$residuo <- tabla_simple(res_pool$carrera, res_pool$resid, qf)
pro_pool <- s129$parteB3 |> mutate(carrera = normaliza(carrera)); stopifnot(setequal(pro_pool$carrera, p17))
ING$propio <- tabla_simple(pro_pool$carrera, pro_pool$cambio, qf)
stopifnot(all(sapply(ING, function(T) setequal(T$carrera, p17))))
cbU <- s124$cambio_universo
INGU <- list(`1t` = s124$tabla_ingreso, `4a` = s123$A_univ$T,
             residuo = tabla_simple(s129$parteC$carrera, s129$parteC$resid, qf_g),
             propio = tabla_simple(s129$parteB3_universo$carrera, s129$parteB3_universo$cambio, qf_g))
stopifnot(all(sapply(INGU, function(T) all(T$carrera %in% U))), nrow(INGU$residuo) == 29, nrow(INGU$propio) == 34)
cat("Ingreso, lugares de QF. Pool:", paste(sprintf("%s %d/%d", names(ING), sapply(ING, lugar, qf), sapply(ING, nrow)), collapse = "; "),
    "\nUniverso:", paste(sprintf("%s %d/%d", names(INGU), sapply(INGU, lugar, qf_g), sapply(INGU, nrow)), collapse = "; "), "\n")

# ==============================================================================================================
# 2. Guardas: los menús vigentes se reproducen
# ==============================================================================================================
tp_viejo <- function(s) { l <- list(demanda = T_dem[[paste(s$demanda, s$estimador, "2015-2019")]], oferta = T_ofe[[paste(s$oferta, s$fecha)]],
                                     matricula = tp$matricula[[as.character(s$fecha)]])
  if (!is.null(s$ingreso)) l <- c(list(ingreso = ING[[s$ingreso]]), l); l }
tu_viejo <- function(s) { l <- list(demanda = T_demU[[paste(s$demanda, s$estimador, "2015-2019")]], oferta = T_ofeU[[paste(s$oferta, s$fecha)]],
                                     matricula = tu$matricula[[as.character(s$fecha)]])
  if (!is.null(s$ingreso)) l <- c(list(ingreso = INGU[[s$ingreso]]), l); l }
G3 <- afinar(specs315, tp_viejo, 2, qf, pool)
stopifnot(max(abs((G3$Q |> arrange(carrera))$Q - (s121$A3$Q |> arrange(carrera))$Q)) < 1e-12, G3$cuenta == 1)
G945 <- afinar(tidyr::crossing(specs315, ingreso = c("1t", "1q", "1r")) |> as.data.frame(), tp_viejo, 2, qf, p17)
stopifnot(G945$cuenta == s121$A4$cuenta, abs(G945$p - s121$A4$p) < 1e-12)
G1260 <- afinar(tidyr::crossing(specs315, ingreso = c("1t", "1q", "1r", "4a")) |> as.data.frame(), tp_viejo, 2, qf, p17)
stopifnot(G1260$cuenta == s123$C_pool$cuenta, abs(G1260$p - s123$C_pool$p) < 1e-12, round(G1260$p, 3) == 0.059)
GU3 <- afinar(specs315, tu_viejo, 5, qf_g, U)
stopifnot(max(abs((GU3$Q |> arrange(carrera))$Q - (s121$AU$Q |> arrange(carrera))$Q)) < 1e-12, GU3$cuenta == 1)
unid46 <- union(s124$previo$carrera, s123$A_univ$T$carrera); stopifnot(length(unid46) == 46)
GU630 <- afinar(tidyr::crossing(specs315, ingreso = c("1t", "4a")) |> as.data.frame(), tu_viejo, floor(0.10 * 46), qf_g, unid46)
stopifnot(GU630$cuenta == s124$C_univ$cuenta, abs(GU630$p - s124$C_univ$p) < 1e-12)
cat("Guardas: se reproducen 1cp (315: 1/18 y 1/50; 945: 1/17), 1cr (1.260: 1/17) y 1cs (630: 1/46)\n")

# ==============================================================================================================
# 3. Lo nuevo
# ==============================================================================================================
bat <- readRDS("data/processed/demre_bateria_pool_universo.rds")
serie_dem <- function(b, m, unidades) {
  anios_m <- if (m == "f") 2007:2018 else ANIOS
  s <- b |> filter(medida == m, anio %in% anios_m, is.finite(valor)) |> select(carrera, anio, valor)
  ok <- s |> count(carrera) |> filter(n == length(anios_m)) |> pull(carrera)
  s |> filter(carrera %in% ok, carrera %in% unidades)
}
# Demanda con la ventana 2015-2017. Guarda: la b con SDID reproduce la Parte D del 129.
for (m in DEMANDAS) {
  sP <- serie_dem(bat$pool, m, pool) |> filter(anio <= 2017); sU <- serie_dem(bat$universo, m, U) |> filter(anio <= 2017)
  for (e in ESTIM) {
    T_dem[[paste(m, e, "2015-2017")]] <- tabla_eslabon(efectos(sP, pool, qf, 2015, e), qf)
    T_demU[[paste(m, e, "2015-2017")]] <- tabla_eslabon(efectos(sU, intersect(U, unique(sU$carrera)), qf_g, 2015, e), qf_g)
  }
  cat("demanda", m, "2015-2017 lista\n")
}
chkD <- function(A, B) { m <- inner_join(A, B, by = "carrera"); nrow(m) == nrow(A) && max(abs(m$ef.x - m$ef.y)) < 1e-8 }
stopifnot(chkD(T_dem[["b SDID 2015-2017"]], s129$parteD_pool), chkD(T_demU[["b SDID 2015-2017"]], s129$parteD_universo))
cat("Guarda: la demanda b con SDID y 2015-2017 reproduce la Parte D del 129\n")

# Oferta: aperturas sin logaritmo y capacidad, con cada fecha.
cola <- function(o, foco, unidades, post) {
  tot <- o |> group_by(carrera) |> summarise(N = sum(o), O = sum(o[anio %in% post]), .groups = "drop")
  p <- sapply(unidades, function(c) {
    otras <- setdiff(unidades, if (c == foco) foco else c(c, foco))
    pi <- sum(tot$O[tot$carrera %in% otras]) / sum(tot$N[tot$carrera %in% otras])
    N <- tot$N[tot$carrera == c]; O <- tot$O[tot$carrera == c]
    if (N == 0 || O == 0) 1 else pbinom(O - 1, N, pi, lower.tail = FALSE) })
  tabla_simple(unidades, -log(p), foco)
}
efectos_cap <- function(dat, unidades, foco, inicio) tabla_eslabon(efectos(dat, unidades, foco, inicio, "SDID"), foco)
for (f in FECHAS) {
  T_ofe[[paste("aperturas", f)]] <- cola(s120$aperturas_pool, qf, pool, f:2019)
  T_ofeU[[paste("aperturas", f)]] <- cola(s120$aperturas_universo, qf_g, U, f:2019)
  T_ofe[[paste("capacidad", f)]] <- efectos_cap(s120$serieB_pool |> select(carrera, anio, valor), pool, qf, f)
  T_ofeU[[paste("capacidad", f)]] <- efectos_cap(s120$serieB_universo |> select(carrera, anio, valor), U, qf_g, f)
}
stopifnot(lugar(T_ofe[["aperturas 2018"]], qf) == s120$lugarA[["pool"]], lugar(T_ofeU[["aperturas 2018"]], qf_g) == s120$lugarA[["universo"]],
          lugar(T_ofe[["capacidad 2018"]], qf) == s120$parteB$r[s120$parteB$carrera == qf],
          lugar(T_ofeU[["capacidad 2018"]], qf_g) == s120$parteB_universo$r[s120$parteB_universo$carrera == qf_g],
          lugar(T_ofe[["aperturas 2018"]], qf) == 1, lugar(T_ofeU[["aperturas 2018"]], qf_g) == 2,
          lugar(T_ofe[["capacidad 2018"]], qf) == 1, lugar(T_ofeU[["capacidad 2018"]], qf_g) == 2)
cat("Guarda: aperturas y capacidad con fecha 2018 reproducen 1co (QF 1 de 18 y 2 de 50 en las dos)\n")

# Matrícula en número de estudiantes, relativa a su nivel de los tres años anteriores a la fecha.
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
matP <- s88 |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor)
matU <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor)
indice <- function(m, f) m |> group_by(carrera) |> mutate(valor = exp(valor) / mean(exp(valor[anio %in% (f - 3):(f - 1)]))) |> ungroup()
chkM <- function(A, B) { m <- inner_join(A, B, by = "carrera"); nrow(m) == nrow(A) && max(abs(m$ef.x - m$ef.y)) < 1e-8 }
stopifnot(chkM(tabla_eslabon(efectos(matP, pool, qf, 2018), qf), tp$matricula$`2018`))
for (f in FECHAS) {
  T_mat[[paste("estudiantes", f)]] <- tabla_eslabon(efectos(indice(matP, f), pool, qf, f), qf)
  T_matU[[paste("estudiantes", f)]] <- tabla_eslabon(efectos(indice(matU, f), U, qf_g, f), qf_g)
}
cat("Matrícula en estudiantes, QF:", paste(sprintf("%d pool %d/18 (ajuste %d), universo %d/50 (ajuste %d)", FECHAS,
    sapply(FECHAS, function(f) lugar(T_mat[[paste("estudiantes", f)]], qf)), sapply(FECHAS, function(f) ajuste(T_mat[[paste("estudiantes", f)]], qf)),
    sapply(FECHAS, function(f) lugar(T_matU[[paste("estudiantes", f)]], qf_g)), sapply(FECHAS, function(f) ajuste(T_matU[[paste("estudiantes", f)]], qf_g))), collapse = " | "), "\n")
cat(sprintf("Insumos listos (%.1f min)\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))

# ==============================================================================================================
# 4. El menú completo
# ==============================================================================================================
OFERTAS <- c("instituciones", "programas", "programas-umbral1", "programas-comuna", "cupos", "aperturas", "capacidad")
specs3 <- expand.grid(fecha = FECHAS, oferta = OFERTAS, demanda = DEMANDAS, estimador = ESTIM, ventana = c("2015-2019", "2015-2017"),
                      matricula = c("log", "estudiantes"), stringsAsFactors = FALSE)
stopifnot(nrow(specs3) == 1764)
tp_nuevo <- function(s) { l <- list(demanda = T_dem[[paste(s$demanda, s$estimador, s$ventana)]], oferta = T_ofe[[paste(s$oferta, s$fecha)]],
                                     matricula = T_mat[[paste(s$matricula, s$fecha)]])
  if (!is.null(s$ingreso)) l <- c(list(ingreso = ING[[s$ingreso]]), l); stopifnot(!any(sapply(l, is.null))); l }
tu_nuevo <- function(s) { l <- list(demanda = T_demU[[paste(s$demanda, s$estimador, s$ventana)]], oferta = T_ofeU[[paste(s$oferta, s$fecha)]],
                                     matricula = T_matU[[paste(s$matricula, s$fecha)]])
  if (!is.null(s$ingreso)) l <- c(list(ingreso = INGU[[s$ingreso]]), l); stopifnot(!any(sapply(l, is.null))); l }

P3 <- afinar(specs3, tp_nuevo, 2, qf, pool); imprime(P3, "POOL, tres eslabones, 1.764 especificaciones, 18 carreras", qf)
specs4 <- tidyr::crossing(specs3, ingreso = names(ING)) |> as.data.frame(); stopifnot(nrow(specs4) == 10584)
P4 <- afinar(specs4, tp_nuevo, 2, qf, p17); imprime(P4, "POOL, cuatro eslabones, 10.584 especificaciones, 17 carreras (LA INFERENCIA DEL PAPER)", qf)
cat(sprintf("(%.1f min)\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
V3 <- afinar(specs3, tu_nuevo, 5, qf_g, U); imprime(V3, "UNIVERSO, tres eslabones, 1.764 especificaciones, 50 carreras", qf_g)
unidU4 <- sort(unique(unlist(lapply(INGU, `[[`, "carrera")))); stopifnot(length(unidU4) == 46)
specsU4 <- tidyr::crossing(specs3, ingreso = names(INGU)) |> as.data.frame(); stopifnot(nrow(specsU4) == 7056)
V4 <- afinar(specsU4, tu_nuevo, floor(0.10 * length(unidU4)), qf_g, unidU4)
imprime(V4, sprintf("UNIVERSO, cuatro eslabones, 7.056 especificaciones, %d carreras", length(unidU4)), qf_g)

cat("\n=== RESUMEN (umbrales: pool 2/18 y 2/17; universo 5/50 y 4/46) ===\n")
res <- data.frame(menu = c("pool, tres eslabones", "pool, cuatro eslabones", "universo, tres eslabones", "universo, cuatro eslabones"),
                  especificaciones = c(1764, 10584, 1764, 7056), carreras = c(P3$N, P4$N, V3$N, V4$N),
                  cuenta = c(P3$cuenta, P4$cuenta, V3$cuenta, V4$cuenta), p = round(c(P3$p, P4$p, V3$p, V4$p), 3),
                  resiste = c(P3$resiste, P4$resiste, V3$resiste, V4$resiste),
                  cadenas_QF = c(P3$Q$n_cumple[P3$Q$carrera == qf], P4$Q$n_cumple[P4$Q$carrera == qf], V3$Q$n_cumple[V3$Q$carrera == qf_g], V4$Q$n_cumple[V4$Q$carrera == qf_g]))
print(res, row.names = FALSE)

guarda <- function(A) A[c("R", "Q", "N", "Q_foco", "cuenta", "p", "resiste", "top", "cumplen")]
saveRDS(list(P3 = guarda(P3), P4 = guarda(P4), V3 = guarda(V3), V4 = guarda(V4), resumen = res,
             specs3 = specs3, specs4 = specs4, specsU4 = specsU4,
             tablas_pool = list(demanda = T_dem, oferta = T_ofe, matricula = T_mat, ingreso = ING),
             tablas_universo = list(demanda = T_demU, oferta = T_ofeU, matricula = T_matU, ingreso = INGU)),
        "data/processed/menu_afinado_completo.rds")
cat(sprintf("\n[guardado] data/processed/menu_afinado_completo.rds (%.1f min)\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
