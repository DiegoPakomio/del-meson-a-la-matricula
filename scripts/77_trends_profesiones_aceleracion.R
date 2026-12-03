# ==============================================================================
# 77_trends_profesiones_aceleracion.R
# ¿SE ACELERA EL INTERES DE BUSQUEDA POR LA PROFESION DE QUIMICO FARMACEUTICO?
#
# ------------------------------------------------------------------------------
# POR QUE ESTE EJERCICIO
# ------------------------------------------------------------------------------
# Idea de Diego (2026-09-23), a partir de la objecion de su companero sobre
# separar el desplazamiento de demanda de la expansion de capacidad.
#
# El argumento: Google Trends es la UNICA medida de demanda del proyecto que NO
# esta contaminada por la capacidad. Las primeras preferencias son una medida
# restringida, porque solo se puede postular a programas que existen, y en 2013
# QF tenia nueve. Una busqueda no tiene esa restriccion: alguien en Punta Arenas
# puede buscar "quimico farmaceutico" sin que exista un programa cerca.
#
# Si el interes se acelera ANTES de la expansion de cupos de 2018, la curva de
# demanda se movio sola. Eso no identifica nada, pero es el unico indicador
# disponible que no puede confundirse con una decision de oferta.
#
# SE USAN LOS NOMBRES DE PROFESION, no los de carrera. "Quimico farmaceutico" no
# lo busca nadie salvo pensando en la profesion, mientras que "derecho" en
# espanol significa otra cosa y "medicina" la busca quien tiene una duda de
# salud. Los diez terminos de profesion son todos inequivocos.
#
# ------------------------------------------------------------------------------
# EL ANTECEDENTE QUE OBLIGA AL PLACEBO
# ------------------------------------------------------------------------------
# El script 72 (hallazgo 1ar) ya intento usar Trends y FRACASO, por una razon que
# hay que tener presente acá: el interes por QF venia subiendo en TODO el periodo,
# asi que cualquier estadistico sin placebo "pasaba". Repitiendo el calculo
# centrado en cada una de las 150 semanas, QF quedaba 1a o 2a en el 41% de ellas.
#
# Por eso este criterio incorpora el placebo in-time DESDE EL PRINCIPIO, y por eso
# el estadistico es un cambio de PENDIENTE y no un cambio de nivel: una serie que
# sube siempre tiene salto de nivel en cualquier fecha de corte.
#
# ------------------------------------------------------------------------------
# CRITERIO FIJADO ANTES DE CORRER
# ------------------------------------------------------------------------------
#
# (1) UNIDADES: los diez terminos de profesion descargados por el script 60, con
#     QF incluida. Piso mecanico del p = 1/10 = 0,100. Se declara de antemano.
#
# (2) SERIE: interes mensual en Chile, enero 2009 a diciembre 2019, 132 meses por
#     termino, verificadas completas. Cuatro series traen meses en cero (QF tiene
#     cinco), asi que se trabaja con log(S + 1). Declarado.
#
# (3) ESTADISTICO: ACELERACION, no cambio de nivel.
#       pendiente = coeficiente de MCO de log(S+1) contra el indice de mes,
#                   estimado por separado antes y despues del corte.
#       aceleracion = pendiente_despues - pendiente_antes.
#     El cambio de nivel se reporta solo como sensibilidad, porque una serie
#     creciente lo tiene alto en cualquier fecha de corte.
#
# (4) FECHA DE CORTE VERDADERA: enero de 2014. La Ley 20.724 se publico en
#     febrero de 2014.
#
# (5) RANGO: se ordenan las diez profesiones por aceleracion descendente y se
#     ubica a QF. p = rango / 10.
#
# (6) PLACEBO IN-TIME, que es lo que decide si el ejercicio vale algo. Se repite
#     todo el calculo poniendo el corte en CADA mes que deje al menos 24 meses a
#     cada lado (meses 25 a 108, unas 84 fechas candidatas). Para cada fecha se
#     calcula el rango de QF entre las diez. Se reporta que fraccion de las fechas
#     candidatas le da a QF un rango igual o mejor que el de enero de 2014.
#
#     ADVERTENCIA DECLARADA: las fechas de corte vecinas estan muy correlacionadas,
#     asi que esa fraccion es una medida de cuan distinguible es 2014, NO un
#     p-value con cobertura. No se la debe reportar como p-value.
#
# (7) VEREDICTO PRE-DECLARADO. Para que el resultado sea informativo tienen que
#     cumplirse LAS DOS condiciones:
#       (a) QF queda en rango 1 o 2 de 10 con el corte de enero de 2014, y
#       (b) menos del 10% de las fechas candidatas le dan a QF un rango igual o
#           mejor.
#     Si falla cualquiera de las dos, el veredicto es NULO y se reporta nulo, como
#     se reporto el del script 72. Un nulo aca significa que el interes de busqueda
#     no distingue el momento de la reforma, no que la demanda no se haya movido.
#
# (8) SENSIBILIDADES DECLARADAS, todas se reportan pasen o no:
#       (i)   corte en enero de 2015, la primera admision que pudo responder
#       (ii)  ventana minima de 36 meses en vez de 24 para el placebo
#       (iii) cambio de NIVEL en vez de cambio de pendiente
#       (iv)  los nueve nombres de CARRERA inequivocos en vez de profesiones
#       (v)   el pool completo de 18 nombres de carrera. Se declara de antemano que
#             su piso de 0,056 NO es evidencia mas fuerte que el 0,100 de los diez
#             terminos limpios: nueve de esos dieciocho miden otra cosa, y agregar
#             comparadores ruidosos hace el ranking mas facil de ganar, no mas
#             informativo. Misma logica que el pool de donantes del paper.
#       (vi)  chequeo de muestreo con muestreo_qf_contador, que el script 60 bajo
#             justamente para medir cuanto cambia la muestra de Google entre
#             consultas.
#
# (9) LO QUE ESTO NO HACE. No identifica un efecto causal. No separa demanda de
#     capacidad por si solo: muestra si el interes, que es una medida libre de la
#     restriccion de oferta, se movio y cuando. Google Trends trabaja sobre una
#     muestra de busquedas y es un indice normalizado por termino, asi que los
#     niveles no son comparables entre terminos; por eso todo el analisis usa
#     cambios dentro de cada serie.
# ==============================================================================

suppressMessages({library(jsonlite); library(dplyr)})

DIR <- "data/raw/google_trends"
pp  <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")

profesiones <- c(
  "p_quimico_farmaceutico", "p_tecnologo_medico", "p_kinesiologo", "p_matrona",
  "p_medico_veterinario", "p_nutricionista", "p_fonoaudiologo",
  "p_ingeniero_comercial", "p_ingeniero_civil_industrial", "p_ingeniero_constructor")
QF <- "p_quimico_farmaceutico"

carreras_9 <- c("qf", "contador_auditor", "ing_civil_industrial", "ing_comercial",
                "ing_construccion", "tecnologia_medica", "nutricion",
                "obstetricia", "medicina_veterinaria")
carreras_18 <- c(carreras_9, "derecho", "enfermeria", "fonoaudiologia",
                 "kinesiologia", "medicina", "odontologia", "terapia_ocupacional",
                 "arquitectura", "psicologia")

# ---- Lectura, identica al script 61 -------------------------------------------
leer <- function(id) {
  x <- fromJSON(file.path(DIR, paste0(id, ".json")), simplifyVector = FALSE)$default$timelineData
  fecha <- as.Date(as.POSIXct(as.numeric(vapply(x, function(e) e$time, "")),
                              origin = "1970-01-01", tz = "UTC"))
  v <- as.numeric(vapply(x, function(e) as.numeric(unlist(e$value))[1], numeric(1)))
  data.frame(id = id, fecha = fecha, S = v, stringsAsFactors = FALSE)
}

cargar <- function(ids) {
  d <- do.call(rbind, lapply(ids, leer))
  d$t <- as.integer(format(d$fecha, "%Y")) * 12 + as.integer(format(d$fecha, "%m"))
  d$t <- d$t - min(d$t) + 1
  d$ly <- log(d$S + 1)
  d
}

# ---- Estadisticos --------------------------------------------------------------
pend <- function(y, t) if (length(y) < 6) NA_real_ else unname(coef(lm(y ~ t))[2])

aceleracion <- function(d, corte_t) {
  vapply(split(d, d$id), function(s) {
    a <- s[s$t <  corte_t, ]; b <- s[s$t >= corte_t, ]
    pend(b$ly, b$t) - pend(a$ly, a$t)
  }, numeric(1))
}

nivel <- function(d, corte_t) {
  vapply(split(d, d$id), function(s) {
    mean(s$ly[s$t >= corte_t]) - mean(s$ly[s$t < corte_t])
  }, numeric(1))
}

rango_de <- function(v, quien) unname(rank(-v, ties.method = "min")[quien])

# ---- Datos y corte verdadero ---------------------------------------------------
d <- cargar(profesiones)
stopifnot(all(table(d$id) == 132))
fechas <- sort(unique(d$fecha))
t_de <- function(anio, mes) {
  i <- which(format(fechas, "%Y-%m") == sprintf("%d-%02d", anio, mes))
  stopifnot(length(i) == 1); i
}
T_2014 <- t_de(2014, 1)

cat("==============================================================\n")
cat("INTERES DE BUSQUEDA POR PROFESION: ACELERACION EN 2014\n")
cat("==============================================================\n")
cat("\nseries:", length(profesiones), "profesiones x 132 meses (ene 2009 - dic 2019)\n")
cat("piso mecanico del p = 1/10 =", pp(1/10), "\n")
cat("meses en cero por serie (se usa log(S+1)):\n")
z <- d %>% group_by(id) %>% summarise(ceros = sum(S == 0), .groups = "drop")
for (i in seq_len(nrow(z))) if (z$ceros[i] > 0) cat("   ", z$id[i], z$ceros[i], "\n")

acc <- aceleracion(d, T_2014)
ord <- sort(acc, decreasing = TRUE)
cat("\n--- ACELERACION con corte en enero de 2014 (log puntos por mes) ---\n")
for (n in names(ord))
  cat(sprintf("   %-30s %9s %s\n", n, pp(ord[[n]], 5), ifelse(n == QF, "  <-- QF", "")))

r_real <- rango_de(acc, QF)
cat(sprintf("\n   QF: rango %d de %d   ->   p = %s\n", r_real, length(acc), pp(r_real/length(acc))))

# ---- Placebo in-time -----------------------------------------------------------
cands <- seq(25, 132 - 24)
rangos <- vapply(cands, function(b) rango_de(aceleracion(d, b), QF), numeric(1))
frac <- mean(rangos <= r_real)

cat("\n--- PLACEBO IN-TIME (criterio 6) ---\n")
cat("   fechas de corte candidatas (>= 24 meses por lado):", length(cands), "\n")
cat("   fechas donde QF queda en rango", r_real, "o mejor:", sum(rangos <= r_real),
    sprintf("(%s%%)", pp(100*frac, 1)), "\n")
cat("   distribucion del rango de QF entre las fechas candidatas:\n")
print(table(rangos))
cat("\n   ADVERTENCIA DECLARADA: las fechas vecinas estan correlacionadas, asi que\n")
cat("   esa fraccion mide cuan distinguible es 2014, NO es un p-value con cobertura.\n")

# ---- Veredicto pre-declarado ---------------------------------------------------
cond_a <- r_real <= 2
cond_b <- frac < 0.10
ver <- if (cond_a && cond_b) "INFORMATIVO: 2014 destaca" else "NULO"
cat("\n--- VEREDICTO PRE-DECLARADO (criterio 7) ---\n")
cat("   (a) QF en rango 1 o 2 de 10:", ifelse(cond_a, "SE CUMPLE", "NO se cumple"),
    sprintf("(rango %d)", r_real), "\n")
cat("   (b) menos del 10%% de las fechas candidatas igual o mejor:",
    ifelse(cond_b, "SE CUMPLE", "NO se cumple"), sprintf("(%s%%)", pp(100*frac, 1)), "\n")
cat("   VEREDICTO:", ver, "\n")

# ---- Sensibilidades ------------------------------------------------------------
cat("\n==============================================================\n")
cat("SENSIBILIDADES DECLARADAS\n")
cat("==============================================================\n")

T_2015 <- t_de(2015, 1)
a15 <- aceleracion(d, T_2015); r15 <- rango_de(a15, QF)
cat("\n(i) corte en enero de 2015: QF rango", r15, "de 10, p =", pp(r15/10), "\n")

c36 <- seq(37, 132 - 36)
r36 <- vapply(c36, function(b) rango_de(aceleracion(d, b), QF), numeric(1))
cat("\n(ii) ventana minima de 36 meses:", length(c36), "fechas candidatas,",
    sprintf("%s%%", pp(100*mean(r36 <= r_real), 1)), "igual o mejor\n")

nv <- nivel(d, T_2014); rnv <- rango_de(nv, QF)
rnv_pl <- vapply(cands, function(b) rango_de(nivel(d, b), QF), numeric(1))
cat("\n(iii) cambio de NIVEL en vez de pendiente: QF rango", rnv, "de 10;",
    sprintf("%s%%", pp(100*mean(rnv_pl <= rnv), 1)),
    "de las fechas candidatas igual o mejor\n")
cat("      (si esta fraccion es alta, confirma por que el nivel no sirve)\n")

d9 <- cargar(carreras_9); a9 <- aceleracion(d9, T_2014); r9 <- rango_de(a9, "qf")
cat("\n(iv) nueve nombres de CARRERA inequivocos: QF rango", r9, "de 9, p =", pp(r9/9), "\n")

d18 <- cargar(carreras_18); a18 <- aceleracion(d18, T_2014); r18 <- rango_de(a18, "qf")
cat("\n(v) pool completo de 18 nombres de carrera: QF rango", r18, "de 18, p =", pp(r18/18), "\n")
cat("    Declarado de antemano: ese piso de 0,056 NO es evidencia mas fuerte.\n")

ms <- tryCatch({
  x <- fromJSON(file.path(DIR, "muestreo_qf_contador.json"), simplifyVector = FALSE)$default$timelineData
  length(x)
}, error = function(e) NA)
cat("\n(vi) chequeo de muestreo: consulta conjunta QF + Contador Auditor,",
    ifelse(is.na(ms), "no disponible", paste(ms, "meses")), "\n")

res <- list(profesiones = profesiones, acc_2014 = acc, rango_qf = r_real,
            placebo = list(fechas = cands, rangos = rangos, fraccion = frac),
            veredicto = ver, cond = c(a = cond_a, b = cond_b),
            sens = list(corte_2015 = r15, vent36 = mean(r36 <= r_real),
                        nivel = list(rango = rnv, frac = mean(rnv_pl <= rnv)),
                        carreras9 = r9, carreras18 = r18),
            criterio = "header del script 77, commiteado antes de correr",
            fecha = Sys.Date())
saveRDS(res, "data/processed/trends_profesiones_aceleracion.rds")
cat("\nGuardado: data/processed/trends_profesiones_aceleracion.rds\n")
