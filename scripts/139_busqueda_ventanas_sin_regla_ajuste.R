# ==============================================================================
# 139_busqueda_ventanas_sin_regla_ajuste.R
# La búsqueda de ventanas con la cadena con una sola fecha, sin la regla de ajuste (adenda del criterio de D8).
#
# Criterio y adenda fijados y subidos antes de correr: docs/criterio_busqueda_ventanas_fecha_unica.md (adenda aprobada en
# b8ebae5). No se estima nada nuevo: usa los lugares de cada carrera en cada eslabón y ventana que guardó el script 138.
#  - Sin la regla, el nivel de cada carrera en cada especificación es el peor de sus lugares relativos, cualquiera sea su
#    ajuste previo. Q(c) es el menor nivel; p afinado: carreras con Q(c) <= Q(QF), QF incluida, sobre las que compiten.
#  - Pool y universo; tres eslabones y con el ingreso; versión reducida.
#  - Se informan las carreras que igualan o superan a QF, con su mejor especificación y el lugar de su ajuste previo, y en
#    el universo la mejor cadena de Ingeniería en Control de Gestión y de Administración Pública.
#  - Lectura: la regla de ajuste sigue siendo la principal. Umbrales: <= 2/18 en el pool y <= 5/50 en el universo.
# Guarda: con la regla, reproduce los p de 1dd (1/18, 1/17, 1/50 y 1/34; 1/18 y 1/50 en la versión reducida).
# ==============================================================================

suppressMessages({library(dplyr)})
coma <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")
LINKS <- c("demanda", "programas", "matricula")
lugar <- function(x, u) sum(x >= x[[u]], na.rm = TRUE)
fitr <- function(pre, u) sum(pre <= pre[[u]])

R <- readRDS("data/processed/busqueda_ventanas_fecha_unica.rds")
V <- R$ventanas; stopifnot(length(V) == 10)
comunes <- c("2015-2019", "2016-2019", "2017-2019", "2018-2019")
grilla <- expand.grid(demanda = V, programas = V, matricula = V, stringsAsFactors = FALSE)

# Ajuste previo de cada carrera: el pool del 134 y el universo del 138
N <- readRDS("data/processed/cadena_fecha_unica_nucleo.rds")$E
pre_pool <- lapply(setNames(LINKS, LINKS), function(k) N[[k]]$pre)
pre_u <- R$universo$pre
ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
iu <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")$cambio_universo

niveles <- function(lug, ajuste_ok, con_regla) {
  unidades <- rownames(lug$demanda); n <- length(unidades)
  nivel <- sapply(unidades, function(u) {
    if (con_regla && !ajuste_ok[[u]]) return(rep(1, nrow(grilla)))
    pmax(lug$demanda[u, grilla$demanda], lug$programas[u, grilla$programas], lug$matricula[u, grilla$matricula]) / n })
  red <- sapply(unidades, function(u) {
    if (con_regla && !ajuste_ok[[u]]) return(rep(1, length(comunes)))
    pmax(lug$demanda[u, "2015-2019"], lug$programas[u, comunes], lug$matricula[u, comunes]) / n })
  list(n = n, nivel = nivel, Q3 = apply(nivel, 2, min), Q3r = apply(red, 2, min))
}
resumen <- function(lug, ajuste_ok, ingreso, foco, con_regla) {
  b <- niveles(lug, ajuste_ok, con_regla)
  ii <- ingreso[!is.na(ingreso)]; ni <- length(ii)
  Q4 <- sapply(names(ii), function(u) max(b$Q3[[u]], lugar(ii, u) / ni))
  c(b, list(Q4 = Q4, ni = ni, p3 = sum(b$Q3 <= b$Q3[[foco]]) / b$n, p4 = sum(Q4 <= Q4[[foco]]) / ni,
            p3r = sum(b$Q3r <= b$Q3r[[foco]]) / b$n))
}
mejor <- function(b, lug, pre, u) {
  i <- which(b$nivel[, u] == b$Q3[[u]]); g <- grilla[i[1], ]
  sprintf("nivel %s (peor lugar %d de %d) | demanda %s (%d), programas %s (%d), matrícula %s (%d) | ajuste %d, %d y %d | en %d especificaciones",
          coma(b$Q3[[u]]), round(b$Q3[[u]] * b$n), b$n, g$demanda, lug$demanda[u, g$demanda], g$programas, lug$programas[u, g$programas],
          g$matricula, lug$matricula[u, g$matricula], fitr(pre$demanda, u), fitr(pre$programas, u), fitr(pre$matricula, u), length(i))
}

# --- Pool ---------------------------------------------------------------------------------------------------------------
qf <- "QUIMICA Y FARMACIA"; LP <- R$pool$lugares; okp <- R$pool$ajuste_ok
ingreso <- setNames(ing$ingreso[match(rownames(LP$demanda), ing$carrera)], rownames(LP$demanda))
con <- resumen(LP, okp, ingreso, qf, TRUE)
stopifnot(abs(con$p3 - 1 / 18) < 1e-12, abs(con$p4 - 1 / 17) < 1e-12, abs(con$p3r - 1 / 18) < 1e-12,
          max(abs(con$Q3 - R$pool$Q3[names(con$Q3)])) < 1e-12)

# --- Universo -----------------------------------------------------------------------------------------------------------
qfu <- "Química y Farmacia"; LU <- R$universo$lugares; oku <- R$universo$ajuste_ok
ingreso_u <- setNames(iu$cambio[match(rownames(LU$demanda), iu$carrera)], rownames(LU$demanda))
conu <- resumen(LU, oku, ingreso_u, qfu, TRUE)
stopifnot(abs(conu$p3 - 1 / 50) < 1e-12, abs(conu$p4 - 1 / 34) < 1e-12, abs(conu$p3r - 1 / 50) < 1e-12,
          max(abs(conu$Q3 - R$universo$Q3[names(conu$Q3)])) < 1e-12)
cat("Guarda cumplida: con la regla de ajuste se reproducen los p de 1dd (pool 1/18, 1/17 y 1/18 reducida; universo 1/50,",
    "1/34 y 1/50 reducida) y los mejores niveles de cada carrera.\n")

# --- Sin la regla -------------------------------------------------------------------------------------------------------
sin <- resumen(LP, okp, ingreso, qf, FALSE)
cat("\n=== POOL SIN LA REGLA DE AJUSTE ===\n")
o <- sort(sin$Q3)
print(data.frame(carrera = names(o), mejor_nivel = round(o, 3), peor_lugar_de_18 = round(o * 18),
                 ajuste = sapply(names(o), function(u) paste(fitr(pre_pool$demanda, u), fitr(pre_pool$programas, u),
                                                             fitr(pre_pool$matricula, u), sep = "/")))[1:8, ], row.names = FALSE)
cat(sprintf("\nQF: nivel %s. p afinado sin la regla, tres eslabones = %d/18 = %s (%s umbral de 2/18)\n", coma(sin$Q3[[qf]]),
            round(sin$p3 * 18), coma(sin$p3), ifelse(sin$p3 <= 2 / 18 + 1e-12, "dentro del", "FUERA del")))
cat(sprintf("Con el ingreso (17): %d/17 = %s. Versión reducida: %d/18 = %s\n", round(sin$p4 * 17), coma(sin$p4),
            round(sin$p3r * 18), coma(sin$p3r)))
iguales <- setdiff(names(sin$Q3)[sin$Q3 <= sin$Q3[[qf]]], qf)
cat("Carreras que igualan o superan a QF:", ifelse(length(iguales) > 0, paste(iguales, collapse = ", "), "ninguna"), "\n")
for (u in c(qf, iguales)) cat(sprintf("  %-28s %s\n", substr(u, 1, 28), mejor(sin, LP, pre_pool, u)))
if (length(iguales) > 0) {
  ig4 <- intersect(iguales, names(sin$Q4)); ig4 <- ig4[sin$Q4[ig4] <= sin$Q4[[qf]]]
  cat("Con el ingreso, igualan o superan a QF:", ifelse(length(ig4) > 0, paste(ig4, collapse = ", "), "ninguna"), "\n")
}

sinu <- resumen(LU, oku, ingreso_u, qfu, FALSE)
cat("\n=== UNIVERSO SIN LA REGLA DE AJUSTE ===\n")
ou <- sort(sinu$Q3)
print(data.frame(carrera = names(ou), mejor_nivel = round(ou, 3), peor_lugar_de_50 = round(ou * 50),
                 ajuste = sapply(names(ou), function(u) paste(fitr(pre_u$demanda, u), fitr(pre_u$programas, u),
                                                              fitr(pre_u$matricula, u), sep = "/")))[1:10, ], row.names = FALSE)
cat(sprintf("\nQF: nivel %s. p afinado sin la regla, tres eslabones = %d/50 = %s (%s umbral de 5/50)\n", coma(sinu$Q3[[qfu]]),
            round(sinu$p3 * 50), coma(sinu$p3), ifelse(sinu$p3 <= 5 / 50 + 1e-12, "dentro del", "FUERA del")))
cat(sprintf("Con el ingreso (34): %d/34 = %s. Versión reducida: %d/50 = %s\n", round(sinu$p4 * 34), coma(sinu$p4),
            round(sinu$p3r * 50), coma(sinu$p3r)))
igu <- setdiff(names(sinu$Q3)[sinu$Q3 <= sinu$Q3[[qfu]]], qfu)
cat("Carreras que igualan o superan a QF:", ifelse(length(igu) > 0, paste(igu, collapse = ", "), "ninguna"), "\n")
nombradas <- grep("Control de Gesti|^Administraci.n P.blica$", rownames(LU$demanda), value = TRUE)
for (u in unique(c(qfu, igu, nombradas))) cat(sprintf("  %-34s %s\n", substr(u, 1, 34), mejor(sinu, LU, pre_u, u)))
for (u in nombradas) cat(sprintf("  %s tiene el ingreso previo a la ley: %s\n", u, ifelse(is.na(ingreso_u[[u]]), "no", "sí")))

saveRDS(list(pool = sin[c("Q3", "Q4", "Q3r", "p3", "p4", "p3r")], universo = sinu[c("Q3", "Q4", "Q3r", "p3", "p4", "p3r")],
             iguales_pool = iguales, iguales_universo = igu),
        "data/processed/busqueda_ventanas_sin_regla_ajuste.rds")
cat("\nGuardado data/processed/busqueda_ventanas_sin_regla_ajuste.rds\n")
