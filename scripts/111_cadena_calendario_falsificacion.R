# ==============================================================================
# 111_cadena_calendario_falsificacion.R
# La cadena con calendario: ley fingida y carreras de control negativo (falsificación 1 y 2 del criterio).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_con_calendario.md (commits fa6a2e5 y
# b6dd9b4).
#  1. Ley fingida: todo el calendario corrido hacia atrás, datos hasta 2014, sin ingreso. Ley fingida en 2009
#     (demanda desde 2010; aperturas y matrícula desde 2013) y en 2010 (demanda desde 2011; aperturas y
#     matrícula en 2014). Misma regla que la principal (QF 1 o 2 de 18 y ajuste fuera del tercio peor en cada
#     eslabón). PASA si la cadena fingida no se cumple en ninguna de las dos.
#  2. Control negativo: Bioquímica y Química, con las fechas reales (demanda 2015; aperturas y matrícula 2018),
#     tratadas frente a las 17 del pool. Tres eslabones (sin ingreso; precisión declarada en b6dd9b4). Su lugar
#     se mide entre ella y los 17 placebos del pool (script 109). PASA si en ninguna se cumple la cadena y las
#     dos quedan bajo QF en la fuerza de esos tres eslabones.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]
series <- readRDS("data/processed/orden_de_la_cadena.rds")$series |>
  mutate(valor = ifelse(eslabon == "oferta", log(valor), valor)) |> filter(eslabon != "corte")

sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
lugar <- function(x, u = qf) sum(x >= x[[u]])

# --- 1. Ley fingida --------------------------------------------------------------------------------
fingida <- function(ley) {
  f <- c(demanda = ley + 1, oferta = ley + 4, matricula = ley + 4)
  res <- lapply(names(f), function(esl) {
    dat <- series |> filter(eslabon == esl, anio <= 2014) |> select(carrera, anio, valor)
    r <- c(setNames(list(sdid(dat, qf, controles, f[[esl]])), qf),
           setNames(lapply(controles, function(d) sdid(dat, d, setdiff(controles, d), f[[esl]])), controles))
    ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); l <- lugar(ef); fit <- sum(pre <= pre[[qf]])
    o <- sort(ef, decreasing = TRUE)
    data.frame(ley = ley, eslabon = esl, desde = f[[esl]], efecto_QF = round(ef[[qf]], 3), lugar = l, ajuste = fit,
               pasa_eslabon = l <= 2 && fit < 13, primera = substr(names(o)[1], 1, 26))
  })
  bind_rows(res)
}
F <- bind_rows(fingida(2009), fingida(2010))
cat("=== 1. Ley fingida (datos hasta 2014; la regla de la prueba principal en cada eslabón) ===\n"); print(F, row.names = FALSE)
cum <- F |> group_by(ley) |> summarise(cadena_fingida = all(pasa_eslabon), .groups = "drop")
print(as.data.frame(cum), row.names = FALSE)
pasa1 <- !any(cum$cadena_fingida)
cat(sprintf("Falsificación 1: %s\n", ifelse(pasa1, "PASA (la cadena no aparece con la ley fingida)", "NO PASA")))

# --- 2. Control negativo -------------------------------------------------------------------------
neg_b <- readRDS("data/processed/plan_a_controles_diagnosticos.rds")$neg_b |> select(carrera, anio, valor)
mi <- readRDS("data/processed/mineduc_primer_anio_generica_inst_2007_2019.rds")
gen <- c(BIOQUIMICA = "Bioquímica", QUIMICA = "Química, Licenciado en Química")
negm <- bind_rows(lapply(names(gen), function(k) mi |> filter(generica == gen[[k]]) |> group_by(anio) |>
  summarise(oferta = log(n_distinct(cod_inst)), matricula = log(sum(n)), n = sum(n), inst = n_distinct(cod_inst), .groups = "drop") |>
  mutate(carrera = k)))
cat("\n=== 2. Control negativo: matrícula e instituciones (clasificación genérica) ===\n")
print(as.data.frame(negm |> select(carrera, anio, n, inst) |> tidyr::pivot_wider(names_from = carrera, values_from = c(n, inst))), row.names = FALSE)
stopifnot(negm$n[negm$carrera == "BIOQUIMICA" & negm$anio == 2013] == 378, negm$n[negm$carrera == "BIOQUIMICA" & negm$anio == 2018] == 494,
          all(count(negm, carrera)$n == 13), all(count(neg_b, carrera)$n == 13))

p109 <- readRDS("data/processed/cadena_calendario_pool.rds")
P <- list(demanda = p109$E$demanda, oferta = p109$E$aperturas, matricula = p109$E$matricula)
fechas <- c(demanda = 2015, oferta = 2018, matricula = 2018)
sd_pl <- sapply(P, function(e) sd(e$ef[names(e$ef) != qf]))
fz_qf <- sum(sapply(names(P), function(k) P[[k]]$ef[[qf]] / sd_pl[[k]]))
neg <- bind_rows(lapply(names(gen), function(k) {
  bind_rows(lapply(names(fechas), function(esl) {
    s_k <- if (esl == "demanda") neg_b |> filter(carrera == k) else negm |> filter(carrera == k) |> transmute(carrera, anio, valor = .data[[esl]])
    dat <- bind_rows(series |> filter(eslabon == esl, carrera %in% controles) |> select(carrera, anio, valor), s_k)
    e <- sdid(dat, k, controles, fechas[[esl]])
    pl_ef <- P[[esl]]$ef[names(P[[esl]]$ef) != qf]; pl_pre <- P[[esl]]$pre[names(P[[esl]]$pre) != qf]
    l <- 1 + sum(pl_ef >= e$att); fit <- 1 + sum(pl_pre <= e$pre)
    data.frame(carrera = k, eslabon = esl, efecto = round(e$att, 3), lugar = l, ajuste = fit, pasa_eslabon = l <= 2 && fit < 13,
               z = e$att / sd_pl[[esl]], brecha = paste(sprintf("%d %+.3f", 2013:2019, e$gap[as.character(2013:2019)]), collapse = " "))
  }))
}))
cat("\nCada control negativo frente a los 17 placebos del pool (lugar entre 18):\n")
print(neg |> select(-brecha, -z), row.names = FALSE)
cat("\nBrechas 2013-2019:\n"); for (i in seq_len(nrow(neg))) cat(sprintf("  %-10s %-9s %s\n", neg$carrera[i], neg$eslabon[i], neg$brecha[i]))
resn <- neg |> group_by(carrera) |> summarise(cadena = all(pasa_eslabon), fuerza = sum(z), .groups = "drop")
cat(sprintf("\nFuerza en los tres eslabones: QF %.2f | %s\n", fz_qf, paste(sprintf("%s %.2f", resn$carrera, resn$fuerza), collapse = " | ")))
pasa2 <- !any(resn$cadena) && all(resn$fuerza < fz_qf)
cat(sprintf("Falsificación 2: %s\n", ifelse(pasa2, "PASA (ninguna cumple la cadena y las dos quedan bajo QF)", "NO PASA")))

saveRDS(list(fingida = F, fingida_cadena = cum, pasa_fingida = pasa1, negativo = neg, negativo_resumen = resn,
             fuerza_qf3 = fz_qf, pasa_negativo = pasa2, series_negativo = negm),
        "data/processed/cadena_calendario_falsificacion.rds")
cat("\n[guardado] data/processed/cadena_calendario_falsificacion.rds\n")
