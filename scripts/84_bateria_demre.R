# ==============================================================================
# 84_bateria_demre.R
# Batería de demanda con las postulaciones del DEMRE, medidas (b) a (f).
#
# Origen: reunión con Paola Bordón (2026-10-05, docs/decisiones.md §14, punto 1).
# Criterio fijado y subido antes de correr: docs/criterio_bateria_demre.md
# (commit 260f6d4). La medida (a) está en el script 83 y no se rehace.
#
# Reglas comunes: Archivo D 2007-2019, vía regular, primeras 8 posiciones;
# universidades con la carrera en el DEMRE los 13 años; período previo 2007-2014
# y posterior 2015-2019 (las listas de la admisión 2014 se cerraron antes de la
# ley). Prueba: promedio posterior menos previo de cada carrera; rango de QF por
# |diferencia| entre 18, p = rango/18; se distingue si queda 1a o 2a.
#
#  (b) PRINCIPAL. Entre quienes ponen la carrera en su lista, fracción que la pone 1a.
#  (c) Descriptiva. Segunda preferencia de quienes ponen QF 1a, y al revés.
#  (d) Puntaje ponderado promedio de la 1a preferencia de quienes ponen la carrera 1a.
#  (e) Entre los seleccionados en la carrera, fracción que la tenía 1a.
#      Secundaria: lista de espera (estado 25) por cupo.
#  (f) Entre quienes la ponen 1a y no quedan en ella, fracción que la vuelve a poner
#      1a al año siguiente. Solo si ID_aux es estable entre años.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
anios <- 2007:2019
N_POS <- 8
PRE <- 2007:2014; POST <- 2015:2019
SELEC <- 24; ESPERA <- 25

# --- Clasificación de programas (reglas del script 26) -------------------------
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
panel <- panel %>% left_join(bal %>% mutate(en_bal = TRUE), by = c("grupo", "universidad")) %>%
  mutate(en_bal = coalesce(en_bal, FALSE))

# Grupos de la medida (c), para todos los programas del sistema.
salud_pool <- c("ENFERMERIA","KINESIOLOGIA","NUTRICION Y DIETETICA","OBSTETRICIA Y PUERICULTURA",
                "TECNOLOGIA MEDICA","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL")
panel <- panel %>% mutate(grupo_c = case_when(
  grupo %in% qf ~ "Otro programa de QF",
  grepl("^BIOQUIMICA|^QUIMICA|LICENCIATURA EN QUIMICA", cn) ~ "Bioquímica o Química",
  grupo %in% salud_pool ~ "Otra carrera de salud",
  grupo %in% c("MEDICINA", "ODONTOLOGIA") ~ "Medicina u Odontología",
  TRUE ~ "Cualquier otra"))
mapa <- panel %>% select(anio, cod, grupo, en_bal, grupo_c, cupos)

# --- Lectura del Archivo D ------------------------------------------------------
leer <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*\\.csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cod <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cod <- cod[num(cod) <= N_POS]
  est <- grep("^ESTADO_PREF_?[0-9]+$", hdr, value = TRUE);      est <- est[num(est) <= N_POS]
  ptj1 <- grep("^PTJE_PREF_?0?1$", hdr, value = TRUE)
  stopifnot(length(cod) == N_POS, length(est) == N_POS, length(ptj1) == 1, "ID_aux" %in% hdr)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% c("ID_aux", cod, est, ptj1), NA, "NULL"), check.names = FALSE)
  d$id <- seq_len(nrow(d))
  p1 <- as.numeric(d[[ptj1]]); p1[p1 > 1000 & !is.na(p1)] <- p1[p1 > 1000 & !is.na(p1)] / 100; p1[p1 == 0] <- NA
  pick <- function(v, n) v[num(v) == n]
  long <- bind_rows(lapply(1:N_POS, function(n) data.frame(
    id = d$id, pos = n, cod = d[[pick(cod, n)]], estado = d[[pick(est, n)]])))
  long <- long %>% filter(!is.na(cod), cod != 0) %>% mutate(anio = y) %>%
    left_join(mapa, by = c("anio", "cod"))
  list(long = long, pers = data.frame(anio = y, id = d$id, ID_aux = d$ID_aux, ptje1 = p1))
}

datos <- lapply(anios, function(y) { x <- leer(y); cat(y, ": ", nrow(x$pers), " postulantes\n", sep = ""); x })
long <- bind_rows(lapply(datos, `[[`, "long"))
pers <- bind_rows(lapply(datos, `[[`, "pers"))
rm(datos); invisible(gc())

primera <- long %>% filter(pos == 1) %>% select(anio, id, g1 = grupo, bal1 = en_bal, gc1 = grupo_c)

# --- Medidas por carrera y año --------------------------------------------------
lb <- long %>% filter(en_bal, grupo %in% carreras_principal)

# (b) entre quienes listan la carrera (conjunto balanceado), fracción que la pone 1a
m_b <- lb %>% group_by(anio, id, carrera = grupo) %>% summarise(primera = any(pos == 1), .groups = "drop") %>%
  group_by(carrera, anio) %>% summarise(valor = 100 * mean(primera), n = n(), .groups = "drop") %>%
  mutate(medida = "b")

# (d) puntaje de la 1a preferencia de quienes ponen la carrera 1a
m_d <- primera %>% filter(bal1, g1 %in% carreras_principal) %>% left_join(pers, by = c("anio", "id")) %>%
  group_by(carrera = g1, anio) %>% summarise(valor = mean(ptje1, na.rm = TRUE), n = sum(!is.na(ptje1)), .groups = "drop") %>%
  mutate(medida = "d")

# (e) entre los seleccionados en la carrera, fracción que la tenía 1a (cualquier programa de la carrera)
m_e <- lb %>% filter(estado == SELEC) %>% select(anio, id, carrera = grupo) %>% distinct() %>%
  left_join(primera, by = c("anio", "id")) %>%
  group_by(carrera, anio) %>% summarise(valor = 100 * mean(g1 %in% carrera), n = n(), .groups = "drop") %>%
  mutate(medida = "e")

# (e) secundaria: lista de espera por cupo
cup <- panel %>% filter(en_bal, grupo %in% carreras_principal) %>% group_by(carrera = grupo, anio) %>%
  summarise(cupos = sum(cupos), .groups = "drop")
m_e2 <- lb %>% filter(estado == ESPERA) %>% count(carrera = grupo, anio, name = "espera") %>%
  right_join(cup, by = c("carrera", "anio")) %>% mutate(espera = coalesce(espera, 0L)) %>%
  transmute(carrera, anio, valor = espera / cupos, n = cupos, medida = "e2")

# --- (f): estabilidad del identificador y re-postulación -------------------------
ids <- split(pers$ID_aux, pers$anio)
solap <- function(a, b) mean(ids[[as.character(a)]] %in% ids[[as.character(b)]])
s1 <- sapply(2007:2018, function(t) solap(t, t + 1))
s2 <- sapply(2007:2017, function(t) solap(t, t + 2))
s3 <- sapply(2007:2016, function(t) solap(t, t + 3))
cat("\n=== (f) Solapamiento de ID_aux ===\n")
cat("t y t+1:", round(100 * s1, 1), "\n"); cat("t y t+2:", round(100 * s2, 1), "\n"); cat("t y t+3:", round(100 * s3, 1), "\n")
f_ok <- all(s1 >= 0.10 & s1 <= 0.30) && mean(s2) < mean(s1) && mean(s3) < mean(s2)
cat("Condición previa de (f):", ifelse(f_ok, "SE CUMPLE", "NO SE CUMPLE: (f) se descarta"), "\n")

m_f <- NULL
if (f_ok) {
  sel_carrera <- lb %>% filter(estado == SELEC) %>% distinct(anio, id, carrera = grupo)
  prim_bal <- primera %>% filter(bal1, g1 %in% carreras_principal) %>% left_join(pers %>% select(anio, id, ID_aux), by = c("anio", "id"))
  base <- prim_bal %>% rename(carrera = g1) %>%
    anti_join(sel_carrera, by = c("anio", "id", "carrera")) %>% filter(anio <= 2018)
  sig <- prim_bal %>% transmute(anio = anio - 1, ID_aux, carrera = g1, vuelve = TRUE) %>% distinct()
  m_f <- base %>% left_join(sig, by = c("anio", "ID_aux", "carrera")) %>%
    group_by(carrera, anio) %>% summarise(valor = 100 * mean(coalesce(vuelve, FALSE)), n = n(), .groups = "drop") %>%
    mutate(medida = "f")
}

medidas <- bind_rows(m_b, m_d, m_e, m_e2, m_f)
etiq <- c(b = "(b) Fracción que la pone 1a, entre quienes la listan (%)",
          d = "(d) Puntaje de la 1a preferencia (puntos)",
          e = "(e) Seleccionados que la tenían 1a (%)",
          e2 = "(e) Lista de espera por cupo",
          f = "(f) No quedan y la vuelven a poner 1a al año siguiente (%)")

# --- Prueba: promedio posterior menos previo, rango entre 18 --------------------
prueba <- function(m) {
  df <- medidas %>% filter(medida == m)
  stopifnot(n_distinct(df$carrera) == 18)
  post <- if (m == "f") 2015:2018 else POST
  dd <- df %>% group_by(carrera) %>%
    summarise(pre = mean(valor[anio %in% PRE]), post = mean(valor[anio %in% post]), .groups = "drop") %>%
    mutate(dif = post - pre) %>% arrange(desc(abs(dif)))
  r <- which(dd$carrera == qf)
  list(tabla = dd, rango = r, p = r / 18, qf = dd[r, ])
}
res <- lapply(setNames(names(etiq)[names(etiq) %in% unique(medidas$medida)], names(etiq)[names(etiq) %in% unique(medidas$medida)]), prueba)

cat("\n=== Series de QF ===\n")
print(as.data.frame(medidas %>% filter(carrera == qf) %>% mutate(valor = round(valor, 2)) %>%
                      select(medida, anio, valor) %>% pivot_wider(names_from = medida, values_from = valor)), row.names = FALSE)

cat("\n=== Prueba: promedio posterior menos previo, QF entre 18 ===\n")
resumen <- bind_rows(lapply(names(res), function(m) data.frame(
  medida = etiq[[m]], qf_pre = round(res[[m]]$qf$pre, 2), qf_post = round(res[[m]]$qf$post, 2),
  dif = round(res[[m]]$qf$dif, 2), rango = paste0(res[[m]]$rango, "/18"), p = round(res[[m]]$p, 3),
  distingue = res[[m]]$rango <= 2)))
print(resumen, row.names = FALSE)
for (m in names(res)) {
  cat("\n--", etiq[[m]], "--\n")
  print(as.data.frame(res[[m]]$tabla %>% mutate(across(c(pre, post, dif), ~ round(.x, 2)))), row.names = FALSE)
}

# --- (c) De dónde vienen --------------------------------------------------------
orden_c <- c("Otro programa de QF", "Bioquímica o Química", "Otra carrera de salud",
             "Medicina u Odontología", "Cualquier otra", "Sin segunda preferencia")
qf1 <- primera %>% filter(bal1, g1 == qf) %>% select(anio, id)
seg <- long %>% filter(pos == 2) %>% select(anio, id, gc2 = grupo_c)
c1 <- qf1 %>% left_join(seg, by = c("anio", "id")) %>% mutate(gc2 = coalesce(gc2, "Sin segunda preferencia")) %>%
  count(anio, gc2) %>% group_by(anio) %>% mutate(pct = 100 * n / sum(n)) %>% ungroup() %>%
  mutate(periodo = ifelse(anio %in% PRE, "2007-2014", "2015-2019")) %>%
  group_by(periodo, gc2) %>% summarise(pct = mean(pct), .groups = "drop") %>%
  complete(periodo, gc2 = orden_c, fill = list(pct = 0)) %>%
  pivot_wider(names_from = periodo, values_from = pct) %>% mutate(gc2 = factor(gc2, orden_c)) %>% arrange(gc2)
cat("\n=== (c) Segunda preferencia de quienes ponen QF 1a (% promedio de los años) ===\n")
print(as.data.frame(c1 %>% mutate(across(where(is.numeric), ~ round(.x, 1)))), row.names = FALSE)

qf2 <- long %>% filter(pos == 2, en_bal, grupo == qf) %>% select(anio, id)
c2 <- qf2 %>% left_join(primera %>% select(anio, id, gc1), by = c("anio", "id")) %>%
  mutate(gc1 = coalesce(gc1, "Cualquier otra")) %>%
  count(anio, gc1) %>% group_by(anio) %>% mutate(pct = 100 * n / sum(n)) %>% ungroup() %>%
  mutate(periodo = ifelse(anio %in% PRE, "2007-2014", "2015-2019")) %>%
  group_by(periodo, gc1) %>% summarise(pct = mean(pct), .groups = "drop") %>%
  complete(periodo, gc1 = orden_c[1:5], fill = list(pct = 0)) %>%
  pivot_wider(names_from = periodo, values_from = pct) %>% mutate(gc1 = factor(gc1, orden_c)) %>% arrange(gc1)
cat("\n=== (c) Primera preferencia de quienes ponen QF 2a (%) ===\n")
print(as.data.frame(c2 %>% mutate(across(where(is.numeric), ~ round(.x, 1)))), row.names = FALSE)
cat("Quienes ponen QF 2a, por año:", paste(count(qf2, anio)$n, collapse = " "), "\n")

# --- Event-study por medida con banda de placebos (base 2014) -------------------
es <- function(dat, unidad, aa) {
  d <- dat %>% filter(anio %in% aa)
  ts <- setdiff(aa, 2014)
  for (a in ts) d[[paste0("t", a)]] <- as.integer(d$carrera == unidad & d$anio == a)
  b <- coef(lm(as.formula(paste("valor ~ factor(carrera) + factor(anio) +", paste0("t", ts, collapse = " + "))), data = d))
  out <- setNames(rep(0, length(aa)), aa); out[as.character(ts)] <- b[paste0("t", ts)]; out
}
fig <- bind_rows(lapply(names(res), function(m) {
  df <- medidas %>% filter(medida == m); aa <- sort(unique(df$anio))
  q <- es(df, qf, aa)
  pl <- sapply(setdiff(carreras_principal, qf), function(u) es(df %>% filter(carrera != qf), u, aa))
  data.frame(medida = etiq[[m]], anio = aa, qf = q, p10 = apply(pl, 1, quantile, 0.1), p90 = apply(pl, 1, quantile, 0.9))
}))
g <- ggplot(fig, aes(anio)) +
  geom_ribbon(aes(ymin = p10, ymax = p90), fill = "grey85") +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey45") +
  geom_line(aes(y = qf), color = "#B22222", linewidth = 1) + geom_point(aes(y = qf), color = "#B22222", size = 1.6) +
  facet_wrap(~ medida, scales = "free_y", ncol = 2, labeller = label_wrap_gen(45)) +
  scale_x_continuous(breaks = seq(2007, 2019, 3)) +
  labs(x = NULL, y = "Diferencia respecto de 2014",
       title = "Batería de demanda del DEMRE: QF frente al pool",
       subtitle = "QF en rojo; percentiles 10-90 de los placebos en gris. La vertical separa la admisión 2014 de la 2015") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
ggsave("output/figuras/demre_bateria_event_study.png", g, width = 9, height = 8, dpi = 150)
cat("\n[figura] output/figuras/demre_bateria_event_study.png\n")

saveRDS(list(medidas = medidas, resumen = resumen, pruebas = res, origen_qf1 = c1, origen_qf2 = c2,
             solapamiento = list(s1 = s1, s2 = s2, s3 = s3, f_ok = f_ok), event_study = fig),
        "data/processed/demre_bateria.rds")
cat("[guardado] data/processed/demre_bateria.rds\n")
