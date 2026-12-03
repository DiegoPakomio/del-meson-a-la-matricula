# ==============================================================================
# 93_descomposicion_corte.R
# Prueba 3 del mapa de rivales (eslabón iv): ¿el corte de los diez programas de QF
# que ya existían en 2013 subió por la demanda o por el recorte de cupos?
#
# Criterio fijado y subido antes de correr:
# docs/criterio_descomposicion_corte.md (commit f0033a0).
#
# Fila del programa = postulaciones con estado 24 (seleccionado) o 25 (lista de
# espera), con su puntaje ponderado. Corte con la fila F y los cupos Q = puntaje del
# lugar Q de F; si F no llena Q, el más bajo de F. Descomposición de Shapley: cada
# parte promedia los dos órdenes posibles, y las dos suman el alza total.
# Lectura: s = parte de los cupos / alza total (promedios de los diez programas);
# s < 1/3 apoya al mandato, 1/3-2/3 mixto, > 2/3 apoya al rival.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
prog  <- readRDS("data/processed/cupos_programas_preexistentes.rds")
qf_cod <- prog$cod
stopifnot(length(qf_cod) == 10)

# --- Clasificación de las 18 carreras (reglas del script 25) ------------------------
norm <- function(x) { x <- toupper(iconv(x, to = "ASCII//TRANSLIT")); gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x))) }
reglas <- list(
  c("MEDICINA VETERINARIA","MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA","QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL","INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL","INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION","INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA","TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL","TERAPIA OCUPACIONAL"), c("NUTRICION","NUTRICION Y DIETETICA"),
  c("OBSTETRICIA","OBSTETRICIA Y PUERICULTURA"), c("CONTADOR","CONTADOR AUDITOR"),
  c("MEDICINA","MEDICINA"), c("ODONTOLOGIA","ODONTOLOGIA"), c("DERECHO","DERECHO"),
  c("FONOAUDIOLOGIA","FONOAUDIOLOGIA"), c("ARQUITECTURA","ARQUITECTURA"),
  c("ENFERMERIA","ENFERMERIA"), c("KINESIOLOGIA","KINESIOLOGIA"), c("PSICOLOGIA","PSICOLOGIA"))
clasificar <- function(cn) { for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_ }
panel$grupo <- vapply(norm(panel$carrera), clasificar, character(1))

# Programas de las 18 presentes en 2013 y en 2019 (mismo código), con cupos los dos años
p1319 <- panel %>% filter(anio %in% c(2013, 2019), !is.na(grupo), !is.na(cupos), cupos > 0)
bal <- p1319 %>% group_by(cod) %>% filter(n_distinct(anio) == 2) %>% ungroup() %>% distinct(cod, grupo)
stopifnot(all(qf_cod %in% bal$cod), all(bal$grupo[bal$cod %in% qf_cod] == "QUIMICA Y FARMACIA"),
          sum(bal$grupo == "QUIMICA Y FARMACIA") == 10)

# --- Filas: estados 24 y 25 del Archivo D -------------------------------------------
leer_fila <- function(y, cods) {
  csv <- sprintf("data/raw/demre/%d/ArchivoD_%d.csv", y, y)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE)
  est <- grep("^ESTADO_PREF_?[0-9]+$", hdr, value = TRUE)
  ptj <- grep("^PTJE_PREF_?[0-9]+$", hdr, value = TRUE)
  prefs <- sort(Reduce(intersect, list(num(cod), num(est), num(ptj))))
  pick <- function(v, n) v[num(v) == n]
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% c(cod, est, ptj), NA, "NULL"), check.names = FALSE)
  bind_rows(lapply(prefs, function(n) data.frame(cod = d[[pick(cod, n)]], est = d[[pick(est, n)]], ptje = d[[pick(ptj, n)]]))) %>%
    filter(cod %in% cods, est %in% c(24, 25), !is.na(ptje), ptje > 0) %>%
    mutate(ptje = ifelse(ptje > 2000, ptje / 100, ptje), anio = y)
}
filas <- bind_rows(lapply(2013:2019, function(y) {
  cat("Archivo D", y, "\n")
  leer_fila(y, if (y %in% c(2013, 2019)) bal$cod else qf_cod)
}))

cupos <- panel %>% filter(anio %in% 2013:2019) %>% select(anio, cod, cupos, corte_obs = corte)
F_ <- function(y, c) filas$ptje[filas$anio == y & filas$cod == c]
Q_ <- function(y, c) cupos$cupos[cupos$anio == y & cupos$cod == c]
corte <- function(f, q) { s <- sort(f, decreasing = TRUE); if (length(s) > q) s[q] else min(s) }

descomponer <- function(c, y0, y1) {
  f0 <- F_(y0, c); f1 <- F_(y1, c); q0 <- Q_(y0, c); q1 <- Q_(y1, c)
  c00 <- corte(f0, q0); c11 <- corte(f1, q1); c01 <- corte(f0, q1); c10 <- corte(f1, q0)
  data.frame(cod = c, desde = y0, hasta = y1, q0 = q0, q1 = q1, fila0 = length(f0), fila1 = length(f1),
             corte0 = c00, corte1 = c11, total = c11 - c00,
             cupos_parte = ((c01 - c00) + (c11 - c10)) / 2,
             demanda_parte = ((c10 - c00) + (c11 - c01)) / 2,
             rival_directo = c01 - c00)
}

# --- Primario: QF, 2013-2019 -----------------------------------------------------------
qf <- bind_rows(lapply(qf_cod, descomponer, y0 = 2013, y1 = 2019)) %>%
  left_join(prog %>% select(cod, universidad, corte_2013_obs = corte_2013, corte_2019_obs = corte_2019), by = "cod") %>%
  mutate(dif0 = corte0 - corte_2013_obs, dif1 = corte1 - corte_2019_obs)
stopifnot(all(abs(qf$cupos_parte + qf$demanda_parte - qf$total) < 1e-9))

cat("\n=== Guarda: corte calculado frente al observado (script 24) ===\n")
print(as.data.frame(qf %>% transmute(cod, universidad = substr(universidad, 1, 28), corte_2013_obs, corte0, dif0,
                                     corte_2019_obs, corte1, dif1)), row.names = FALSE, digits = 4)
alza_obs <- mean(qf$corte_2019_obs - qf$corte_2013_obs)
cat(sprintf("Alza media observada %.2f | calculada %.2f | diferencia %.2f\n", alza_obs, mean(qf$total), mean(qf$total) - alza_obs))
stopifnot(abs(mean(qf$total) - alza_obs) <= 2)

cat("\n=== Descomposición por programa, 2013-2019 ===\n")
print(as.data.frame(qf %>% arrange(corte0) %>%
  transmute(universidad = substr(universidad, 1, 28), cod, cupos = paste(q0, "->", q1), fila = paste(fila0, "->", fila1),
            corte0 = round(corte0, 1), total = round(total, 1), cupos_parte = round(cupos_parte, 1),
            demanda_parte = round(demanda_parte, 1), rival_directo = round(rival_directo, 1))), row.names = FALSE)

m_tot <- mean(qf$total); m_cup <- mean(qf$cupos_parte); m_dem <- mean(qf$demanda_parte); s <- m_cup / m_tot
lectura <- if (s < 1/3) "APOYA AL MANDATO" else if (s <= 2/3) "MIXTO" else "APOYA AL RIVAL"
cat(sprintf("\nPromedio de los diez: alza %.1f = cupos %.1f + demanda %.1f | s = %.3f | LECTURA: %s\n",
            m_tot, m_cup, m_dem, s, lectura))
cat(sprintf("Mediana del alza (calculada): %.1f | programas donde la demanda pesa más que los cupos: %d de 10\n",
            median(qf$total), sum(qf$demanda_parte > qf$cupos_parte)))
cat(sprintf("Secundario 1, contrafactual del rival (fila 2013, cupos 2019): media %.1f, mediana %.1f, rango %.1f a %.1f\n",
            mean(qf$rival_directo), median(qf$rival_directo), min(qf$rival_directo), max(qf$rival_directo)))

# --- Secundario 2: año por año frente a 2013 ------------------------------------------
anual <- bind_rows(lapply(2014:2019, function(y) bind_rows(lapply(qf_cod, descomponer, y0 = 2013, y1 = y)))) %>%
  group_by(hasta) %>% summarise(alza = mean(total), cupos_parte = mean(cupos_parte), demanda_parte = mean(demanda_parte),
                                s = cupos_parte / alza, .groups = "drop")
cat("\n=== Secundario 2: año por año frente a 2013 (promedio de los diez) ===\n")
print(as.data.frame(anual %>% mutate(across(-hasta, ~ round(.x, 2)))), row.names = FALSE)

# --- Secundario 3: las 18 carreras ------------------------------------------------------
otros <- setdiff(bal$cod, qf_cod)
pool <- bind_rows(lapply(bal$cod, function(c) {
  if (length(F_(2013, c)) == 0 || length(F_(2019, c)) == 0) return(NULL)
  descomponer(c, 2013, 2019) })) %>% left_join(bal, by = "cod")
sin_fila <- setdiff(bal$cod, pool$cod)
cat(sprintf("\n=== Secundario 3: 18 carreras, %d programas con fila en 2013 y 2019 (%d sin fila en algún año) ===\n",
            nrow(pool), length(sin_fila)))
obs_pool <- panel %>% filter(anio %in% c(2013, 2019), cod %in% pool$cod) %>% select(anio, cod, corte)
gp <- pool %>% left_join(obs_pool %>% filter(anio == 2013) %>% select(cod, o0 = corte), by = "cod") %>%
  left_join(obs_pool %>% filter(anio == 2019) %>% select(cod, o1 = corte), by = "cod")
cat(sprintf("Guarda del pool: programas con corte calculado a menos de 1 punto del observado: %.1f%% (2013), %.1f%% (2019)\n",
            100 * mean(abs(gp$corte0 - gp$o0) < 1, na.rm = TRUE), 100 * mean(abs(gp$corte1 - gp$o1) < 1, na.rm = TRUE)))
rk <- pool %>% group_by(grupo) %>% summarise(programas = n(), alza = mean(total), cupos_parte = mean(cupos_parte),
                                             demanda_parte = mean(demanda_parte), .groups = "drop") %>%
  arrange(desc(demanda_parte)) %>% mutate(rango = row_number())
print(as.data.frame(rk %>% mutate(across(c(alza, cupos_parte, demanda_parte), ~ round(.x, 1)))), row.names = FALSE)
r_qf <- rk$rango[rk$grupo == "QUIMICA Y FARMACIA"]
cat(sprintf("QF por parte media de la demanda: rango %d de %d (p = %.3f) | %s\n", r_qf, nrow(rk), r_qf / nrow(rk),
            if (r_qf == 1) "DESTACA" else "NO DESTACA"))

# --- Figura -----------------------------------------------------------------------------
corto <- c("41058" = "Andrés Bello, Santiago", "41097" = "Andrés Bello, Viña del Mar", "23047" = "Arturo Prat",
           "18063" = "Católica del Norte", "17034" = "Austral", "13049" = "Concepción", "19090" = "Valparaíso",
           "16039" = "Santiago de Chile", "11037" = "Chile", "12055" = "Pontificia Católica")
stopifnot(all(as.character(qf_cod) %in% names(corto)))
base_fig <- qf %>% arrange(corte0) %>%
  mutate(et = factor(sprintf("%s (corte 2013: %.0f)", corto[as.character(cod)], corte0),
                     levels = sprintf("%s (corte 2013: %.0f)", corto[as.character(cod)], corte0)))
fig <- base_fig %>% select(et, `Parte de la demanda` = demanda_parte, `Parte de los cupos` = cupos_parte) %>%
  pivot_longer(-et, names_to = "parte", values_to = "puntos")
g <- ggplot(fig, aes(puntos, et)) + geom_col(aes(fill = parte), width = 0.65) + geom_vline(xintercept = 0, color = "grey40") +
  geom_point(data = base_fig, aes(total, et, shape = "Alza total"), size = 2.6, color = "black") +
  scale_shape_manual(values = c("Alza total" = 18), name = NULL) +
  scale_fill_manual(values = c("Parte de la demanda" = "#B22222", "Parte de los cupos" = "grey70"), name = NULL) +
  labs(x = "Puntos de corte, 2013 a 2019", y = NULL, title = "El alza del corte de QF: demanda frente a cupos",
       subtitle = sprintf("Diez programas que ya estaban en 2013, del corte más bajo (abajo) al más alto. Promedio: %.1f de demanda, %.1f de cupos",
                          m_dem, m_cup)) +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/descomposicion_corte_qf.png", g, width = 9, height = 5, dpi = 150)
cat("\n[figura] output/figuras/descomposicion_corte_qf.png\n")

saveRDS(list(qf = qf, anual = anual, pool = pool, ranking = rk, s = s, lectura = lectura),
        "data/processed/descomposicion_corte.rds")
cat("[guardado] data/processed/descomposicion_corte.rds\n")
