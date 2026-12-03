# ==============================================================================
# 104_matricula_desde_2015_nucleo.R
# La matrícula con tratamiento desde 2015: estimación central, inferencia y robustez del núcleo.
#
# Criterio fijado y subido antes de correr: docs/criterio_matricula_desde_2015.md (commit aaa3c84).
# Origen: referato simulado del 2026-10-06 (sexta corrida), R1.1. La cohorte de 2014 se matriculó en
# enero, antes de la ley (14-02-2014), y en el SDID preregistrado ya está 0,113 sobre su contrafactual.
#
# Igual que los scripts 18, 19, 20, 56, 68 y 99 salvo el año de tratamiento (2015; 2014 pasa al
# período previo). Pool congelado de 18, log de la matrícula de primer año, ventana 2007-2019, placebo
# in-space con QF fuera de los donantes de cada placebo. Rangos con empates en contra de QF.
#
#  1. Guarda: la versión preregistrada (tratamiento 2014) reproduce ATT 0,239, RMSPE previo 0,039,
#     brecha de 2014 de 0,113, QF 2 de 18 por |ATT|, 1 por cociente y 3 por ajuste (Cuadro A2).
#  2. Principal: ATT 2015-2019; efecto de cada año 2015-2019 y bloque 2018-2019, cada uno con su lugar
#     entre 18 (brechas de cada placebo con el mismo procedimiento); 2015-2017; cociente de RMSPE;
#     intervalo con la varianza placebo.
#  3. Secundario preregistrado: ATT 2016-2019 (pre 2007-2014, se omite 2015).
#  4. Leave-one-donor-out del ATT 2015-2019.
#  5. Placebos en el tiempo: datos 2007-2014, ley fingida en 2009-2014. Pasa si los seis |ATT falso|
#     son menores que el ATT nuevo.
#  6. Secundario 1: brecha de 2014 de cada carrera (tratada en 2014 con datos 2007-2014).
#  7. Ventana previa corta 2011-2014.
#  8. Secundario 2: matrícula de primer año de QF por institución, 2011-2015 (microdatos).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})
set.seed(20261006)

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera %in% pool, anio %in% 2007:2019) |> mutate(logm = log(n_matricula_nueva))
stopifnot(n_distinct(panel$carrera) == 18, nrow(panel) == 18 * 13, all(is.finite(panel$logm)))

ajustar <- function(tratada, donantes, anios, inicio) {
  df <- panel |> filter(carrera %in% c(tratada, donantes), anio %in% anios) |>
    mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(est, "weights"); Y <- S$Y; ctrl <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ctrl, , drop = FALSE])
  cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  list(att = as.numeric(est), gap = gap, obs = setNames(Y[tr, ], aa), cf = setNames(cf, aa),
       pre = sqrt(mean(gap[aa < inicio]^2)), post = sqrt(mean(gap[aa >= inicio]^2)),
       omega = setNames(as.numeric(w$omega), rownames(Y)[ctrl]),
       lambda = setNames(as.numeric(w$lambda), colnames(Y)[1:S$T0]), est = est)
}
placebos <- function(anios, inicio) {
  c(list(QF = ajustar(qf, controles, anios, inicio)),
    setNames(lapply(controles, function(d) ajustar(d, setdiff(controles, d), anios, inicio)), controles))
}
rango <- function(x) sum(x >= x[["QF"]])                    # 1 = el mayor; empates en contra
rangos <- function(r) {
  att <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); ratio <- sapply(r, function(u) u$post / u$pre)
  list(att = att[["QF"]], pre = pre[["QF"]], r_abs = rango(abs(att)), r_fit = sum(pre <= pre[["QF"]]),
       r_ratio = rango(ratio), atts = att)
}
lectura <- function(rg) if (rg$r_fit >= 13) "no concluyente (ajuste en el tercio peor)" else
  if (rg$r_abs <= 2) "se distingue (1 o 2 de 18)" else "no se distingue"
pct <- function(b) sprintf("%+.1f%%", 100 * (exp(b) - 1))

# --- 1. Guarda: versión preregistrada ------------------------------------------------------
g14 <- placebos(2007:2019, 2014); rg14 <- rangos(g14)
cat(sprintf("Guarda (tratamiento 2014): ATT %.4f | RMSPE previo %.4f | brecha 2014 %.4f | |ATT| %d | ajuste %d | cociente %d\n",
            rg14$att, rg14$pre, g14$QF$gap[["2014"]], rg14$r_abs, rg14$r_fit, rg14$r_ratio))
stopifnot(round(rg14$att, 3) == 0.239, round(rg14$pre, 3) == 0.039, round(g14$QF$gap[["2014"]], 3) == 0.113,
          rg14$r_abs == 2, rg14$r_ratio == 1, rg14$r_fit == 3)

# --- 2. Principal: tratamiento desde 2015 ----------------------------------------------------
g15 <- placebos(2007:2019, 2015); rg15 <- rangos(g15)
qf15 <- g15$QF
stopifnot(abs(mean(qf15$gap[as.character(2015:2019)]) - qf15$att) < 1e-8)
se <- sqrt(as.numeric(vcov(qf15$est, method = "placebo"))); ic <- qf15$att + c(-1, 1) * 1.96 * se
cat("\n=== PRINCIPAL: tratamiento desde 2015, ATT 2015-2019 ===\n")
cat(sprintf("ATT %+.4f (%s) | RMSPE previo %.4f (ajuste %d de 18) | |ATT| %d de 18 (p = %.3f) | cociente %d de 18 | %s\n",
            rg15$att, pct(rg15$att), rg15$pre, rg15$r_fit, rg15$r_abs, rg15$r_abs / 18, rg15$r_ratio, lectura(rg15)))
cat(sprintf("Intervalo con varianza placebo: [%+.3f; %+.3f]\n", ic[1], ic[2]))

ventana <- function(r, aa) sapply(r, function(u) mean(u$gap[as.character(aa)]))
tray <- bind_rows(lapply(list(`2015` = 2015, `2016` = 2016, `2017` = 2017, `2018` = 2018, `2019` = 2019,
                              `2015-2017` = 2015:2017, `2018-2019` = 2018:2019, `2015-2019` = 2015:2019), function(aa) {
  v <- ventana(g15, aa); data.frame(efecto = v[["QF"]], pct = pct(v[["QF"]]), lugar = rango(abs(v)))
}), .id = "anios")
cat("\nTrayectoria de QF (brecha frente al contrafactual y lugar por |brecha| entre 18):\n")
print(tray |> mutate(efecto = round(efecto, 3)), row.names = FALSE)
cat("\nBrecha año a año de QF, 2007-2019:\n"); print(round(qf15$gap, 3))
cat("\nATT de las 18, por |ATT|:\n"); print(round(rg15$atts[order(-abs(rg15$atts))], 3))
v1819 <- ventana(g15, 2018:2019)
cat("\nBloque 2018-2019, las 18 por |brecha|:\n"); print(round(v1819[order(-abs(v1819))], 3))

# --- 3. Secundario preregistrado: 2016-2019 ------------------------------------------------
g16 <- placebos(c(2007:2014, 2016:2019), 2015); rg16 <- rangos(g16)
cat(sprintf("\n=== 2016-2019 (pre 2007-2014, sin 2015) ===\nATT %+.4f (%s) | ajuste %d | |ATT| %d de 18 | cociente %d | %s\n",
            rg16$att, pct(rg16$att), rg16$r_fit, rg16$r_abs, rg16$r_ratio, lectura(rg16)))

# --- 4. Leave-one-donor-out ----------------------------------------------------------------
loo <- sapply(controles, function(d) ajustar(qf, setdiff(controles, d), 2007:2019, 2015)$att)
cat(sprintf("\n=== Leave-one-donor-out ===\nATT entre %+.3f (sin %s) y %+.3f (sin %s)\n",
            min(loo), names(which.min(loo)), max(loo), names(which.max(loo))))

# --- 5. Placebos en el tiempo --------------------------------------------------------------
falsos <- sapply(2009:2014, function(f) ajustar(qf, controles, 2007:2014, f)$att); names(falsos) <- 2009:2014
pasa <- all(abs(falsos) < rg15$att)
cat("\n=== Placebos en el tiempo (datos 2007-2014) ===\n"); print(round(falsos, 3))
cat(sprintf("Lectura fijada: %s (los seis |ATT falso| %s menores que %.3f)\n",
            ifelse(pasa, "PASA", "NO PASA"), ifelse(pasa, "son", "no son todos"), rg15$att))

# --- 6. Secundario 1: brecha de 2014 frente a las demás -------------------------------------
g1314 <- placebos(2007:2014, 2014); b14 <- sapply(g1314, `[[`, "att")
r14 <- rango(abs(b14))
cat(sprintf("\n=== Secundario 1: brecha de 2014 (tratada en 2014, datos 2007-2014) ===\nQF %+.3f, lugar %d de 18 por |brecha|: %s\n",
            b14[["QF"]], r14, ifelse(r14 <= 2, "propia de QF, anterior a la ley", "dentro de la variación de un año del pool")))
print(round(b14[order(-abs(b14))], 3))

# --- 7. Ventana previa corta 2011-2014 -----------------------------------------------------
gc <- placebos(2011:2019, 2015); rgc <- rangos(gc)
cat(sprintf("\n=== Ventana previa 2011-2014 ===\nATT %+.4f (%s) | RMSPE previo %.4f (ajuste %d) | |ATT| %d de 18 | cociente %d\n",
            rgc$att, pct(rgc$att), rgc$pre, rgc$r_fit, rgc$r_abs, rgc$r_ratio))

# --- Pesos de la versión nueva --------------------------------------------------------------
cat("\nPesos de unidad >= 0,05:\n"); om <- sort(qf15$omega, decreasing = TRUE); print(round(om[om >= 0.05], 3))
cat("Pesos de tiempo >= 0,05:\n"); la <- qf15$lambda; print(round(la[la >= 0.05], 3))

# --- 8. Secundario 2: QF por institución, 2011-2015 -----------------------------------------
mat <- readRDS("data/processed/matricula_microdatos_2007_2024.rds")
inst <- mat |> filter(nomb_carrera == qf, anio %in% 2011:2015) |> count(anio, nomb_inst)
tot <- inst |> group_by(anio) |> summarise(micro = sum(n), .groups = "drop") |>
  left_join(panel |> filter(carrera == qf) |> select(anio, panel = n_matricula_nueva), by = "anio")
cat("\n=== Secundario 2: totales de QF, microdatos frente al panel ===\n"); print(as.data.frame(tot), row.names = FALSE)
usa_inst <- all(tot$micro == tot$panel)
if (!usa_inst) cat("Los totales difieren: la descomposición se informa pero no se usa (regla del criterio).\n")
tab_inst <- inst |> pivot_wider(names_from = anio, values_from = n, values_fill = 0) |>
  mutate(d1213 = `2013` - `2012`, d1314 = `2014` - `2013`) |> arrange(desc(d1314))
cat("\nMatrícula de primer año de QF por institución (y cambios 2012-2013 y 2013-2014):\n")
print(as.data.frame(tab_inst |> mutate(nomb_inst = substr(iconv(nomb_inst, to = "ASCII//TRANSLIT"), 1, 45))), row.names = FALSE)

# --- Figuras ----------------------------------------------------------------------------------
coma <- function(x) format(x, decimal.mark = ",", big.mark = ".")
dfa <- data.frame(anio = rep(as.integer(names(qf15$obs)), 2), m = exp(c(qf15$obs, qf15$cf)),
                  serie = rep(c("Química y Farmacia", "Contrafactual sintético"), each = 13))
p1 <- ggplot(dfa, aes(anio, m, color = serie, linetype = serie)) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey50") +
  geom_line(linewidth = 1) + geom_point(size = 1.6) +
  scale_color_manual(values = c("Química y Farmacia" = "#B22222", "Contrafactual sintético" = "grey45"), name = NULL) +
  scale_linetype_manual(values = c("Química y Farmacia" = "solid", "Contrafactual sintético" = "22"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = coma) +
  labs(x = NULL, y = "Matrícula de primer año") +
  theme_minimal(base_size = 12) + theme(legend.position = "top", legend.justification = "left", panel.grid.minor = element_blank())
ggsave("output/figuras/scm_sdid_matricula_2015.png", p1, width = 8, height = 5, dpi = 150)
dfb <- bind_rows(lapply(g15, function(u) data.frame(anio = as.integer(names(u$gap)), gap = as.numeric(u$gap))), .id = "unidad")
p2 <- ggplot() + geom_hline(yintercept = 0, color = "grey70") +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey50") +
  geom_line(data = filter(dfb, unidad != "QF"), aes(anio, gap, group = unidad), color = "grey75", linewidth = 0.4) +
  geom_line(data = filter(dfb, unidad == "QF"), aes(anio, gap), color = "#B22222", linewidth = 1.1) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = coma) +
  labs(x = NULL, y = "Brecha frente al contrafactual (log)") + theme_minimal(base_size = 12) + theme(panel.grid.minor = element_blank())
ggsave("output/figuras/scm_placebo_inspace_2015.png", p2, width = 8, height = 5, dpi = 150)
cat("\n[figuras] output/figuras/scm_sdid_matricula_2015.png, scm_placebo_inspace_2015.png\n")

saveRDS(list(guarda_2014 = rg14, gaps_2014 = lapply(g14, `[[`, "gap"),
             principal = rg15, qf = qf15[c("att", "gap", "obs", "cf", "pre", "post", "omega", "lambda")],
             ic = ic, trayectoria = tray, gaps = lapply(g15, `[[`, "gap"),
             v2016_2019 = rg16, loo = loo, placebos_tiempo = falsos, pasa_tiempo = pasa,
             brecha_2014 = b14, lugar_2014 = r14, ventana_corta = rgc,
             instituciones = tab_inst, totales = tot, usa_inst = usa_inst),
        "data/processed/matricula_desde_2015_nucleo.rds")
cat("[guardado] data/processed/matricula_desde_2015_nucleo.rds\n")
