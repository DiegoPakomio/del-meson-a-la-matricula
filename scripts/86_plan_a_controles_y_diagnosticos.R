# ==============================================================================
# 86_plan_a_controles_y_diagnosticos.R
# "De plan B a plan A" (hallazgo 1bi): controles negativos y diagnósticos.
#
# Criterio fijado y subido antes de correr:
# docs/criterio_plan_a_controles_y_diagnosticos.md (commit 4a56713).
#
#  1. Control negativo: Bioquímica y Química (sin mandato, mismos postulantes),
#     con el procedimiento idéntico al de QF (primera y segunda etapa).
#  2. Placebo en el tiempo para QF: leyes falsas en 2010, 2011 y 2012, datos 2007-2014.
#  3. Control sintético clásico (sin intercepto ni pesos de tiempo) como chequeo.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(synthdid); library(ggplot2)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
donantes <- setdiff(carreras_principal, qf)
anios <- 2007:2019; N_POS <- 8
PRE <- 2007:2014; POST <- 2015:2019
bat <- readRDS("data/processed/demre_bateria.rds")
sd1 <- readRDS("data/processed/demre_bateria_sdid.rds")$resultados$b
ATT_QF <- sd1$e$att; MITAD <- ATT_QF / 2
pool_b <- bat$medidas %>% filter(medida == "b") %>% select(carrera, anio, valor)

# --- SDID / control sintético genérico -----------------------------------------
estimar <- function(dat, unidad, t_trat, sc = FALSE) {
  df <- dat %>% mutate(treat = as.integer(carrera == unidad & anio >= t_trat))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio", outcome = "valor", treatment = "treat")
  e <- if (sc) sc_estimate(S$Y, S$N0, S$T0) else synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  scv <- as.numeric(w$omega %*% Y[ct, , drop = FALSE])
  cf <- scv + sum(w$lambda * (Y[tr, 1:S$T0] - scv[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- Y[tr, ] - cf
  list(att = as.numeric(e), rmspe = sqrt(mean(gap[aa < t_trat]^2)), gap = setNames(gap, aa),
       omega = setNames(as.numeric(w$omega), rownames(Y)[ct]))
}

# ==============================================================================
# 1. Control negativo
# ==============================================================================
panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
norm <- function(x){x <- toupper(iconv(x, to = "ASCII//TRANSLIT"))
                    gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x)))}
panel <- panel %>% mutate(cn = norm(carrera), neg = case_when(
  grepl("QUIMICA Y FARMACIA", cn) ~ NA_character_,
  grepl("^BIOQUIMICA", cn) ~ "BIOQUIMICA",
  grepl("^QUIMICA", cn) | grepl("LICENCIATURA EN QUIMICA", cn) ~ "QUIMICA",
  TRUE ~ NA_character_))
bal_neg <- panel %>% filter(!is.na(neg)) %>% distinct(neg, universidad, anio) %>%
  group_by(neg, universidad) %>% filter(n_distinct(anio) == 13) %>% ungroup() %>% distinct(neg, universidad)
cat("=== Universidades con la carrera los 13 años ===\n"); print(as.data.frame(count(bal_neg, neg)), row.names = FALSE)
print(as.data.frame(bal_neg %>% arrange(neg, universidad)), row.names = FALSE)
prog_neg <- panel %>% semi_join(bal_neg, by = c("neg", "universidad")) %>% select(anio, cod, neg)
cat("\nProgramas por año y carrera:\n"); print(as.data.frame(count(prog_neg, neg, anio) %>% pivot_wider(names_from = anio, values_from = n)))

leer_codigos <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*[.]csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cod <- cod[num(cod) <= N_POS]
  stopifnot(length(cod) == N_POS)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% cod, NA, "NULL"), check.names = FALSE)
  bind_rows(lapply(cod, function(cc) data.frame(id = seq_len(nrow(d)), pos = num(cc), cod = d[[cc]]))) %>%
    filter(!is.na(cod), cod != 0) %>% mutate(anio = y)
}
neg_b <- bind_rows(lapply(anios, function(y) {
  leer_codigos(y) %>% inner_join(prog_neg, by = c("anio", "cod")) %>%
    group_by(anio, id, carrera = neg) %>% summarise(primera = any(pos == 1), .groups = "drop") %>%
    group_by(carrera, anio) %>% summarise(valor = 100 * mean(primera), n = n(), .groups = "drop")
}))
cat("\n=== 'De plan B a plan A' en los controles negativos (%), y quienes listan la carrera ===\n")
print(as.data.frame(neg_b %>% mutate(valor = round(valor, 1)) %>% pivot_wider(names_from = carrera, values_from = c(valor, n))), row.names = FALSE)

tabla1 <- bat$pruebas$b$tabla %>% filter(carrera != qf)
sd_pl_att <- sd1$att[names(sd1$att) != "QF"]; sd_pl_rms <- sd1$rms[names(sd1$rms) != "QF"]
ctrl_neg <- bind_rows(lapply(unique(neg_b$carrera), function(k) {
  s <- neg_b %>% filter(carrera == k)
  nu <- sum(bal_neg$neg == k)
  pre <- mean(s$valor[s$anio %in% PRE]); post <- mean(s$valor[s$anio %in% POST]); dif <- post - pre
  r1 <- 1 + sum(abs(tabla1$dif) > abs(dif))
  e <- estimar(bind_rows(pool_b %>% filter(carrera != qf), s %>% select(carrera, anio, valor)), k, 2015)
  r2 <- 1 + sum(abs(sd_pl_att) > abs(e$att)); rfit <- 1 + sum(sd_pl_rms < e$rmspe)
  lect <- if (nu < 3) "solo descriptiva (< 3 universidades)" else if (rfit >= 13) "no concluyente (ajuste)" else
          if (e$att >= MITAD && r2 <= 2) "RIVAL SERIO" else if (e$att < MITAD && r2 > 2) "apoya al mandato" else "mixto"
  data.frame(carrera = k, universidades = nu, pre = round(pre, 1), post = round(post, 1), dif = round(dif, 2),
             rango_etapa1 = paste0(r1, "/18"), att_sdid = round(e$att, 2), rmspe = round(e$rmspe, 2),
             ajuste = paste0(rfit, "/18"), rango_etapa2 = paste0(r2, "/18"), lectura = lect)
}))
cat(sprintf("\n=== 1. Control negativo (ATT de QF = %.2f; mitad = %.2f) ===\n", ATT_QF, MITAD))
print(ctrl_neg, row.names = FALSE)
lect_neg <- if (any(ctrl_neg$lectura == "RIVAL SERIO")) "RIVAL SERIO" else
            if (all(ctrl_neg$lectura == "apoya al mandato")) "APOYA AL MANDATO" else "MIXTO"
cat("Lectura conjunta del control negativo:", lect_neg, "\n")

# ==============================================================================
# 2. Placebo en el tiempo
# ==============================================================================
pre_b <- pool_b %>% filter(anio %in% PRE)
tiempo <- bind_rows(lapply(c(2010, 2011, 2012), function(tf) {
  e <- estimar(pre_b, qf, tf)
  pl <- sapply(donantes, function(d) estimar(pre_b %>% filter(carrera != qf), d, tf)$att)
  r <- 1 + sum(abs(pl) > abs(e$att))
  data.frame(fecha_falsa = tf, anios_previos = tf - 2007, att = round(e$att, 2), rmspe = round(e$rmspe, 2),
             rango = paste0(r, "/18"), falla = r <= 2 && abs(e$att) >= MITAD)
}))
cat("\n=== 2. Placebo en el tiempo (QF, datos 2007-2014) ===\n"); print(tiempo, row.names = FALSE)
cat("Resultado:", ifelse(any(tiempo$falla), "FALLA en alguna fecha", "PASA"), "\n")

# ==============================================================================
# 3. Control sintético clásico
# ==============================================================================
e_sc <- estimar(pool_b, qf, 2015, sc = TRUE)
pl_sc <- t(sapply(donantes, function(d) { r <- estimar(pool_b %>% filter(carrera != qf), d, 2015, sc = TRUE); c(r$att, r$rmspe) }))
r_sc <- 1 + sum(abs(pl_sc[, 1]) > abs(e_sc$att)); rfit_sc <- 1 + sum(pl_sc[, 2] < e_sc$rmspe)
r_rat <- 1 + sum(abs(pl_sc[, 1]) / pl_sc[, 2] > abs(e_sc$att) / e_sc$rmspe)
cat("\n=== 3. Control sintético clásico ===\n")
cat(sprintf("ATT = %+.2f pp | RMSPE previo = %.2f (ajuste %d/18) | rango |ATT| %d/18 | cociente %d/18\n",
            e_sc$att, e_sc$rmspe, rfit_sc, r_sc, r_rat))
cat("brecha:\n"); print(round(e_sc$gap, 2))
om <- sort(e_sc$omega, decreasing = TRUE); cat("pesos >= 0,05:\n"); print(round(om[om >= 0.05], 3))

# --- Figura: plan A de QF, Bioquímica y Química ---------------------------------
fig <- bind_rows(pool_b %>% filter(carrera == qf) %>% mutate(carrera = "Química y Farmacia"),
                 neg_b %>% select(carrera, anio, valor) %>%
                   mutate(carrera = recode(carrera, BIOQUIMICA = "Bioquímica", QUIMICA = "Química")))
g <- ggplot(fig, aes(anio, valor, color = carrera)) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey45") +
  geom_line(linewidth = 1) + geom_point(size = 1.8) +
  scale_color_manual(values = c("Química y Farmacia" = "#B22222", "Bioquímica" = "grey35", "Química" = "grey65"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "% de quienes listan la carrera que la ponen primera",
       title = "De plan B a plan A: QF frente a Bioquímica y Química",
       subtitle = "Universidades con la carrera en el DEMRE los 13 años") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank())
ggsave("output/figuras/demre_plan_a_controles_negativos.png", g, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/demre_plan_a_controles_negativos.png\n")

saveRDS(list(neg_b = neg_b, bal_neg = bal_neg, control_negativo = ctrl_neg, lectura_negativo = lect_neg,
             tiempo = tiempo, sc = list(e = e_sc, placebos = pl_sc, rango = r_sc, ajuste = rfit_sc, cociente = r_rat)),
        "data/processed/plan_a_controles_diagnosticos.rds")
cat("[guardado] data/processed/plan_a_controles_diagnosticos.rds\n")
