# ==============================================================================
# 85_bateria_demre_sdid.R
# Segunda etapa de la batería del DEMRE: SDID sobre cada medida, para descontar las
# tendencias previas de cada carrera.
#
# DECLARADA POSTERIOR: se diseñó después de ver que, en la medida principal (b),
# QF sale de la banda de placebos desde 2015 mientras la prueba de promedios de la
# primera etapa la deja 4 de 18 (hallazgo 1bh). Criterio fijado y subido antes de
# correr: docs/criterio_bateria_demre_etapa2.md (commit 36f69b0).
#
# - Mismas series de la primera etapa (scripts 83 y 84) y las primeras preferencias
#   del conjunto balanceado en logaritmo (como el script 37).
# - Tratamiento: QF desde la admisión 2015. Ventana 2007-2019; (f) 2007-2018.
# - Placebo in-space, QF fuera del pool. Primario: rango por |ATT| entre 18.
#   Se distingue si rango <= 2 y el RMSPE previo de QF no está en el tercio peor
#   (rango de ajuste 13 o peor = no concluyente).
# - Si (b) distingue: leave-one-donor-out de (b).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
T_TRAT <- 2015

# --- Series ---------------------------------------------------------------------
bat <- readRDS("data/processed/demre_bateria.rds")$medidas %>% select(medida, carrera, anio, valor)
rep <- readRDS("data/processed/demre_repite_carrera.rds")$serie %>%
  transmute(medida = "a", carrera, anio, valor = frac2)

# Primeras preferencias del conjunto balanceado, en logaritmo (igual que el script 37).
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
uxg <- panel %>% filter(grupo %in% carreras_principal) %>% group_by(grupo, universidad, anio) %>%
  summarise(post1 = sum(post_primera), .groups = "drop")
bal <- uxg %>% group_by(grupo, universidad) %>% filter(n_distinct(anio) == 13) %>% ungroup() %>% distinct(grupo, universidad)
pp <- uxg %>% semi_join(bal, by = c("grupo", "universidad")) %>% group_by(carrera = grupo, anio) %>%
  summarise(valor = log(sum(post1)), .groups = "drop") %>% mutate(medida = "pp")
# Guarda: QF suma 645 en 2013 y 1.092 en 2019 (Figura A4).
stopifnot(round(exp(pp$valor[pp$carrera == qf & pp$anio == 2013])) == 645,
          round(exp(pp$valor[pp$carrera == qf & pp$anio == 2019])) == 1092)

series <- bind_rows(bat, rep, pp)
etiq <- c(b = "(b) Entre quienes la listan, fracción que la pone 1a (pp)  [PRINCIPAL]",
          a = "(a) Fracción que repite la carrera (pp)",
          d = "(d) Puntaje de la 1a preferencia (puntos)",
          e = "(e) Seleccionados que la tenían 1a (pp)",
          e2 = "(e) Lista de espera por cupo",
          f = "(f) No quedan y la vuelven a poner 1a (pp)",
          pp = "Primeras preferencias (log)")

# --- SDID con brecha y RMSPE previo ---------------------------------------------
sdid_unidad <- function(dat, unidad) {
  df <- dat %>% mutate(treat = as.integer(carrera == unidad & anio >= T_TRAT))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio", outcome = "valor", treatment = "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE])
  cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- Y[tr, ] - cf
  list(att = as.numeric(e), rmspe = sqrt(mean(gap[aa < T_TRAT]^2)), gap = setNames(gap, aa),
       obs = setNames(Y[tr, ], aa), cf = setNames(cf, aa),
       omega = setNames(as.numeric(w$omega), rownames(Y)[ct]), lambda = setNames(as.numeric(w$lambda), colnames(Y)[1:S$T0]))
}

inferencia <- function(m) {
  dat <- series %>% filter(medida == m) %>% select(carrera, anio, valor)
  stopifnot(n_distinct(dat$carrera) == 18, !anyNA(dat$valor))
  e <- sdid_unidad(dat, qf)
  donantes <- setdiff(carreras_principal, qf)
  pl <- t(vapply(donantes, function(d) { r <- sdid_unidad(dat %>% filter(carrera != qf), d); c(r$att, r$rmspe) }, numeric(2)))
  att <- c(QF = e$att, pl[, 1]); rms <- c(QF = e$rmspe, pl[, 2])
  r_abs <- which(order(-abs(att)) == 1); r_rat <- which(order(-abs(att) / rms) == 1); r_fit <- which(order(rms) == 1)
  estado <- if (r_fit >= 13) "no concluyente (ajuste en el tercio peor)" else if (r_abs <= 2) "DISTINGUE" else "no distingue"
  list(e = e, att = att, rms = rms, r_abs = r_abs, r_rat = r_rat, r_fit = r_fit, estado = estado, dat = dat)
}

res <- lapply(setNames(names(etiq), names(etiq)), inferencia)

resumen <- bind_rows(lapply(names(res), function(m) with(res[[m]], data.frame(
  medida = etiq[[m]], att = round(e$att, 3), rmspe_previo = round(e$rmspe, 3), ajuste = paste0(r_fit, "/18"),
  rango_abs = paste0(r_abs, "/18"), p = round(r_abs / 18, 3), rango_cociente = paste0(r_rat, "/18"), lectura = estado))))
cat("=== Segunda etapa: SDID, QF tratada desde 2015 ===\n")
print(resumen, row.names = FALSE)

for (m in names(res)) {
  cat("\n--", etiq[[m]], "--\n")
  cat("brecha QF año a año:\n"); print(round(res[[m]]$e$gap, 3))
  cat("ATT de las 18, por |ATT|:\n"); print(round(res[[m]]$att[order(-abs(res[[m]]$att))], 3))
  om <- sort(res[[m]]$e$omega, decreasing = TRUE); cat("pesos de donantes >= 0,05:\n"); print(round(om[om >= 0.05], 3))
  la <- res[[m]]$e$lambda; cat("pesos de años previos >= 0,05:\n"); print(round(la[la >= 0.05], 3))
}

# --- Leave-one-donor-out de (b), solo si distingue ------------------------------
loo <- NULL
if (res$b$estado == "DISTINGUE") {
  loo <- sapply(setdiff(carreras_principal, qf), function(d) sdid_unidad(res$b$dat %>% filter(carrera != d), qf)$att)
  cat("\n=== Leave-one-donor-out de (b) ===\n"); print(round(sort(loo), 3))
  cat(sprintf("Rango del ATT: [%.2f; %.2f]\n", min(loo), max(loo)))
}

# --- Figura de (b): QF frente a su sintético -----------------------------------
b <- res$b$e
dfp <- data.frame(anio = rep(as.integer(names(b$obs)), 2), valor = c(b$obs, b$cf),
                  serie = rep(c("Química y Farmacia", "QF sintético"), each = length(b$obs)))
g <- ggplot(dfp, aes(anio, valor, color = serie, linetype = serie)) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey45") +
  geom_line(linewidth = 1) + geom_point(size = 1.8) +
  scale_color_manual(values = c("Química y Farmacia" = "#B22222", "QF sintético" = "grey40"), name = NULL) +
  scale_linetype_manual(values = c("Química y Farmacia" = "solid", "QF sintético" = "22"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "% de quienes listan la carrera que la ponen primera",
       title = "De plan B a plan A: QF frente a su control sintético",
       subtitle = chartr(".", ",", sprintf("SDID, admisión 2015 en adelante. ATT %+.1f pp; rango %d de 18; RMSPE previo %.2f",
                          b$att, res$b$r_abs, b$rmspe))) +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank())
ggsave("output/figuras/demre_plan_a_sdid.png", g, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/demre_plan_a_sdid.png\n")

saveRDS(list(resumen = resumen, resultados = lapply(res, function(r) r[c("e", "att", "rms", "r_abs", "r_rat", "r_fit", "estado")]),
             loo_b = loo), "data/processed/demre_bateria_sdid.rds")
cat("[guardado] data/processed/demre_bateria_sdid.rds\n")
