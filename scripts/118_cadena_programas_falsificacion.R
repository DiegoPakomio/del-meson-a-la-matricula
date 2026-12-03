# ==============================================================================
# 118_cadena_programas_falsificacion.R
# Criterio fijado y subido antes de correr: docs/criterio_cadena_programas_falsificacion.md (commit fa6f6da).
#
# La cadena con calendario en el pool de 18 con la oferta medida en programas (1ch), repitiendo lo que en 1cd, 1cf y
# 1cg se hizo contando instituciones:
#  1. ley fingida en 2009 y 2010 (datos hasta 2014, sin ingreso);
#  2. Bioquímica y Química como controles negativos (tres eslabones, frente a los 17 placebos del pool);
#  3. fuerza y conteo;
#  4. programas y matrícula desde 2017 y 2016, y orden por tamaño absoluto;
#  5. la figura del calendario (QF y Bioquímica) con la fila de programas;
#  6. el perfil previo de QF, Terapia Ocupacional y Obstetricia (descriptivo).
# Reglas de 1cd: SDID por eslabón desde su fecha, QF fuera de los donantes de cada placebo, orden con signo y empates
# en contra de QF, ajuste fuera del tercio peor (13 o peor de 18), p de la cadena = el mayor p de sus eslabones.
# Guardas: programas de QF y prueba principal de 1ch; con instituciones, la ley fingida, los controles negativos y la
# fuerza de 1cf y 1cd; matrícula genérica de Bioquímica 378 (2013) y 494 (2018).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; ANIOS <- 2007:2019
to <- "TERAPIA OCUPACIONAL"; ob <- "OBSTETRICIA Y PUERICULTURA"
corto <- function(x) substr(x, 1, 26)
coma <- function(x) format(x, decimal.mark = ",")

# --- Series ---------------------------------------------------------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
serie <- function(esl, f = identity) s88 |> filter(eslabon == esl) |> transmute(carrera, anio, valor = f(valor))
Pp <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool
datos <- list(demanda = serie("demanda"), matricula = serie("matricula"), instituciones = serie("oferta", log),
              programas = Pp |> transmute(carrera, anio, valor = log(prog)))
stopifnot(all(sapply(datos, function(d) nrow(d) == 18 * 13 && all(is.finite(d$valor)) && setequal(unique(d$carrera), pool))))
ing <- readRDS("data/processed/test_conjunto_rangos_cadena.rds")$base
ingreso <- setNames(ing$ingreso, ing$carrera)[pool]
stopifnot(sum(!is.na(ingreso)) == 17, round(ingreso[[qf]], 3) == 0.174)

sdid <- function(dat, tratada, donantes, inicio) {
  df <- dat |> filter(carrera %in% c(tratada, donantes)) |> mutate(treat = as.integer(carrera == tratada & anio >= inicio))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "valor", "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0); w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE]); cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- setNames(Y[tr, ] - cf, aa)
  stopifnot(abs(mean(gap[aa >= inicio]) - as.numeric(e)) < 1e-8)
  list(att = as.numeric(e), gap = gap, pre = sqrt(mean(gap[aa < inicio]^2)))
}
placebos <- function(dat, inicio) c(setNames(list(sdid(dat, qf, controles, inicio)), qf),
                                    setNames(lapply(controles, function(d) sdid(dat, d, setdiff(controles, d), inicio)), controles))
lugar <- function(x, u = qf) sum(x >= x[[u]], na.rm = TRUE)
eslabon_sdid <- function(r, nombre) {
  ef <- sapply(r, `[[`, "att"); pre <- sapply(r, `[[`, "pre"); l <- lugar(ef); fit <- sum(pre <= pre[[qf]])
  list(nombre = nombre, ef = ef, pre = pre, lugar = l, n = length(ef), p = l / length(ef), fit = fit, pasa = l <= 2 && fit < 13, r = r)
}
eslabon_ingreso <- function() { ef <- ingreso[!is.na(ingreso)]; l <- lugar(ef)
  list(nombre = "ingreso", ef = ingreso, pre = NULL, lugar = l, n = length(ef), p = l / length(ef), fit = NA, pasa = l <= 2) }
dem <- eslabon_sdid(placebos(datos$demanda, 2015), "demanda")
correr <- function(oferta = "programas", f_baja = 2018)
  setNames(list(eslabon_ingreso(), dem, eslabon_sdid(placebos(datos[[oferta]], f_baja), oferta),
                eslabon_sdid(placebos(datos$matricula, f_baja), "matricula")), c("ingreso", "demanda", oferta, "matricula"))
cadena <- function(E, nombre) {
  p <- sapply(E, `[[`, "p"); pasa <- sapply(E, `[[`, "pasa")
  data.frame(version = nombre, lugares = paste(sapply(E, function(e) paste0(e$lugar, "/", e$n)), collapse = " | "),
             ajustes = paste(sapply(E, function(e) ifelse(is.na(e$fit), "-", e$fit)), collapse = " | "),
             p_cadena = round(max(p), 3), mas_debil = names(which.max(p)), se_cumple = all(pasa),
             fallan = paste(names(pasa)[!pasa], collapse = ", "))
}
fuerza_de <- function(E) {
  Z <- sapply(E, function(e) { ef <- e$ef; ef / sd(ef[names(ef) != qf], na.rm = TRUE) })
  S <- rowSums(Z); S <- S[!is.na(S)]; o <- sort(S, decreasing = TRUE); seg <- o[names(o) != qf][1]
  list(Z = Z, S = S, lugar = lugar(S), n = length(S), segunda = names(seg), s_qf = S[[qf]], s_seg = unname(seg), margen = S[[qf]] - unname(seg))
}

# --- Guardas ------------------------------------------------------------------------------------------
pq <- Pp |> filter(carrera == qf) |> arrange(anio)
stopifnot(pq$prog[pq$anio == 2007] == 9, all(pq$prog[pq$anio %in% 2013:2015] == 12), pq$prog[pq$anio == 2016] == 13,
          pq$prog[pq$anio == 2017] == 14, pq$prog[pq$anio == 2018] == 19, pq$prog[pq$anio == 2019] == 20)
E <- correr("programas"); principal <- cadena(E, "Principal con programas (desde 2018)")
stopifnot(all(sapply(E, `[[`, "lugar") == 1), round(principal$p_cadena, 3) == 0.059)
Ei <- correr("instituciones"); Fi <- fuerza_de(Ei)
stopifnot(round(Fi$s_qf, 2) == 11.12, round(Fi$margen, 2) == 4.17)
cat("Guardas: programas de QF y prueba principal de 1ch (1, 1, 1 y 1; p 0,059); fuerza con instituciones de 1cd (11,12; margen 4,17).\n")

# --- 1. Ley fingida -------------------------------------------------------------------------------------
fingida <- function(ley, oferta) {
  f <- c(demanda = ley + 1, oferta = ley + 4, matricula = ley + 4)
  bind_rows(lapply(names(f), function(esl) {
    dat <- datos[[if (esl == "oferta") oferta else esl]] |> filter(anio <= 2014)
    e <- eslabon_sdid(placebos(dat, f[[esl]]), esl); o <- sort(e$ef, decreasing = TRUE)
    data.frame(oferta = oferta, ley = ley, eslabon = esl, desde = f[[esl]], efecto_QF = round(e$ef[[qf]], 3), lugar = e$lugar,
               ajuste = e$fit, pasa_eslabon = e$pasa, primera = corto(names(o)[1]))
  }))
}
Fi1 <- bind_rows(fingida(2009, "instituciones"), fingida(2010, "instituciones"))
stopifnot(identical(as.integer(Fi1$lugar), c(5L, 3L, 4L, 4L, 15L, 1L)))
cat("Guarda: con instituciones, la ley fingida reproduce 1cf (2009: 5, 3, 4; 2010: 4, 15, 1).\n")
F1 <- bind_rows(fingida(2009, "programas"), fingida(2010, "programas"))
cat("\n=== 1. Ley fingida con programas (datos hasta 2014; regla principal en cada eslabón) ===\n"); print(F1, row.names = FALSE)
cum <- F1 |> group_by(ley) |> summarise(cadena_fingida = all(pasa_eslabon), lugares = paste(lugar, collapse = ", "), .groups = "drop")
print(as.data.frame(cum), row.names = FALSE)
pasa1 <- !any(cum$cadena_fingida)
cat(sprintf("Falsificación 1 con programas: %s\n", ifelse(pasa1, "PASA (la cadena no aparece con la ley fingida)", "NO PASA")))

# --- 2. Bioquímica y Química ----------------------------------------------------------------------------
neg_b <- readRDS("data/processed/plan_a_controles_diagnosticos.rds")$neg_b |> select(carrera, anio, valor)
mi <- readRDS("data/processed/mineduc_primer_anio_generica_inst_2007_2019.rds")
cache <- readRDS("data/processed/mineduc_primer_anio_programas_2007_2019.rds")
gen <- c(BIOQUIMICA = "Bioquímica", QUIMICA = "Química, Licenciado en Química")
negm <- bind_rows(lapply(names(gen), function(k) {
  m <- mi |> filter(generica == gen[[k]]) |> group_by(anio) |>
    summarise(instituciones = log(n_distinct(cod_inst)), matricula = log(sum(n)), n = sum(n), .groups = "drop")
  p <- cache |> filter(generica == gen[[k]]) |> group_by(anio, cod_inst, region) |> summarise(n = sum(n), .groups = "drop") |>
    filter(n >= 5) |> count(anio, name = "prog")
  m |> left_join(p, by = "anio") |> mutate(prog = coalesce(prog, 0L), carrera = k)
}))
stopifnot(negm$n[negm$carrera == "BIOQUIMICA" & negm$anio == 2013] == 378, negm$n[negm$carrera == "BIOQUIMICA" & negm$anio == 2018] == 494,
          all(count(negm, carrera)$n == 13), all(count(neg_b, carrera)$n == 13))
cat("\nProgramas activos (al menos cinco de primer año):\n")
print(as.data.frame(negm |> select(carrera, anio, prog) |> pivot_wider(names_from = carrera, values_from = prog) |>
                      left_join(pq |> select(anio, QF = prog), by = "anio")), row.names = FALSE)
log1p_prog <- any(negm$prog == 0)
cat("¿Algún control negativo con cero programas en algún año?", log1p_prog, "\n")

negativo <- function(P, fechas, oferta_pool, oferta_neg) {
  sd_pl <- sapply(P, function(e) sd(e$ef[names(e$ef) != qf]))
  fz_qf <- sum(sapply(names(P), function(k) P[[k]]$ef[[qf]] / sd_pl[[k]]))
  neg <- bind_rows(lapply(names(gen), function(k) bind_rows(lapply(names(fechas), function(esl) {
    s_k <- switch(esl, demanda = neg_b |> filter(carrera == k),
                  oferta = oferta_neg |> filter(carrera == k),
                  matricula = negm |> filter(carrera == k) |> transmute(carrera, anio, valor = matricula))
    s_pool <- switch(esl, demanda = datos$demanda, oferta = oferta_pool, matricula = datos$matricula)
    e <- sdid(bind_rows(s_pool |> filter(carrera %in% controles), s_k), k, controles, fechas[[esl]])
    pl_ef <- P[[esl]]$ef[names(P[[esl]]$ef) != qf]; pl_pre <- P[[esl]]$pre[names(P[[esl]]$pre) != qf]
    l <- 1 + sum(pl_ef >= e$att); fit <- 1 + sum(pl_pre <= e$pre)
    data.frame(carrera = k, eslabon = esl, efecto = round(e$att, 3), lugar = l, ajuste = fit, pasa_eslabon = l <= 2 && fit < 13,
               z = e$att / sd_pl[[esl]], brecha = paste(sprintf("%d %+.3f", 2013:2019, e$gap[as.character(2013:2019)]), collapse = " "))
  }))))
  res <- neg |> group_by(carrera) |> summarise(cadena = all(pasa_eslabon), fuerza = sum(z), .groups = "drop")
  list(neg = neg, res = res, fz_qf = fz_qf, pasa = !any(res$cadena) && all(res$fuerza < fz_qf))
}
fechas <- c(demanda = 2015, oferta = 2018, matricula = 2018)
Ni <- negativo(list(demanda = dem, oferta = Ei$instituciones, matricula = Ei$matricula), fechas, datos$instituciones,
               negm |> transmute(carrera, anio, valor = instituciones))
stopifnot(identical(as.integer(Ni$neg$lugar), c(12L, 2L, 1L, 6L, 18L, 10L)), round(Ni$fz_qf, 2) == 8.91,
          all(round(Ni$res$fuerza, 2) == c(3.96, -6.52)))
cat("Guarda: con instituciones, los controles negativos reproducen 1cf (Bioquímica 12, 2, 1; Química 6, 18, 10; fuerza 3,96 y -6,52; QF 8,91).\n")

if (log1p_prog) {
  dp1 <- Pp |> transmute(carrera, anio, valor = log1p(prog)); Pprog <- eslabon_sdid(placebos(dp1, 2018), "programas")
  on <- negm |> transmute(carrera, anio, valor = log1p(prog))
} else { dp1 <- datos$programas; Pprog <- E$programas; on <- negm |> transmute(carrera, anio, valor = log(prog)) }
Np <- negativo(list(demanda = dem, oferta = Pprog, matricula = E$matricula), fechas, dp1, on)
cat("\n=== 2. Bioquímica y Química con programas (lugar entre ella y los 17 placebos del pool) ===\n")
print(Np$neg |> select(-brecha, -z), row.names = FALSE)
cat("Brechas 2013-2019:\n"); for (i in seq_len(nrow(Np$neg))) cat(sprintf("  %-10s %-9s %s\n", Np$neg$carrera[i], Np$neg$eslabon[i], Np$neg$brecha[i]))
cat(sprintf("Fuerza en los tres eslabones: QF %.2f | %s\n", Np$fz_qf, paste(sprintf("%s %.2f", Np$res$carrera, Np$res$fuerza), collapse = " | ")))
cat(sprintf("Falsificación 2 con programas: %s\n", ifelse(Np$pasa, "PASA (ninguna cumple la cadena y las dos quedan bajo QF)", "NO PASA")))

# --- 3. Fuerza y conteo con programas ---------------------------------------------------------------------
Fz <- fuerza_de(E)
cat(sprintf("\n=== 3. Fuerza con programas ===\nQF %.2f, lugar %d de %d; segunda %s (%.2f); margen %.2f\n",
            Fz$s_qf, Fz$lugar, Fz$n, Fz$segunda, Fz$s_seg, Fz$margen))
print(round(sort(Fz$S, decreasing = TRUE)[1:6], 2))
cuenta <- sapply(names(Fz$S), function(cc) sum(sapply(E, function(e) { ef <- e$ef[!is.na(e$ef)]; lugar(ef, cc) <= 2 })))
cat(sprintf("Conteo: QF primera o segunda en %d de 4 eslabones; carreras con %d o más: %d de %d\n",
            cuenta[[qf]], cuenta[[qf]], sum(cuenta >= cuenta[[qf]]), length(cuenta)))
print(sort(cuenta[cuenta > 0], decreasing = TRUE))

# --- 4. Sensibilidades con programas ------------------------------------------------------------------------
E17 <- correr("programas", 2017); E16 <- correr("programas", 2016)
dos <- lapply(E, function(e) { ef <- abs(e$ef); l <- lugar(ef); e$lugar <- l; e$p <- l / e$n; e$pasa <- l <= 2 && (is.na(e$fit) || e$fit < 13); e })
sens <- bind_rows(principal, cadena(E17, "Programas y matrícula desde 2017"), cadena(E16, "Programas y matrícula desde 2016"),
                  cadena(dos, "Dos lados (tamaño absoluto)"))
cat("\n=== 4. Sensibilidades con programas (lugares: ingreso | demanda | programas | matrícula) ===\n"); print(sens, row.names = FALSE)
for (nm in c("E17", "E16")) { Ex <- get(nm)
  cat(sprintf("  %s: programas %+.3f, matrícula %+.3f\n", nm, Ex$programas$ef[[qf]], Ex$matricula$ef[[qf]])) }

# --- 5. Figura del calendario con programas -------------------------------------------------------------------
raz <- readRDS("data/processed/ingreso_1er_anio_previo_2012_2014.rds")$principal$razones
ingf0 <- raz |> filter(momento %in% c("justo antes", "después")) |> group_by(carrera) |>
  mutate(cambio = log(r) - log(r[momento == "justo antes"])) |> ungroup() |> filter(momento == "después") |>
  group_by(edicion) |> mutate(lugar = rank(-cambio, ties.method = "max")) |> ungroup()
sdid_gap <- function(dat, tratada, inicio) sdid(dat, tratada, controles, inicio)$gap
bq <- list(demanda = sdid_gap(bind_rows(datos$demanda |> filter(carrera %in% controles), neg_b |> filter(carrera == "BIOQUIMICA")), "BIOQUIMICA", 2015),
           programas = sdid_gap(bind_rows(dp1 |> filter(carrera %in% controles), on |> filter(carrera == "BIOQUIMICA")), "BIOQUIMICA", 2018),
           matricula = sdid_gap(bind_rows(datos$matricula |> filter(carrera %in% controles),
                                          negm |> filter(carrera == "BIOQUIMICA") |> transmute(carrera, anio, valor = matricula)), "BIOQUIMICA", 2018))
ING <- "Ingreso al primer año (log de la razón)"
nombres <- c(demanda = "% en primera preferencia (pp)", programas = "Programas (log)", matricula = "Matrícula (log)")
niveles <- c(ING, unname(nombres)); unidades <- c("Química y Farmacia", "Bioquímica (control negativo)")
Efig <- list(demanda = dem, programas = if (log1p_prog) Pprog else E$programas, matricula = E$matricula)
panel_unidad <- function(foco_gap, foco_nombre, unidad) bind_rows(lapply(names(nombres), function(k) {
  g <- Efig[[k]]$r; pl <- bind_rows(lapply(controles, function(cc) data.frame(carrera = cc, anio = ANIOS, gap = as.numeric(g[[cc]]$gap))))
  fo <- data.frame(carrera = foco_nombre, anio = ANIOS, gap = as.numeric(foco_gap[[k]][as.character(ANIOS)]))
  bind_rows(fo, pl) |> group_by(anio) |> mutate(lugar = sapply(gap, function(v) sum(gap >= v))) |> ungroup() |>
    mutate(eslabon = nombres[[k]], unidad = unidad, foco = carrera == foco_nombre)
}))
qf_gap <- lapply(Efig, function(e) e$r[[qf]]$gap)
ingf <- ingf0 |> transmute(carrera = ifelse(carrera == "Química y Farmacia", qf, carrera), anio = mid1, gap = cambio, lugar,
                           eslabon = ING, unidad = unidades[1], foco = carrera == qf)
dfc <- bind_rows(panel_unidad(qf_gap, qf, unidades[1]), panel_unidad(bq, "BIOQUIMICA", unidades[2]), ingf) |>
  mutate(eslabon = factor(eslabon, niveles), unidad = factor(unidad, unidades))
inicio <- expand.grid(eslabon = niveles, unidad = unidades, stringsAsFactors = FALSE) |>
  mutate(x = c(2013.5, 2014.5, 2017.5, 2017.5)[match(eslabon, niveles)]) |> filter(!(eslabon == ING & unidad == unidades[2])) |>
  mutate(eslabon = factor(eslabon, niveles), unidad = factor(unidad, unidades))
lab <- dfc |> filter(foco, (anio >= 2015 & eslabon == nombres[["demanda"]]) | (anio >= 2018 & eslabon %in% nombres[2:3]) | eslabon == ING)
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
    "Programa: carrera por institución y región de la sede, con al menos cinco estudiantes de primer año.",
    "Hitos: ley 14-02-2014; primera admisión posterior 2015; La Frontera abre en 2016; oferta preliminar con la Autónoma 01-06-2017;",
    "Decreto N°17 dictado 28-08-2017 y publicado 29-12-2017; ingreso publicado 22-11-2017; programas nuevos 2018; Católica del Maule 2019.", sep = "\n")) +
  theme_minimal(base_size = 11) + theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
                                        plot.caption = element_text(hjust = 0, size = 8))
ggsave("output/figuras/cadena_calendario_qf_programas.png", pc, width = 11, height = 10, dpi = 200)

# --- 6. Perfil previo de QF, Terapia Ocupacional y Obstetricia (descriptivo) ----------------------------------------
pm <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |> filter(carrera %in% pool, anio %in% 2007:2017) |>
  mutate(carrera = unname(carrera), n = n_matricula_nueva)
stopifnot(nrow(pm) == 18 * 11)
tam <- pm |> group_by(anio) |> mutate(lugar_tamano = rank(-n, ties.method = "max")) |> ungroup()
qf_tam <- tam |> filter(carrera == qf) |> arrange(anio)
desde_chica <- { r <- rev(qf_tam$lugar_tamano == 18); k <- if (all(r)) length(r) else which(!r)[1] - 1; if (k == 0) NA else qf_tam$anio[nrow(qf_tam) - k + 1] }
pend <- pm |> group_by(carrera) |> summarise(pend_log_mat = coef(lm(log(n) ~ anio))[[2]], .groups = "drop")
lvl <- pm |> filter(anio %in% c(2007, 2011, 2014, 2017)) |> select(carrera, anio, n) |>
  pivot_wider(names_from = anio, values_from = n, names_prefix = "mat_")
prg <- Pp |> filter(anio %in% c(2007, 2014, 2017)) |> select(carrera, anio, prog) |>
  pivot_wider(names_from = anio, values_from = prog, names_prefix = "prog_") |> mutate(cambio_log_prog = log(prog_2014) - log(prog_2007))
pa <- datos$demanda |> filter(anio %in% 2007:2014) |> group_by(carrera) |>
  summarise(planA_2007 = valor[anio == 2007], planA_2014 = valor[anio == 2014], cambio_planA = planA_2014 - planA_2007,
            pend_planA = coef(lm(valor ~ anio))[[2]], .groups = "drop")
perfil <- lvl |> left_join(pend, by = "carrera") |> left_join(prg, by = "carrera") |> left_join(pa, by = "carrera") |>
  mutate(lugar_pend_mat = rank(-pend_log_mat, ties.method = "max"), lugar_cambio_prog = rank(-cambio_log_prog, ties.method = "max"),
         lugar_cambio_planA = rank(-cambio_planA, ties.method = "max"), lugar_pend_planA = rank(-pend_planA, ties.method = "max"))
cat("\n=== 6. Perfil previo (2007-2017; plan A 2007-2014) ===\n")
cat("Lugar de QF por tamaño de la matrícula (1 = la mayor de 18):", paste(qf_tam$anio, qf_tam$lugar_tamano, collapse = " | "), "\n")
cat("QF es la más chica del pool en todos los años desde:", desde_chica, "\n")
print(as.data.frame(perfil |> filter(carrera %in% c(qf, to, ob)) |> mutate(across(where(is.double), ~ round(.x, 3))) |>
                      mutate(carrera = corto(carrera))), row.names = FALSE)
cat("\nPendiente de la log-matrícula 2007-2017, las 18:\n")
print(as.data.frame(perfil |> arrange(lugar_pend_mat) |> transmute(carrera = corto(carrera), pend = round(pend_log_mat, 3), lugar = lugar_pend_mat,
                                                                cambio_planA = round(cambio_planA, 1), lugar_planA = lugar_cambio_planA,
                                                                prog_2007, prog_2014, lugar_prog = lugar_cambio_prog)), row.names = FALSE)
conocido <- data.frame(dato = c("TO mat 2007", "TO mat 2014", "Obst mat 2007", "Obst mat 2014", "QF mat 2007", "QF mat 2014",
                                "TO pendiente", "Obst pendiente", "QF pendiente", "QF lugar pendiente", "TO prog 2007", "TO prog 2014",
                                "Obst prog 2007", "Obst prog 2014", "QF prog 2007", "QF prog 2014", "QF la más chica desde"),
                       chat = c(567, 2163, 577, 1320, 687, 868, 0.161, 0.122, 0.035, 9, 10, 35, 9, 17, 9, 12, 2011))
g <- function(cc, v) perfil[[v]][perfil$carrera == cc]
conocido$script <- c(g(to, "mat_2007"), g(to, "mat_2014"), g(ob, "mat_2007"), g(ob, "mat_2014"), g(qf, "mat_2007"), g(qf, "mat_2014"),
                     round(g(to, "pend_log_mat"), 3), round(g(ob, "pend_log_mat"), 3), round(g(qf, "pend_log_mat"), 3), g(qf, "lugar_pend_mat"),
                     g(to, "prog_2007"), g(to, "prog_2014"), g(ob, "prog_2007"), g(ob, "prog_2014"), g(qf, "prog_2007"), g(qf, "prog_2014"), desde_chica)
conocido$coincide <- abs(conocido$chat - conocido$script) < 1e-9
cat("\nCifras miradas en el chat frente al script (manda el script):\n"); print(conocido, row.names = FALSE)

saveRDS(list(E = lapply(E, function(e) e[c("ef", "pre", "lugar", "n", "p", "fit", "pasa")]), principal = principal,
             fingida = F1, fingida_cadena = cum, pasa_fingida = pasa1, fingida_instituciones = Fi1,
             negativo = Np$neg, negativo_resumen = Np$res, fuerza_qf3 = Np$fz_qf, pasa_negativo = Np$pasa, log1p_programas = log1p_prog,
             series_negativo = negm, fuerza = Fz, cuenta = cuenta, sensibilidades = sens, bioquimica_gaps = bq,
             perfil = perfil, tamano_qf = qf_tam, qf_mas_chica_desde = desde_chica, conocido = conocido),
        "data/processed/cadena_programas_falsificacion.rds")
cat("\n[figura] output/figuras/cadena_calendario_qf_programas.png\n[guardado] data/processed/cadena_programas_falsificacion.rds\n")
