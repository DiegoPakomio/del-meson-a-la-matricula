# ==============================================================================
# 132_menu_completo_sin_regla_ajuste.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_menu_completo_sin_regla_ajuste.md (2026-10-10, 368b1a7).
# Responde a R1.2 del referato simulado de la undécima corrida: la sensibilidad sin la regla de ajuste existía solo para el
# menú anterior (1ct, script 128).
#
# No estima nada. Con las tablas guardadas por el script 130 recalcula el p afinado de los cuatro menús completos (pool de 18
# con 1.764 especificaciones; pool de 17 con el ingreso, 10.584; universo de 50, 1.764; universo de 46 con el ingreso,
# 7.056), con la regla registrada (guarda: reproduce 1cv) y sin regla de ajuste.
# Nivel de una cadena: peor lugar sobre el número de carreras del eslabón; con la regla, 1 si algún ajuste previo cae en el
# tercio peor. Cada carrera se queda con su mejor nivel (desempate por la fuerza, como en 130); p = fracción de carreras con
# nivel <= el de QF (empates en contra).
# Implementación: matrices carrera x tabla por eslabón, en lugar del bucle por especificación del 130; la guarda verifica que
# den lo mismo.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr)})
t0 <- Sys.time()

M <- readRDS("data/processed/menu_afinado_completo.rds")
QF_P <- "QUIMICA Y FARMACIA"; QF_U <- "Química y Farmacia"
TP <- M$tablas_pool; TU <- M$tablas_universo

# Matrices carrera x tabla de un eslabón: nivel (r/n), ajuste aceptable, fuerza (z) y los datos para informar.
matrices <- function(lista, unidades) {
  nm <- names(lista); vacia <- matrix(NA_real_, length(unidades), length(nm), dimnames = list(unidades, nm))
  q <- vacia; ok <- vacia; z <- vacia; r <- vacia; n <- vacia; fit <- vacia
  for (k in nm) {
    T <- lista[[k]] |> filter(carrera %in% unidades); i <- match(T$carrera, unidades)
    q[i, k] <- T$r / T$n; ok[i, k] <- as.numeric(is.na(T$fit) | T$fit <= floor(2 * T$n / 3)); z[i, k] <- T$z
    r[i, k] <- T$r; n[i, k] <- T$n; fit[i, k] <- T$fit
  }
  list(q = q, ok = ok, z = z, r = r, n = n, fit = fit)
}
clave <- function(sp) list(demanda = paste(sp$demanda, sp$estimador, sp$ventana), oferta = paste(sp$oferta, sp$fecha),
                            matricula = paste(sp$matricula, sp$fecha), ingreso = if (!is.null(sp$ingreso)) sp$ingreso)

afinar_mat <- function(specs, tablas, unidades, foco, top) {
  K <- clave(specs); K <- K[!vapply(K, is.null, TRUE)]
  E <- lapply(names(K), function(k) matrices(tablas[[k]], unidades)); names(E) <- names(K)
  for (k in names(K)) stopifnot(all(K[[k]] %in% colnames(E[[k]]$q)))
  pega <- function(campo) lapply(names(K), function(k) E[[k]][[campo]][, K[[k]], drop = FALSE])
  qs <- pega("q"); oks <- pega("ok"); zs <- pega("z"); rs <- pega("r")
  q_sin <- Reduce(pmax, qs)                       # NA si a la carrera le falta algún eslabón en esa especificación
  ok <- Reduce(`*`, oks) == 1
  q_con <- ifelse(ok, q_sin, 1); q_con[is.na(q_sin)] <- NA
  fuerza <- Reduce(`+`, zs)
  cumple_sin <- Reduce(`&`, lapply(rs, function(x) x <= top)); cumple_con <- cumple_sin & ok
  mejor <- function(Q) {
    res <- lapply(seq_along(unidades), function(j) {
      v <- Q[j, ]; f <- fuerza[j, ]; s <- which(!is.na(v))
      if (!length(s)) return(data.frame(carrera = unidades[j], Q = 1, spec = NA_integer_, Fmax = -Inf))
      o <- s[order(v[s], -f[s])][1]
      data.frame(carrera = unidades[j], Q = v[o], spec = o, Fmax = max(f[s]))
    })
    bind_rows(res)
  }
  cuenta <- function(Q) { qq <- Q$Q[Q$carrera == foco]; c(cuenta = sum(Q$Q <= qq + 1e-12), Q_foco = qq) }
  Qc <- mejor(q_con) |> mutate(n_cumple = rowSums(cumple_con, na.rm = TRUE)) |> arrange(Q, desc(Fmax))
  Qs <- mejor(q_sin) |> mutate(n_cumple = rowSums(cumple_sin, na.rm = TRUE)) |> arrange(Q, desc(Fmax))
  cc <- cuenta(Qc); cs <- cuenta(Qs)
  list(con = list(Q = Qc, cuenta = cc[["cuenta"]], p = cc[["cuenta"]] / length(unidades), Q_foco = cc[["Q_foco"]]),
       sin = list(Q = Qs, cuenta = cs[["cuenta"]], p = cs[["cuenta"]] / length(unidades), Q_foco = cs[["Q_foco"]]),
       E = E, K = K, top = top, N = length(unidades))
}
etiqueta <- function(specs, i) paste(unlist(specs[i, ]), collapse = " · ")
detalle <- function(A, cc, i) {
  j <- match(cc, rownames(A$E[[1]]$q))
  paste(vapply(names(A$K), function(k) {
    e <- A$E[[k]]; t <- A$K[[k]][i]; fit <- e$fit[j, t]; n <- e$n[j, t]
    sprintf("%s %d/%d (ajuste %s%s)", k, e$r[j, t], n, ifelse(is.na(fit), "-", fit),
            ifelse(!is.na(fit) && fit > floor(2 * n / 3), ", tercio peor", ""))
  }, ""), collapse = "; ")
}

pool <- sort(unique(TP$matricula[["log 2018"]]$carrera)); stopifnot(length(pool) == 18, QF_P %in% pool)
U <- sort(unique(TU$matricula[["log 2018"]]$carrera)); stopifnot(length(U) == 50, QF_U %in% U)
p17 <- setdiff(pool, "DERECHO")
U46 <- sort(unique(unlist(lapply(TU$ingreso, `[[`, "carrera")))); stopifnot(length(U46) == 46)
menus <- list(
  pool3 = list(sp = M$specs3, tab = TP, unid = pool, foco = QF_P, top = 2, ref = M$P3, umbral = 2),
  pool4 = list(sp = M$specs4, tab = TP, unid = p17, foco = QF_P, top = 2, ref = M$P4, umbral = 2),
  univ3 = list(sp = M$specs3, tab = TU, unid = U, foco = QF_U, top = 5, ref = M$V3, umbral = 5),
  univ4 = list(sp = M$specsU4, tab = TU, unid = U46, foco = QF_U, top = floor(0.10 * 46), ref = M$V4, umbral = floor(0.10 * 46)))
stopifnot(nrow(menus$pool3$sp) == 1764, nrow(menus$pool4$sp) == 10584, nrow(menus$univ4$sp) == 7056)

res <- list()
for (m in names(menus)) {
  X <- menus[[m]]; A <- afinar_mat(X$sp, X$tab, X$unid, X$foco, X$top)
  # Guardas: con la regla registrada se reproducen el p, el mejor nivel de cada carrera y las cadenas completas de 1cv
  ref <- X$ref$Q |> select(carrera, Q_ref = Q, nc_ref = n_cumple) |> inner_join(A$con$Q |> select(carrera, Q, n_cumple), by = "carrera")
  stopifnot(nrow(ref) == length(X$unid), max(abs(ref$Q - ref$Q_ref)) < 1e-12, all(ref$n_cumple == ref$nc_ref),
            A$con$cuenta == X$ref$cuenta, abs(A$con$p - X$ref$p) < 1e-12)
  cat(sprintf("\n=== %s (%d carreras, %d especificaciones; franja: %d primeras) ===\n", m, A$N, nrow(X$sp), X$top))
  cat(sprintf("Con la regla registrada: p afinado = %d/%d = %.3f (guarda cumplida: niveles y cadenas de 1cv)\n", A$con$cuenta, A$N, A$con$p))
  cat(sprintf("Sin regla de ajuste: nivel de QF %.4f; p afinado = %d/%d = %.3f -> %s (umbral: a lo sumo %d)\n", A$sin$Q_foco,
              A$sin$cuenta, A$N, A$sin$p, ifelse(A$sin$cuenta <= X$umbral, "DENTRO DEL UMBRAL", "FUERA DEL UMBRAL"), X$umbral))
  iguales <- A$sin$Q |> filter(Q <= A$sin$Q_foco + 1e-12)
  for (j in seq_len(nrow(iguales))) {
    cc <- iguales$carrera[j]; i <- iguales$spec[j]
    cat(sprintf("  %-28s nivel %.4f | %s\n      %s\n", substr(cc, 1, 28), iguales$Q[j], etiqueta(X$sp, i), detalle(A, cc, i)))
  }
  cat("Mejores niveles sin regla (primeros 8), con las especificaciones en que cada carrera completa su cadena sin la regla:\n")
  print(as.data.frame(head(A$sin$Q, 8) |> transmute(carrera = substr(carrera, 1, 28), Q = round(Q, 4), Fmax = round(Fmax, 2), n_cumple)), row.names = FALSE)
  res[[m]] <- list(con = A$con, sin = A$sin, iguales_sin = iguales |> mutate(etiqueta = vapply(spec, function(i) etiqueta(X$sp, i), ""),
                                                                              detalle = mapply(function(cc, i) detalle(A, cc, i), carrera, spec)),
                   top = X$top, umbral = X$umbral, N = A$N)
}

cat("\n=== RESUMEN (umbrales de 1cn: pool 2/18 y 2/17; universo 5/50 y 4/46) ===\n")
tab <- data.frame(menu = names(res), carreras = sapply(res, `[[`, "N"),
                  p_con = sprintf("%d/%d", sapply(res, function(r) r$con$cuenta), sapply(res, `[[`, "N")),
                  p_sin = sprintf("%d/%d", sapply(res, function(r) r$sin$cuenta), sapply(res, `[[`, "N")),
                  dentro = sapply(res, function(r) r$sin$cuenta <= r$umbral),
                  igualan = sapply(res, function(r) paste(substr(setdiff(r$iguales_sin$carrera, c(QF_P, QF_U)), 1, 22), collapse = ", ")))
print(tab, row.names = FALSE)
saveRDS(list(menus = res, resumen = tab), "data/processed/menu_completo_sin_regla_ajuste.rds")
cat(sprintf("\n[guardado] data/processed/menu_completo_sin_regla_ajuste.rds (%.1f min)\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
