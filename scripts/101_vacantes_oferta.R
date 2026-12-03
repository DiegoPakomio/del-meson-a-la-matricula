# ==============================================================================
# 101_vacantes_oferta.R
# Eslabón (v), la oferta, frente a la rival de la expansión general de las instituciones:
# ¿QF ganó peso dentro de la oferta de las instituciones que la dictan, más que las otras
# carreras en las suyas?
#
# Criterio fijado y subido antes de correr: docs/criterio_vacantes_oferta.md (commit 7e669a0). Desviación
# declarada antes de ver resultados (commit 2283783): la guarda de exclusiones no cuenta las menciones
# "DIPLOMA EN" de un plan común, que no tienen vacantes propias.
#
# Fuente: base de Oferta Académica del SIES 2010-2025 (data/raw/sies_oferta). Programas de
# pregrado profesionales (con y sin licenciatura), Plan Regular, vigentes con estudiantes
# nuevos, todos los tipos de institución; carrera = genérica del SIES; vacantes = semestre
# uno + dos. Un cero en un programa activo se reemplaza por el promedio de sus vacantes en el
# año informado más cercano antes y el más cercano después (2010-2019); un programa que nunca
# informa queda fuera. Medida: log(vacantes de la carrera / vacantes del resto de los programas
# profesionales de las instituciones que la dictan en algún año 2010-2019). SDID sobre las 18
# carreras del pool, 2010-2019, tratamiento desde 2015 (primer proceso informado después de la
# ley); placebo in-space con las otras 16 de donantes, sin QF (convención del script 19).
# Lectura: apoya si QF queda 1 o 2 de 18 por |ATT| con ATT > 0; no apoya si ATT <= 0; no
# distingue si ATT > 0 y rango 3 o peor; no concluyente si el ajuste previo cae en el tercio
# peor (rango 13 o peor). El ajuste se evalúa primero, como en los scripts 97 y 99.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})

anios <- 2010:2019
QF <- "Química y Farmacia"
POOL <- c(QF, "Medicina", "Odontología", "Derecho", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Fonoaudiología", "Terapia Ocupacional", "Medicina Veterinaria", "Arquitectura", "Enfermería",
          "Kinesiología", "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura",
          "Psicología", "Contador Auditor", "Ingeniería en Construcción")
a <- function(x) iconv(x, "UTF-8", "ASCII//TRANSLIT")
POOL_A <- setNames(POOL, a(POOL))   # nombre sin tildes (como queda la base) -> nombre del paper

# --- 1. Lectura ------------------------------------------------------------------------------
cache <- "data/processed/sies_oferta_profesional_2010_2019.rds"
if (file.exists(cache)) {
  b <- readRDS(cache)
} else {
  f <- "data/raw/sies_oferta/Oferta_Academica_2010_al_2025_SIES_02_06_2025_WEB_E.csv"
  d <- read.csv2(f, fileEncoding = "latin1", check.names = FALSE, colClasses = "character")
  stopifnot(ncol(d) == 67, grepl("Vacantes Semestre Uno", names(d)[60]), grepl("Vacantes Semestre Dos", names(d)[61]),
            names(d)[67] == "Vigencia", grepl("Carrera Gen", names(d)[12]), grepl("Tipo Carrera", names(d)[25]))
  names(d)[c(1, 2, 3, 12, 16, 17, 21, 25, 34, 35, 60, 61, 67)] <-
    c("anio", "codigo", "tipo1", "generica", "cod_ies", "ies", "carrera", "tipo_carrera", "nivel_global",
      "nivel_carrera", "vac1", "vac2", "vigencia")
  b <- d |>
    select(anio, codigo, tipo1, generica, cod_ies, ies, carrera, tipo_carrera, nivel_global, nivel_carrera,
           vac1, vac2, vigencia) |>
    mutate(across(c(tipo1, generica, tipo_carrera, nivel_global, nivel_carrera, vigencia), a),
           anio = as.integer(sub("OFE_", "", anio)), vac = as.numeric(vac1) + as.numeric(vac2)) |>
    filter(anio %in% anios, nivel_global == "Pregrado",
           nivel_carrera %in% c("Profesional Con Licenciatura", "Profesional Sin Licenciatura"),
           vigencia == "Vigente con estudiantes nuevos") |>
    select(-vac1, -vac2, -nivel_global, -vigencia)
  saveRDS(b, cache)
}
stopifnot(all(!is.na(b$vac)), all(b$vac >= 0), all(names(POOL_A) %in% b$generica))
stopifnot(!any(duplicated(b[c("anio", "codigo")])))
cat(sprintf("Programas-año en la base (pregrado profesional, vigentes con estudiantes nuevos, 2010-2019): %d\n", nrow(b)))

# --- 2. Corrección de la falla de reporte y medida --------------------------------------------
imputar <- function(x) {
  x |> group_by(codigo) |> arrange(anio, .by_group = TRUE) |>
    mutate(rep = vac > 0,
           ant = sapply(seq_along(anio), function(i) { j <- which(rep & anio < anio[i]); if (length(j)) vac[max(j)] else NA_real_ }),
           sig = sapply(seq_along(anio), function(i) { j <- which(rep & anio > anio[i]); if (length(j)) vac[min(j)] else NA_real_ }),
           vac_c = if_else(rep, vac, rowMeans(cbind(ant, sig), na.rm = TRUE)),
           nunca = !any(rep)) |>
    ungroup()
}

construir <- function(planes = "Plan Regular", solo_univ = FALSE, corregir = TRUE) {
  x <- b |> filter(tipo_carrera %in% planes)
  if (solo_univ) x <- x |> filter(tipo1 == "Universidades")
  x <- imputar(x)
  excl <- x |> filter(generica %in% names(POOL_A), !grepl("DIPLOMA EN", carrera)) |> distinct(generica, codigo, nunca) |>
    group_by(carrera = POOL_A[generica]) |> summarise(programas = n(), excluidos = sum(nunca), .groups = "drop") |>
    mutate(frac = excluidos / programas)
  imput <- x |> filter(generica %in% names(POOL_A), !nunca) |>
    group_by(carrera = POOL_A[generica], anio) |> summarise(frac_imputada = sum(vac_c[!rep]) / sum(vac_c), .groups = "drop")
  x <- if (corregir) x |> filter(!nunca) |> mutate(v = vac_c) else x |> mutate(v = vac)
  pool_x <- x |> filter(generica %in% names(POOL_A))
  inst <- pool_x |> distinct(generica, cod_ies)                       # I(c): fijo en 2010-2019
  num <- pool_x |> group_by(generica, anio) |> summarise(V = sum(v), .groups = "drop")
  den <- inst |> inner_join(x |> select(cod_ies, anio, gen_p = generica, v), by = "cod_ies",
                            relationship = "many-to-many") |>
    filter(gen_p != generica) |> group_by(generica, anio) |> summarise(R = sum(v), .groups = "drop")
  panel <- expand_grid(generica = names(POOL_A), anio = anios) |>
    left_join(num, by = c("generica", "anio")) |> left_join(den, by = c("generica", "anio")) |>
    mutate(V = coalesce(V, 0), R = coalesce(R, 0), carrera = unname(POOL_A[generica]),
           razon = log(V / R), sistema = log(V))
  n_inst <- inst |> group_by(carrera = POOL_A[generica]) |> summarise(instituciones = n(), .groups = "drop")
  qf19 <- x |> filter(generica == a(QF), anio == 2019) |> distinct(cod_ies, ies)
  list(panel = panel, excl = excl, imput = imput, n_inst = n_inst, qf19 = qf19)
}

# --- 3. SDID (funciones de los scripts 19, 80 y 97, con el año de tratamiento como parámetro) ----
sdid_gap <- function(est, S, t0) {
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; trt <- nrow(Y)
  sc <- as.numeric(om %*% Y[1:N0, , drop = FALSE])
  gap <- Y[trt, ] - (sc + sum(lam * (Y[trt, 1:T0] - sc[1:T0])))
  yr <- as.integer(colnames(Y))
  list(pre = sqrt(mean(gap[yr < t0]^2)), post = sqrt(mean(gap[yr >= t0]^2)))
}
fit <- function(panel, var, treated, donors, t0) {
  df <- panel |> filter(carrera %in% c(treated, donors)) |>
    transmute(carrera, anio, y = .data[[var]], treat = as.integer(carrera == treated & anio >= t0))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "y", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0); g <- sdid_gap(est, S, t0)
  tibble(carrera = treated, att = as.numeric(est), rmspe_pre = g$pre, cociente = g$post / g$pre)
}
evaluar <- function(panel, var, t0, etiqueta) {
  validas <- panel |> group_by(carrera) |> summarise(ok = all(is.finite(.data[[var]])), .groups = "drop") |>
    filter(ok) |> pull(carrera)
  fuera <- setdiff(POOL, validas)
  stopifnot(QF %in% validas)
  ctrl <- setdiff(validas, QF)
  r <- bind_rows(fit(panel, var, QF, ctrl, t0), bind_rows(lapply(ctrl, function(u) fit(panel, var, u, setdiff(ctrl, u), t0)))) |>
    mutate(rango_att = rank(-abs(att), ties.method = "max"), rango_ajuste = rank(rmspe_pre, ties.method = "max"),
           rango_cociente = rank(-cociente, ties.method = "max"))
  q <- r |> filter(carrera == QF); n <- nrow(r)
  estado <- if (q$rango_ajuste > floor(2 * n / 3)) "NO CONCLUYENTE (ajuste en el tercio peor)" else
    if (q$att <= 0) "NO APOYA" else if (q$rango_att <= 2) "APOYA AL MANDATO" else "NO DISTINGUE"
  list(etiqueta = etiqueta, tabla = r, att = q$att, rango = q$rango_att, n = n, ajuste = q$rango_ajuste,
       cociente = q$rango_cociente, estado = estado, fuera = fuera)
}
mostrar <- function(e) {
  cat(sprintf("%-44s ATT QF %+.3f | |ATT| %d de %d (p = %.3f) | ajuste %d de %d | cociente %d de %d | %s\n",
              e$etiqueta, e$att, e$rango, e$n, e$rango / e$n, e$ajuste, e$n, e$cociente, e$n, e$estado))
  if (length(e$fuera)) cat("   fuera por vacantes nulas en algún año:", paste(e$fuera, collapse = ", "), "\n")
}

# --- 4. Primario ----------------------------------------------------------------------------------
B0 <- construir()
stopifnot(all(B0$panel$V > 0), all(B0$panel$R > 0))
cat("Guarda: las 18 carreras tienen vacantes positivas en 2010-2019 tras la corrección.\n")
cat("\nProgramas excluidos por no informar nunca vacantes (Plan Regular; sin contar las menciones \"DIPLOMA EN\"):\n")
print(as.data.frame(B0$excl |> mutate(frac = round(frac, 3))))
stopifnot(all(B0$excl$frac <= 0.10))
cat("Guarda: ninguna carrera con más de 10% de programas excluidos.\n")
cat(sprintf("\nInstituciones con QF vigente con estudiantes nuevos en el proceso 2019: %d (referencia: 14 universidades)\n",
            nrow(B0$qf19)))
print(B0$qf19$ies)

P <- evaluar(B0$panel, "razon", 2015, "Primario: peso en la oferta de sus instituciones")
cat("\n=== Primario ===\n"); mostrar(P)
cat("\nTabla del primario (ordenada por |ATT|):\n")
print(as.data.frame(P$tabla |> arrange(rango_att) |> left_join(B0$n_inst, by = "carrera") |>
                      mutate(across(c(att, rmspe_pre, cociente), ~round(.x, 3)))))
cat(sprintf("\nLECTURA DEL PRIMARIO: %s\n", P$estado))

# --- 5. Secundarios ---------------------------------------------------------------------------------
S <- list()
S$s1 <- evaluar(B0$panel, "sistema", 2015, "S1: vacantes de todo el sistema (sin normalizar)")
B2 <- construir(corregir = FALSE)
S$s2 <- evaluar(B2$panel, "razon", 2015, "S2: sin corregir la falla de reporte")
B3 <- construir(planes = c("Plan Regular", "Plan Especial", "Plan Regular de Continuidad"))
S$s3 <- evaluar(B3$panel, "razon", 2015, "S3: todos los tipos de plan")
B4 <- construir(solo_univ = TRUE)
S$s4 <- evaluar(B4$panel, "razon", 2015, "S4: solo universidades")
S$s5 <- evaluar(B0$panel, "razon", 2014, "S5: tratamiento desde 2014")
cat("\n=== Secundarios (SDID) ===\n"); invisible(lapply(S, mostrar))

prom <- B0$panel |> group_by(carrera) |>
  summarise(dif = mean(razon[anio >= 2015]) - mean(razon[anio <= 2014]), .groups = "drop") |>
  mutate(rango_abs = rank(-abs(dif), ties.method = "max"), rango_valor = rank(-dif, ties.method = "max")) |>
  arrange(rango_abs)
q6 <- prom |> filter(carrera == QF)
cat(sprintf("\nS6: diferencia de promedios 2015-2019 menos 2010-2014: QF %+.3f | rango %d de 18 por |dif| | %d de 18 por valor\n",
            q6$dif, q6$rango_abs, q6$rango_valor))
print(as.data.frame(prom |> mutate(dif = round(dif, 3))))

# --- 6. Descriptivo: la serie de QF -----------------------------------------------------------------
cat("\nQF: vacantes corregidas, resto de sus instituciones y fracción imputada, por año\n")
print(as.data.frame(B0$panel |> filter(carrera == QF) |> select(anio, V, R) |>
                      left_join(B0$imput |> filter(carrera == QF) |> select(anio, frac_imputada), by = "anio") |>
                      mutate(peso = round(V / R, 4), frac_imputada = round(frac_imputada, 3), V = round(V), R = round(R))))
cat("\nFracción imputada de las vacantes del pool (sin QF), por año:\n")
print(round(tapply(B0$imput$frac_imputada[B0$imput$carrera != QF], B0$imput$anio[B0$imput$carrera != QF], mean), 3))

# --- 7. Guardar y figura ------------------------------------------------------------------------------
saveRDS(list(primario = P, secundarios = S, promedios = prom, panel = B0$panel, excluidos = B0$excl,
             qf_2019 = B0$qf19, imputacion = B0$imput), "data/processed/vacantes_oferta.rds")

serie <- B0$panel |> group_by(carrera) |> mutate(y = razon - mean(razon[anio <= 2014])) |> ungroup() |>
  mutate(qf = carrera == QF)
g <- ggplot(serie, aes(anio, y, group = carrera)) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", colour = "grey40") +
  geom_line(data = filter(serie, !qf), colour = "grey70") +
  geom_line(data = filter(serie, qf), colour = "#B22222", linewidth = 1.1) +
  scale_x_continuous(breaks = anios) +
  labs(x = "Proceso de oferta (año académico)", y = "Log del peso en la oferta de sus instituciones\n(diferencia con el promedio 2010-2014)",
       title = "Peso de cada carrera en la oferta de las instituciones que la dictan",
       subtitle = "QF en rojo; las otras 17 carreras del pool en gris. El proceso 2015 es el primero informado después de la ley.") +
  theme_minimal(base_size = 11)
ggsave("output/figuras/vacantes_peso_oferta.png", g, width = 9, height = 5.5, dpi = 150)
cat("\nFigura: output/figuras/vacantes_peso_oferta.png\n")
