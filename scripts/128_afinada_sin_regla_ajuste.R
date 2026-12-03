# ==============================================================================
# 128_afinada_sin_regla_ajuste.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_afinada_estimador_ajuste_interferencia.md
# (2026-10-08, a30f663). Responde al R1.2 del referato simulado de la novena corrida: la regla de ajuste descarta la cadena
# más fuerte de Obstetricia en la búsqueda afinada (Figura A4), y el paper no decía cuánto pesa.
#
# No estima nada. Con las tablas de los scripts 119, 121, 123 y 124 recalcula el p afinado de los cuatro menús del paper
# (pool de 18 con 315 especificaciones; pool de 17 con el ingreso, 1.260; universo de 50, 315; universo de 46 con el
# ingreso, 630), con la regla registrada (guarda: reproduce 1cp, 1cr y 1cs) y sin regla de ajuste.
# Nivel de una cadena: peor lugar sobre el número de carreras del eslabón; con la regla, 1 si algún ajuste previo cae en el
# tercio peor. Cada carrera se queda con su mejor nivel; p = fracción de carreras con nivel <= el de QF (empates en contra).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr)})

s119 <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- s119$tablas_pool; tu <- s119$tablas_universo
s121 <- readRDS("data/processed/busqueda_afinada_estimador.rds")
s123 <- readRDS("data/processed/ingreso_4to_anio_ediciones_previas.rds")
s124 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")
specs <- s121$specs; stopifnot(nrow(specs) == 315)
QF_P <- "QUIMICA Y FARMACIA"; QF_U <- "Química y Farmacia"
pool <- sort(unique(tp$matricula[["2018"]]$carrera)); stopifnot(length(pool) == 18, QF_P %in% pool)
U <- sort(unique(tu$matricula[["2018"]]$carrera)); stopifnot(length(U) == 50, QF_U %in% U)
ING_P <- c(tp$ingreso, list(`4a` = s123$T4_17)); ING_U <- list(`1t` = s124$tabla_ingreso, `4a` = s123$A_univ$T)
U46 <- union(ING_U[["1t"]]$carrera, ING_U[["4a"]]$carrera); stopifnot(length(U46) == 46)

tablas <- function(sp, univ) {
  l <- if (univ) list(demanda = s121$tablas_demanda_universo[[paste(sp$demanda, sp$estimador)]],
                      oferta = s121$tablas_oferta_universo[[paste(sp$oferta, sp$fecha)]], matricula = tu$matricula[[as.character(sp$fecha)]])
       else list(demanda = s121$tablas_demanda[[paste(sp$demanda, sp$estimador)]],
                 oferta = s121$tablas_oferta[[paste(sp$oferta, sp$fecha)]], matricula = tp$matricula[[as.character(sp$fecha)]])
  if (!is.null(sp$ingreso)) l <- c(list(ingreso = (if (univ) ING_U else ING_P)[[sp$ingreso]]), l)
  stopifnot(!any(vapply(l, is.null, TRUE)))
  bind_rows(lapply(names(l), function(k) l[[k]] |> select(carrera, r, n, fit, z) |> mutate(eslabon = k)))
}
# Una fila por carrera y especificación, con los lugares y ajustes de cada eslabón (las carreras con todos los eslabones)
largo <- function(sp_df, univ) bind_rows(lapply(seq_len(nrow(sp_df)), function(i) {
  sp <- as.list(sp_df[i, , drop = FALSE]); t <- tablas(sp, univ); k <- n_distinct(t$eslabon)
  t |> group_by(carrera) |> filter(n() == k) |> ungroup() |> mutate(spec = i)
}))
nivel <- function(L, regla) L |> group_by(carrera, spec) |>
  summarise(ok = if (regla == "registrada") all(is.na(fit) | fit <= floor(2 * n / 3)) else TRUE,
            q = if (ok) max(r / n) else 1, fuerza = sum(z), .groups = "drop")
afinar <- function(L, regla, unidades, foco) {
  N <- nivel(L, regla) |> filter(carrera %in% unidades)
  Q <- N |> arrange(q, desc(fuerza)) |> group_by(carrera) |> summarise(Q = first(q), spec = first(spec), .groups = "drop")
  falta <- setdiff(unidades, Q$carrera); if (length(falta)) Q <- bind_rows(Q, data.frame(carrera = falta, Q = 1, spec = NA))
  qq <- Q$Q[Q$carrera == foco]
  list(Q = Q |> arrange(Q), p = sum(Q$Q <= qq + 1e-12) / length(unidades), cuenta = sum(Q$Q <= qq + 1e-12), Q_foco = qq)
}
etiqueta <- function(sp_df, i) paste(unlist(sp_df[i, ]), collapse = " · ")

menus <- list(
  pool3 = list(sp = specs, univ = FALSE, unid = pool, foco = QF_P, ref = s121$A3$Q, p_ref = 1 / 18),
  pool4 = list(sp = tidyr::crossing(specs, ingreso = c("1t", "1q", "1r", "4a")) |> as.data.frame(), univ = FALSE,
               unid = setdiff(pool, "DERECHO"), foco = QF_P, ref = s123$C_pool$Q, p_ref = 1 / 17),
  univ3 = list(sp = specs, univ = TRUE, unid = U, foco = QF_U, ref = s121$AU$Q, p_ref = 1 / 50),
  univ4 = list(sp = tidyr::crossing(specs, ingreso = c("1t", "4a")) |> as.data.frame(), univ = TRUE,
               unid = U46, foco = QF_U, ref = s124$C_univ$Q, p_ref = 1 / 46))
stopifnot(nrow(menus$pool4$sp) == 1260, nrow(menus$univ4$sp) == 630)

res <- list()
for (m in names(menus)) {
  M <- menus[[m]]; L <- largo(M$sp, M$univ)
  con <- afinar(L, "registrada", M$unid, M$foco); sin <- afinar(L, "sin", M$unid, M$foco)
  # Guardas: con la regla registrada se reproducen el p y los mejores niveles guardados
  ref <- M$ref |> select(carrera, Q_ref = Q) |> inner_join(con$Q |> select(carrera, Q), by = "carrera")
  stopifnot(nrow(ref) == length(M$unid), max(abs(ref$Q - ref$Q_ref)) < 1e-12, abs(con$p - M$p_ref) < 1e-12)
  cat(sprintf("\n=== %s (%d carreras, %d especificaciones) ===\nCon la regla registrada: p afinado = %d/%d = %.3f (guarda cumplida)\n",
              m, length(M$unid), nrow(M$sp), con$cuenta, length(M$unid), con$p))
  cat(sprintf("Sin regla de ajuste: nivel de QF %.4f; p afinado = %d/%d = %.3f\n", sin$Q_foco, sin$cuenta, length(M$unid), sin$p))
  iguales <- sin$Q |> filter(Q <= sin$Q_foco + 1e-12)
  for (j in seq_len(nrow(iguales))) {
    cc <- iguales$carrera[j]; i <- iguales$spec[j]
    d <- L |> filter(spec == i, carrera == cc) |> mutate(tercio_peor = !is.na(fit) & fit > floor(2 * n / 3))
    cat(sprintf("  %-28s nivel %.4f | %s | %s\n", substr(cc, 1, 28), iguales$Q[j], etiqueta(M$sp, i),
                paste(sprintf("%s %d/%d (ajuste %s%s)", d$eslabon, d$r, d$n, ifelse(is.na(d$fit), "-", d$fit),
                              ifelse(d$tercio_peor, ", tercio peor", "")), collapse = "; ")))
  }
  cat("Mejores niveles sin regla (primeras 6):\n")
  print(as.data.frame(head(sin$Q, 6) |> mutate(carrera = substr(carrera, 1, 28), Q = round(Q, 4))), row.names = FALSE)
  res[[m]] <- list(con = con[c("Q", "p", "cuenta")], sin = sin[c("Q", "p", "cuenta", "Q_foco")], iguales_sin = iguales)
}
saveRDS(res, "data/processed/afinada_sin_regla_ajuste.rds")
cat("\n[guardado] data/processed/afinada_sin_regla_ajuste.rds\n")
