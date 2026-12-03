# ==============================================================================
# 103_denominador_primera_opcion.R
# ¿La fracción que pone QF primera entre quienes la listan sube porque más
# postulantes la ponen primera (A) o porque quienes la tenían de respaldo dejan de
# listarla cuando sube el corte (B)?
#
# Origen: referato simulado del 2026-10-06, comentario R2.1. Criterio fijado y
# subido antes de correr: docs/criterio_denominador_primera_opcion.md (commit 38c676f).
#
# Conjunto de programas de la medida (b) del script 84: universidades con la carrera
# en el DEMRE los 13 años, vía regular, primeras 8 posiciones.
#  A(t) = postulantes que ponen un programa de la carrera en la posición 1.
#  B(t) = postulantes que la listan en las posiciones 2 a 8 y no la ponen primera.
#  Ambos por cada 1.000 postulantes del sistema ese año. f = A / (A + B).
#
# Principal: Shapley del cambio de f entre 2012-2014 y 2015-2016, con A y B
# promediados en cada período. m = parte de B / cambio total.
#   m <= 1/3 apoya al mandato; m >= 1/2 apoya a la rival; entre medio, mixto;
#   m negativo (B sube) se lee como apoyo al mandato.
# Secundarios: (1) series de A y B; (2) misma descomposición 2015-2016 frente a
# 2018-2019; (3) fracción entre los de admisión probable, SDID desde 2008 con la
# regla de 1bi; (4) la descomposición para las otras 17 carreras.
#
# Implementación del secundario 3, fijada antes de ver resultados: un postulante que
# lista la carrera es de admisión probable si en alguno de los programas de la
# carrera que lista su puntaje ponderado es igual o mayor que el corte de ese
# programa el año anterior. Se clasifica solo a quien lista al menos un programa con
# corte del año anterior; un puntaje 0 o vacío cuenta como bajo el corte. Desviación
# declarada antes de ver el secundario 3 (commit f74a9e3): los códigos de 2011 se
# traducen a los de cinco dígitos de 2012 para tomar el corte del año anterior.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2); library(synthdid)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
anios <- 2007:2019
N_POS <- 8
ANTES <- 2012:2014; ESC1 <- 2015:2016; ESC2 <- 2018:2019
T_TRAT <- 2015

# --- Clasificación de programas (reglas del script 84) --------------------------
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

bal <- panel %>% filter(grupo %in% carreras_principal) %>% distinct(grupo, universidad, anio) %>%
  group_by(grupo, universidad) %>% filter(n_distinct(anio) == 13) %>% ungroup() %>% distinct(grupo, universidad)
prog <- panel %>% semi_join(bal, by = c("grupo", "universidad")) %>% select(anio, cod, grupo, corte)
# En la admisión 2012 el DEMRE pasó de cuatro a cinco dígitos: ABCD -> AB0CD (desviación
# declarada en el criterio, commit f74a9e3). El corte de 2011 se traduce al código de 2012.
corte_prev <- prog %>% transmute(anio = anio + 1, cod = ifelse(anio == 2012, (cod %/% 100) * 1000 + cod %% 100, cod),
                                 corte_prev = corte)
prog <- prog %>% left_join(corte_prev, by = c("anio", "cod"))

# --- Lectura del Archivo D: listados de los programas del conjunto --------------
leer <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*\\.csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cod <- cod[num(cod) <= N_POS]
  ptj <- grep("^PTJE_PREF_?[0-9]+$", hdr, value = TRUE);        ptj <- ptj[num(ptj) <= N_POS]
  stopifnot(length(cod) == N_POS, length(ptj) == N_POS)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% c(cod, ptj), NA, "NULL"), check.names = FALSE)
  pick <- function(v, n) v[num(v) == n]
  p_y <- prog %>% filter(anio == y)
  long <- bind_rows(lapply(1:N_POS, function(n) {
    x <- data.frame(id = seq_len(nrow(d)), pos = n, cod = d[[pick(cod, n)]], ptje = as.numeric(d[[pick(ptj, n)]]))
    x[!is.na(x$cod) & x$cod %in% p_y$cod, ]
  }))
  long <- long %>% mutate(ptje = ifelse(!is.na(ptje) & ptje > 1000, ptje / 100, ptje), anio = y) %>%
    left_join(p_y %>% select(cod, grupo, corte_prev), by = "cod")
  list(long = long, n = nrow(d))
}
datos <- lapply(anios, function(y) { x <- leer(y); cat(y, ": ", x$n, " postulantes\n", sep = ""); x })
long <- bind_rows(lapply(datos, `[[`, "long"))
N <- data.frame(anio = anios, n_sistema = vapply(datos, `[[`, numeric(1), "n"))
rm(datos); invisible(gc())

# --- A, B y f por carrera y año --------------------------------------------------
pers <- long %>% group_by(anio, id, carrera = grupo) %>%
  summarise(primera = any(pos == 1),
            clasificable = any(!is.na(corte_prev)),
            probable = any(!is.na(corte_prev) & !is.na(ptje) & ptje > 0 & ptje >= corte_prev),
            .groups = "drop")
ab <- pers %>% group_by(carrera, anio) %>% summarise(A = sum(primera), B = sum(!primera), .groups = "drop") %>%
  left_join(N, by = "anio") %>%
  mutate(a = 1000 * A / n_sistema, b = 1000 * B / n_sistema, f = 100 * A / (A + B))
stopifnot(n_distinct(ab$carrera) == 18, nrow(ab) == 18 * 13)

# Guardas: f reproduce la serie (b) del script 84; A de QF = 645 en 2013 y 1.092 en 2019.
b84 <- readRDS("data/processed/demre_bateria.rds")$medidas %>% filter(medida == "b") %>%
  select(carrera, anio, valor)
g1 <- ab %>% inner_join(b84, by = c("carrera", "anio"))
stopifnot(nrow(g1) == 18 * 13)
cat("\nGuarda 1, máxima diferencia con la serie (b) del script 84 (pp):", signif(max(abs(g1$f - g1$valor)), 3), "\n")
stopifnot(max(abs(g1$f - g1$valor)) < 1e-8)
aqf <- ab %>% filter(carrera == qf)
cat("Guarda 2, A de QF en 2013 y 2019:", aqf$A[aqf$anio == 2013], aqf$A[aqf$anio == 2019], "\n")
stopifnot(aqf$A[aqf$anio == 2013] == 645, aqf$A[aqf$anio == 2019] == 1092)

# --- Descomposición de Shapley ---------------------------------------------------
fx <- function(a, b) 100 * a / (a + b)
descomponer <- function(df, p0, p1) {
  a0 <- mean(df$a[df$anio %in% p0]); b0 <- mean(df$b[df$anio %in% p0])
  a1 <- mean(df$a[df$anio %in% p1]); b1 <- mean(df$b[df$anio %in% p1])
  total <- fx(a1, b1) - fx(a0, b0)
  parte_a <- ((fx(a1, b0) - fx(a0, b0)) + (fx(a1, b1) - fx(a0, b1))) / 2
  parte_b <- ((fx(a0, b1) - fx(a0, b0)) + (fx(a1, b1) - fx(a1, b0))) / 2
  data.frame(a0, b0, a1, b1, f0 = fx(a0, b0), f1 = fx(a1, b1), total, parte_a, parte_b, m = parte_b / total)
}
leer_m <- function(m) if (m < 0) "apoya al mandato (B sube)" else if (m <= 1/3) "apoya al mandato" else
  if (m >= 1/2) "apoya a la rival" else "mixto"

princ <- descomponer(aqf, ANTES, ESC1)
cat("\n=== PRINCIPAL: QF, 2012-2014 frente a 2015-2016 (A y B por 1.000 postulantes) ===\n")
print(round(princ, 3), row.names = FALSE)
cat("Lectura fijada antes:", leer_m(princ$m), "\n")

esc2 <- descomponer(aqf, ESC1, ESC2)
cat("\n=== Secundario 2: QF, 2015-2016 frente a 2018-2019 ===\n")
print(round(esc2, 3), row.names = FALSE)

cat("\n=== Secundario 1: series de QF ===\n")
print(as.data.frame(aqf %>% transmute(anio, A, B, a = round(a, 2), b = round(b, 2), f = round(f, 2), n_sistema)), row.names = FALSE)

todas <- bind_rows(lapply(carreras_principal, function(cc) {
  df <- ab %>% filter(carrera == cc)
  cbind(carrera = cc, descomponer(df, ANTES, ESC1))
})) %>% arrange(desc(total))
cat("\n=== Secundario 4: las 18 carreras, 2012-2014 frente a 2015-2016 ===\n")
print(as.data.frame(todas %>% transmute(carrera, f0 = round(f0, 2), f1 = round(f1, 2), total = round(total, 2),
                                        parte_a = round(parte_a, 2), parte_b = round(parte_b, 2), m = round(m, 2))),
      row.names = FALSE)

# --- Secundario 3: fracción entre los de admisión probable, SDID ------------------
prob <- pers %>% filter(anio >= 2008, clasificable, probable) %>% group_by(carrera, anio) %>%
  summarise(valor = 100 * mean(primera), n = n(), .groups = "drop")
cobert <- pers %>% filter(anio >= 2008) %>% group_by(carrera, anio) %>%
  summarise(clasif = mean(clasificable), prob = mean(probable), .groups = "drop")
cat("\n=== Secundario 3: cobertura de la clasificación ===\n")
cat("Fracción clasificable (con corte del año anterior), mínimo por carrera-año:", round(min(cobert$clasif), 3), "\n")
print(as.data.frame(cobert %>% group_by(anio) %>% summarise(clasif_min = round(min(clasif), 3))), row.names = FALSE)
stopifnot(all(cobert$clasif[cobert$anio == 2012] > 0.9))
print(as.data.frame(cobert %>% filter(carrera == qf) %>% mutate(across(c(clasif, prob), ~ round(.x, 3)))), row.names = FALSE)
cat("Postulantes de admisión probable por carrera-año, mínimo:", min(prob$n), "\n")
stopifnot(n_distinct(prob$carrera) == 18, nrow(prob) == 18 * 12)

sdid_unidad <- function(dat, unidad) {
  df <- dat %>% mutate(treat = as.integer(carrera == unidad & anio >= T_TRAT))
  S <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio", outcome = "valor", treatment = "treat")
  e <- synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(e, "weights"); Y <- S$Y; ct <- 1:S$N0; tr <- nrow(Y)
  sc <- as.numeric(w$omega %*% Y[ct, , drop = FALSE])
  cf <- sc + sum(w$lambda * (Y[tr, 1:S$T0] - sc[1:S$T0]))
  aa <- as.integer(colnames(Y)); gap <- Y[tr, ] - cf
  list(att = as.numeric(e), rmspe = sqrt(mean(gap[aa < T_TRAT]^2)), gap = setNames(gap, aa),
       obs = setNames(Y[tr, ], aa), cf = setNames(cf, aa))
}
dat3 <- prob %>% select(carrera, anio, valor)
e3 <- sdid_unidad(dat3, qf)
pl <- t(vapply(setdiff(carreras_principal, qf), function(d) {
  r <- sdid_unidad(dat3 %>% filter(carrera != qf), d); c(r$att, r$rmspe) }, numeric(2)))
att <- c(QF = e3$att, pl[, 1]); rms <- c(QF = e3$rmspe, pl[, 2])
r_abs <- which(order(-abs(att)) == 1); r_rat <- which(order(-abs(att) / rms) == 1); r_fit <- which(order(rms) == 1)
estado3 <- if (r_fit >= 13) "no concluyente (ajuste en el tercio peor)" else if (r_abs <= 2) "DISTINGUE" else "no distingue"
cat("\n=== Secundario 3: SDID de la fracción entre los de admisión probable, QF desde 2015 ===\n")
cat(sprintf("ATT %+.2f pp; RMSPE previo %.2f (ajuste %d/18); rango |ATT| %d/18 (p = %.3f); rango cociente %d/18; %s\n",
            e3$att, e3$rmspe, r_fit, r_abs, r_abs / 18, r_rat, estado3))
cat("brecha QF año a año:\n"); print(round(e3$gap, 2))
cat("ATT de las 18, por |ATT|:\n"); print(round(att[order(-abs(att))], 2))
cat("serie QF observada:\n"); print(round(e3$obs, 2))

# --- Figura: A y B de QF por 1.000 postulantes -----------------------------------
fig <- aqf %>% select(anio, a, b) %>% pivot_longer(c(a, b), names_to = "serie", values_to = "valor") %>%
  mutate(serie = recode(serie, a = "La ponen primera (A)", b = "La listan en 2a a 8a posición y no primera (B)"))
g <- ggplot(fig, aes(anio, valor, color = serie, linetype = serie)) +
  annotate("rect", xmin = 2011.5, xmax = 2014.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  annotate("rect", xmin = 2014.5, xmax = 2016.5, ymin = -Inf, ymax = Inf, fill = "grey85") +
  geom_line(linewidth = 1) + geom_point(size = 1.8) +
  scale_color_manual(values = c("La ponen primera (A)" = "#B22222",
                                "La listan en 2a a 8a posición y no primera (B)" = "grey35"), name = NULL) +
  scale_linetype_manual(values = c("La ponen primera (A)" = "solid",
                                   "La listan en 2a a 8a posición y no primera (B)" = "22"), name = NULL) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  scale_y_continuous(labels = function(x) format(x, decimal.mark = ",")) +
  expand_limits(y = 0) +
  labs(x = NULL, y = "Postulantes por cada 1.000 del sistema") +
  theme_minimal(base_size = 12) + theme(legend.position = "top", legend.justification = "left",
                                        legend.direction = "vertical", panel.grid.minor = element_blank())
ggsave("output/figuras/denominador_primera_opcion.png", g, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/denominador_primera_opcion.png\n")

saveRDS(list(ab = ab, principal = princ, lectura = leer_m(princ$m), escalon2 = esc2, todas = todas,
             probable = list(serie = prob, cobertura = cobert, att = att, rms = rms, r_abs = r_abs,
                             r_rat = r_rat, r_fit = r_fit, estado = estado3, qf = e3)),
        "data/processed/denominador_primera_opcion.rds")
cat("[guardado] data/processed/denominador_primera_opcion.rds\n")
