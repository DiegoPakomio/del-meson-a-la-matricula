# ==============================================================================
# 112_cadena_calendario_honestdid_figura.R
# La cadena con calendario: HonestDiD de la matrícula con su fecha (falsificación 3), los dos episodios de
# expansión de QF (falsificación 5, descriptivo) y la figura del calendario (QF y Bioquímica).
#
# Criterio fijado y subido antes de correr: docs/criterio_cadena_con_calendario.md (commits fa6a2e5 y
# b6dd9b4).
#  3. Event-study de las 18 carreras con efectos fijos de carrera y año, base 2017 (previos 2007-2016,
#     posteriores 2018-2019), como el script 106. HonestDiD sobre el promedio de 2018-2019, con magnitudes
#     relativas y con suavidad. RESISTE si el intervalo excluye el cero con magnitudes relativas hasta 1 y con
#     suavidad hasta la mayor segunda diferencia de los coeficientes previos (2007-2017, con 2017 = 0). Se
#     informan la varianza iid y la agrupada por carrera, cada una con su lectura.
#     Figura: el event-study con la extrapolación lineal de 2012-2014.
#  5. QF en 2010-2019: "plan A", corte, primeras preferencias por cupo, instituciones y matrícula.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(plm); library(ggplot2); library(HonestDiD)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; ANIOS <- 2007:2019
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera %in% pool, anio %in% ANIOS) |> mutate(carrera = unname(carrera), logm = log(n_matricula_nueva))
stopifnot(nrow(panel) == 18 * 13)
coma <- function(x) format(x, decimal.mark = ",")

# --- 3. Event-study con base 2017 y HonestDiD ------------------------------------------------------
es <- function(tratada, base) {
  d <- panel |> mutate(tr = as.integer(carrera == tratada)); yrs <- setdiff(ANIOS, base); vn <- paste0("d", yrs)
  for (a in yrs) d[[paste0("d", a)]] <- d$tr * as.integer(d$anio == a)
  m <- plm(as.formula(paste("logm ~", paste(vn, collapse = " + "), "+ factor(anio)")),
           data = pdata.frame(d, index = c("carrera", "anio")), model = "within", effect = "individual")
  list(m = m, b = setNames(as.numeric(coef(m)[vn]), yrs), vn = vn)
}
g14 <- es(qf, 2014)
cat(sprintf("Guarda (base 2014, script 106): 2018 = %.3f, 2019 = %.3f\n", g14$b[["2018"]], g14$b[["2019"]]))
stopifnot(round(g14$b[["2018"]], 3) == 0.339, round(g14$b[["2019"]], 3) == 0.503)
e17 <- es(qf, 2017)
pl <- lapply(setNames(controles, controles), function(cc) es(cc, 2017)$b)
coefs <- data.frame(anio = ANIOS, qf = c(e17$b, `2017` = 0)[as.character(ANIOS)])
coefs$lugar <- sapply(ANIOS, function(a) if (a == 2017) NA else { v <- c(e17$b[[as.character(a)]], sapply(pl, function(x) x[[as.character(a)]])); sum(v >= v[1]) })
cat("\n=== Event-study, base 2017: coeficiente de QF y su lugar con signo entre 18 ===\n")
print(coefs |> mutate(qf = round(qf, 3)), row.names = FALSE)
blq <- c(QF = mean(e17$b[c("2018", "2019")]), sapply(pl, function(x) mean(x[c("2018", "2019")])))
cat(sprintf("Promedio 2018-2019: QF %+.3f, lugar %d de 18 con signo\n", blq[["QF"]], sum(blq >= blq[["QF"]])))

ord <- paste0("d", c(2007:2016, 2018:2019)); bh <- as.numeric(coef(e17$m)[ord])
sig <- list(iid = as.matrix(vcov(e17$m)[ord, ord]),
            agrupada = as.matrix(plm::vcovHC(e17$m, method = "arellano", type = "HC1", cluster = "group")[ord, ord]))
pre_path <- c(bh[1:10], 0)                                  # 2007-2016 y la base 2017
M_star <- max(abs(diff(pre_path, differences = 2)))
cat(sprintf("Mayor segunda diferencia de los coeficientes previos (2007-2017): %.4f\n", M_star))
Mbar_grid <- c(0, 0.5, 1, 1.5, 2, 3, 4, 5, 6); M_grid <- sort(unique(c(0, 0.01, 0.02, 0.03, 0.05, 0.075, 0.1, 0.15, 0.2, round(M_star, 4))))
l_vec <- c(0.5, 0.5)
hd <- bind_rows(lapply(names(sig), function(s) {
  rm <- createSensitivityResults_relativeMagnitudes(betahat = bh, sigma = sig[[s]], numPrePeriods = 10, numPostPeriods = 2,
                                                    l_vec = l_vec, Mbarvec = Mbar_grid)
  sd <- createSensitivityResults(betahat = bh, sigma = sig[[s]], numPrePeriods = 10, numPostPeriods = 2, l_vec = l_vec, Mvec = M_grid)
  org <- constructOriginalCS(betahat = bh, sigma = sig[[s]], numPrePeriods = 10, numPostPeriods = 2, l_vec = l_vec)
  rm1 <- rm |> filter(Mbar <= 1); sdm <- sd |> filter(M <= M_star + 1e-9)
  ok_rm <- all(rm1$lb > 0 | rm1$ub < 0); ok_sd <- all(sdm$lb > 0 | sdm$ub < 0)
  qb <- function(tab, col) { inc <- tab$lb <= 0 & tab$ub >= 0; if (!any(inc)) paste0("> ", max(tab[[col]])) else paste0("~", min(tab[[col]][inc])) }
  cat(sprintf("\n-- varianza %s --\nIC original [%.3f; %.3f]\n", s, org$lb, org$ub))
  cat("Magnitudes relativas:\n"); print(as.data.frame(rm |> transmute(Mbar, lb = round(lb, 3), ub = round(ub, 3))), row.names = FALSE)
  cat("Suavidad:\n"); print(as.data.frame(sd |> transmute(M, lb = round(lb, 3), ub = round(ub, 3))), row.names = FALSE)
  data.frame(varianza = s, ic_original = sprintf("[%.3f; %.3f]", org$lb, org$ub), quiebre_Mbar = qb(rm, "Mbar"),
             quiebre_M = qb(sd, "M"), resiste_RM_hasta_1 = ok_rm, resiste_SD_hasta_Mstar = ok_sd,
             lectura = ifelse(ok_rm && ok_sd, "RESISTE", "NO RESISTE"))
}))
cat("\n=== HonestDiD, promedio 2018-2019, base 2017 ===\n"); print(hd, row.names = FALSE)

# Figura: event-study con la extrapolación lineal de 2012-2014
plac <- bind_rows(lapply(names(pl), function(cc) data.frame(carrera = cc, anio = ANIOS, b = c(pl[[cc]], `2017` = 0)[as.character(ANIOS)])))
tr <- coef(lm(qf ~ anio, data = coefs |> filter(anio %in% 2012:2014)))
ext <- data.frame(anio = 2012:2019, y = tr[1] + tr[2] * (2012:2019))
p <- ggplot() + geom_hline(yintercept = 0, color = "grey50", linewidth = 0.4) +
  annotate("rect", xmin = 2014.5, xmax = 2017.5, ymin = -Inf, ymax = Inf, fill = "grey94") +
  geom_vline(xintercept = 2017.5, linetype = "dashed", color = "grey30", linewidth = 0.4) +
  geom_line(data = plac, aes(anio, b, group = carrera), color = "grey65", linewidth = 0.3) +
  geom_line(data = ext, aes(anio, y), color = "#B22222", linetype = "22", linewidth = 0.6) +
  geom_line(data = coefs, aes(anio, qf), color = "#B22222", linewidth = 1) + geom_point(data = coefs, aes(anio, qf), color = "#B22222", size = 2) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = coma) +
  labs(x = NULL, y = "Diferencia en log de la matrícula (base 2017)") +
  theme_minimal(base_size = 12) + theme(panel.grid.minor = element_blank())
ggsave("output/figuras/cadena_calendario_event_study_2017.png", p, width = 9, height = 5.4, dpi = 300)

# --- 5. Los dos episodios de expansión de QF (descriptivo) ------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series |> filter(carrera == qf)
dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
norm <- function(x) gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", toupper(iconv(x, to = "ASCII//TRANSLIT")))))
dq <- dp |> filter(grepl("QUIMICA Y FARMACIA", norm(carrera)))
balq <- dq |> distinct(universidad, anio) |> group_by(universidad) |> filter(n_distinct(anio) == 13) |> ungroup() |> distinct(universidad)
ppc <- dq |> group_by(anio) |> summarise(pp_por_cupo_todas = sum(post_primera) / sum(cupos), cupos_todas = sum(cupos), .groups = "drop") |>
  left_join(dq |> semi_join(balq, by = "universidad") |> group_by(anio) |>
              summarise(pp_por_cupo_13 = sum(post_primera) / sum(cupos), .groups = "drop"), by = "anio")
epi <- s88 |> select(eslabon, anio, valor) |> pivot_wider(names_from = eslabon, values_from = valor) |>
  transmute(anio, plan_a = round(demanda, 1), corte = round(corte, 1), instituciones = oferta, matricula = round(exp(matricula))) |>
  left_join(ppc |> mutate(across(starts_with("pp"), ~ round(.x, 2))), by = "anio") |> filter(anio >= 2010)
cat("\n=== 5. QF en 2010-2019: los dos episodios de expansión ===\n"); print(as.data.frame(epi), row.names = FALSE)

# --- Figura del calendario: QF y Bioquímica ---------------------------------------------------------
p109 <- readRDS("data/processed/cadena_calendario_pool.rds"); E <- p109$E
fal <- readRDS("data/processed/cadena_calendario_falsificacion.rds")
raz <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")$principal$razones
ing <- raz |> filter(momento %in% c("justo antes", "después")) |> group_by(carrera) |>
  mutate(cambio = log(r) - log(r[momento == "justo antes"])) |> ungroup() |> filter(momento == "después") |>
  group_by(edicion) |> mutate(lugar = rank(-cambio, ties.method = "max")) |> ungroup()
cat("\nIngreso de QF por edición (cambio del log de la razón frente a 2015-2016 y lugar entre 17):\n")
print(as.data.frame(ing |> filter(carrera == "Química y Farmacia") |> transmute(edicion, titulados = c("2014-2016", "2016-2018", "2017-2019"), cambio = round(cambio, 3), lugar)), row.names = FALSE)
# Bioquímica (control negativo, 1cd-falsificación 2): sus brechas con el mismo SDID frente a las 17 del pool.
sdid_gap <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- synthdid::panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid::synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  setNames(Y[tr, ] - cf, colnames(Y))
}
s_pool <- readRDS("data/processed/orden_de_la_cadena.rds")$series |> mutate(valor = ifelse(eslabon == "oferta", log(valor), valor))
neg_b <- readRDS("data/processed/plan_a_controles_diagnosticos.rds")$neg_b |> filter(carrera == "BIOQUIMICA") |> select(carrera, anio, valor)
negm <- fal$series_negativo |> filter(carrera == "BIOQUIMICA")
bq <- list(demanda = sdid_gap(bind_rows(s_pool |> filter(eslabon == "demanda", carrera %in% controles) |> select(carrera, anio, valor), neg_b),
                              "BIOQUIMICA", controles, 2015),
           aperturas = sdid_gap(bind_rows(s_pool |> filter(eslabon == "oferta", carrera %in% controles) |> select(carrera, anio, valor),
                                          negm |> transmute(carrera, anio, valor = oferta)), "BIOQUIMICA", controles, 2018),
           matricula = sdid_gap(bind_rows(s_pool |> filter(eslabon == "matricula", carrera %in% controles) |> select(carrera, anio, valor),
                                          negm |> transmute(carrera, anio, valor = matricula)), "BIOQUIMICA", controles, 2018))
chk <- fal$negativo |> filter(carrera == "BIOQUIMICA")
stopifnot(abs(mean(bq$demanda[as.character(2015:2019)]) - chk$efecto[chk$eslabon == "demanda"]) < 1e-3,
          abs(mean(bq$matricula[c("2018", "2019")]) - chk$efecto[chk$eslabon == "matricula"]) < 1e-3)

ING <- "Ingreso al primer año (log de la razón)"
nombres <- c(demanda = "Plan A (pp)", aperturas = "Instituciones (log)", matricula = "Matrícula (log)")
niveles <- c(ING, unname(nombres)); unidades <- c("Química y Farmacia", "Bioquímica (control negativo)")
panel_unidad <- function(foco_gap, foco_nombre, unidad) bind_rows(lapply(names(nombres), function(k) {
  g <- E[[k]]$r; pl <- bind_rows(lapply(controles, function(cc) data.frame(carrera = cc, anio = ANIOS, gap = as.numeric(g[[cc]]$gap))))
  fo <- data.frame(carrera = foco_nombre, anio = ANIOS, gap = as.numeric(foco_gap[[k]][as.character(ANIOS)]))
  bind_rows(fo, pl) |> group_by(anio) |> mutate(lugar = sapply(gap, function(v) sum(gap >= v))) |> ungroup() |>
    mutate(eslabon = nombres[[k]], unidad = unidad, foco = carrera == foco_nombre)
}))
qf_gap <- lapply(E[names(nombres)], function(e) e$r[[qf]]$gap)
ingf <- ing |> transmute(carrera = ifelse(carrera == "Química y Farmacia", qf, carrera), anio = mid1, gap = cambio, lugar,
                         eslabon = ING, unidad = unidades[1], foco = carrera == qf)
dfc <- bind_rows(panel_unidad(qf_gap, qf, unidades[1]), panel_unidad(bq, "BIOQUIMICA", unidades[2]), ingf) |>
  mutate(eslabon = factor(eslabon, niveles), unidad = factor(unidad, unidades))
inicio <- expand.grid(eslabon = niveles, unidad = unidades, stringsAsFactors = FALSE) |>
  mutate(x = c(2013.5, 2014.5, 2017.5, 2017.5)[match(eslabon, niveles)]) |> filter(!(eslabon == ING & unidad == unidades[2])) |>
  mutate(eslabon = factor(eslabon, niveles), unidad = factor(unidad, unidades))
lab <- dfc |> filter(foco, (anio >= 2015 & eslabon == "Plan A (pp)") | (anio >= 2018 & eslabon %in% nombres[2:3]) | eslabon == ING)
pc <- ggplot(dfc, aes(anio, gap)) + geom_hline(yintercept = 0, color = "grey60", linewidth = 0.3) +
  geom_vline(data = inicio, aes(xintercept = x), linetype = "dashed", color = "grey30") +
  geom_line(data = filter(dfc, !foco, eslabon != ING), aes(group = carrera), color = "grey75", linewidth = 0.3) +
  geom_point(data = filter(dfc, !foco, eslabon == ING), color = "grey65", size = 1.2) +
  geom_line(data = filter(dfc, foco), aes(color = unidad), linewidth = 1) + geom_point(data = filter(dfc, foco), aes(color = unidad), size = 1.6) +
  geom_text(data = lab, aes(label = lugar, color = unidad), vjust = -0.9, size = 3) +
  scale_color_manual(values = c("Química y Farmacia" = "#B22222", "Bioquímica (control negativo)" = "grey15"), guide = "none") +
  facet_grid(eslabon ~ unidad, scales = "free_y", labeller = label_wrap_gen(24)) +
  scale_x_continuous(breaks = seq(2007, 2019, 2), limits = c(2007, 2019.4)) +
  scale_y_continuous(labels = coma, expand = expansion(mult = c(0.08, 0.25))) +
  labs(x = NULL, y = "Brecha frente al contrafactual", caption = paste(
    "Línea punteada: inicio de cada eslabón. Números: lugar entre 18 (QF o Bioquímica y los 17 placebos del pool); en el ingreso, entre 17.",
    "Hitos: ley 14-02-2014; primera admisión posterior 2015; La Frontera abre en 2016; oferta preliminar con la Autónoma 01-06-2017;",
    "Decreto N°17 dictado 28-08-2017 y publicado 29-12-2017; ingreso publicado 22-11-2017; programas nuevos 2018; Católica del Maule 2019.", sep = "\n")) +
  theme_minimal(base_size = 11) + theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
                                        plot.caption = element_text(hjust = 0, size = 8))
ggsave("output/figuras/cadena_calendario_qf.png", pc, width = 11, height = 10, dpi = 200)

saveRDS(list(event_study = coefs, placebos = pl, bloque = blq, M_star = M_star, honestdid = hd, episodios = epi,
             ingreso_ediciones = ing, bioquimica_gaps = bq), "data/processed/cadena_calendario_honestdid.rds")
cat("\n[figuras] output/figuras/cadena_calendario_event_study_2017.png, cadena_calendario_qf.png\n[guardado] data/processed/cadena_calendario_honestdid.rds\n")
