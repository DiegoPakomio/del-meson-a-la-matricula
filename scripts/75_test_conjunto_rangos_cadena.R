# ==============================================================================
# 75_test_conjunto_rangos_cadena.R
# TEST CONJUNTO DE LA CADENA DE TRANSMISION: un solo p-value para el conjunto
# de eslabones, por permutacion de carreras (no por GMM).
#
# ORIGEN: companeros de Diego sugirieron "un GMM con todas las proxies". GMM no
# aplica a este diseno: no hay regresor endogeno que instrumentar (la
# identificacion es de diseno, con pool de donantes), y la matriz de ponderacion
# optima y el test J de Hansen son asintoticos en N, con N = 18 unidades. La
# traduccion correcta del instinto que hay detras (combinar la evidencia en vez
# de leer proxy por proxy) es un test de permutacion conjunto sobre los rangos.
# La dependencia ENTRE resultados no necesita modelarse: se permuta la CARRERA
# entera, con su vector de resultados junto, asi que la correlacion entre
# eslabones queda respetada por construccion.
#
# QUE RESPONDE: el paper reporta el rango de QF eslabon por eslabon (1 de 17 en
# ingreso, 1 de 18 en aceleracion de demanda, etc.). Un referi puede objetar que
# mirar seis cosas y reportar las buenas infla el resultado. Este test contesta
# esa objecion y NADA MAS: no agrega informacion que no este ya en el paper, no
# identifica nada nuevo y no convierte los eslabones no identificados en
# identificados. Sigue siendo evidencia de consistencia.
#
# ------------------------------------------------------------------------------
# CRITERIO FIJADO ANTES DE CORRER (commit previo a la ejecucion)
# ------------------------------------------------------------------------------
#
# (1) RESULTADOS QUE ENTRAN EN LA ESPECIFICACION PRINCIPAL: uno por eslabon
#     DISTINTO de la cadena, cuatro en total. No "todas las proxies": dos medidas
#     del mismo eslabon lo cuentan dos veces y corren el rango sin agregar
#     evidencia.
#       A. Lo que paga el titulo -> cambio log de la razon de ingreso al 1er ano
#          (ingreso_1er_anio_previo_2012_2014.rds, principal$cambio$cambio_log)
#       B. Demanda por estudiarla -> aceleracion de 1as preferencias DEMRE
#          (demre_quiebre_pretrend.rds, aceleracion)
#       C. Respuesta de las universidades -> cambio del flujo de aperturas
#          (aperturas_por_carrera.rds, res_sis$D)
#       D. Matricula -> ATT del SDID por carrera, estimado aqui
#     La empleabilidad estaba disponible en mifuturo_panel_pool18.rds y NO entra:
#     no existe un estadistico por carrera pre-declarado para ella, y construirlo
#     despues de ver los otros seria justamente la busqueda de especificacion que
#     este test pretende descartar.
#
# (2) DIRECCION: de un lado. El marco predice que los cuatro suben. El rango 1 es
#     el valor MAS ALTO en cada resultado. Una carrera que se desploma no cuenta
#     como anomala. La version de dos lados (por valor absoluto) se reporta como
#     sensibilidad declarada, no como principal.
#
# (3) ESTADISTICO PRINCIPAL: suma de rangos (Wilcoxon). S(c) = suma sobre los
#     cuatro resultados del rango de la carrera c. Empates por rango promedio.
#     Menor S = mas anomala en la direccion predicha.
#
# (4) INFERENCIA: p = (numero de carreras con S <= S_QF) / n. Es el mismo placebo
#     in-space del paper: reasignar la etiqueta de tratada a cada carrera es,
#     aqui, mirar el S de esa carrera.
#
# (5) CONJUNTO DE CARRERAS: la interseccion con dato en los cuatro resultados.
#     El ingreso cubre 17 de las 18 del pool (falta Derecho), asi que n = 17 y el
#     PISO MECANICO del p-value es 1/17 = 0,059. Se declara de antemano: con QF
#     en rango 1 o 2 de cada componente, lo esperable es que el test toque su
#     piso. Si eso pasa, el p-value NO es el resultado informativo, porque no
#     distingue "fuerte" de "abrumador". El resultado informativo es el MARGEN:
#     cuanto separa a QF de la segunda carrera en la suma de rangos. Se reporta.
#
# (6) CONVENCION DEL PLACEBO EN EL COMPONENTE D (regla del proyecto, hallazgo
#     1an): al reasignar el tratamiento a una carrera de control, QF SALE del
#     pool donante. Dejarla adentro mueve el rango de 2/18 a 3/18 y los numeros
#     del paper dejan de replicar. QF tratada usa los 17 donantes; cada placebo
#     usa 16.
#
# (7) GUARDA DE REPLICACION: el ATT de QF estimado aqui debe dar 0,239 a tres
#     decimales, el numero del paper. Si no, el script se detiene: seria senal de
#     que el join o el panel cambiaron.
#
# (8) SENSIBILIDADES DECLARADAS, todas reportadas pasen o no:
#       (i)   indice de Anderson (2008) con ponderacion por inversa de la
#             covarianza, en vez de suma de rangos. Es la version literal de
#             "combinar eficientemente los momentos", pero la matriz se usa SOLO
#             para armar el estadistico; el p-value sigue viniendo de la
#             permutacion, no de asintotica.
#       (ii)  dos lados (valor absoluto) en vez de un lado.
#       (iii) las cinco proxies disponibles, agregando la aceleracion del puntaje
#             de corte, que se excluye de la principal por ser la misma variacion
#             DEMRE del componente B.
#       (iv)  n = 18 sin el eslabon de ingreso, para usar el pool completo.
#       (v)   dejar fuera un resultado por vez (leave-one-outcome-out).
#
# (9) QUE NO PRUEBA ESTO. Rechazar dice que el perfil CONJUNTO de QF es raro
#     dentro del pool bajo intercambiabilidad de etiquetas. No atribuye esa
#     rareza a la ley por si solo, igual que cualquier placebo del paper. Y no
#     corrige la eleccion del pool ni de la ventana, que estan pre-registradas
#     en otro lado.
# ==============================================================================

library(dplyr)
library(synthdid)

set.seed(20260922)

carreras_principal <- c(
  "QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA", "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA",
  "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA", "OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf        <- "QUIMICA Y FARMACIA"
controles <- setdiff(carreras_principal, qf)
stopifnot(length(controles) == 17)

# Normaliza a MAYUSCULAS sin tildes, sin usar escapes de regex.
normaliza <- function(x) {
  x <- toupper(trimws(x))
  de <- c("Á", "É", "Í", "Ó", "Ú", "Ñ", "Ü")
  a  <- c("A", "E", "I", "O", "U", "N", "U")
  for (i in seq_along(de)) x <- gsub(de[i], a[i], x, fixed = TRUE)
  x
}

# ---- Componente D: ATT del SDID por carrera ----------------------------------
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

fit_att <- function(tratada, donantes, anios = 2007:2019) {
  df <- panel %>%
    filter(carrera %in% c(tratada, donantes), anio %in% anios) %>%
    mutate(logm  = log(n_matricula_nueva),
           treat = as.integer(carrera == tratada & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))
  stopifnot(nrow(df) == (length(donantes) + 1) * length(anios))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio",
                      outcome = "logm", treatment = "treat")
  as.numeric(synthdid_estimate(S$Y, S$N0, S$T0))
}

cat("Estimando el ATT del SDID para las 18 carreras (QF fuera del pool donante\n")
cat("en cada reasignacion, regla del proyecto)...\n")
att <- vapply(carreras_principal, function(c) {
  donantes <- if (c == qf) controles else setdiff(controles, c)
  fit_att(c, donantes)
}, numeric(1))

# Guarda de replicacion (criterio 7)
att_qf <- unname(att[qf])
cat(sprintf("ATT de QF estimado: %.4f (el paper reporta 0,239)\n", att_qf))
if (abs(att_qf - 0.239) > 0.0005) {
  stop("El ATT de QF NO replica 0,239. Revisar panel o convencion antes de seguir.")
}
cat("OK: replica el numero del paper.\n\n")

d_matricula <- data.frame(carrera = names(att), matricula = as.numeric(att),
                          stringsAsFactors = FALSE)

# ---- Componente A: lo que paga el titulo -------------------------------------
ing <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")$principal$cambio
d_ingreso <- data.frame(carrera = normaliza(ing$carrera),
                        ingreso = as.numeric(ing$cambio_log),
                        stringsAsFactors = FALSE)

# ---- Componentes B y E: demanda y corte (DEMRE) ------------------------------
dem <- readRDS("data/processed/demre_quiebre_pretrend.rds")
d_demanda <- data.frame(carrera = normaliza(as.character(dem$grupo)),
                        demanda = as.numeric(dem$aceleracion),
                        corte   = as.numeric(dem$corte_acel),
                        stringsAsFactors = FALSE)

# ---- Componente C: flujo de aperturas ----------------------------------------
ape <- readRDS("data/processed/aperturas_por_carrera.rds")$res_sis
d_aperturas <- data.frame(carrera = normaliza(ape$carrera),
                          aperturas = as.numeric(ape$D),
                          stringsAsFactors = FALSE)

# ---- Join y verificacion de cobertura ----------------------------------------
base <- data.frame(carrera = carreras_principal, stringsAsFactors = FALSE) %>%
  left_join(d_matricula, by = "carrera") %>%
  left_join(d_ingreso,   by = "carrera") %>%
  left_join(d_demanda,   by = "carrera") %>%
  left_join(d_aperturas, by = "carrera")

cat("--- COBERTURA POR RESULTADO (de 18 carreras del pool) ---\n")
for (v in c("matricula", "ingreso", "demanda", "corte", "aperturas"))
  cat(sprintf("  %-10s %2d con dato   %s\n", v, sum(!is.na(base[[v]])),
              paste(base$carrera[is.na(base[[v]])], collapse = ", ")))

stopifnot(sum(!is.na(base$matricula)) == 18)
stopifnot(sum(!is.na(base$demanda))   == 18)
stopifnot(sum(!is.na(base$aperturas)) == 18)

# ---- Maquinaria del test -----------------------------------------------------
# rango 1 = valor mas alto (direccion predicha por el marco)
rangos_de <- function(d, vars, dos_lados = FALSE) {
  r <- sapply(vars, function(v) {
    x <- d[[v]]
    if (dos_lados) x <- abs(x - median(x))
    rank(-x, ties.method = "average")
  })
  matrix(r, nrow = nrow(d), dimnames = list(d$carrera, vars))
}

test_rangos <- function(d, vars, dos_lados = FALSE) {
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  R <- rangos_de(d, vars, dos_lados)
  S <- rowSums(R)
  n <- length(S)
  s_qf <- S[qf]
  p <- sum(S <= s_qf) / n
  orden <- sort(S)
  list(n = n, vars = vars, R = R, S = S, s_qf = unname(s_qf), p = p,
       rango_qf = unname(rank(S, ties.method = "min")[qf]),
       segunda = names(orden)[2], s_segunda = unname(orden[2]),
       margen = unname(orden[2] - orden[1]),
       s_min_posible = length(vars))
}

# Indice de Anderson (2008): z-scores + ponderacion por inversa de covarianza.
# La matriz se usa SOLO para armar el estadistico; el p-value es de permutacion.
test_anderson <- function(d, vars) {
  d <- d[stats::complete.cases(d[, vars, drop = FALSE]), , drop = FALSE]
  Z <- scale(as.matrix(d[, vars, drop = FALSE]))
  Sig <- stats::cov(Z)
  Si  <- solve(Sig)
  uno <- rep(1, length(vars))
  idx <- as.numeric(Z %*% Si %*% uno) / as.numeric(t(uno) %*% Si %*% uno)
  names(idx) <- d$carrera
  n <- length(idx)
  p <- sum(idx >= idx[qf]) / n
  orden <- sort(idx, decreasing = TRUE)
  list(n = n, vars = vars, idx = idx, idx_qf = unname(idx[qf]), p = p,
       rango_qf = unname(rank(-idx, ties.method = "min")[qf]),
       pesos = as.numeric(Si %*% uno) / as.numeric(t(uno) %*% Si %*% uno),
       segunda = names(orden)[2], margen = unname(orden[1] - orden[2]))
}

imprime <- function(x, titulo) {
  cat(sprintf("\n--- %s ---\n", titulo))
  cat(sprintf("  n = %d  |  piso mecanico del p = %.3f\n", x$n, 1 / x$n))
  if (!is.null(x$S)) {
    cat(sprintf("  suma de rangos de QF = %.1f (minimo posible %d)\n",
                x$s_qf, x$s_min_posible))
    cat(sprintf("  rango de QF = %d de %d  |  p = %.3f\n", x$rango_qf, x$n, x$p))
    cat(sprintf("  segunda: %s con %.1f  |  margen = %.1f puestos\n",
                x$segunda, x$s_segunda, x$margen))
  } else {
    cat(sprintf("  indice de QF = %.3f  |  rango %d de %d  |  p = %.3f\n",
                x$idx_qf, x$rango_qf, x$n, x$p))
    cat(sprintf("  segunda: %s  |  margen = %.3f desviaciones\n",
                x$segunda, x$margen))
  }
}

# ---- PRINCIPAL ---------------------------------------------------------------
vars4 <- c("ingreso", "demanda", "aperturas", "matricula")
principal <- test_rangos(base, vars4)

cat("\n==============================================================\n")
cat("ESPECIFICACION PRINCIPAL: suma de rangos, un lado, cuatro eslabones\n")
cat("==============================================================\n")
cat("\n--- Rango de cada carrera en cada eslabon (1 = mas alto) ---\n")
tab <- as.data.frame(principal$R)
tab$suma <- principal$S
print(tab[order(tab$suma), ], digits = 3)
imprime(principal, "RESULTADO PRINCIPAL")

# ---- SENSIBILIDADES ----------------------------------------------------------
cat("\n==============================================================\n")
cat("SENSIBILIDADES DECLARADAS\n")
cat("==============================================================\n")

s_anderson <- test_anderson(base, vars4)
imprime(s_anderson, "(i) indice de Anderson con inversa de covarianza")
cat(sprintf("     pesos implicitos: %s\n",
            paste(sprintf("%s %.2f", vars4, s_anderson$pesos), collapse = " | ")))

s_dos_lados <- test_rangos(base, vars4, dos_lados = TRUE)
imprime(s_dos_lados, "(ii) dos lados (desvio absoluto respecto de la mediana)")

vars5 <- c("ingreso", "demanda", "corte", "aperturas", "matricula")
s_cinco <- test_rangos(base, vars5)
imprime(s_cinco, "(iii) las cinco proxies, agregando el puntaje de corte")

vars18 <- c("demanda", "aperturas", "matricula")
s_pool18 <- test_rangos(base, vars18)
imprime(s_pool18, "(iv) pool completo de 18, sin el eslabon de ingreso")

cat("\n--- (v) dejando fuera un eslabon por vez ---\n")
loo <- do.call(rbind, lapply(vars4, function(v) {
  x <- test_rangos(base, setdiff(vars4, v))
  data.frame(sin = v, n = x$n, suma_qf = x$s_qf, rango_qf = x$rango_qf,
             p = x$p, margen = x$margen, stringsAsFactors = FALSE)
}))
print(loo, row.names = FALSE, digits = 3)

# ---- Guardado ----------------------------------------------------------------
res <- list(
  base = base, principal = principal,
  sensibilidades = list(anderson = s_anderson, dos_lados = s_dos_lados,
                        cinco = s_cinco, pool18 = s_pool18, loo = loo),
  criterio = "fijado en el header del script 75, commiteado antes de correr",
  fecha = Sys.Date())
saveRDS(res, "data/processed/test_conjunto_rangos_cadena.rds")
cat("\nGuardado: data/processed/test_conjunto_rangos_cadena.rds\n")
