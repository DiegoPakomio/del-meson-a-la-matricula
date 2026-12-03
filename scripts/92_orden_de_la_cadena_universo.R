# ==============================================================================
# 92_orden_de_la_cadena_universo.R
# Prueba C: el orden de la cadena (especificación congelada de 1bm, oferta en log)
# sobre las 50 carreras del universo del script 80 con al menos tres universidades
# en el DEMRE los 13 años (asignación del script 91).
#
# Criterio fijado y subido antes de correr:
# docs/criterio_orden_de_la_cadena_universo.md (commit b92c6da).
# Apoya la cadena si QF la sigue y la siguen a lo más 5 de las 50 (p <= 0,10).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

qf_g <- "Química y Farmacia"
anios <- 2007:2019; cand <- 2010:2018; N_POS <- 8
niveles_validos <- c("Profesional Con Licenciatura", "Profesional Sin Licenciatura")

mp <- readRDS("data/processed/mapeo_demre_genericas.rds")
cober <- mp$cobertura
U50 <- cober$generica[cober$univ_13 >= 3]; U32 <- cober$generica[cober$univ_13 >= 5]
stopifnot(length(U50) == 50, qf_g %in% U50, qf_g %in% U32)
cat(sprintf("Universo: %d carreras (secundario: %d)\n", length(U50), length(U32)))

# --- Demanda: "plan A" con la asignación genérica ------------------------------------
bal <- mp$mapeo %>% filter(generica %in% U50) %>% distinct(generica, u, anio) %>%
  group_by(generica, u) %>% filter(n_distinct(anio) == 13) %>% ungroup() %>% distinct(generica, u)
prog_bal <- mp$mapeo %>% semi_join(bal, by = c("generica", "u")) %>% distinct(anio, cod, generica)
stopifnot(nrow(prog_bal) == nrow(distinct(prog_bal, anio, cod)))   # cada programa, una sola carrera

leer <- function(y) {
  csv <- list.files(file.path("data/raw/demre", y), pattern = "^ArchivoD.*[.]csv$", full.names = TRUE)
  hdr <- names(read.csv2(csv, nrows = 1, check.names = FALSE))
  num <- function(v) as.integer(str_extract(v, "[0-9]+$"))
  cc <- grep("^COD_CARRERA_PREF_?[0-9]+$", hdr, value = TRUE); cc <- cc[num(cc) <= N_POS]
  stopifnot(length(cc) == N_POS)
  d <- read.csv2(csv, colClasses = ifelse(hdr %in% cc, NA, "NULL"), check.names = FALSE)
  bind_rows(lapply(cc, function(x) data.frame(id = seq_len(nrow(d)), pos = num(x), cod = d[[x]]))) %>%
    filter(!is.na(cod), cod != 0) %>% mutate(anio = y) %>% inner_join(prog_bal, by = c("anio", "cod"))
}
dem <- bind_rows(lapply(anios, function(y) {
  cat("DEMRE", y, "\n")
  leer(y) %>% group_by(anio, id, generica) %>% summarise(primera = any(pos == 1), .groups = "drop") %>%
    group_by(carrera = generica, anio) %>% summarise(valor = 100 * mean(primera), .groups = "drop")
}))

# --- Oferta y matrícula: MINEDUC, primer año, clasificación genérica -------------------
cols <- c("cat_periodo", "anio_ing_carr_ori", "nivel_global", "nivel_carrera_1", "cod_inst", "area_carrera_generica")
cache <- "data/processed/mineduc_primer_anio_generica_inst_2007_2019.rds"
if (file.exists(cache)) mi <- readRDS(cache) else {
  mi <- bind_rows(lapply(anios, function(y) {
    cat("MINEDUC", y, "\n")
    f <- list.files("data/raw/mineduc", pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN[.]csv$"), full.names = TRUE)
    hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
    read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) %>%
      filter(nivel_global == "Pregrado", nivel_carrera_1 %in% niveles_validos,
             as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) %>%
      count(anio = as.integer(cat_periodo), generica = area_carrera_generica, cod_inst, name = "n")
  }))
  saveRDS(mi, cache)
}
ofe <- mi %>% filter(generica %in% U50) %>% group_by(carrera = generica, anio) %>%
  summarise(valor = log(n_distinct(cod_inst)), .groups = "drop")
mat <- mi %>% filter(generica %in% U50) %>% group_by(carrera = generica, anio) %>%
  summarise(valor = log(sum(n)), .groups = "drop")

series <- bind_rows(dem %>% mutate(eslabon = "demanda"), ofe %>% mutate(eslabon = "oferta"),
                    mat %>% mutate(eslabon = "matricula"))
stopifnot(all(count(series, eslabon, carrera)$n == 13), n_distinct(series$carrera) == 50)

# --- Guardas: QF idéntica a los scripts 84 y 88 ------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series %>% filter(carrera == "QUIMICA Y FARMACIA")
g_dem <- max(abs(dem$valor[dem$carrera == qf_g] - s88$valor[s88$eslabon == "demanda"][order(s88$anio[s88$eslabon == "demanda"])]))
g_ofe <- max(abs(exp(ofe$valor[ofe$carrera == qf_g]) - s88$valor[s88$eslabon == "oferta"][order(s88$anio[s88$eslabon == "oferta"])]))
g_mat <- max(abs(mat$valor[mat$carrera == qf_g] - s88$valor[s88$eslabon == "matricula"][order(s88$anio[s88$eslabon == "matricula"])]))
cat(sprintf("Guardas QF (diferencia máxima): demanda %.2e, oferta %.2e, matrícula %.2e\n", g_dem, g_ofe, g_mat))
stopifnot(g_dem < 1e-8, g_ofe < 1e-8, g_mat < 1e-8)

# --- Prueba ----------------------------------------------------------------------------
quiebre <- function(y, anio) {
  n <- length(y)
  r <- bind_rows(lapply(cand, function(k) {
    d <- as.integer(anio >= k)
    data.frame(k = k, ssr = sum(resid(lm(y ~ d))^2), salto = mean(y[d == 1]) - mean(y[d == 0]))
  }))
  lw <- -(n - 2) / 2 * log(r$ssr); r$peso <- exp(lw - max(lw)) / sum(exp(lw - max(lw)))
  b <- which.min(r$ssr); data.frame(anio_q = r$k[b], salto = r$salto[b], peso = r$peso[b])
}
prueba <- function(universo) {
  s <- series %>% filter(carrera %in% universo)
  q <- bind_rows(lapply(c("demanda", "oferta", "matricula"), function(e) {
    se <- s %>% filter(eslabon == e)
    bind_rows(lapply(universo, function(c) {
      otras <- if (c == qf_g) setdiff(universo, qf_g) else setdiff(universo, c(qf_g, c))
      d <- se %>% group_by(anio) %>% summarise(y = valor[carrera == c] - mean(valor[carrera %in% otras]), .groups = "drop")
      cbind(data.frame(eslabon = e, carrera = c), quiebre(d$y, d$anio))
    }))
  }))
  t <- q %>% select(carrera, eslabon, anio_q, salto) %>% pivot_wider(names_from = eslabon, values_from = c(anio_q, salto)) %>%
    mutate(alza = salto_demanda > 0 & salto_oferta > 0 & salto_matricula > 0,
           post2015 = anio_q_demanda >= 2015 & anio_q_oferta >= 2015 & anio_q_matricula >= 2015,
           orden = anio_q_demanda <= anio_q_oferta & anio_q_oferta <= anio_q_matricula,
           sigue = alza & post2015 & orden)
  m <- sum(t$sigue); qs <- t$sigue[t$carrera == qf_g]
  list(q = q, t = t, m = m, qf = qs, n = length(universo),
       lectura = if (!qs) "NO APOYA" else if (m <= 5) "APOYA LA CADENA" else "DÉBIL")
}

r50 <- prueba(U50); r32 <- prueba(U32)

cat("\n=== Prueba C, 50 carreras ===\n")
print(as.data.frame(r50$t %>% arrange(desc(sigue), desc(alza), carrera) %>%
                      transmute(carrera = substr(carrera, 1, 42), dem = anio_q_demanda, ofe = anio_q_oferta, mat = anio_q_matricula,
                                s_dem = round(salto_demanda, 2), s_ofe = round(salto_oferta, 3), s_mat = round(salto_matricula, 3),
                                alza, post2015, orden, sigue)), row.names = FALSE)
cat(sprintf("\nSiguen la cadena: %d de 50 (%s)\n", r50$m, paste(r50$t$carrera[r50$t$sigue], collapse = ", ")))
cat(sprintf("QF la sigue: %s | p = %d/50 = %.3f | LECTURA: %s\n", r50$qf, r50$m, r50$m / 50, r50$lectura))
f <- r50$t %>% filter(carrera == qf_g)
cat("Condiciones de QF: al alza =", f$alza, "| 2015 o después =", f$post2015, "| en orden =", f$orden, "\n")
cat("Años de QF: demanda", f$anio_q_demanda, "| oferta", f$anio_q_oferta, "| matrícula", f$anio_q_matricula, "\n")
cat("Cumplen cada condición: alza", sum(r50$t$alza), "| post 2015", sum(r50$t$post2015), "| orden", sum(r50$t$orden), "\n")

cat(sprintf("\n=== Secundario, 32 carreras con al menos cinco universidades: siguen %d (%s) | QF la sigue: %s | %s ===\n",
            r32$m, paste(r32$t$carrera[r32$t$sigue], collapse = ", "), r32$qf, r32$lectura))

# --- Figura -------------------------------------------------------------------------------
fig <- r50$q %>% mutate(eslabon = factor(eslabon, c("demanda", "oferta", "matricula"),
                                         c("Demanda (plan A)", "Oferta (log instituciones)", "Matrícula")),
                        es_qf = carrera == qf_g, sube = salto > 0)
g <- ggplot(fig, aes(anio_q, eslabon)) +
  annotate("rect", xmin = 2014.5, xmax = 2018.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_jitter(data = filter(fig, !es_qf), aes(shape = sube), height = 0.22, width = 0.15, color = "grey55", size = 1.8) +
  geom_point(data = filter(fig, es_qf), color = "#B22222", size = 4.5) +
  geom_path(data = filter(fig, es_qf) %>% arrange(eslabon), aes(group = 1), color = "#B22222", linewidth = 0.8) +
  scale_shape_manual(values = c("TRUE" = 16, "FALSE" = 1), labels = c("TRUE" = "Al alza", "FALSE" = "A la baja"), name = NULL) +
  scale_x_continuous(breaks = cand) +
  labs(x = "Año de quiebre estimado (admisión)", y = NULL, title = "El orden de la cadena en 50 carreras",
       subtitle = "QF en rojo; las otras 49 en gris; sombreado: desde 2015") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        legend.position = "top", legend.justification = "left")
ggsave("output/figuras/orden_de_la_cadena_universo.png", g, width = 8, height = 4.5, dpi = 150)
cat("\n[figura] output/figuras/orden_de_la_cadena_universo.png\n")

saveRDS(list(series = series, r50 = r50, r32 = r32), "data/processed/orden_de_la_cadena_universo.rds")
cat("[guardado] data/processed/orden_de_la_cadena_universo.rds\n")
