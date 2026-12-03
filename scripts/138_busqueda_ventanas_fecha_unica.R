# ==============================================================================
# 138_busqueda_ventanas_fecha_unica.R
# La búsqueda de ventanas con la cadena con una sola fecha (tarea D8 del plan de mejora; R1.1 de la duodécima corrida).
#
# Criterio fijado y subido antes de correr: docs/criterio_busqueda_ventanas_fecha_unica.md (commit 6501ff3).
#  - El diseño de los scripts 134 y 135 sin cambios: ley en 2014, admisión 2015 como primera cohorte expuesta, período
#    previo 2007-2014 y posterior 2015-2019 en el ajuste, SDID de synthdid, cada carrera de control tratada por turno con
#    QF fuera de sus donantes. Las brechas de cada año y el ajuste previo no dependen de la ventana.
#  - Cada carrera elige su ventana en cada eslabón con series anuales, por separado, entre las diez de al menos dos años
#    seguidos dentro de 2015-2019: 10 x 10 x 10 = 1.000 especificaciones. El ingreso tiene una sola medida.
#  - Lugar con signo entre las carreras del eslabón, empates en contra. Nivel de la cadena de c en s: el mayor de sus lugares
#    relativos si su ajuste está fuera del tercio peor en los tres eslabones; si no, 1. Q(c): el menor nivel de c.
#  - p afinado: carreras con Q(c) <= Q(QF), QF incluida, sobre las que compiten; empates en contra de QF.
#  - Principal: tres eslabones con series anuales, 18 carreras; resiste si p <= 2/18. Con el ingreso, 17 carreras.
#  - Universo de 50: tres eslabones, resiste si p <= 5/50; con el ingreso, las 34 que lo tienen.
#  - Se informan: el lugar de QF en cada eslabón y ventana; la mejor cadena de QF y de las dos carreras de control más
#    cercanas, con sus ventanas; la versión reducida (demanda 2015-2019 y una ventana común a programas y matrícula entre las
#    cuatro que terminan en 2019).
# Guardas: el núcleo del 134 (demanda +5,75, 1 de 18, ajuste 8; programas +0,387, 2 de 18, ajuste 4; matrícula +0,350,
# 1 de 18, ajuste 11; p de la cadena 0,111; matrícula 2015-2019 +0,145, 3 de 18 con signo) y el universo del 135 (2, 4 y 4
# de 50; ajustes 27, 4 y 20; p 0,088).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid)})
coma <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")
LINKS <- c("demanda", "programas", "matricula")
VENTANAS <- unlist(lapply(2015:2018, function(a) lapply((a + 1):2019, function(b) a:b)), recursive = FALSE)
names(VENTANAS) <- sapply(VENTANAS, function(v) paste0(min(v), "-", max(v)))
stopifnot(length(VENTANAS) == 10)
lugar <- function(x, u) sum(x >= x[[u]], na.rm = TRUE)                        # con signo; empates en contra de u

# --- Pool: brechas anuales y ajuste del script 134 ---------------------------------------------------------------------
N <- readRDS("data/processed/cadena_fecha_unica_nucleo.rds")$E
qf <- "QUIMICA Y FARMACIA"; pool <- rownames(N$demanda$anual); stopifnot(length(pool) == 18, pool[1] == qf)
ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
ingreso <- setNames(ing$ingreso, ing$carrera)[pool]
anual_pool <- lapply(setNames(LINKS, LINKS), function(k) N[[k]]$anual)
pre_pool <- lapply(setNames(LINKS, LINKS), function(k) N[[k]]$pre[pool])

# --- Guardas del pool -------------------------------------------------------------------------------------------------
ef_v <- function(anual, v) rowMeans(anual[, as.character(v), drop = FALSE])
fitr <- function(pre, u) sum(pre <= pre[[u]])
d <- ef_v(anual_pool$demanda, 2015:2019); p <- ef_v(anual_pool$programas, 2018:2019); m <- ef_v(anual_pool$matricula, 2018:2019)
stopifnot(round(d[[qf]], 2) == 5.75, lugar(d, qf) == 1, fitr(pre_pool$demanda, qf) == 8,
          round(p[[qf]], 3) == 0.387, lugar(p, qf) == 2, fitr(pre_pool$programas, qf) == 4,
          round(m[[qf]], 3) == 0.350, lugar(m, qf) == 1, fitr(pre_pool$matricula, qf) == 11,
          round(ef_v(anual_pool$matricula, 2015:2019)[[qf]], 3) == 0.145, lugar(ef_v(anual_pool$matricula, 2015:2019), qf) == 3,
          sum(!is.na(ingreso)) == 17, round(ingreso[[qf]], 3) == 0.174, lugar(ingreso[!is.na(ingreso)], qf) == 1)
p_cad <- max(1 / 17, 1 / 18, 2 / 18, 1 / 18); stopifnot(round(p_cad, 3) == 0.111)
for (k in LINKS) stopifnot(all(abs(N[[k]]$ef[pool] - ef_v(anual_pool[[k]], c(demanda = list(2015:2019), programas = list(2018:2019),
                                                                              matricula = list(2018:2019))[[k]])) < 1e-12))

# --- Universo: se estima de nuevo con el código del 135, guardando las brechas anuales ------------------------------------
s88u <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
cu <- readRDS("data/processed/cadena_universo_programas.rds")
uni <- list(demanda = s88u |> filter(eslabon == "demanda") |> transmute(carrera, anio, valor),
            programas = cu$series_programas |> transmute(carrera, anio, valor),
            matricula = s88u |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor))
U <- sort(unique(uni$demanda$carrera)); qfu <- "Química y Farmacia"; stopifnot(length(U) == 50, qfu %in% U)
U <- c(qfu, setdiff(U, qfu))
iu <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")$cambio_universo
ingreso_u <- setNames(iu$cambio, iu$carrera); stopifnot(length(ingreso_u) == 34)
estimar <- function(dat, tratada, donantes, inicio = 2015) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat"); T0 <- S$T0
  e <- synthdid_estimate(S$Y, S$N0, T0); w <- attr(e, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE]); gap <- Y[tr, ] - (sc + sum(w$lambda * (Y[tr, 1:T0] - sc[1:T0])))
  aa <- as.integer(colnames(Y)); names(gap) <- aa
  list(gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
anual_u <- list(); pre_u <- list()
for (k in LINKS) {
  otras <- setdiff(U, qfu)
  r <- c(setNames(list(estimar(uni[[k]], qfu, otras)), qfu),
         setNames(lapply(otras, function(x) estimar(uni[[k]], x, setdiff(otras, x))), otras))
  anual_u[[k]] <- t(sapply(r, function(u) u$gap[as.character(2007:2019)])); colnames(anual_u[[k]]) <- 2007:2019
  pre_u[[k]] <- sapply(r, `[[`, "pre")
}
R135 <- readRDS("data/processed/cadena_fecha_unica_robustez.rds")$universo
vent_u <- list(demanda = 2015:2019, programas = 2018:2019, matricula = 2018:2019)
for (k in LINKS) {
  e <- ef_v(anual_u[[k]], vent_u[[k]])
  stopifnot(max(abs(e[names(R135[[k]]$ef)] - R135[[k]]$ef)) < 1e-10, lugar(e, qfu) == R135[[k]]$lugar,
            fitr(pre_u[[k]], qfu) == R135[[k]]$fit)
}
stopifnot(identical(sapply(LINKS, function(k) R135[[k]]$lugar), c(demanda = 2L, programas = 4L, matricula = 4L)),
          identical(sapply(LINKS, function(k) R135[[k]]$fit), c(demanda = 27L, programas = 4L, matricula = 20L)),
          lugar(ingreso_u, qfu) == 3)
cat("Guardas cumplidas: pool del 134 (demanda +5,75 1/18 ajuste 8; programas +0,387 2/18 ajuste 4; matrícula +0,350 1/18",
    "ajuste 11; 2015-2019 +0,145 3/18; ingreso 0,174 1/17; p de la cadena 0,111) y universo del 135 (2, 4 y 4 de 50;",
    "ajustes 27, 4 y 20; ingreso 3 de 34; efectos idénticos).\n")

# --- La búsqueda ---------------------------------------------------------------------------------------------------------
# lugares[[k]]: matriz carreras x ventanas con el lugar con signo de cada carrera entre las del eslabón
buscar <- function(anual, pre, ingreso, foco, techo) {
  unidades <- rownames(anual[[1]]); n <- length(unidades)
  lug <- lapply(anual, function(a) sapply(VENTANAS, function(v) { e <- ef_v(a, v); sapply(unidades, function(u) lugar(e, u)) }))
  ef <- lapply(anual, function(a) sapply(VENTANAS, function(v) ef_v(a, v)))
  ajuste_ok <- sapply(unidades, function(u) all(sapply(pre, function(p) fitr(p, u) <= floor(2 * n / 3))))
  grilla <- expand.grid(demanda = names(VENTANAS), programas = names(VENTANAS), matricula = names(VENTANAS),
                        stringsAsFactors = FALSE)
  # Nivel de cada carrera en cada especificación (tres eslabones)
  nivel <- sapply(unidades, function(u) {
    if (!ajuste_ok[[u]]) return(rep(1, nrow(grilla)))
    pmax(lug$demanda[u, grilla$demanda], lug$programas[u, grilla$programas], lug$matricula[u, grilla$matricula]) / n
  })
  Q3 <- apply(nivel, 2, min)
  # Con el ingreso: las carreras que lo tienen, con su lugar relativo entre ellas
  ii <- ingreso[!is.na(ingreso)]; ni <- length(ii)
  rel_ing <- sapply(names(ii), function(u) lugar(ii, u) / ni)
  Q4 <- sapply(names(ii), function(u) max(Q3[[u]], rel_ing[[u]]))
  # Versión reducida: demanda 2015-2019 y una ventana común a programas y matrícula entre las que terminan en 2019
  comunes <- c("2015-2019", "2016-2019", "2017-2019", "2018-2019")
  nivel_r <- sapply(unidades, function(u) {
    if (!ajuste_ok[[u]]) return(rep(1, length(comunes)))
    pmax(lug$demanda[u, "2015-2019"], lug$programas[u, comunes], lug$matricula[u, comunes]) / n })
  Q3r <- apply(nivel_r, 2, min)
  # La cadena de QF se cumple en una especificación si cada eslabón queda dentro del techo, con el ajuste aceptable
  cumple_qf <- ajuste_ok[[foco]] & nivel[, foco] <= techo / n
  list(n = n, lug = lug, ef = ef, ajuste_ok = ajuste_ok, grilla = grilla, nivel = nivel, Q3 = Q3, Q4 = Q4, Q3r = Q3r,
       p3 = sum(Q3 <= Q3[[foco]]) / n, p4 = sum(Q4 <= Q4[[foco]]) / ni, p3r = sum(Q3r <= Q3r[[foco]]) / n, ni = ni,
       cumple_qf = sum(cumple_qf), mejor = function(u) {
         i <- which(nivel[, u] == Q3[[u]])
         grilla[i[1], ] |> mutate(nivel = Q3[[u]], n_especificaciones = length(i)) })
}
B <- buscar(anual_pool, pre_pool, ingreso, qf, 2)
BU <- buscar(anual_u, pre_u, ingreso_u[U], qfu, 5)

# --- Resultados del pool ----------------------------------------------------------------------------------------------
cat("\n=== QF en cada eslabón y cada ventana (pool de 18): efecto | lugar con signo ===\n")
tabqf <- bind_rows(lapply(LINKS, function(k) data.frame(eslabon = k, ventana = names(VENTANAS),
  efecto = round(B$ef[[k]][qf, ], 3), lugar = B$lug[[k]][qf, ])))
print(tabqf |> mutate(celda = paste0(coma(efecto), " (", lugar, ")")) |> select(eslabon, ventana, celda) |>
        pivot_wider(names_from = eslabon, values_from = celda) |> as.data.frame(), row.names = FALSE)

cat("\nAjuste aceptable en los tres eslabones (fuera del tercio peor):",
    sum(B$ajuste_ok), "de 18. Fuera por el ajuste:", paste(names(B$ajuste_ok)[!B$ajuste_ok], collapse = ", "), "\n")
orden <- sort(B$Q3)
cat("\n=== Mejor cadena de cada carrera, tres eslabones (nivel = peor lugar relativo; 1 = ajuste en el tercio peor) ===\n")
print(data.frame(carrera = names(orden), mejor_nivel = round(orden, 3), peor_lugar_de_18 = round(orden * 18)), row.names = FALSE)
cat(sprintf("\nQF: Q = %s (peor lugar %d de 18). p afinado, tres eslabones = %d/18 = %s. %s (umbral 2/18)\n",
            coma(B$Q3[[qf]]), round(B$Q3[[qf]] * 18), round(B$p3 * 18), coma(B$p3),
            ifelse(B$p3 <= 2 / 18 + 1e-12, "RESISTE", "NO RESISTE")))
cat(sprintf("Con el ingreso (17 carreras): p afinado = %d/17 = %s\n", round(B$p4 * 17), coma(B$p4)))
cat(sprintf("Versión reducida (demanda 2015-2019; ventana común a programas y matrícula entre las 4 que terminan en 2019): p = %d/18 = %s\n",
            round(B$p3r * 18), coma(B$p3r)))
cat(sprintf("La cadena de QF (1 o 2 en los tres eslabones) se cumple en %d de las 1.000 especificaciones\n", B$cumple_qf))
cerca <- names(sort(B$Q3[setdiff(names(B$Q3), qf)]))[1:2]
cat("\nMejor cadena de QF y de las dos carreras de control más cercanas (primera especificación que la alcanza):\n")
for (u in c(qf, cerca)) {
  b <- B$mejor(u)
  cat(sprintf("  %-28s nivel %s | demanda %s (%d), programas %s (%d), matrícula %s (%d) | alcanzada en %d especificaciones\n",
              substr(u, 1, 28), coma(b$nivel), b$demanda, B$lug$demanda[u, b$demanda], b$programas, B$lug$programas[u, b$programas],
              b$matricula, B$lug$matricula[u, b$matricula], b$n_especificaciones))
}
cat("\nLugar de las dos más cercanas en cada eslabón y ventana (con signo, entre 18):\n")
for (u in cerca) {
  cat(" ", u, "\n")
  print(as.data.frame(sapply(LINKS, function(k) B$lug[[k]][u, ])), row.names = TRUE)
}

# --- Resultados del universo ------------------------------------------------------------------------------------------
cat("\n=== Universo de 50 ===\n")
tabu <- bind_rows(lapply(LINKS, function(k) data.frame(eslabon = k, ventana = names(VENTANAS),
  celda = paste0(coma(BU$ef[[k]][qfu, ]), " (", BU$lug[[k]][qfu, ], ")"))))
print(tabu |> pivot_wider(names_from = eslabon, values_from = celda) |> as.data.frame(), row.names = FALSE)
ordu <- sort(BU$Q3)
cat("\nLas diez mejores cadenas del universo (tres eslabones):\n")
print(data.frame(carrera = names(ordu)[1:10], mejor_nivel = round(ordu[1:10], 3), peor_lugar_de_50 = round(ordu[1:10] * 50)),
      row.names = FALSE)
cat(sprintf("\nQF: Q = %s (peor lugar %d de 50). p afinado, tres eslabones = %d/50 = %s. %s (umbral 5/50)\n",
            coma(BU$Q3[[qfu]]), round(BU$Q3[[qfu]] * 50), round(BU$p3 * 50), coma(BU$p3),
            ifelse(BU$p3 <= 5 / 50 + 1e-12, "RESISTE", "NO RESISTE")))
cat(sprintf("Con el ingreso (34 carreras): p afinado = %d/34 = %s\n", round(BU$p4 * 34), coma(BU$p4)))
cat(sprintf("Versión reducida: p = %d/50 = %s\n", round(BU$p3r * 50), coma(BU$p3r)))
cat(sprintf("La cadena de QF (entre las cinco primeras en los tres) se cumple en %d de las 1.000 especificaciones\n", BU$cumple_qf))

saveRDS(list(ventanas = names(VENTANAS),
             pool = list(lugares = B$lug, efectos = B$ef, ajuste_ok = B$ajuste_ok, Q3 = B$Q3, Q4 = B$Q4, Q3r = B$Q3r,
                         p3 = B$p3, p4 = B$p4, p3r = B$p3r, cumple_qf = B$cumple_qf, tabla_qf = tabqf),
             universo = list(lugares = BU$lug, efectos = BU$ef, ajuste_ok = BU$ajuste_ok, Q3 = BU$Q3, Q4 = BU$Q4, Q3r = BU$Q3r,
                             p3 = BU$p3, p4 = BU$p4, p3r = BU$p3r, cumple_qf = BU$cumple_qf, anual = anual_u, pre = pre_u)),
        "data/processed/busqueda_ventanas_fecha_unica.rds")
cat("\nGuardado data/processed/busqueda_ventanas_fecha_unica.rds\n")
