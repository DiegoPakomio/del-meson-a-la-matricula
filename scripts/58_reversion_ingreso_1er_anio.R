# ==============================================================================
# 58_reversion_ingreso_1er_anio.R
# ¿Es la recuperación del ingreso de entrada de QF una reversión a la media?
#
# POR QUÉ: con el punto de 2009 (script 57) la razón de QF va 1,456 (2009) -> 1,282
# (2012-2014) -> 1,525 (después). Cae y después sube. Una lectura escéptica es que
# cualquier carrera que cae luego rebota, y que QF rebota más solo porque cayó más. El
# rango 1 de 17 del cambio posterior (scripts 48 y 57) no responde a eso: si QF fue la
# que más cayó, la reversión a la media también la pondría primera. Hay que comparar el
# rebote de QF con el de las demás carreras DESCONTANDO cuánto cayó cada una.
#
# QUÉ SE MIDE, para cada una de las 17 carreras del pool (misma razón de los scripts 48 y
# 57: ingreso al 1er año de titulación dividido por la mediana de las demás carreras de
# la misma edición, leave-self-out):
#   caída  = log( r(2012-2014) / r(2009) )
#   rebote = log( r(después)   / r(2012-2014) ),  después = promedio de las ediciones
#            2017-2018, 2019-2020 y 2020-2021 (ingresos 2014-2019, sin pandemia).
# Para las otras 16 carreras, 2009 -> 2012-14 -> después es un período sin reforma
# propia: la relación entre su caída y su rebote es la reversión a la media "normal"
# del ingreso de entrada.
#
# PRUEBA PRINCIPAL: para cada carrera j se ajusta rebote = a + b x caída por MCO con las
# otras 16 (sin j) y se calcula el residuo de j: rebote observado menos el que predice
# su caída. Se ordenan los 17 residuos de mayor a menor. Para QF, esto equivale a ajustar
# la recta con las 16 carreras sin reforma y ver cuánto se aleja QF de ella; hacerlo con
# todas deja a QF y a las demás en igualdad de condiciones.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-18):
#   - SE SOSTIENE si el residuo de QF es positivo y queda en el tercio alto de las 17
#     carreras (rango <= ceiling(17/3) = 6): QF rebota más de lo que predice su caída.
#   - NO SE SOSTIENE en cualquier otro caso: la recuperación de QF no se distingue de la
#     reversión a la media, y el paper tiene que decirlo al presentar el eslabón de precio.
#   - Frase permitida: "la mayor recuperación de las 17 carreras, aun descontando la
#     reversión a la media" SOLO si el residuo de QF es el rango 1 en la prueba principal.
#     Si SE SOSTIENE con rango 2 a 6, se escribe el rango y no "la mayor".
#   No existe "parcialmente confirmado".
#   Límite que se declara y no cambia el veredicto: si la caída de QF está fuera del rango
#   de caídas de las otras 16, la predicción para QF es una extrapolación de la recta.
#
# CHEQUEOS QUE SE REPORTAN Y NO CAMBIAN EL VEREDICTO:
#   (i)   promedio en vez de mediana en el denominador de la razón;
#   (ii)  sacar una carrera a la vez del pool (sale del denominador y de la recta): rango
#         y residuo de QF en las 16 exclusiones;
#   (iii) exceso sobre el nivel previo propio, sin recta: log(r(después) / promedio de
#         r(2009) y r(2012-14)) y log(r(después) / máximo de r(2009) y r(2012-14)). Si la
#         recuperación fuera solo volver a la media propia, el primero rondaría cero y casi
#         ninguna carrera superaría su máximo previo. Rango de QF y cuántas lo superan;
#   (iv)  sin recta, solo entre las carreras que cayeron entre 2009 y 2012-14: rango del
#         rebote de QF entre ellas, y el rebote de las cuatro carreras cuya caída se parece
#         más a la de QF;
#   (v)   la caída medida desde 2006-2007 en vez de 2009, con la composición comparable de
#         esa edición (Kinesiología y Terapia Ocupacional fusionadas, sin Tecnología Médica:
#         15 grupos), misma prueba de residuos.
#
# DECLARACIÓN DE HONESTIDAD: antes de commitear este script ya se conocían la razón de QF
# en los cuatro momentos (script 57), el cambio posterior de QF (+0,174, rango 1 de 17) y
# los extremos de ese ranking (Medicina +0,149, Contador Auditor +0,107, Enfermería
# -0,172; hallazgo 1t). La figura del script 57 muestra las razones de las demás carreras
# como puntos grises sin identificar ni unir. NO se calculó antes la caída 2009 -> 2012-14
# de ninguna otra carrera, ni la recta caída-rebote, ni residuos, ni rangos de ningún
# chequeo.
#
# MODOS: --solo-lectura imprime la cobertura por momento y se detiene, sin razones ni
# veredicto. --falso reemplaza todos los ingresos por valores al azar (semilla fija)
# para verificar que la tubería corre y que el veredicto reacciona.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

args <- commandArgs(trailingOnly = TRUE)
SOLO_LECTURA <- "--solo-lectura" %in% args
FALSO <- "--falso" %in% args

QF <- "Química y Farmacia"
POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología",
          "Medicina Veterinaria")
MOMENTOS <- c("antes lejano", "previo 2009", "justo antes", "después")

# ---- 1. Datos: los ingresos que armó el script 57 -----------------------------
x57 <- readRDS("data/processed/ingreso_1er_anio_punto_2009.rds")
obs <- x57$razones |> filter(momento %in% MOMENTOS) |>
  select(edicion, momento, mid1, carrera, ing1)

cat("=== Cobertura por edición y momento ===\n")
print(as.data.frame(obs |> count(momento, edicion)))
cob <- obs |> filter(momento != "antes lejano") |> group_by(edicion) |>
  summarise(ok = setequal(carrera, POOL))
stopifnot(all(cob$ok), n_distinct(obs$edicion[obs$momento == "después"]) == 3)
stopifnot(sum(obs$momento == "antes lejano") == 15)

if (FALSO) {
  set.seed(20260918)
  obs$ing1 <- round(runif(nrow(obs), 400000, 1400000))
  cat("\n  MODO FALSO: todos los ingresos se reemplazaron por valores al azar\n")
}
if (SOLO_LECTURA) {
  cat("\n=== MODO SOLO LECTURA: no se calculan razones ni veredicto ===\n")
  quit(save = "no")
}

# ---- 2. Funciones -------------------------------------------------------------
razones <- function(o, estad = median) {
  o |> group_by(edicion) |>
    mutate(r = sapply(seq_along(ing1), function(i) ing1[i] / estad(ing1[-i]))) |>
    ungroup()
}

niveles <- function(o, estad = median) {
  razones(o, estad) |> group_by(carrera, momento) |> summarise(r = mean(r), .groups = "drop") |>
    pivot_wider(names_from = momento, values_from = r)
}

# residuo de cada carrera respecto de la recta ajustada con las demás
residuos <- function(d) {
  d$pred <- sapply(seq_len(nrow(d)), function(i) {
    f <- lm(rebote ~ caida, data = d[-i, ])
    unname(predict(f, d[i, ]))
  })
  d |> mutate(resid = rebote - pred) |> arrange(desc(resid)) |> mutate(rango = row_number())
}

prueba <- function(o, estad = median, desde = "previo 2009") {
  n <- niveles(o, estad)
  d <- tibble(carrera = n$carrera, r0 = n[[desde]], rpre = n[["justo antes"]],
              rpost = n[["después"]]) |>
    filter(!is.na(r0)) |>
    mutate(caida = log(rpre / r0), rebote = log(rpost / rpre))
  stopifnot(!anyNA(d))
  residuos(d)
}

lee_qf <- function(d) {
  q <- d |> filter(carrera == QF)
  list(resid = q$resid, rango = q$rango, n = nrow(d), caida = q$caida, rebote = q$rebote,
       pred = q$pred)
}

# ---- 3. Prueba principal ------------------------------------------------------
cat("\n=== PRUEBA PRINCIPAL: rebote contra caída (2009 -> 2012-14 -> después) ===\n")
P <- prueba(obs)
recta <- lm(rebote ~ caida, data = P |> filter(carrera != QF))
cat(sprintf("  Recta de las 16 carreras sin reforma: rebote = %+.3f %+.3f x caída  (R2 = %.2f)\n",
            coef(recta)[1], coef(recta)[2], summary(recta)$r.squared))
cat(sprintf("  (pendiente negativa = reversión: la que más cae, más rebota; positiva = persistencia)\n\n"))
print(as.data.frame(P |> select(rango, carrera, r0, rpre, rpost, caida, rebote, pred, resid) |>
                      mutate(across(where(is.numeric) & !rango, ~ round(.x, 3)))))

q <- lee_qf(P)
otras <- P |> filter(carrera != QF)
rk_caida <- rank(P$caida, ties.method = "min")[P$carrera == QF]
fuera <- q$caida < min(otras$caida) || q$caida > max(otras$caida)
cat(sprintf("\n  QF: caída %+.3f (rango %d de %d, 1 = la que más cayó), rebote observado %+.3f,\n",
            q$caida, rk_caida, q$n, q$rebote))
cat(sprintf("      rebote que predice su caída %+.3f, residuo %+.3f, rango %d de %d\n",
            q$pred, q$resid, q$rango, q$n))
cat(sprintf("  Caídas de las otras 16: entre %+.3f y %+.3f. La de QF %s.\n",
            min(otras$caida), max(otras$caida),
            ifelse(fuera, "queda FUERA de ese rango: la predicción es una extrapolación",
                   "queda dentro de ese rango")))

tercio <- ceiling(q$n / 3)
veredicto <- if (q$resid > 0 && q$rango <= tercio) "SE SOSTIENE" else "NO SE SOSTIENE"
frase_mayor <- veredicto == "SE SOSTIENE" && q$rango == 1

# ---- 4. Chequeos --------------------------------------------------------------
cat("\n=== CHEQUEO (i): promedio en vez de mediana ===\n")
qi <- lee_qf(prueba(obs, mean))
cat(sprintf("  QF: residuo %+.3f, rango %d de %d\n", qi$resid, qi$rango, qi$n))

cat("\n=== CHEQUEO (ii): sacar una carrera a la vez del pool ===\n")
loo <- lapply(setdiff(POOL, QF), function(k) {
  e <- lee_qf(prueba(obs |> filter(carrera != k)))
  tibble(sin = k, resid = round(e$resid, 3), rango = e$rango, n = e$n)
}) |> bind_rows()
print(as.data.frame(loo))
cat(sprintf("  residuo de QF entre %+.3f y %+.3f; rango 1 en %d de %d; tercio alto en %d de %d\n",
            min(loo$resid), max(loo$resid), sum(loo$rango == 1), nrow(loo),
            sum(loo$resid > 0 & loo$rango <= ceiling(loo$n / 3)), nrow(loo)))

cat("\n=== CHEQUEO (iii): exceso sobre el nivel previo propio (sin recta) ===\n")
ex <- P |> mutate(sobre_prom = log(rpost / ((r0 + rpre) / 2)), sobre_max = log(rpost / pmax(r0, rpre))) |>
  select(carrera, sobre_prom, sobre_max) |> arrange(desc(sobre_prom)) |>
  mutate(rango_prom = row_number(), rango_max = rank(-sobre_max, ties.method = "min"))
print(as.data.frame(ex |> mutate(across(c(sobre_prom, sobre_max), ~ round(.x, 3)))))
exq <- ex |> filter(carrera == QF)
cat(sprintf("  QF: %+.3f sobre su promedio previo (rango %d de 17); %+.3f sobre su máximo previo (rango %d de 17)\n",
            exq$sobre_prom, exq$rango_prom, exq$sobre_max, exq$rango_max))
cat(sprintf("  Carreras que superan su máximo previo: %d de 17\n", sum(ex$sobre_max > 0)))

cat("\n=== CHEQUEO (iv): solo entre las carreras que cayeron (sin recta) ===\n")
cayeron <- P |> filter(caida < 0) |> arrange(desc(rebote)) |> mutate(rango_rebote = row_number())
print(as.data.frame(cayeron |> select(rango_rebote, carrera, caida, rebote) |>
                      mutate(across(c(caida, rebote), ~ round(.x, 3)))))
cat(sprintf("  Cayeron %d de 17. Rebote de QF: rango %s de %d entre ellas\n", nrow(cayeron),
            ifelse(QF %in% cayeron$carrera, cayeron$rango_rebote[cayeron$carrera == QF], "-"),
            nrow(cayeron)))
vecinas <- otras |> mutate(dist = abs(caida - q$caida)) |> arrange(dist) |> slice_head(n = 4)
cat("  Las cuatro carreras con la caída más parecida a la de QF:\n")
print(as.data.frame(vecinas |> select(carrera, caida, rebote) |>
                      mutate(across(c(caida, rebote), ~ round(.x, 3)))))
cat(sprintf("  QF: caída %+.3f, rebote %+.3f; rebote promedio de las cuatro %+.3f\n",
            q$caida, q$rebote, mean(vecinas$rebote)))

cat("\n=== CHEQUEO (v): caída medida desde 2006-2007 (composición de esa edición, 15 grupos) ===\n")
fusionar <- function(o) {
  o |> mutate(carrera = ifelse(carrera %in% c("Kinesiología", "Terapia Ocupacional"),
                               "Kinesiología + Terapia Ocupacional", carrera)) |>
    filter(carrera != "Tecnología Médica") |>
    group_by(edicion, momento, mid1, carrera) |> summarise(ing1 = mean(ing1), .groups = "drop")
}
Pv <- prueba(fusionar(obs), desde = "antes lejano")
qv <- lee_qf(Pv)
stopifnot(qv$n == 15)
rv <- lm(rebote ~ caida, data = Pv |> filter(carrera != QF))
cat(sprintf("  Recta de los otros 14 grupos: rebote = %+.3f %+.3f x caída (R2 = %.2f)\n",
            coef(rv)[1], coef(rv)[2], summary(rv)$r.squared))
cat(sprintf("  QF: caída %+.3f, rebote %+.3f, predicho %+.3f, residuo %+.3f, rango %d de %d\n",
            qv$caida, qv$rebote, qv$pred, qv$resid, qv$rango, qv$n))

# ---- 5. Veredicto y guardado --------------------------------------------------
cat(sprintf("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO: %s ===\n", veredicto))
cat(sprintf("  residuo de QF %+.3f, rango %d de %d (tercio alto = rango <= %d)\n",
            q$resid, q$rango, q$n, tercio))
cat(sprintf("  Frase \"la mayor recuperación de las 17, aun descontando la reversión\": %s\n",
            ifelse(frase_mayor, "PERMITIDA", "NO PERMITIDA")))
if (fuera) cat("  Límite: la caída de QF está fuera del rango de las demás (extrapolación).\n")

if (!FALSO) {
  saveRDS(list(principal = P, recta = coef(recta), r2 = summary(recta)$r.squared,
               veredicto = veredicto, frase_mayor = frase_mayor, extrapolacion = fuera,
               chequeo_i = qi, chequeo_ii = loo, chequeo_iii = ex, chequeo_iv = cayeron,
               vecinas = vecinas, chequeo_v = Pv),
          "data/processed/reversion_ingreso_1er_anio.rds")

  corto <- c("Química y Farmacia" = "QF", "Medicina" = "Med", "Odontología" = "Odo",
             "Enfermería" = "Enf", "Kinesiología" = "Kin", "Fonoaudiología" = "Fon",
             "Terapia Ocupacional" = "TO", "Nutrición y Dietética" = "Nut",
             "Tecnología Médica" = "TM", "Obstetricia y Puericultura" = "Obs",
             "Ingeniería Comercial" = "IComl", "Ingeniería Civil Industrial" = "ICI",
             "Ingeniería en Construcción" = "IConst", "Contador Auditor" = "CA",
             "Arquitectura" = "Arq", "Psicología" = "Psi", "Medicina Veterinaria" = "MVet")
  fig <- P |> mutate(et = corto[carrera], es_qf = carrera == QF)
  p <- ggplot(fig, aes(caida, rebote)) +
    geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
    geom_vline(xintercept = 0, colour = "grey40", linewidth = 0.3) +
    geom_abline(intercept = coef(recta)[1], slope = coef(recta)[2], colour = "grey50",
                linetype = "dashed", linewidth = 0.5) +
    geom_point(data = ~ filter(.x, !es_qf), colour = "grey70", size = 1.8) +
    geom_point(data = ~ filter(.x, es_qf), colour = "#B22222", size = 2.6) +
    geom_text(data = ~ filter(.x, !es_qf), aes(label = et), colour = "grey45", size = 2.6,
              vjust = -0.9) +
    geom_text(data = ~ filter(.x, es_qf), aes(label = et), colour = "#B22222", size = 3.2,
              fontface = "bold", vjust = -0.9) +
    labs(x = "Caída: log de la razón 2012-2014 sobre la de 2009",
         y = "Rebote: log de la razón posterior sobre la de 2012-2014") +
    theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank())
  ggsave("output/figuras/reversion_ingreso_1er_anio.png", p, width = 6.5, height = 4.5, dpi = 300)
}
