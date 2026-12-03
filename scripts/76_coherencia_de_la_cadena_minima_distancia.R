# ==============================================================================
# 76_coherencia_de_la_cadena_minima_distancia.R
# COHERENCIA INTERNA DE LA CADENA: estimacion por minima distancia y test de
# sobreidentificacion. Es la version aplicable de la sugerencia de GMM.
#
# ------------------------------------------------------------------------------
# DE DONDE SALE
# ------------------------------------------------------------------------------
# Companeros de Diego sugirieron "un GMM con todas las proxies". Como ESTIMADOR
# no aplica: no hay regresor endogeno que instrumentar y la ponderacion optima y
# el test J asintotico necesitan N grande, con N = 18 carreras. Pero la parte de
# GMM que SI aplica es la SOBREIDENTIFICACION: si todos los eslabones fueron
# generados por un mismo shock, los tamanos tienen que cerrar entre si.
#
# Y el paper ya tiene ese test a medio hacer. El cociente 0,239 / 0,174 = 1,37 es
# la elasticidad de matricula al retorno que la cadena EXIGE. Los scripts 70 y 71
# estimaron esa misma elasticidad cuatro veces y dieron entre 0,02 y 0,20, con
# intervalos que el hallazgo 1aq ya declara "por debajo de 1,4". Este script
# formaliza esa comparacion en vez de dejarla como dos oraciones de la Seccion VII.
#
# NO produce informacion nueva: usa numeros que ya estan estimados. Produce una
# AFIRMACION CUANTITATIVA donde hoy hay una reconciliacion verbal.
#
# ------------------------------------------------------------------------------
# EL MODELO (dos ecuaciones, dos parametros)
# ------------------------------------------------------------------------------
#   (1)  dlog w = theta * s        traspaso del shock de dotacion al retorno
#   (2)  dlog E = eta   * dlog w   respuesta de la matricula al retorno
#
#   s      = shock mandatado de QF, relativo al stock habilitado previo
#   dlog w = cambio de lo que paga el titulo
#   dlog E = cambio de la matricula de primer ano
#   theta  = traspaso;  eta = elasticidad de la decision de matricularse
#
# Es deliberadamente minimo. No modela cupos, ni entrada de universidades, ni
# expectativas. Un modelo mas rico tendria mas parametros que momentos y dejaria
# de ser testeable.
#
# ------------------------------------------------------------------------------
# LOS MOMENTOS Y DE DONDE SALE CADA UNO
# ------------------------------------------------------------------------------
#   M1  dlog E = 0,239        ATT del SDID, admisiones 2014-2019, pool de 18
#   M2  dlog w = 0,174        razon de ingreso al primer ano de QF contra el pool,
#                             "justo antes" (edicion 2015-2016, ingresos 2012-2014)
#                             contra "despues" (ediciones 2017-2018 a 2020-2021)
#   M3  s                     1.310 a 1.840 QF requeridos sobre el stock de QF
#                             habilitados al 2013 (registro Superintendencia)
#   M4  eta directo           cuatro estimaciones de los scripts 70 y 71
#
# Cuatro momentos, dos parametros: dos restricciones sobreidentificantes.
#
# ------------------------------------------------------------------------------
# CRITERIO FIJADO ANTES DE CORRER
# ------------------------------------------------------------------------------
#
# (1) LA PRUEBA PRINCIPAL es sobre eta, no sobre theta. La cadena implica
#     eta_cadena = M1 / M2. La pregunta pre-declarada: el RANGO de eta_cadena,
#     se superpone con los intervalos de las cuatro estimaciones directas de M4?
#     theta se REPORTA como magnitud implicada, no se testea: el stock de QF al
#     2013 tiene su propia incertidumbre y no conviene cargarla sobre el test.
#
# (2) EMPAREJAMIENTOS ADMISIBLES, declarados de antemano. Un cociente entre dos
#     estimandos distintos no es una elasticidad, asi que se restringe:
#       M1 debe ser el ATT de matricula TOTAL: 0,239 (2014-2019) o 0,298
#       (2016-2019). Los +0,149 de programas preexistentes y +0,136 de
#       universidad x ano son OTROS ESTIMANDOS segun el propio reencuadre del
#       paper, y entran solo como sensibilidad con su lectura propia.
#       M2 debe ser una especificacion de ingreso al PRIMER ano: 0,174
#       (principal), 0,152 (promedio) o 0,223 (con pandemia). La de 5to ano
#       (0,065) mide otro objeto, y el paper ya declara que a mitad de carrera el
#       ingreso solo recupera su nivel previo: entra solo como sensibilidad.
#
# (3) PONDERACION: identidad, momentos igualmente pesados. NO la inversa de la
#     covarianza. La razon es empirica y del 2026-09-22: el indice de Anderson
#     del script 75, con 17 observaciones y cuatro momentos, produjo un peso
#     NEGATIVO sobre la demanda y dejo de ser interpretable. A este N la
#     ponderacion eficiente no es confiable. La inversa de varianza va como
#     sensibilidad declarada.
#
# (4) INFERENCIA: NO asintotica y NO un test J con chi-cuadrado. Se propagan
#     intervalos sobre las especificaciones que el propio paper ya declara
#     admisibles (criterio 2), y se compara el rango resultante con los intervalos
#     de M4. Con dos parametros y cuatro momentos medidos sobre ventanas distintas,
#     un p-value asintotico seria falsa precision.
#
# (5) VEREDICTOS PRE-DECLARADOS. Se reporta el que salga, y en los tres casos el
#     resultado entra al paper con su numero en el cuerpo:
#       (a) El rango de eta_cadena queda ENTERO por encima de los cuatro
#           intervalos de M4 -> la cadena NO se reconcilia con las propias
#           estimaciones del paper bajo este modelo. Hay que escribir la
#           reconciliacion explicita: los postulantes responden a algo mas que la
#           cifra publicada, y cuanto mas.
#       (b) Se SUPERPONEN -> declarar en que esquina del rango y que fraccion del
#           rango es reconciliable. Una superposicion que exige estar en el
#           extremo favorable de ambos rangos a la vez se reporta como tal, no
#           como "es consistente".
#       (c) eta_cadena cae DENTRO del grueso de M4 -> la cadena cierra sin
#           supuestos extra. Seria el resultado mas favorable y el menos esperable.
#
# (6) AMENAZAS DECLARADAS ANTES DE VER EL NUMERO. La tercera es la que mas
#     debilita la prueba y se declara igual:
#
#     1. DESFASE TEMPORAL. El "despues" de M2 sale de ediciones publicadas entre
#        2017 y 2021. Un postulante de 2014 no podia observarlo. Entonces eta no
#        es "respuesta al ingreso observado" sino "respuesta al giro del mercado
#        laboral que el ingreso revelo despues".
#     2. M2 ES UNA RAZON, no un salario. Es el ingreso de QF relativo al pool, no
#        el nivel del salario de contratacion.
#     3. M4 NO ES EL MISMO PARAMETRO. Los scripts 70 y 71 usan admisiones 2018 y
#        2020-2024, despues de la pandemia, y miden la respuesta a la CIFRA
#        PUBLICADA, que es una senal entre varias. La cadena habla de la respuesta
#        al retorno real. Comparar los dos es informativo pero no es una prueba
#        de igualdad de parametros, y eso acota lo que el veredicto puede decir.
#     4. NO HAY RESTRICCION DE CUPOS en el modelo, pero la evidencia del paper
#        dice que la matricula estuvo limitada por cupos. Si los cupos atan, la
#        respuesta de matricula SUBESTIMA la respuesta de demanda, de modo que
#        eta_cadena es una COTA INFERIOR de la elasticidad verdadera. La tension
#        del veredicto (a) empeora, no mejora. Declarado antes de correr.
#     5. LA OFERTA DE QF NO ES PERFECTAMENTE INELASTICA en el corto plazo, asi
#        que theta implicado es una cota superior del traspaso.
#
# (7) SENSIBILIDADES DECLARADAS, todas se reportan:
#       (i)   ponderacion por inversa de varianza en vez de identidad
#       (ii)  M1 con programas preexistentes (0,149), leido como margen intensivo
#       (iii) M2 con ingreso de 5to ano (0,065)
#       (iv)  usar postulaciones DEMRE en vez de matricula como respuesta, que no
#             esta limitada por cupos y ataca la amenaza 4
#       (v)   sub-ventana 2016-2019 (M1 = 0,298)
#
# (8) LO QUE ESTO NO HACE. No identifica nada, no agrega datos y no baja ningun
#     p-value. Testea si los numeros que el paper ya reporta son mutuamente
#     consistentes bajo el modelo mas simple de la cadena. Un fracaso NO refuta el
#     paper: refuta el modelo de dos ecuaciones, o senala que la respuesta corre
#     por un canal distinto del ingreso publicado. Eso hay que escribirlo asi.
# ==============================================================================

library(dplyr)

pp <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")
nom_5to <- "(iii) 5° año"

cat("==============================================================\n")
cat("MOMENTOS, cargados de los .rds del proyecto\n")
cat("==============================================================\n")

# ---- M1: ATT de matricula (estimando: matricula total) -----------------------
s3 <- readRDS("data/processed/scm_paso3_sdid.rds")
M1 <- c("2014-2019" = as.numeric(s3$att_primario),
        "2016-2019" = as.numeric(s3$att_secundario))
cat("\nM1 dlog matricula:\n")
for (n in names(M1)) cat("   ", n, "=", pp(M1[[n]], 4), "\n")

# ---- M2: cambio del retorno (ingreso al primer ano) --------------------------
ing <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")$resumen
M2_todas <- setNames(as.numeric(ing$cambio_qf), ing$especificacion)
adm <- c("principal", "(i) promedio", "(iv) con pandemia")
stopifnot(all(adm %in% names(M2_todas)), nom_5to %in% names(M2_todas))
M2 <- M2_todas[adm]
cat("\nM2 dlog retorno, admisibles (criterio 2):\n")
for (n in names(M2)) cat("   ", n, "=", pp(M2[[n]], 4), "\n")
cat("    fuera del rango principal:", nom_5to, "=", pp(M2_todas[[nom_5to]], 4), "\n")

# ---- M4: eta estimado de forma directa ---------------------------------------
e70 <- readRDS("data/processed/elasticidad_ingreso_publicado.rds")
e71 <- readRDS("data/processed/elasticidad_postulaciones_ingreso_publicado.rds")
M4 <- data.frame(
  fuente = c("matricula, EF carrera y anio", "matricula, 1as diferencias",
             "postulaciones, EF carrera y anio", "postulaciones, 1as diferencias"),
  beta = c(e70$principal[["beta"]], e70$diferencias[["beta"]],
           e71$principal[["beta"]], e71$diferencias[["beta"]]),
  se   = c(e70$principal[["se"]],   e70$diferencias[["se"]],
           e71$principal[["se"]],   e71$diferencias[["se"]]),
  stringsAsFactors = FALSE)
M4$lo <- M4$beta - 1.96 * M4$se
M4$hi <- M4$beta + 1.96 * M4$se
cat("\nM4 eta estimado directo (scripts 70 y 71):\n")
for (i in seq_len(nrow(M4)))
  cat(sprintf("    %-34s %7s   IC95 [%7s , %7s]\n", M4$fuente[i],
              pp(M4$beta[i]), pp(M4$lo[i]), pp(M4$hi[i])))

# ---- M3: shock relativo (solo para reportar theta, no se testea) -------------
# Stock de QF inscritos hasta 2013 en el registro de la Superintendencia: 6.005.
# Calculado de base_control_2025.xlsx, hoja Titulos, titulos "Quimico
# Farmaceutico" y "Quimica Farmaceutica" con fecha de inscripcion <= 2013.
stock_qf_2013 <- 6005
shock <- c(inf = 1310, sup = 1840)
s_rel <- shock / stock_qf_2013
cat("\nM3 shock relativo, QF requeridos sobre stock habilitado al 2013:\n")
cat("    stock =", stock_qf_2013, "| shock =", shock[["inf"]], "a", shock[["sup"]],
    "| s =", pp(s_rel[["inf"]]), "a", pp(s_rel[["sup"]]), "\n")

# =============================================================================
# PRUEBA PRINCIPAL
# =============================================================================
cat("\n==============================================================\n")
cat("PRUEBA PRINCIPAL: eta que la cadena exige = M1 / M2\n")
cat("==============================================================\n\n")

rej <- expand.grid(m1 = names(M1), m2 = names(M2), stringsAsFactors = FALSE)
rej$v1 <- M1[rej$m1]; rej$v2 <- M2[rej$m2]
rej$eta <- rej$v1 / rej$v2
rej <- rej[order(rej$eta), ]
for (i in seq_len(nrow(rej)))
  cat(sprintf("    M1 %-9s / M2 %-17s   %6s / %6s   eta = %s\n",
              rej$m1[i], rej$m2[i], pp(rej$v1[i]), pp(rej$v2[i]), pp(rej$eta[i])))

eta_lo <- min(rej$eta); eta_hi <- max(rej$eta)
eta_central <- M1[["2014-2019"]] / M2[["principal"]]
cat("\n    RANGO exigido por la cadena: [", pp(eta_lo), ",", pp(eta_hi), "]\n")
cat("    central, 0,239 sobre 0,174 =", pp(eta_central), "\n")

cat("\n--- superposicion con cada estimacion directa ---\n")
M4$solapa <- (M4$hi >= eta_lo) & (M4$lo <= eta_hi)
for (i in seq_len(nrow(M4)))
  cat(sprintf("    %-34s IC [%7s , %7s]   %s\n", M4$fuente[i], pp(M4$lo[i]),
              pp(M4$hi[i]), ifelse(M4$solapa[i], "SE SUPERPONE", "no se superpone")))

n_sol <- sum(M4$solapa)
cat("\n    estimaciones directas que se superponen:", n_sol, "de 4\n")
if (n_sol > 0) {
  esq <- max(M4$hi[M4$solapa])
  frac <- (min(esq, eta_hi) - eta_lo) / (eta_hi - eta_lo)
  cat("    la superposicion llega solo hasta eta =", pp(esq),
      "-> fraccion inferior del rango:", pp(100 * frac, 1), "%\n")
}

veredicto <- if (n_sol == 0) {
  "(a) NO SE RECONCILIA bajo este modelo"
} else if (all(M4$beta >= eta_lo)) {
  "(c) la cadena cierra sin supuestos extra"
} else {
  "(b) SE SUPERPONEN solo en la esquina favorable de ambos rangos"
}
cat("\n    VEREDICTO PRE-DECLARADO:", veredicto, "\n")

cat("\n--- theta implicado (se reporta, no se testea) ---\n")
th <- M2[["principal"]] / s_rel
cat("    theta =", pp(th[["sup"]]), "a", pp(th[["inf"]]),
    " (cota superior: la oferta de QF no es perfectamente inelastica)\n")

# =============================================================================
# MINIMA DISTANCIA FORMAL, ponderacion identidad (criterio 3)
# =============================================================================
cat("\n==============================================================\n")
cat("MINIMA DISTANCIA, ponderacion identidad\n")
cat("==============================================================\n")

obj <- function(par, dlogw, dlogE, etas) {
  u <- par[1]; eta <- par[2]
  sum(c(dlogw - u, dlogE - eta * u, etas - eta)^2)
}
fit <- optim(c(M2[["principal"]], 1), obj, dlogw = M2[["principal"]],
             dlogE = M1[["2014-2019"]], etas = M4$beta, method = "BFGS")
u_h <- fit$par[1]; eta_h <- fit$par[2]
cat("\n    eta conjunto =", pp(eta_h), " | cadena sola =", pp(eta_central),
    " | promedio de las directas =", pp(mean(M4$beta)), "\n")
cat("    J (suma de cuadrados en el optimo) =", pp(fit$value, 4), "\n")
cat("\n    residuo por momento:\n")
gg <- c(M2[["principal"]] - u_h, M1[["2014-2019"]] - eta_h * u_h, M4$beta - eta_h)
nm <- c("M2 retorno", "M1 matricula", "M4 mat EF", "M4 mat dif", "M4 post EF", "M4 post dif")
for (i in seq_along(gg)) cat(sprintf("       %-14s %9s\n", nm[i], pp(gg[i], 4)))

# =============================================================================
# SENSIBILIDADES DECLARADAS (criterio 7)
# =============================================================================
cat("\n==============================================================\n")
cat("SENSIBILIDADES DECLARADAS\n")
cat("==============================================================\n")

w <- 1 / M4$se^2
eta_prec <- sum(w * M4$beta) / sum(w)
se_prec <- sqrt(1 / sum(w))
cat("\n(i) inversa de varianza sobre las cuatro directas:\n")
cat("    eta directo =", pp(eta_prec), " IC95 [", pp(eta_prec - 1.96 * se_prec),
    ",", pp(eta_prec + 1.96 * se_prec), "]  contra rango de cadena [",
    pp(eta_lo), ",", pp(eta_hi), "]\n")
cat("    se superpone:", ifelse(eta_prec + 1.96 * se_prec >= eta_lo, "SI", "NO"), "\n")

inc <- readRDS("data/processed/sdid_incumbentes.rds")
att_inc <- suppressWarnings(as.numeric(inc$principal$att))
if (length(att_inc) != 1 || is.na(att_inc)) att_inc <- 0.1493
cat("\n(ii) M1 con programas preexistentes,", pp(att_inc, 4), ", margen intensivo:\n")
cat("     eta =", pp(att_inc / M2[["principal"]]), "\n")

cat("\n(iii) M2 con ingreso de 5to ano,", pp(M2_todas[[nom_5to]], 4), ":\n")
cat("      eta =", pp(M1[["2014-2019"]] / M2_todas[[nom_5to]]),
    "a", pp(M1[["2016-2019"]] / M2_todas[[nom_5to]]), "\n")

dlogA <- log(1.76)
cat("\n(iv) respuesta en POSTULACIONES en vez de matricula, no limitada por cupos.\n")
cat("     1as preferencias del conjunto balanceado 2013-2019: +76%, dlog =", pp(dlogA), "\n")
cat("     eta =", pp(dlogA / M2[["principal"]]), "\n")
cat("     Ataca la amenaza 4: si los cupos atan, esta es la elasticidad relevante.\n")

cat("\n(v) sub-ventana 2016-2019, ya dentro del rango principal: eta =",
    pp(M1[["2016-2019"]] / M2[["principal"]]), "\n")

res <- list(M1 = M1, M2 = M2, M2_todas = M2_todas, M4 = M4, s_rel = s_rel,
            stock_qf_2013 = stock_qf_2013, rejilla = rej,
            eta_rango = c(eta_lo, eta_hi), eta_central = eta_central,
            veredicto = veredicto, md = list(u = u_h, eta = eta_h, J = fit$value),
            sens = list(eta_precision = c(eta_prec, se_prec),
                        eta_preexistentes = att_inc / M2[["principal"]],
                        eta_5to = M1[["2014-2019"]] / M2_todas[[nom_5to]],
                        eta_postulaciones = dlogA / M2[["principal"]]),
            criterio = "header del script 76, commiteado en d4fceb3 antes de correr",
            fecha = Sys.Date())
saveRDS(res, "data/processed/coherencia_cadena_minima_distancia.rds")
cat("\nGuardado: data/processed/coherencia_cadena_minima_distancia.rds\n")
