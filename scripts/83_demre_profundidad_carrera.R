# ==============================================================================
# 83_demre_profundidad_carrera.R
# ¿Los postulantes quieren la carrera o la universidad? Fracción de quienes ponen
# la carrera en primera preferencia que vuelven a ponerla en otra universidad.
#
# Origen: reunión con Paola Bordón (2026-10-05, docs/decisiones.md §14, punto 1).
# Criterio fijado antes de correr: docs/criterio_demre_profundidad_carrera.md.
#
# - Población: postulantes cuya 1a preferencia es un programa de la carrera en una
#   universidad del conjunto balanceado (con la carrera en el DEMRE los 13 años,
#   2007-2019; como en el script 37).
# - Principal: fracción que lista >= 2 programas distintos de la carrera en ese
#   conjunto, dentro de las primeras 8 posiciones. Secundario: número promedio.
# - SDID en puntos porcentuales, pool de 18, tratamiento QF desde 2014; placebo
#   in-space (QF fuera del pool). Event-study con banda de placebos.
# - Descriptivo: QF por tercio del puntaje de la 1a preferencia, 2013 y 2019.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(synthdid); library(ggplot2)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
anios <- 2007:2019
N_POS <- 8

# --- Programas del conjunto balanceado (reglas de nombre del script 26) --------
panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
norm <- function(x){x <- toupper(iconv(x, to = "ASCII//TRANSLIT"))
                    gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x)))}
panel$cn <- norm(panel$carrera)
reglas <- list(
  c("MEDICINA VETERINARIA","MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA","QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL","INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL","INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION","INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA","TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL","TERAPIA OCUPACIONAL"), c("NUTRICION","NUTRICION Y DIETETICA"),
  c("OBSTETRICIA","OBSTETRICIA Y PUERICULTURA"), c("CONTADOR","CONTADOR AUDITOR"),
  c("MEDICINA","MEDICINA"), c("ODONTOLOGIA","ODONTOLOGIA"), c("DERECHO","DERECHO"),
  c("FONOAUDIOLOGIA","FONOAUDIOLOGIA"), c("ARQUITECTURA","ARQUITECTURA"),
  c("ENFERMERIA","ENFERMERIA"), c("KINESIOLOGIA","KINESIOLOGIA"), c("PSICOLOGIA","PSICOLOGIA"))
panel$grupo <- vapply(panel$cn, function(cn){
  for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_}, character(1))

bal <- panel %>% filter(grupo %in% carreras_principal) %>%
  distinct(grupo, universidad, anio) %>%
  group_by(grupo, universidad) %>% filter(n_distinct(anio) == 13) %>%
  ungroup() %>% distinct(grupo, universidad)
prog_bal <- panel %>% semi_join(bal, by = c("grupo", "universidad")) %>%
  select(anio, cod, grupo, post_primera)

cat("=== universidades por carrera en el conjunto balanceado ===\n")
print(as.data.frame(count(bal, grupo, name = "n_univ")), row.names = FALSE)

# --- Archivo D: primeras 8 posiciones y puntaje de la 1a preferencia ----------
leer_listas <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*\\.csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE)
  cod <- cod[num(cod) <= N_POS]
  ptj1 <- grep("^PTJE_PREF_?0?1$", hdr, value = TRUE)
  stopifnot(length(cod) == N_POS, length(ptj1) == 1)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% c(cod, ptj1), NA, "NULL"), check.names = FALSE)
  d$id <- seq_len(nrow(d))
  long <- d %>% select(id, all_of(cod)) %>%
    pivot_longer(-id, names_to = "col", values_to = "cod") %>%
    mutate(pos = num(col), anio = y) %>% select(-col) %>%
    filter(!is.na(cod), cod != 0)
  # Hasta 2017 el puntaje viene en centésimas (59719); desde 2018, con coma decimal
  # (588,55). Un 0 es puntaje no informado.
  p1 <- as.numeric(d[[ptj1]]); p1[p1 > 1000 & !is.na(p1)] <- p1[p1 > 1000 & !is.na(p1)] / 100
  p1[p1 == 0] <- NA
  list(long = long, ptje = data.frame(anio = y, id = d$id, ptje1 = p1))
}

res <- lapply(anios, function(y) {
  x <- leer_listas(y)
  l <- x$long %>% inner_join(prog_bal %>% select(anio, cod, grupo), by = c("anio", "cod"))
  primera <- l %>% filter(pos == 1) %>% select(anio, id, grupo1 = grupo)
  ind <- l %>% inner_join(primera, by = c("anio", "id")) %>%
    filter(grupo == grupo1) %>%
    group_by(anio, id, grupo = grupo1) %>% summarise(n_prog = n_distinct(cod), .groups = "drop") %>%
    left_join(x$ptje, by = c("anio", "id"))
  cat(sprintf("%d: %d postulantes con 1a preferencia en el conjunto balanceado\n", y, nrow(ind)))
  ind
})
ind <- bind_rows(res)

# Control: la población coincide con las 1as preferencias del panel (script 37).
chk <- prog_bal %>% group_by(grupo, anio) %>% summarise(p1 = sum(post_primera), .groups = "drop") %>%
  full_join(count(ind, grupo, anio, name = "n"), by = c("grupo", "anio"))
stopifnot(all(chk$p1 == chk$n))

serie <- ind %>% group_by(carrera = grupo, anio) %>%
  summarise(n = n(), frac2 = 100 * mean(n_prog >= 2), prom = mean(n_prog), .groups = "drop")
stopifnot(nrow(serie) == 18 * 13)

cat("\n=== QF: postulantes en 1a preferencia y fracción que repite la carrera ===\n")
print(as.data.frame(serie %>% filter(carrera == qf) %>% mutate(frac2 = round(frac2, 1), prom = round(prom, 2))),
      row.names = FALSE)
cat("\n=== Las 18 carreras, 2013 y 2019 (fracción en %) ===\n")
print(as.data.frame(serie %>% filter(anio %in% c(2013, 2019)) %>% select(carrera, anio, frac2) %>%
                      mutate(frac2 = round(frac2, 1)) %>% pivot_wider(names_from = anio, values_from = frac2) %>%
                      mutate(cambio = `2019` - `2013`) %>% arrange(desc(cambio))), row.names = FALSE)

# --- SDID y placebo in-space (como el script 37, en niveles) ------------------
sdid_unidad <- function(dat, unidad, y) {
  df <- dat %>% mutate(yv = .data[[y]], treat = as.integer(carrera == unidad & anio >= 2014))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio", outcome = "yv", treatment = "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE])
  gap <- Y[tr, ] - (sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0])))
  aa <- as.integer(colnames(Y))
  list(att = as.numeric(e), rmspe = sqrt(mean(gap[aa <= 2013]^2)), gap = setNames(gap, aa),
       omega = setNames(as.numeric(w$omega), rownames(Y)[ct]))
}

inferencia <- function(y) {
  e <- sdid_unidad(serie, qf, y)
  donantes <- setdiff(carreras_principal, qf)
  pl <- t(vapply(donantes, function(d) {
    r <- sdid_unidad(serie %>% filter(carrera != qf), d, y); c(r$att, r$rmspe)}, numeric(2)))
  att <- c(QF = e$att, pl[, 1]); rms <- c(QF = e$rmspe, pl[, 2])
  ratio <- abs(att) / rms
  list(att = e$att, rmspe = e$rmspe, gap = e$gap, omega = e$omega,
       todos_att = att, todos_rmspe = rms,
       rango_abs = which(order(-abs(att)) == 1), rango_ratio = which(order(-ratio) == 1),
       rango_rmspe = which(order(rms) == 1))
}

reporta <- function(r, etiqueta, unidad) {
  cat(sprintf("\n=== SDID: %s ===\n", etiqueta))
  cat(sprintf("ATT 2014-2019 = %+.3f %s | RMSPE previo = %.3f (rango de ajuste %d/18, 1 = mejor)\n",
              r$att, unidad, r$rmspe, r$rango_rmspe))
  cat(sprintf("|ATT|: QF rango %d/18 (p = %.3f) | cociente: rango %d/18 (p = %.3f)\n",
              r$rango_abs, r$rango_abs / 18, r$rango_ratio, r$rango_ratio / 18))
  cat("brecha año a año:\n"); print(round(r$gap, 2))
  cat("ATT de las 18 (ordenadas por |ATT|):\n"); print(round(r$todos_att[order(-abs(r$todos_att))], 2))
  om <- sort(r$omega, decreasing = TRUE); cat("pesos >= 0,05:\n"); print(round(om[om >= 0.05], 3))
}

r_frac <- inferencia("frac2"); reporta(r_frac, "fracción que repite la carrera (principal)", "pp")
r_prom <- inferencia("prom");  reporta(r_prom, "número promedio de programas (secundario)", "programas")

# --- Event-study con banda de placebos -----------------------------------------
es_coefs <- function(dat, unidad, y) {
  d <- dat %>% mutate(yv = .data[[y]])
  for (a in setdiff(anios, 2013)) d[[paste0("t", a)]] <- as.integer(d$carrera == unidad & d$anio == a)
  f <- as.formula(paste("yv ~ factor(carrera) + factor(anio) +", paste0("t", setdiff(anios, 2013), collapse = " + ")))
  b <- coef(lm(f, data = d))[paste0("t", setdiff(anios, 2013))]
  setNames(c(b[as.character(paste0("t", anios[anios < 2013]))], 0, b[paste0("t", anios[anios > 2013])]), anios)
}
es_qf <- es_coefs(serie, qf, "frac2")
es_pl <- sapply(setdiff(carreras_principal, qf), function(d) es_coefs(serie %>% filter(carrera != qf), d, "frac2"))
banda <- data.frame(anio = anios, p10 = apply(es_pl, 1, quantile, 0.1), p90 = apply(es_pl, 1, quantile, 0.9))
cat("\n=== Event-study de QF (pp, base 2013) ===\n"); print(round(es_qf, 1))

g <- ggplot() +
  geom_ribbon(data = banda, aes(anio, ymin = p10, ymax = p90), fill = "grey85") +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey45") +
  geom_line(data = data.frame(anio = anios, b = es_qf), aes(anio, b), color = "#B22222", linewidth = 1.1) +
  geom_point(data = data.frame(anio = anios, b = es_qf), aes(anio, b), color = "#B22222", size = 2) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "Puntos porcentuales respecto de 2013",
       title = "Postulantes que repiten la carrera en su lista",
       subtitle = "QF frente al pool (rojo) y percentiles 10-90 de los placebos (gris)") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
ggsave("output/figuras/demre_repite_carrera_event_study.png", g, width = 8, height = 5, dpi = 150)
cat("[figura] output/figuras/demre_repite_carrera_event_study.png\n")

# --- QF por tercio de puntaje, 2013 y 2019 -------------------------------------
q13 <- quantile(ind$ptje1[ind$grupo == qf & ind$anio == 2013], c(1/3, 2/3), na.rm = TRUE)
terc <- ind %>% filter(grupo == qf, anio %in% c(2013, 2019)) %>%
  mutate(tercio = cut(ptje1, c(-Inf, q13, Inf), labels = c("bajo", "medio", "alto"))) %>%
  group_by(anio, tercio) %>% summarise(n = n(), frac2 = round(100 * mean(n_prog >= 2), 1), .groups = "drop")
cat(sprintf("\n=== QF por tercio de puntaje (cortes de 2013: %.1f y %.1f) ===\n", q13[1], q13[2]))
print(as.data.frame(terc), row.names = FALSE)

saveRDS(list(serie = serie, frac = r_frac, prom = r_prom, es_qf = es_qf, banda = banda,
             tercios = terc, cortes_tercio_2013 = q13),
        "data/processed/demre_repite_carrera.rds")
cat("[guardado] data/processed/demre_repite_carrera.rds\n")
