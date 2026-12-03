# ==============================================================================
# 105_matricula_desde_2015_bateria.R
# La matrícula con tratamiento desde 2015: batería de robustez de la Sección VI y los Cuadros A2 a A4.
#
# Criterio fijado y subido antes de correr: docs/criterio_matricula_desde_2015.md (commit aaa3c84; el
# lugar del bloque 2018-2019 como dato adicional se agregó en 12ad226, antes de correr este script).
# Cada análisis reproduce primero su número con tratamiento en 2014 (guarda) y después cambia solo el año
# de tratamiento. Cada uno conserva su regla de lectura ya fijada.
#
#  1. DiD y control sintético con intercepto (script 99): sostiene a QF con 1 o 2 de 18 y ajuste fuera
#     del tercio peor. La lectura de la batería (99) además exige pasar los placebos en el tiempo, que el
#     script 104 dio como NO PASA.
#  2. Pools por primeras preferencias y pool del paper con carreras genéricas (script 97): regla de 1bi.
#  3. Pools de salud, otras áreas y salud amplio (script 41, Cuadro A3): se informa el rango.
#  4. Programas preexistentes (script 23, Figura 4): se informa el rango.
#  5. Universo de carreras genéricas (script 80, Cuadro A4): rango por |ATT| primario, cociente secundario.
#  6. Comparación dentro de cada universidad (scripts 39 y 73), base 2014 y promedio 2015-2019: la regla
#     del 73 (1 o 2 se distingue; 7 o más no se distingue; entre medio, intermedio).
# En cada uno se informa además el lugar de QF en el bloque 2018-2019.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(purrr)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]
ANIOS <- 2007:2019; SEC <- function(inicio) c(2007:(inicio - 1), (inicio + 1 + (inicio == 2014)):2019)
panel0 <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(anio %in% ANIOS) |> transmute(unidad = unname(carrera), anio, n = n_matricula_nueva)

# --- Estimador genérico sobre un panel (unidad, anio, n) -------------------------------------
ajustar <- function(dat, tratada, donantes, anios, inicio, metodo = "sdid") {
  df <- dat |> filter(unidad %in% c(tratada, donantes), anio %in% anios) |>
    mutate(logm = log(n), treat = as.integer(unidad == tratada & anio >= inicio))
  stopifnot(all(is.finite(df$logm)), n_distinct(df$unidad) == length(donantes) + 1)
  S <- panel.matrices(as.data.frame(df), "unidad", "anio", "logm", "treat")
  T0 <- S$T0
  est <- switch(metodo,
                sdid = synthdid_estimate(S$Y, S$N0, T0),
                did = did_estimate(S$Y, S$N0, T0),
                sc_int = synthdid_estimate(S$Y, S$N0, T0, eta.omega = 1e-6, omega.intercept = TRUE,
                                           weights = list(lambda = rep(1 / T0, T0))))
  w <- attr(est, "weights"); Y <- S$Y; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[1:S$N0, , drop = FALSE])
  gap <- Y[tr, ] - (sc + sum(w$lambda * (Y[tr, 1:T0] - sc[1:T0])))
  aa <- as.integer(colnames(Y)); names(gap) <- aa
  list(att = as.numeric(est), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)),
       post = sqrt(mean(gap[aa >= inicio]^2)))
}
# QF y cada donante del grupo como placebo (QF fuera de los donantes de cada placebo)
evaluar <- function(dat, donantes, anios, inicio, metodo = "sdid", tratada = qf) {
  r <- c(list(ajustar(dat, tratada, donantes, anios, inicio, metodo)),
         lapply(donantes, function(d) ajustar(dat, d, setdiff(donantes, d), anios, inicio, metodo)))
  names(r) <- c("QF", donantes)
  att <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); rat <- sapply(r, function(u) u$post / u$pre)
  blq <- sapply(r, function(u) mean(u$gap[as.character(2018:2019)]))
  n <- length(r)
  list(att = att[["QF"]], n = n, r_abs = sum(abs(att) >= abs(att[["QF"]])), r_fit = sum(pre <= pre[["QF"]]),
       r_ratio = sum(rat >= rat[["QF"]]), blq = blq[["QF"]], r_blq = sum(abs(blq) >= abs(blq[["QF"]])),
       pre = pre[["QF"]], atts = att, tercio_peor = sum(pre <= pre[["QF"]]) > floor(2 * n / 3))
}
fila <- function(e, etiqueta) data.frame(
  analisis = etiqueta, att = round(e$att, 3), pct = sprintf("%+.1f%%", 100 * (exp(e$att) - 1)),
  lugar = sprintf("%d de %d", e$r_abs, e$n), ajuste = e$r_fit, cociente = e$r_ratio,
  bloque_1819 = sprintf("%+.3f (%d de %d)", e$blq, e$r_blq, e$n),
  regla_1bi = if (e$tercio_peor) "no concluyente" else if (e$r_abs <= 2) "se distingue" else "no se distingue")
chk <- function(x, y, tol = 5e-4) stopifnot(abs(x - y) < tol)

salida <- list(); tabla <- list()

# --- 1. DiD y control sintético con intercepto ----------------------------------------------
for (m in c("did", "sc_int")) {
  g <- evaluar(panel0, controles, ANIOS, 2014, m)
  ref <- list(did = c(0.208, 7), sc_int = c(0.221, 4))[[m]]
  cat(sprintf("Guarda %s (2014): ATT %.3f, %d de 18\n", m, g$att, g$r_abs)); chk(round(g$att, 3), ref[1]); stopifnot(g$r_abs == ref[2])
  e <- evaluar(panel0, controles, ANIOS, 2015, m); salida[[m]] <- e
  tabla[[length(tabla) + 1]] <- fila(e, c(did = "Diferencias en diferencias", sc_int = "Control sintético con intercepto")[[m]])
}

# --- 2. Pools por primeras preferencias y pool del paper con carreras genéricas ---------------
QFg <- "Química y Farmacia"
POOL_GEN <- c("Medicina", "Odontología", "Derecho", "Ingeniería Comercial", "Ingeniería Civil Industrial",
              "Fonoaudiología", "Terapia Ocupacional", "Medicina Veterinaria", "Arquitectura", "Enfermería",
              "Kinesiología", "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura",
              "Psicología", "Contador Auditor", "Ingeniería en Construcción")
mp <- readRDS("data/processed/mapeo_demre_genericas.rds")
U50 <- mp$cobertura$generica[mp$cobertura$univ_13 >= 3]; stopifnot(length(U50) == 50, QFg %in% U50)
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds") |> select(anio, cod, post_primera, cupos)
mag <- mp$mapeo |> filter(anio %in% 2011:2013, !is.na(generica), generica %in% U50) |> distinct(anio, cod, generica) |>
  inner_join(dp, by = c("anio", "cod")) |>
  group_by(generica, anio) |> summarise(pp = sum(post_primera), cupos = sum(cupos, na.rm = TRUE), .groups = "drop") |>
  group_by(generica) |> summarise(razon = mean(pp / cupos), volumen = mean(pp), .groups = "drop")
m_qf <- mag |> filter(generica == QFg)
elegir <- function(var) mag |> filter(generica != QFg) |> mutate(dist = abs(log(.data[[var]]) - log(m_qf[[var]]))) |>
  arrange(dist, generica) |> slice_head(n = 17) |> pull(generica)
gen <- readRDS("data/processed/matricula_genericas_2007_2019.rds") |> complete(generica, anio = ANIOS, fill = list(n = 0L)) |>
  transmute(unidad = generica, anio, n)
pools_mag <- list(`Pool por primeras preferencias por cupo` = elegir("razon"),
                  `Pool por número de primeras preferencias` = elegir("volumen"),
                  `Pool del paper con carreras genéricas` = POOL_GEN)
ref_mag <- c(0.286, 0.294, 0.243); rr_mag <- c(3, 6, 3)
for (i in seq_along(pools_mag)) {
  g <- evaluar(gen, pools_mag[[i]], ANIOS, 2014, tratada = QFg)
  cat(sprintf("Guarda %s (2014): ATT %.3f, %d de 18\n", names(pools_mag)[i], g$att, g$r_abs))
  chk(round(g$att, 3), ref_mag[i]); stopifnot(g$r_abs == rr_mag[i])
  e <- evaluar(gen, pools_mag[[i]], ANIOS, 2015, tratada = QFg); salida[[names(pools_mag)[i]]] <- e
  tabla[[length(tabla) + 1]] <- fila(e, names(pools_mag)[i])
}

# --- 3. Pools de salud (clasificación CINE del registro de 2013, como el script 41) ----------
mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
f13 <- list.files("data/raw/mineduc", pattern = "Matr.cula_Ed_Superior_2013_PUBL_MRUN[.]csv$", full.names = TRUE)
areas <- read.csv2(f13[1], encoding = "Latin1", stringsAsFactors = FALSE) |>
  filter(nivel_global == "Pregrado", nivel_carrera_1 %in% c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")) |>
  left_join(mapa, by = "nomb_carrera") |> filter(!is.na(carrera), carrera %in% pool) |>
  group_by(carrera) |> summarise(cine13 = names(sort(table(cine_f_13_area), decreasing = TRUE))[1], .groups = "drop")
salud <- setdiff(areas$carrera[areas$cine13 == "Salud y Bienestar"], qf); no_salud <- setdiff(controles, salud)
pools_salud <- list(Salud = salud, `Otras áreas` = no_salud, `Salud amplio` = union(salud, c("MEDICINA VETERINARIA", "PSICOLOGIA")))
stopifnot(length(salud) == 9, length(no_salud) == 8)
ref_s <- c(0.292, 0.270, 0.203); rr_s <- c(1, 1, 4)
for (i in seq_along(pools_salud)) {
  g <- evaluar(panel0, pools_salud[[i]], ANIOS, 2014)
  cat(sprintf("Guarda pool %s (2014): ATT %.3f, %d de %d\n", names(pools_salud)[i], g$att, g$r_abs, g$n))
  chk(round(g$att, 3), ref_s[i]); stopifnot(g$r_abs == rr_s[i])
  e <- evaluar(panel0, pools_salud[[i]], ANIOS, 2015); salida[[paste("Pool", names(pools_salud)[i])]] <- e
  tabla[[length(tabla) + 1]] <- fila(e, paste("Pool", names(pools_salud)[i]))
  e2 <- evaluar(panel0, pools_salud[[i]], SEC(2015), 2015)
  cat(sprintf("  %s, 2016-2019 desde 2015: ATT %.3f, %d de %d\n", names(pools_salud)[i], e2$att, e2$r_abs, e2$n))
  salida[[paste("Pool", names(pools_salud)[i], "2016-2019")]] <- e2
}

# --- 4. Programas preexistentes (script 23) ---------------------------------------------------
md <- readRDS("data/processed/matricula_microdatos_2007_2024.rds") |> filter(nomb_carrera == qf)
incumb <- md |> count(nomb_inst, anio) |> group_by(nomb_inst) |> summarise(pa = min(anio), .groups = "drop") |>
  filter(pa <= 2013) |> pull(nomb_inst)
serie_inc <- md |> filter(nomb_inst %in% incumb) |> count(anio, name = "n_inc")
stopifnot(all((md |> count(anio) |> filter(anio %in% ANIOS) |> pull(n)) ==
                (panel0 |> filter(unidad == qf) |> arrange(anio) |> pull(n))))
panel_inc <- panel0 |> left_join(serie_inc, by = "anio") |>
  mutate(n = if_else(unidad == qf & !is.na(n_inc), as.integer(n_inc), as.integer(n))) |> select(unidad, anio, n)
g <- evaluar(panel_inc, controles, ANIOS, 2014)
cat(sprintf("Guarda programas preexistentes (2014): ATT %.3f, %d de 18\n", g$att, g$r_abs)); chk(round(g$att, 3), 0.149); stopifnot(g$r_abs == 6)
e <- evaluar(panel_inc, controles, ANIOS, 2015); salida[["Programas preexistentes"]] <- e
tabla[[length(tabla) + 1]] <- fila(e, "Programas preexistentes")

# --- 5. Universo de carreras genéricas (script 80) --------------------------------------------
excl_educ <- c("Programas de Formación Pedagógica", "Otros Profesionales de Educación")
excl_sust <- c("Bioquímica", "Química, Licenciado en Química", "Analista Químico", "Ingeniería Civil Química",
               "Ingeniería en Química", "Ingeniería Civil Bioquímica")
excl_resid <- c("Ingeniería Civil, plan común y licenciatura en Ciencias de la Ingeniería", "Otras Ingenierías",
                "Otras Ingenierías Civiles", "Otros Profesionales de Tecnología", "Otros Profesionales de Ciencias Sociales")
min_gen <- gen |> group_by(unidad) |> summarise(min_n = min(n), .groups = "drop")
nuevas <- function(umbral) {
  g <- min_gen$unidad[min_gen$min_n >= umbral]
  sort(g[!(g == QFg | startsWith(g, "Pedagogía") | g %in% c(excl_educ, excl_sust, excl_resid, POOL_GEN))])
}
NU <- list(`100` = nuevas(100), `50` = nuevas(50), `200` = nuevas(200))
panel_u <- bind_rows(panel0, gen |> filter(unidad %in% NU[["50"]]))
stopifnot(all(panel_u$n > 0))
universo <- function(inicio, anios) {
  q <- ajustar(panel_u, qf, controles, anios, inicio)
  pl <- lapply(c(controles, NU[["50"]]), function(u) ajustar(panel_u, u, setdiff(controles, u), anios, inicio))
  names(pl) <- c(controles, NU[["50"]])
  list(qf = q, pl = pl)
}
rangos_u <- function(q, pl, etiqueta) {
  att <- sapply(pl, `[[`, "att"); rat <- sapply(pl, function(u) u$post / u$pre)
  blq <- sapply(pl, function(u) mean(u$gap[as.character(2018:2019)])); bq <- mean(q$gap[as.character(2018:2019)])
  data.frame(variante = etiqueta, unidades = length(pl) + 1, att_qf = round(q$att, 3),
             rango_abs = 1 + sum(abs(att) >= abs(q$att)), rango_cociente = 1 + sum(rat >= q$post / q$pre),
             bloque_1819 = sprintf("%+.3f (%d)", bq, 1 + sum(abs(blq) >= abs(bq))))
}
u14 <- universo(2014, ANIOS); en100 <- c(controles, NU[["100"]])
r_g <- rangos_u(u14$qf, u14$pl[en100], "guarda")
cat(sprintf("Guarda universo (2014): ATT %.4f, rango %d de %d\n", u14$qf$att, r_g$rango_abs, r_g$unidades))
stopifnot(round(u14$qf$att, 4) == 0.2387, r_g$rango_abs == 23, r_g$unidades == 81)
u15 <- universo(2015, ANIOS); u15s <- universo(2015, SEC(2015))
tab_u <- bind_rows(
  rangos_u(u15$qf, u15$pl[en100], "Principal: al menos 100 matriculados por año"),
  rangos_u(u15$qf, u15$pl[c(controles, NU[["50"]])], "Al menos 50 por año"),
  rangos_u(u15$qf, u15$pl[c(controles, NU[["200"]])], "Al menos 200 por año"),
  bind_rows(lapply(c(20, 5, 2), function(k) {
    keep <- en100[sapply(u15$pl[en100], function(u) u$pre^2) <= k * u15$qf$pre^2]
    rangos_u(u15$qf, u15$pl[keep], sprintf("Sin placebos con MSPE previo mayor a %d veces el de QF", k))
  })),
  rangos_u(u15s$qf, u15s$pl[en100], "Ventana 2016-2019"))
# Universo completo como donantes
q_a2 <- ajustar(panel_u, qf, en100, ANIOS, 2015)
pl_a2 <- lapply(en100, function(u) ajustar(panel_u, u, setdiff(en100, u), ANIOS, 2015)); names(pl_a2) <- en100
tab_u <- bind_rows(tab_u, rangos_u(q_a2, pl_a2, "Universo completo como donantes"))
cat("\n=== Universo de carreras genéricas, tratamiento desde 2015 ===\n"); print(tab_u, row.names = FALSE)
lect_u <- function(p) if (p <= 0.05) "se distingue del movimiento del sistema" else if (p <= 0.10) "sugestivo" else "no se distingue del movimiento del sistema"
cat(sprintf("Lectura (regla del 80): %s (p = %.3f)\n", lect_u(tab_u$rango_abs[1] / tab_u$unidades[1]), tab_u$rango_abs[1] / tab_u$unidades[1]))

# --- 6. Comparación dentro de cada universidad (scripts 39 y 73) ------------------------------
pp0 <- readRDS("data/processed/panel_matricula_programa_pool18.rds") |> mutate(carrera = unname(carrera)) |>
  filter(anio %in% ANIOS) |>
  mutate(programa = paste(carrera, cod_inst, sep = "@"), uxa = paste(cod_inst, anio, sep = "@"), y = log(n_matricula_nueva))
coefs_univ <- function(tratada, base, dat = pp0) {
  d <- dat |> mutate(es = as.integer(carrera == tratada))
  d <- d |> filter(uxa %in% unique(d$uxa[d$es == 1]))
  dn <- paste0("d", setdiff(ANIOS, base))
  for (a in setdiff(ANIOS, base)) d[[paste0("d", a)]] <- d$es * (d$anio == a)
  usar <- dn[vapply(dn, function(k) sum(d[[k]]) > 0, TRUE)]
  m <- lm(as.formula(paste("y ~", paste(usar, collapse = " + "), "+ factor(programa) + factor(uxa)")), data = d)
  setNames(coef(m)[usar], sub("d", "", usar))
}
prom <- function(b, aa) mean(b[as.character(aa)[as.character(aa) %in% names(b)]], na.rm = TRUE)
b13 <- coefs_univ(qf, 2013)
cat(sprintf("\nGuarda universidad por año (base 2013): promedio 2014-2019 de QF %.3f\n", prom(b13, 2014:2019)))
chk(round(prom(b13, 2014:2019), 3), 0.136)
carr <- sort(unique(pp0$carrera))
univ <- map_dfr(carr, function(cc) { b <- coefs_univ(cc, 2014)
  tibble(carrera = cc, prom_1519 = prom(b, 2015:2019), blq_1819 = prom(b, 2018:2019)) }) |>
  mutate(rango_abs = rank(-abs(prom_1519), ties.method = "min"), rango_blq = rank(-abs(blq_1819), ties.method = "min"))
qu <- univ |> filter(carrera == qf)
ver_u <- if (qu$rango_abs <= 2) "SE DISTINGUE" else if (qu$rango_abs >= 7) "NO SE DISTINGUE" else "INTERMEDIO"
cat(sprintf("Universidad por año, base 2014: QF promedio 2015-2019 %+.3f (%+.1f%%), %d de %d (%s); bloque 2018-2019 %+.3f, %d de %d\n",
            qu$prom_1519, 100 * (exp(qu$prom_1519) - 1), qu$rango_abs, nrow(univ), ver_u, qu$blq_1819, qu$rango_blq, nrow(univ)))
# Panel balanceado de programas preexistentes (especificación C del 39)
univ_qf13 <- unique(pp0$cod_inst[pp0$carrera == qf & pp0$anio == 2013])
compl <- pp0 |> filter(cod_inst %in% univ_qf13) |> count(programa) |> filter(n == length(ANIOS)) |> pull(programa)
bC <- coefs_univ(qf, 2014, pp0 |> filter(programa %in% compl))
cat(sprintf("Balanceado de programas preexistentes, base 2014: promedio 2015-2019 %+.3f; bloque 2018-2019 %+.3f\n",
            prom(bC, 2015:2019), prom(bC, 2018:2019)))

# --- Resumen ------------------------------------------------------------------------------------
tab <- bind_rows(tabla)
cat("\n=== RESUMEN: tratamiento desde 2015 (ATT 2015-2019; bloque 2018-2019 como dato adicional) ===\n")
print(tab, row.names = FALSE)
q99 <- tab |> filter(analisis %in% c("Diferencias en diferencias", "Control sintético con intercepto"))
pasa_t <- readRDS("data/processed/matricula_desde_2015_nucleo.rds")$pasa_tiempo
lect99 <- if (!pasa_t) "NO SE SOSTIENE (falla un placebo en el tiempo, script 104)" else
  if (all(q99$regla_1bi == "se distingue")) "SE SOSTIENE" else "PARCIAL"
n97 <- sum(tab$regla_1bi[tab$analisis %in% names(pools_mag)[1:2]] == "se distingue")
cat(sprintf("\nLectura de la batería del 99: %s\nLectura del control por magnitud (97): %s\n", lect99,
            c("NO SE SOSTIENE", "MIXTO", "SE SOSTIENE")[n97 + 1]))

saveRDS(list(resultados = salida, tabla = tab, universo = tab_u, universidad = univ, univ_balanceado = bC,
             lectura_99 = lect99, lectura_97 = c("NO SE SOSTIENE", "MIXTO", "SE SOSTIENE")[n97 + 1]),
        "data/processed/matricula_desde_2015_bateria.rds")
cat("[guardado] data/processed/matricula_desde_2015_bateria.rds\n")
