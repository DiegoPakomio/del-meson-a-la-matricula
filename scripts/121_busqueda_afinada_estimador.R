# ==============================================================================
# 121_busqueda_afinada_estimador.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_busqueda_afinada_estimador.md (2026-10-07).
# Responde al R1.1 del referato simulado de la octava corrida: el menú de la inferencia afinada (1cn, script 119) no
# incluía el estimador de la demanda, elegido después de ver los datos, ni las variantes de la definición del programa.
#
# Menú ampliado: fecha (2016, 2017, 2018) x oferta (instituciones; programas región-5; programas región-1; programas
# comuna-5; cupos) x demanda (las siete de 1bi) x estimador de la demanda (SDID; control sintético clásico; diferencia de
# promedios 2015-2019 menos 2007-2014) = 315 especificaciones; con el ingreso (1t, 1q, 1r), 945. Programas y matrícula con
# SDID. Con promedios no se aplica la regla de ajuste. Regla, estadístico y lectura de 1cn: resiste si p afinado <= 2/18
# (con el ingreso, <= 2/17); universo, <= 5/50.
# Reutiliza las tablas del 119 (SDID de la demanda, instituciones, programas región-5, cupos, matrícula, ingreso) y
# calcula solo lo nuevo: la demanda con control sintético clásico y con promedios, y las dos variantes de programa.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; qf_g <- "Química y Farmacia"; ANIOS <- 2007:2019; FECHAS <- c(2016, 2017, 2018)
DEMANDAS <- c("b", "a", "d", "e", "e2", "f", "pp"); ESTIM <- c("SDID", "SC", "promedios")
OFERTAS <- c("instituciones", "programas", "programas-umbral1", "programas-comuna", "cupos")
corto <- function(x) substr(x, 1, 26)

# --- Estimadores ----------------------------------------------------------------------------------------------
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
lugar <- function(T, cc) T$r[T$carrera == cc]; ajuste <- function(T, cc) T$fit[T$carrera == cc]

# --- Búsqueda afinada (la de 1cn) ----------------------------------------------------------------------------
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
  print(as.data.frame(head(A$Q, 10) |> mutate(carrera = corto(carrera), Q = round(Q, 3), Fmax = round(Fmax, 2))), row.names = FALSE)
  cc <- A$Q |> filter(carrera != foco, n_cumple > 0)
  cat("Carreras de control que completan su cadena en alguna especificación:\n")
  if (nrow(cc)) { print(as.data.frame(cc |> mutate(carrera = corto(carrera), Q = round(Q, 3))));
    print(as.data.frame(A$cumplen |> mutate(carrera = corto(carrera), q = round(q, 3)) |> arrange(carrera, q)), row.names = FALSE) } else cat("  ninguna\n")
}

# ==============================================================================================================
# 1. Insumos
# ==============================================================================================================
s119 <- readRDS("data/processed/cadena_placebos_afinados.rds")
tp <- s119$tablas_pool; tu <- s119$tablas_universo
bat <- readRDS("data/processed/demre_bateria_pool_universo.rds")
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50)
serie_dem <- function(b, m, unidades) {
  anios_m <- if (m == "f") 2007:2018 else ANIOS
  s <- b |> filter(medida == m, anio %in% anios_m, is.finite(valor)) |> select(carrera, anio, valor)
  ok <- s |> count(carrera) |> filter(n == length(anios_m)) |> pull(carrera)
  s |> filter(carrera %in% ok, carrera %in% unidades)
}

# Demanda: SDID del 119; control sintético clásico y promedios, nuevos.
T_dem <- list(); T_demU <- list()
for (m in DEMANDAS) {
  T_dem[[paste(m, "SDID")]] <- tp$demanda[[m]]; T_demU[[paste(m, "SDID")]] <- tu$demanda[[m]]
  sP <- serie_dem(bat$pool, m, pool); sU <- serie_dem(bat$universo, m, U)
  for (e in c("SC", "promedios")) {
    T_dem[[paste(m, e)]] <- tabla_eslabon(efectos(sP, pool, qf, 2015, e), qf)
    T_demU[[paste(m, e)]] <- tabla_eslabon(efectos(sU, intersect(U, unique(sU$carrera)), qf_g, 2015, e), qf_g)
  }
  cat("demanda", m, "lista\n")
}
# Guardas de la demanda: promedios de 1bh y control sintético clásico del script 86.
stopifnot(round(T_dem[["b promedios"]]$ef[T_dem[["b promedios"]]$carrera == qf], 1) == 7.2,
          round(T_dem[["b SC"]]$ef[T_dem[["b SC"]]$carrera == qf], 2) == 3.92, ajuste(T_dem[["b SC"]], qf) == 10)
cat("Guardas: \"plan A\" con promedios +7,2 (1bh); con control sintético clásico +3,92, ajuste 10 de 18 (script 86)\n")

# Oferta: instituciones, programas región-5 y cupos del 119; variantes de programa nuevas.
raw <- readRDS("data/processed/mineduc_primer_anio_programas_2007_2019.rds")
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
rawP <- raw |> left_join(mapa, by = "nomb_carrera") |> filter(carrera %in% pool) |> mutate(carrera = unname(carrera))
rawU <- raw |> filter(generica %in% U) |> mutate(carrera = generica)
serie_prog <- function(d, unidades, umbral, nivel) {
  s <- d |> group_by(across(all_of(c("carrera", "anio", "cod_inst", nivel)))) |> summarise(n = sum(n), .groups = "drop") |>
    filter(n >= umbral) |> count(carrera, anio, name = "prog") |> complete(carrera = unidades, anio = ANIOS, fill = list(prog = 0L))
  if (any(s$prog == 0)) stop("Hay carreras con cero programas: ", paste(unique(s$carrera[s$prog == 0]), collapse = ", "))
  s |> transmute(carrera, anio, valor = log(prog))
}
variantes <- list(`programas-umbral1` = c(1, "region"), `programas-comuna` = c(5, "comuna"))
T_ofe <- list(); T_ofeU <- list()
for (f in FECHAS) for (o in c("instituciones", "programas", "cupos")) {
  T_ofe[[paste(o, f)]] <- tp$oferta[[paste(o, f)]]; T_ofeU[[paste(o, f)]] <- tu$oferta[[paste(o, f)]] }
for (v in names(variantes)) {
  sp <- serie_prog(rawP, pool, as.integer(variantes[[v]][1]), variantes[[v]][2])
  su <- serie_prog(rawU, U, as.integer(variantes[[v]][1]), variantes[[v]][2])
  for (f in FECHAS) {
    T_ofe[[paste(v, f)]] <- tabla_eslabon(efectos(sp, pool, qf, f), qf)
    T_ofeU[[paste(v, f)]] <- tabla_eslabon(efectos(su, U, qf_g, f), qf_g)
  }
  cat("oferta", v, "lista\n")
}
stopifnot(lugar(T_ofeU[["programas-umbral1 2018"]], qf_g) == 3, lugar(T_ofeU[["programas-comuna 2018"]], qf_g) == 2)
cat("Guarda: en el universo, programas con umbral 1 y por comuna dejan a QF 3 y 2 de 50 (1ch)\n")
cat("Pool, programas con fecha 2018: umbral 1 QF", lugar(T_ofe[["programas-umbral1 2018"]], qf), "(ajuste", ajuste(T_ofe[["programas-umbral1 2018"]], qf),
    "); comuna QF", lugar(T_ofe[["programas-comuna 2018"]], qf), "(ajuste", ajuste(T_ofe[["programas-comuna 2018"]], qf), ")\n")

# ==============================================================================================================
# 2. Búsquedas afinadas
# ==============================================================================================================
tablas_pool <- function(s) {
  l <- list(demanda = T_dem[[paste(s$demanda, s$estimador)]], oferta = T_ofe[[paste(s$oferta, s$fecha)]], matricula = tp$matricula[[as.character(s$fecha)]])
  if (!is.null(s$ingreso)) l <- c(list(ingreso = tp$ingreso[[s$ingreso]]), l)
  l
}
tablas_univ <- function(s) list(demanda = T_demU[[paste(s$demanda, s$estimador)]], oferta = T_ofeU[[paste(s$oferta, s$fecha)]], matricula = tu$matricula[[as.character(s$fecha)]])

# Guarda: con el menú de 1cn (SDID; instituciones, programas, cupos) se reproduce el resultado de 1cn.
specs63 <- expand.grid(fecha = FECHAS, oferta = c("instituciones", "programas", "cupos"), demanda = DEMANDAS, estimador = "SDID", stringsAsFactors = FALSE)
G <- afinar(specs63, tablas_pool, 2, qf, pool)
ref <- s119$A3$Q |> select(carrera, Q_119 = Q) |> inner_join(G$Q |> select(carrera, Q), by = "carrera")
stopifnot(nrow(ref) == 18, max(abs(ref$Q - ref$Q_119)) < 1e-12, G$cuenta == 1)
cat("Guarda: con el menú de 1cn se reproducen los mejores niveles de las 18 carreras (QF 1/18)\n")

specs <- expand.grid(fecha = FECHAS, oferta = OFERTAS, demanda = DEMANDAS, estimador = ESTIM, stringsAsFactors = FALSE)
stopifnot(nrow(specs) == 315)
A3 <- afinar(specs, tablas_pool, 2, qf, pool); imprime(A3, "PRINCIPAL: pool de 18, tres eslabones, 315 especificaciones", qf)
specs4 <- tidyr::crossing(specs, ingreso = c("1t", "1q", "1r")) |> as.data.frame(); stopifnot(nrow(specs4) == 945)
A4 <- afinar(specs4, tablas_pool, 2, qf, setdiff(pool, "DERECHO")); imprime(A4, "Con el ingreso: 17 carreras, cuatro eslabones, 945 especificaciones", qf)
AU <- afinar(specs, tablas_univ, 5, qf_g, U); imprime(AU, "Universo de 50, tres eslabones, 315 especificaciones", qf_g)

# Descriptivo: lugares de QF en la demanda por estimador y medida.
cat("\nLugar de QF en la demanda (pool) por medida y estimador [lugar/ajuste]:\n")
print(do.call(rbind, lapply(DEMANDAS, function(m) data.frame(medida = m, t(sapply(ESTIM, function(e) {
  T <- T_dem[[paste(m, e)]]; sprintf("%d/%s", lugar(T, qf), ifelse(is.na(ajuste(T, qf)), "-", ajuste(T, qf))) }))))), row.names = FALSE)
cat("Cadenas de QF que se cumplen en el pool:", sum(A3$R$cumple[A3$R$carrera == qf]), "de 315\n")

saveRDS(list(A3 = A3[c("R", "Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")], A4 = A4[c("Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")],
             AU = AU[c("R", "Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")], specs = specs,
             tablas_demanda = T_dem, tablas_demanda_universo = T_demU, tablas_oferta = T_ofe, tablas_oferta_universo = T_ofeU),
        "data/processed/busqueda_afinada_estimador.rds")
cat("\n[guardado] data/processed/busqueda_afinada_estimador.rds\n")
