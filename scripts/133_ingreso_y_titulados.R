# ==============================================================================
# 133_ingreso_y_titulados.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_ingreso_y_titulados.md (2026-10-10, 368b1a7).
# Responde a R2.1 del referato simulado de la undécima corrida: el ingreso relativo de QF sube porque cae el de las demás
# (1cu), y una explicación sin mandato es que las demás carreras titulan cohortes cada vez más grandes y QF no.
#
# Datos: titulados MINEDUC (versión 20250718) de 2007 a 2019, universidades, pregrado profesional (con y sin licenciatura,
# los niveles del script 30), por carrera genérica (area_generica, la clasificación de mifuturo).
# Cohortes de cada edición del ingreso (scripts 48 y 124; el ingreso al primer año de la cohorte c se percibe en c + 1):
#   2015-2016 (ingresos 2012-2014): cohortes 2011-2013; 2017-2018, 2019-2020 y 2020-2021: 2013-2015, 2015-2017, 2016-2018.
# Cambio de la oferta = log(promedio de los tres promedios posteriores / promedio de 2011-2013).
# Prueba (la de 1ag, script 58, con la oferta en lugar de la caída): para cada carrera j del pool de 17, MCO del cambio del
# ingreso de 1t (log de la razón contra la mediana de las demás, de 2012-2014 a 2014-2019) sobre el cambio de su oferta con
# las otras 16; residuo de j; lugar de mayor a menor, empates en contra de QF.
# Lectura fijada: 1 o 2, la rival no explica el alza; 3 a 6, el alza supera la que predice su oferta, sin "la mayor";
# 7 o más, o residuo negativo, la rival sigue en pie.
# Sensibilidades sin lectura: universo de 34 (1cs); recta de cada placebo sin QF (como en 1cn); el cambio del propio
# ingreso real (B3 de 1cu) en lugar de la razón.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr)})

QF <- "Química y Farmacia"
s129 <- readRDS("data/processed/medidas_ingreso_y_demanda.rds")
s124 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")
ing_pool <- s129$residuo_pool |> select(carrera, cambio); stopifnot(nrow(ing_pool) == 17)
stopifnot(abs(ing_pool$cambio[ing_pool$carrera == QF] - 0.1736) < 1e-4)          # 1t: +0,174, primera de 17
ing_univ <- s124$cambio_universo |> select(carrera, cambio); stopifnot(nrow(ing_univ) == 34)
real_pool <- s129$parteB3 |> select(carrera, cambio); stopifnot(nrow(real_pool) == 17)
stopifnot(abs(real_pool$cambio[real_pool$carrera == QF] - 0.01821) < 1e-4)        # B3: +0,018

# --- Titulados ------------------------------------------------------------------------------------------------
CACHE <- "data/processed/titulados_univ_profesional_generica_2007_2019.rds"
if (file.exists(CACHE)) TIT <- readRDS(CACHE) else {
  cols <- c("cat_periodo", "tipo_inst_1", "nivel_global", "nivel_carrera_1", "area_generica")
  TIT <- bind_rows(lapply(2007:2019, function(a) {
    f <- sprintf("data/raw/mineduc/20250718_Titulados_Ed_Superior_%d_WEB.csv", a); cat("Titulados", a, "\n")
    hh <- names(read.csv2(f, nrows = 1, encoding = "UTF-8")); stopifnot(all(cols %in% hh))
    read.csv2(f, encoding = "UTF-8", colClasses = ifelse(hh %in% cols, "character", "NULL")) |>
      filter(tipo_inst_1 == "Universidades", nivel_global == "Pregrado") |>
      count(anio = as.integer(cat_periodo), nivel = nivel_carrera_1, gen = area_generica, name = "tit")
  }))
  saveRDS(TIT, CACHE)
}
cat("Niveles de pregrado en universidades (titulados 2011-2018):\n")
print(TIT |> filter(anio %in% 2011:2018) |> count(nivel, wt = tit), row.names = FALSE)
TP <- TIT |> filter(nivel %in% c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")) |>
  group_by(anio, gen) |> summarise(tit = sum(tit), .groups = "drop")
stopifnot(all(ing_pool$carrera %in% TP$gen), all(ing_univ$carrera %in% TP$gen))

# Guarda: QF en 2013-2015 a menos de 5% de los 497 por año de 1cl
qf1315 <- mean(TP$tit[TP$gen == QF & TP$anio %in% 2013:2015])
cat(sprintf("\nGuarda: titulados de QF, promedio 2013-2015 = %.1f (1cl: 497; diferencia %.1f%%)\n", qf1315, 100 * (qf1315 / 497 - 1)))
if (abs(qf1315 / 497 - 1) >= 0.05) stop("La guarda falla: el criterio pide usar la regla de glosas del script 117 para todas las carreras")
cat("Serie de QF 2007-2019:", paste(sprintf("%d %d", 2007:2019, sapply(2007:2019, function(a) sum(TP$tit[TP$gen == QF & TP$anio == a]))), collapse = "; "), "\n")

prom <- function(g, aa) { v <- sapply(aa, function(a) sum(TP$tit[TP$gen == g & TP$anio == a])); mean(v) }
oferta <- function(carreras) data.frame(carrera = carreras) |> rowwise() |>
  mutate(pre = prom(carrera, 2011:2013), e1 = prom(carrera, 2013:2015), e2 = prom(carrera, 2015:2017), e3 = prom(carrera, 2016:2018),
         post = mean(c(e1, e2, e3)), dof = log(post / pre)) |> ungroup()
OP <- oferta(ing_pool$carrera); OU <- oferta(ing_univ$carrera)
stopifnot(all(OP$pre > 0), all(OU$pre > 0), all(is.finite(OP$dof)), all(is.finite(OU$dof)))

# --- La prueba -------------------------------------------------------------------------------------------------
# sin_qf = TRUE: la recta de cada placebo se estima sin QF (la de QF, con las otras 16, no cambia).
prueba <- function(ing, of, sin_qf = FALSE) {
  d <- inner_join(ing, of |> select(carrera, pre, post, dof), by = "carrera"); stopifnot(nrow(d) == nrow(ing))
  d$pred <- sapply(seq_len(nrow(d)), function(j) {
    otras <- setdiff(seq_len(nrow(d)), j); if (sin_qf && d$carrera[j] != QF) otras <- setdiff(otras, which(d$carrera == QF))
    m <- lm(cambio ~ dof, data = d[otras, ]); unname(predict(m, newdata = d[j, ]))
  })
  d$resid <- d$cambio - d$pred
  d$rango <- sapply(d$resid, function(v) sum(d$resid >= v))
  mq <- lm(cambio ~ dof, data = d[d$carrera != QF, ])
  list(d = d |> arrange(rango), pendiente = unname(coef(mq)[2]), r2 = summary(mq)$r.squared,
       rango_qf = d$rango[d$carrera == QF], resid_qf = d$resid[d$carrera == QF], pred_qf = d$pred[d$carrera == QF],
       dof_qf = d$dof[d$carrera == QF], lugar_dof_qf = sum(d$dof <= d$dof[d$carrera == QF]),
       mediana_dof_otras = median(d$dof[d$carrera != QF]), n = nrow(d))
}
informa <- function(R, titulo) {
  cat(sprintf("\n=== %s ===\n", titulo))
  cat(sprintf("Recta de QF (las otras %d): pendiente %.3f, R2 %.3f\n", R$n - 1, R$pendiente, R$r2))
  cat(sprintf("Oferta de QF: %+.3f (%+.1f%%), lugar %d de %d de menor a mayor crecimiento; mediana de las demás %+.3f (%+.1f%%)\n",
              R$dof_qf, 100 * (exp(R$dof_qf) - 1), R$lugar_dof_qf, R$n, R$mediana_dof_otras, 100 * (exp(R$mediana_dof_otras) - 1)))
  cat(sprintf("QF: cambio observado %+.3f, predicho por su oferta %+.3f, residuo %+.3f -> lugar %d de %d\n",
              R$d$cambio[R$d$carrera == QF], R$pred_qf, R$resid_qf, R$rango_qf, R$n))
  print(as.data.frame(R$d |> transmute(carrera = substr(carrera, 1, 30), tit_pre = round(pre), tit_post = round(post), dof = round(dof, 3),
                                       cambio = round(cambio, 3), pred = round(pred, 3), resid = round(resid, 3), rango)), row.names = FALSE)
}

P <- prueba(ing_pool, OP); informa(P, "PRUEBA PRINCIPAL: pool de 17, cambio del ingreso de 1t sobre el cambio de la oferta de titulados")
lectura <- if (P$resid_qf <= 0 || P$rango_qf >= 7) "LA RIVAL SIGUE EN PIE" else if (P$rango_qf <= 2) "LA RIVAL NO EXPLICA EL ALZA" else
  "EL ALZA SUPERA LA QUE PREDICE SU OFERTA (sin 'la mayor')"
cat(sprintf("\nLECTURA FIJADA: QF %d de %d, residuo %+.3f -> %s\n", P$rango_qf, P$n, P$resid_qf, lectura))

S1 <- prueba(ing_univ, OU); informa(S1, "Sensibilidad 1: universo de 34, cambio del ingreso de 1t (1cs)")
S2 <- prueba(ing_pool, OP, sin_qf = TRUE); informa(S2, "Sensibilidad 2: pool de 17, recta de cada placebo sin QF")
S3 <- prueba(real_pool, OP); informa(S3, "Sensibilidad 3: pool de 17, cambio del propio ingreso real (B3 de 1cu)")

cat("\n=== RESUMEN ===\n")
res <- data.frame(prueba = c("principal (pool 17, 1t)", "universo 34 (1t)", "pool 17, rectas sin QF", "pool 17, ingreso real propio"),
                  lugar_QF = sprintf("%d de %d", c(P$rango_qf, S1$rango_qf, S2$rango_qf, S3$rango_qf), c(P$n, S1$n, S2$n, S3$n)),
                  residuo = round(c(P$resid_qf, S1$resid_qf, S2$resid_qf, S3$resid_qf), 3),
                  pendiente = round(c(P$pendiente, S1$pendiente, S2$pendiente, S3$pendiente), 3),
                  r2 = round(c(P$r2, S1$r2, S2$r2, S3$r2), 3))
print(res, row.names = FALSE)
saveRDS(list(principal = P, universo = S1, sin_qf = S2, real = S3, resumen = res, lectura = lectura, oferta_pool = OP,
             oferta_universo = OU, qf_2013_2015 = qf1315), "data/processed/ingreso_y_titulados.rds")
cat("\n[guardado] data/processed/ingreso_y_titulados.rds\n")
