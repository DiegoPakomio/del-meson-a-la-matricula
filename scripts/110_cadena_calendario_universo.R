# ==============================================================================
# 110_cadena_calendario_universo.R
# La cadena con calendario en el universo de 50 carreras (secundario 4 del criterio).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_con_calendario.md (commits fa6a2e5 y
# b6dd9b4). Las 50 carreras de 1bo (al menos tres universidades en el DEMRE los 13 años), con sus series
# del script 92: "plan A", log del número de instituciones y log de la matrícula de primer año (clasificación
# genérica del MINEDUC). El ingreso no existe para el universo.
#
# Cada eslabón con su fecha (demanda desde 2015; aperturas y matrícula desde 2018), SDID con las otras
# carreras del universo como donantes (QF fuera de los placebos). Orden con signo, empates en contra de QF.
# La cadena se cumple en el universo si QF queda entre las cinco primeras de 50 (p <= 0,10) en los tres
# eslabones, con ajuste previo fuera del tercio peor (lugar 34 o peor = no concluyente).
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid)})

qf <- "Química y Farmacia"
u <- readRDS("data/processed/orden_de_la_cadena_universo.rds")
series <- u$series; U <- sort(unique(series$carrera))
stopifnot(length(U) == 50, qf %in% U, all(count(series, eslabon, carrera)$n == 13), !anyNA(series$valor))
s109 <- readRDS("data/processed/orden_de_la_cadena.rds")$series |> filter(carrera == "QUIMICA Y FARMACIA")
g <- sapply(c("demanda", "matricula"), function(e) max(abs(series$valor[series$carrera == qf & series$eslabon == e] -
                                                            s109$valor[s109$eslabon == e])))
g["oferta"] <- max(abs(exp(series$valor[series$carrera == qf & series$eslabon == "oferta"]) - s109$valor[s109$eslabon == "oferta"]))
cat("Guarda: series de QF idénticas a las del pool (diferencia máxima):", signif(g, 2), "\n"); stopifnot(all(g < 1e-8))

sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
lugar <- function(x, u = qf) sum(x >= x[[u]])
otras <- setdiff(U, qf)
eslabon <- function(esl, inicio) {
  dat <- series |> filter(eslabon == esl) |> select(carrera, anio, valor)
  r <- c(setNames(list(sdid(dat, qf, otras, inicio)), qf),
         setNames(lapply(otras, function(d) sdid(dat, d, setdiff(otras, d), inicio)), otras))
  ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); l <- lugar(ef); fit <- sum(pre <= pre[[qf]])
  list(ef = ef, pre = pre, lugar = l, p = l / 50, fit = fit, pasa = l <= 5 && fit < 34, r = r)
}
E <- list(demanda = eslabon("demanda", 2015), aperturas = eslabon("oferta", 2018), matricula = eslabon("matricula", 2018))

cat("\n=== Universo de 50: cada eslabón desde su fecha ===\n")
print(bind_rows(lapply(names(E), function(k) { e <- E[[k]]; o <- sort(e$ef, decreasing = TRUE)
  data.frame(eslabon = k, efecto_QF = round(e$ef[[qf]], 3), lugar = paste0(e$lugar, "/50"), p = round(e$p, 3),
             ajuste = paste0(e$fit, "/50"), pasa = e$pasa,
             primeras = paste(sprintf("%s %.3f", substr(names(o)[1:5], 1, 24), o[1:5]), collapse = "; ")) })), row.names = FALSE)
p <- sapply(E, `[[`, "p"); pasa <- sapply(E, `[[`, "pasa")
cat(sprintf("\np de la cadena en el universo = %.3f (más débil: %s). LA CADENA %s EN EL UNIVERSO%s\n", max(p), names(which.max(p)),
            ifelse(all(pasa), "SE CUMPLE", "NO SE CUMPLE"), ifelse(all(pasa), "", paste0(" (fallan: ", paste(names(pasa)[!pasa], collapse = ", "), ")"))))

# Fuerza y conteo (descriptivos)
Z <- sapply(E, function(e) e$ef / sd(e$ef[names(e$ef) != qf])); S <- rowSums(Z); o <- sort(S, decreasing = TRUE)
cat(sprintf("\nFuerza (suma de tres efectos estandarizados): QF %.2f, lugar %d de 50; siguen %s\n", S[[qf]], lugar(S),
            paste(sprintf("%s %.2f", names(o)[names(o) != qf][1:4], o[names(o) != qf][1:4]), collapse = "; ")))
cuenta <- sapply(U, function(cc) sum(sapply(E, function(e) lugar(e$ef, cc) <= 5)))
cat(sprintf("Eslabones con la carrera entre las cinco primeras: QF %d de 3; carreras con %d: %d (%s)\n", cuenta[[qf]], cuenta[[qf]],
            sum(cuenta >= cuenta[[qf]]), paste(names(cuenta)[cuenta >= cuenta[[qf]]], collapse = ", ")))
cat("\nBrechas de QF año a año:\n")
for (k in names(E)) cat(sprintf("  %-10s %s\n", k, paste(sprintf("%d %+.3f", 2007:2019, E[[k]]$r[[qf]]$gap), collapse = " ")))

# Descriptivo: dos lados (tamaño absoluto)
l2 <- sapply(E, function(e) lugar(abs(e$ef)))
cat("\nDescriptivo, lugar de QF por tamaño absoluto:", paste(names(l2), l2, sep = " ", collapse = " | "), "\n")

saveRDS(list(E = lapply(E, function(e) e[c("ef", "pre", "lugar", "p", "fit", "pasa")]), gaps = lapply(E, function(e) lapply(e$r, `[[`, "gap")),
             fuerza = S, cuenta = cuenta, p_cadena = max(p), se_cumple = all(pasa)),
        "data/processed/cadena_calendario_universo.rds")
cat("\n[guardado] data/processed/cadena_calendario_universo.rds\n")
