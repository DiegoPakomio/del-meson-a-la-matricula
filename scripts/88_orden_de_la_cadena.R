# ==============================================================================
# 88_orden_de_la_cadena.R
# El orden de la cadena: año de quiebre de la demanda ("de plan B a plan A"), la
# oferta (instituciones que dictan la carrera) y la matrícula, para las 18 carreras.
#
# Criterio fijado y subido antes de correr: docs/criterio_orden_de_la_cadena.md
# (commit e29bae3). Método idéntico al del hallazgo 1bk (script 87).
#
# Una carrera SIGUE LA CADENA si: (1) los tres quiebres son al alza; (2) los tres
# ocurren en 2015 o después; (3) año demanda <= año oferta <= año matrícula.
# Apoya la cadena si QF la sigue y la siguen a lo más dos carreras en total.
# Secundarios: el corte; si el segundo escalón de "plan A" en 2018-2019 es mecánico.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

qf <- "QUIMICA Y FARMACIA"
cand <- 2010:2018; anios <- 2007:2019; N_POS <- 8

quiebre <- function(y, anio) {
  n <- length(y)
  r <- bind_rows(lapply(cand, function(k) {
    d <- as.integer(anio >= k)
    data.frame(k = k, ssr = sum(resid(lm(y ~ d))^2), salto = mean(y[d == 1]) - mean(y[d == 0]))
  }))
  lw <- -(n - 2) / 2 * log(r$ssr); r$peso <- exp(lw - max(lw)) / sum(exp(lw - max(lw)))
  b <- which.min(r$ssr)
  data.frame(anio_q = r$k[b], salto = r$salto[b], peso = r$peso[b])
}

# --- Series ----------------------------------------------------------------------
dem <- readRDS("data/processed/demre_bateria.rds")$medidas %>% filter(medida == "b") %>%
  transmute(carrera, anio, valor)
carreras <- sort(unique(dem$carrera)); stopifnot(length(carreras) == 18)

ofe <- readRDS("data/processed/panel_matricula_programa_pool18.rds") %>%
  filter(anio %in% anios, n_matricula_nueva > 0) %>%
  count(carrera, anio, name = "valor") %>%
  complete(carrera = carreras, anio = anios, fill = list(valor = 0L)) %>%
  mutate(carrera = unname(carrera), valor = as.numeric(valor))

mat <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") %>%
  filter(carrera %in% carreras, anio %in% anios) %>% transmute(carrera, anio, valor = log(n_matricula_nueva))

# Corte: programas de las universidades con la carrera los 13 años (reglas del script 26).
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
bal <- panel %>% filter(grupo %in% carreras) %>% distinct(grupo, universidad, anio) %>%
  group_by(grupo, universidad) %>% filter(n_distinct(anio) == 13) %>% ungroup() %>% distinct(grupo, universidad)
cor <- panel %>% semi_join(bal, by = c("grupo", "universidad")) %>% filter(!is.na(corte)) %>%
  group_by(carrera = grupo, anio) %>% summarise(valor = mean(corte), .groups = "drop")

series <- bind_rows(dem %>% mutate(eslabon = "demanda"), ofe %>% mutate(eslabon = "oferta"),
                    mat %>% mutate(eslabon = "matricula"), cor %>% mutate(eslabon = "corte"))
stopifnot(all(count(series, eslabon, carrera)$n == 13))

cat("=== Series de QF ===\n")
print(as.data.frame(series %>% filter(carrera == qf) %>% mutate(valor = round(valor, 2)) %>%
                      select(eslabon, anio, valor) %>% pivot_wider(names_from = eslabon, values_from = valor)), row.names = FALSE)

# --- Quiebres: cada carrera menos el promedio de las otras del pool (sin QF para los donantes)
quiebres <- bind_rows(lapply(unique(series$eslabon), function(e) {
  s <- series %>% filter(eslabon == e)
  bind_rows(lapply(carreras, function(c) {
    otras <- if (c == qf) setdiff(carreras, qf) else setdiff(carreras, c(qf, c))
    d <- s %>% group_by(anio) %>% summarise(y = valor[carrera == c] - mean(valor[carrera %in% otras]), .groups = "drop")
    cbind(data.frame(eslabon = e, carrera = c), quiebre(d$y, d$anio))
  }))
}))

tabla <- quiebres %>% select(carrera, eslabon, anio_q, salto) %>%
  pivot_wider(names_from = eslabon, values_from = c(anio_q, salto)) %>%
  mutate(sigue = salto_demanda > 0 & salto_oferta > 0 & salto_matricula > 0 &
           anio_q_demanda >= 2015 & anio_q_oferta >= 2015 & anio_q_matricula >= 2015 &
           anio_q_demanda <= anio_q_oferta & anio_q_oferta <= anio_q_matricula,
         c1_alza = salto_demanda > 0 & salto_oferta > 0 & salto_matricula > 0,
         c2_post = anio_q_demanda >= 2015 & anio_q_oferta >= 2015 & anio_q_matricula >= 2015,
         c3_orden = anio_q_demanda <= anio_q_oferta & anio_q_oferta <= anio_q_matricula) %>%
  arrange(desc(sigue), carrera)

cat("\n=== Año de quiebre y salto por eslabón (cada carrera menos el promedio de las otras) ===\n")
print(as.data.frame(tabla %>% transmute(carrera, dem = anio_q_demanda, ofe = anio_q_oferta, mat = anio_q_matricula,
                                        corte = anio_q_corte, s_dem = round(salto_demanda, 2), s_ofe = round(salto_oferta, 2),
                                        s_mat = round(salto_matricula, 3), s_corte = round(salto_corte, 1),
                                        alza = c1_alza, post2015 = c2_post, orden = c3_orden, sigue)), row.names = FALSE)

m <- sum(tabla$sigue); qf_sigue <- tabla$sigue[tabla$carrera == qf]
lect <- if (!qf_sigue) "NO APOYA" else if (m <= 2) "APOYA LA CADENA" else "DÉBIL"
cat(sprintf("\nCarreras que siguen la cadena: %d de 18 (%s)\n", m, paste(tabla$carrera[tabla$sigue], collapse = ", ")))
cat(sprintf("QF la sigue: %s | p = %d/18 = %.3f | LECTURA: %s\n", qf_sigue, m, m / 18, lect))
if (!qf_sigue) {
  f <- tabla %>% filter(carrera == qf)
  cat("Condiciones de QF: al alza =", f$c1_alza, "| 2015 o después =", f$c2_post, "| en orden =", f$c3_orden, "\n")
}
cat("Carreras que cumplen cada condición por separado: alza", sum(tabla$c1_alza), "| post 2015", sum(tabla$c2_post),
    "| orden", sum(tabla$c3_orden), "\n")
cat("Pesos de los años de QF:\n"); print(as.data.frame(quiebres %>% filter(carrera == qf) %>% mutate(across(c(salto, peso), ~ round(.x, 3)))), row.names = FALSE)

# --- Secundario: el corte ---------------------------------------------------------
fq <- tabla %>% filter(carrera == qf)
cat(sprintf("\n=== Corte de QF: quiebre en %d, salto %+.1f puntos; %s ===\n", fq$anio_q_corte, fq$salto_corte,
            ifelse(fq$salto_corte > 0 && fq$anio_q_corte >= fq$anio_q_demanda,
                   "al alza y no antes de la demanda", "no cumple (baja o antes de la demanda)")))

# --- Secundario: ¿el segundo escalón de "plan A" es mecánico? ----------------------
prog <- panel %>% filter(grupo == qf) %>%
  left_join(bal %>% filter(grupo == qf) %>% mutate(b = TRUE) %>% select(universidad, b), by = "universidad") %>%
  transmute(anio, cod, b = coalesce(b, FALSE))
leer <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*[.]csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cc <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cc <- cc[num(cc) <= N_POS]
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% cc, NA, "NULL"), check.names = FALSE)
  bind_rows(lapply(cc, function(x) data.frame(id = seq_len(nrow(d)), pos = num(x), cod = d[[x]]))) %>%
    filter(!is.na(cod), cod != 0) %>% mutate(anio = y) %>% inner_join(prog, by = c("anio", "cod"))
}
mec <- bind_rows(lapply(anios, function(y) {
  leer(y) %>% group_by(anio, id) %>%
    summarise(lista_bal = any(b), primera_bal = any(b & pos == 1), lista_nueva = any(!b), .groups = "drop") %>%
    filter(lista_bal) %>% group_by(anio) %>%
    summarise(completa = 100 * mean(primera_bal), sin_nuevas = 100 * mean(primera_bal[!lista_nueva]),
              n = n(), n_sin_nuevas = sum(!lista_nueva), .groups = "drop")
}))
chk <- dem %>% filter(carrera == qf) %>% arrange(anio)
stopifnot(max(abs(mec$completa - chk$valor)) < 1e-8)
cat("\n=== 'Plan A' de QF completo y sin quienes listan programas de universidades nuevas ===\n")
print(as.data.frame(mec %>% mutate(across(c(completa, sin_nuevas), ~ round(.x, 2)))), row.names = FALSE)
alza <- function(v) mean(v[mec$anio %in% 2018:2019]) - mean(v[mec$anio %in% 2015:2017])
a_c <- alza(mec$completa); a_s <- alza(mec$sin_nuevas)
cat(sprintf("Alza 2018-2019 frente a 2015-2017: completa %+.2f, sin nuevas %+.2f (razón %.2f) -> %s\n", a_c, a_s, a_s / a_c,
            ifelse(a_s / a_c >= 0.5, "NO ES MECÁNICO", "SOBRE TODO MECÁNICO")))

# --- Figura: año de quiebre por eslabón, QF frente a las otras ------------------------
fig <- quiebres %>% filter(eslabon != "corte") %>%
  mutate(eslabon = factor(eslabon, c("demanda", "oferta", "matricula"), c("Demanda (plan A)", "Oferta (instituciones)", "Matrícula")),
         es_qf = carrera == qf, sube = salto > 0)
g <- ggplot(fig, aes(anio_q, eslabon)) +
  annotate("rect", xmin = 2014.5, xmax = 2018.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_jitter(data = filter(fig, !es_qf), aes(shape = sube), height = 0.18, width = 0.12, color = "grey55", size = 2.2) +
  geom_point(data = filter(fig, es_qf), color = "#B22222", size = 4.5) +
  geom_path(data = filter(fig, es_qf) %>% arrange(eslabon), aes(group = 1), color = "#B22222", linewidth = 0.8) +
  scale_shape_manual(values = c("TRUE" = 16, "FALSE" = 1), labels = c("TRUE" = "Al alza", "FALSE" = "A la baja"), name = NULL) +
  scale_x_continuous(breaks = cand) +
  labs(x = "Año de quiebre estimado (admisión)", y = NULL, title = "El orden de la cadena",
       subtitle = "QF en rojo; las otras 17 carreras en gris. Zona sombreada: 2015 en adelante") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        legend.position = "top", legend.justification = "left")
ggsave("output/figuras/orden_de_la_cadena.png", g, width = 8, height = 4.5, dpi = 150)
cat("\n[figura] output/figuras/orden_de_la_cadena.png\n")

saveRDS(list(series = series, quiebres = quiebres, tabla = tabla, m = m, lectura = lect, mecanico = mec,
             alza = c(completa = a_c, sin_nuevas = a_s)), "data/processed/orden_de_la_cadena.rds")
cat("[guardado] data/processed/orden_de_la_cadena.rds\n")
