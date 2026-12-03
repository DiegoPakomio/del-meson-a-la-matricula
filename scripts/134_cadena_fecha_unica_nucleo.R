# ==============================================================================
# 134_cadena_fecha_unica_nucleo.R
# La cadena con una sola fecha: el núcleo en el pool de 18 (tarea D3 del plan de mejora).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_fecha_unica.md (commit 846596e).
#  - Ley publicada el 14-02-2014; primera cohorte expuesta, la admisión 2015. Período previo común 2007-2014
#    (vacantes 2010-2014); período posterior 2015-2019.
#  - Eslabones: ingreso (medida de 1t, sin cambio), fracción en primera preferencia (ventana 2015-2019),
#    log de programas (1ch; ventana 2018-2019) y log de la matrícula de primer año (ventana 2018-2019).
#  - Fuera de la regla: log de las vacantes del SIES (1bx, S1) y la matrícula de los programas preexistentes
#    (ya estimada con este mismo diseño en el script 105). El corte es evidencia del eslabón de demanda (1bp).
#  - SDID de synthdid sin covariables; cada carrera de control tratada por turno, QF fuera de los donantes.
#  - Regla: un eslabón se cumple si QF queda 1 o 2 de 18 en su ventana (orden con signo, empates en contra) con el
#    ajuste previo fuera del tercio peor (13 o peor). La cadena se cumple si se cumplen los cuatro; su p es el mayor.
#  - Se informan siempre el promedio de 2015-2019, el orden por tamaño absoluto y el lugar de cada año.
# Guardas: demanda de la cadena (+5,75; 1 de 18; ajuste 8); matrícula de 1bz (ATT 2015-2019 0,145; brechas 0,006,
# 0,018, 0,001, 0,288 y 0,411; bloque 2018-2019 0,350); vacantes de 1bx S1 (+0,210; 3 de 18 por tamaño absoluto);
# programas de QF (12, 12, 12, 13, 14, 19 y 20 en 2013-2019); ingreso de QF 0,174 con 17 carreras.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; INICIO <- 2015
coma <- function(x, d = 3) formatC(x, format = "f", digits = d, decimal.mark = ",")

# --- Series ---------------------------------------------------------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
Pp <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool
vac <- readRDS("data/processed/vacantes_oferta.rds")
datos <- list(
  demanda   = s88 |> filter(eslabon == "demanda") |> transmute(carrera, anio, valor),
  programas = Pp |> transmute(carrera, anio, valor = log(prog)),
  matricula = s88 |> filter(eslabon == "matricula") |> transmute(carrera, anio, valor),
  vacantes  = vac$panel |> transmute(carrera = toupper(chartr("áéíóúÁÉÍÓÚ", "aeiouAEIOU", carrera)), anio, valor = sistema))
anios <- list(demanda = 2007:2019, programas = 2007:2019, matricula = 2007:2019, vacantes = 2010:2019)
for (k in names(datos)) {
  d <- datos[[k]] |> filter(anio %in% anios[[k]])
  stopifnot(setequal(unique(d$carrera), pool), nrow(d) == 18 * length(anios[[k]]), all(is.finite(d$valor)))
  datos[[k]] <- d
}
ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
ingreso <- setNames(ing$ingreso, ing$carrera)[pool]

# --- SDID -------------------------------------------------------------------------------------------------
sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)),
       omega = setNames(as.numeric(w$omega), rownames(Y)[ct]), lambda = setNames(as.numeric(w$lambda), colnames(Y)[1:S$T0]))
}
placebos <- function(dat, inicio = INICIO)
  c(setNames(list(sdid(dat, qf, controles, inicio)), qf),
    setNames(lapply(controles, function(d) sdid(dat, d, setdiff(controles, d), inicio)), controles))
lugar <- function(x, u = qf) sum(x >= x[[u]], na.rm = TRUE)          # con signo; empates en contra de QF
lugar_abs <- function(x, u = qf) sum(abs(x) >= abs(x[[u]]), na.rm = TRUE)
media <- function(r, yrs) sapply(r, function(u) mean(u$gap[as.character(yrs)]))
eslabon <- function(k, ventana) {
  r <- placebos(datos[[k]]); pre <- sapply(r, `[[`, "pre"); fit <- sum(pre <= pre[[qf]])
  v <- list(`2015-2017` = media(r, 2015:2017), `2018-2019` = media(r, 2018:2019), `2015-2019` = media(r, 2015:2019))
  anual <- sapply(as.character(2007:2019), function(a) sapply(r, function(u) if (a %in% names(u$gap)) u$gap[[a]] else NA))
  ef <- v[[ventana]]; l <- lugar(ef)
  list(nombre = k, ventana = ventana, r = r, v = v, anual = anual, pre = pre, fit = fit, ef = ef, lugar = l,
       n = length(ef), p = l / length(ef), pasa = l <= 2 && fit < 13)
}

# --- Guardas -----------------------------------------------------------------------------------------------
pq <- Pp |> filter(carrera == qf, anio %in% 2013:2019) |> arrange(anio)
stopifnot(identical(as.integer(pq$prog), c(12L, 12L, 12L, 13L, 14L, 19L, 20L)))
stopifnot(sum(!is.na(ingreso)) == 17, round(ingreso[[qf]], 3) == 0.174)
E <- list(demanda = eslabon("demanda", "2015-2019"), programas = eslabon("programas", "2018-2019"),
          matricula = eslabon("matricula", "2018-2019"), vacantes = eslabon("vacantes", "2018-2019"))
d <- E$demanda; stopifnot(round(d$v[["2015-2019"]][[qf]], 2) == 5.75, d$lugar == 1, d$fit == 8)
m <- E$matricula; gq <- m$r[[qf]]$gap
stopifnot(round(m$v[["2015-2019"]][[qf]], 3) == 0.145,
          identical(round(unname(gq[as.character(2015:2019)]), 3), c(0.006, 0.018, 0.001, 0.288, 0.411)),
          round(m$v[["2018-2019"]][[qf]], 3) == 0.350, lugar_abs(m$v[["2018-2019"]]) == 2,
          lugar_abs(m$v[["2015-2019"]]) == 5)
vv <- E$vacantes; stopifnot(round(vv$v[["2015-2019"]][[qf]], 3) == 0.210, lugar_abs(vv$v[["2015-2019"]]) == 3)
cat("Guardas cumplidas: programas de QF 2013-2019; ingreso 0,174 (17 carreras); demanda +5,75, 1 de 18, ajuste 8;",
    "matrícula de 1bz (0,145; brechas 2015-2019; bloque 0,350, 2 por tamaño absoluto); vacantes +0,210, 3 de 18.\n")

# --- Resultados ---------------------------------------------------------------------------------------------
cat("\n=== Cada margen: QF en cada ventana (efecto | lugar con signo | lugar por tamaño absoluto), entre 18 ===\n")
tab <- bind_rows(lapply(E, function(e) bind_rows(lapply(names(e$v), function(w) {
  x <- e$v[[w]]; o <- sort(x, decreasing = TRUE)
  data.frame(margen = e$nombre, ventana = w, efecto_QF = round(x[[qf]], 3), lugar = lugar(x), lugar_abs = lugar_abs(x),
             ajuste = e$fit, primeras = paste(sprintf("%s %s", substr(names(o)[1:3], 1, 20), coma(o[1:3])), collapse = "; "))
}))))
print(tab, row.names = FALSE)

cat("\n=== Brecha de QF año a año y su lugar con signo entre 18 ===\n")
anual <- bind_rows(lapply(E, function(e) {
  a <- e$anual; yrs <- colnames(a)[colSums(!is.na(a)) > 0]
  data.frame(margen = e$nombre, anio = as.integer(yrs), brecha_QF = round(a[qf, yrs], 3),
             lugar = sapply(yrs, function(y) lugar(a[, y])))
}))
print(anual |> filter(anio >= 2012) |> pivot_wider(names_from = anio, values_from = c(brecha_QF, lugar)) |> as.data.frame(),
      row.names = FALSE)

pre <- readRDS("data/processed/matricula_desde_2015_bateria.rds")$resultados[["Programas preexistentes"]]
stopifnot(round(pre$att, 3) == 0.038, pre$r_abs == 14)
cat(sprintf("\nMatrícula de los programas preexistentes (script 105, mismo diseño): 2015-2019 %+.3f, %d de 18 por tamaño absoluto;",
            pre$att, pre$r_abs), sprintf("2018-2019 %+.3f, %d de 18. Predicción del cupo lleno: no se separa.\n", pre$blq, pre$r_blq))

# --- La cadena ----------------------------------------------------------------------------------------------------
ing_e <- ingreso[!is.na(ingreso)]
eslabones <- list(
  ingreso   = list(ef = ing_e[[qf]], lugar = lugar(ing_e), n = length(ing_e), fit = NA, pasa = lugar(ing_e) <= 2),
  demanda   = E$demanda, programas = E$programas, matricula = E$matricula)
cad <- bind_rows(lapply(names(eslabones), function(k) { e <- eslabones[[k]]
  data.frame(eslabon = k, ventana = c(ingreso = "ingresos 2014-2019", demanda = "2015-2019", programas = "2018-2019",
                                       matricula = "2018-2019")[[k]],
             efecto_QF = round(if (k == "ingreso") e$ef else e$ef[[qf]], 3), lugar = paste0(e$lugar, "/", e$n),
             p = round(e$lugar / e$n, 3), ajuste = ifelse(is.na(e$fit), "-", as.character(e$fit)), cumple = e$pasa) }))
cat("\n=== LA CADENA CON UNA SOLA FECHA (pool de 18) ===\n"); print(cad, row.names = FALSE)
p_cad <- max(cad$p); se_cumple <- all(cad$cumple)
cat(sprintf("p de la cadena = %s (eslabón más débil: %s). LA CADENA %s%s\n", coma(p_cad), cad$eslabon[which.max(cad$p)],
            ifelse(se_cumple, "SE CUMPLE", "NO SE CUMPLE"),
            ifelse(se_cumple, "", paste0(" (fallan: ", paste(cad$eslabon[!cad$cumple], collapse = ", "), ")"))))
otras <- sapply(controles, function(cc) all(c(if (!is.na(ingreso[[cc]])) lugar(ing_e, cc) <= 2 else FALSE,
                                              sapply(E[c("demanda", "programas", "matricula")], function(e) lugar(e$ef, cc) <= 2))))
cat("Carreras de control primeras o segundas en los cuatro eslabones:", ifelse(any(otras), paste(names(otras)[otras], collapse = ", "), "ninguna"), "\n")

# --- Pesos del sintético de QF (D1) ----------------------------------------------------------------------------------
cat("\n=== Pesos del sintético de QF: donantes con al menos 5% y pesos de tiempo positivos ===\n")
for (k in names(E)) {
  w <- E[[k]]$r[[qf]]$omega; l <- E[[k]]$r[[qf]]$lambda
  cat(sprintf("%-10s donantes: %s\n", k, paste(sprintf("%s %s", substr(names(sort(w[w >= 0.05], decreasing = TRUE)), 1, 20),
                                                      coma(sort(w[w >= 0.05], decreasing = TRUE), 2)), collapse = "; ")))
  cat(sprintf("%-10s años:     %s\n", "", paste(sprintf("%s %s", names(l[l > 0.005]), coma(l[l > 0.005], 2)), collapse = "; ")))
}

# --- Figura: la brecha de QF año a año sobre la banda de los placebos -----------------------------------------------
rot <- c(demanda = "Fracción en primera preferencia (puntos)", programas = "Programas (log)",
         matricula = "Matrícula de primer año (log)", vacantes = "Vacantes del SIES (log)")
fig <- bind_rows(lapply(names(E), function(k) { a <- E[[k]]$anual
  as.data.frame(as.table(a)) |> setNames(c("carrera", "anio", "brecha")) |>
    mutate(margen = factor(rot[[k]], levels = rot), anio = as.integer(as.character(anio)), qf = carrera == qf,
           desde = ifelse(k == "demanda", 2014.5, 2017.5)) |> filter(!is.na(brecha)) }))
p <- ggplot(fig, aes(anio, brecha, group = carrera)) +
  geom_rect(data = distinct(fig, margen, desde), inherit.aes = FALSE,
            aes(xmin = desde, xmax = 2019.5, ymin = -Inf, ymax = Inf), fill = "grey93") +
  geom_hline(yintercept = 0, color = "grey50", linewidth = 0.3) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey30", linewidth = 0.4) +
  geom_line(data = filter(fig, !qf), color = "grey70", linewidth = 0.4) +
  geom_line(data = filter(fig, qf), color = "#B22222", linewidth = 1) +
  facet_wrap(~margen, scales = "free_y", ncol = 2) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = function(x) coma(x, 2)) +
  labs(x = NULL, y = "Brecha frente al sintético") + theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"))
ggsave("output/figuras/cadena_fecha_unica_brechas.png", p, width = 8, height = 5.5, dpi = 300)
cat("\nFigura: output/figuras/cadena_fecha_unica_brechas.png (QF en rojo; placebos en gris; línea: la ley; franja: la ventana)\n")

# --- Cifras derivadas para el manuscrito (agregado el 2026-10-18 al integrar, E1) --------------------------------------
pm <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera == qf, anio %in% 2018:2019) |> arrange(anio)
gq <- E$matricula$anual[qf, c("2018", "2019")]
adic <- pm$n_matricula_nueva * (1 - exp(-gq))
cat(sprintf("\nMatrícula de QF sobre su contrafactual: 2018 %.0f (observada %d, contrafactual %.0f); 2019 %.0f (observada %d, contrafactual %.0f); total %.0f\n",
            adic[1], pm$n_matricula_nueva[1], pm$n_matricula_nueva[1] - adic[1], adic[2], pm$n_matricula_nueva[2], pm$n_matricula_nueva[2] - adic[2], sum(adic)))
for (k in c("demanda", "programas", "matricula")) {
  a <- E[[k]]$anual[qf, as.character(2007:2014)]
  cat(sprintf("Brechas previas de QF (2007-2014), %s: entre %s y %s\n", k, coma(min(a)), coma(max(a))))
}
pesos_tab <- bind_rows(lapply(c("demanda", "programas", "matricula"), function(k)
  data.frame(eslabon = k, carrera = names(E[[k]]$r[[qf]]$omega), omega = round(E[[k]]$r[[qf]]$omega, 3)))) |>
  pivot_wider(names_from = eslabon, values_from = omega) |>
  left_join(data.frame(carrera = names(E$matricula$pre), rmspe_matricula = round(E$matricula$pre, 3)), by = "carrera")
cat("\nPesos de cada donante en el sintético de QF y error previo de la matrícula de cada carrera (2007-2014):\n")
print(as.data.frame(pesos_tab |> arrange(desc(matricula))), row.names = FALSE)
cat(sprintf("Error previo de la matrícula de QF: %.3f\n", E$matricula$pre[[qf]]))

saveRDS(list(E = lapply(E, function(e) e[c("nombre", "ventana", "v", "anual", "pre", "fit", "ef", "lugar", "n", "p", "pasa")]),
             adicional_2018_2019 = setNames(adic, c("2018", "2019")), pesos_tabla = pesos_tab,
             pesos = lapply(E, function(e) e$r[[qf]][c("omega", "lambda")]), tabla = tab, anual = anual, cadena = cad,
             p_cadena = p_cad, se_cumple = se_cumple, otras_completas = names(otras)[otras], preexistentes = pre[c("att", "r_abs", "blq", "r_blq")]),
        "data/processed/cadena_fecha_unica_nucleo.rds")
cat("Guardado data/processed/cadena_fecha_unica_nucleo.rds\n")
