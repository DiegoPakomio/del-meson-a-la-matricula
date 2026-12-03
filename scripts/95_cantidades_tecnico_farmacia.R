# ==============================================================================
# 95_cantidades_tecnico_farmacia.R
# ¿El crecimiento de la matrícula de Técnico en Farmacia (153 en 2013, 844 en 2019)
# es propio de farmacia o parte de una ola de las carreras técnicas de salud?
# Parte (b) del bloque del técnico como termómetro del sector (mapa de rivales).
#
# Criterio fijado y subido antes de correr:
# docs/criterio_cantidades_tecnico_farmacia.md (commit f16089f).
#
# Aceleración = ritmo posterior - ritmo previo del log de la matrícula de primer año,
# con promedios de tres años: antes 2007-2009, base 2011-2013, después 2017-2019.
# Primario: Técnico en Farmacia frente a los 8 técnicos de salud con al menos 50 de
# primer año cada año. Primera de 9 = "propio de farmacia"; si no, "no se distingue".
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

TF <- "Técnico en Farmacia"; anios <- 2007:2019

# --- Matrícula técnica de primer año, con área -------------------------------------------
cols <- c("cat_periodo", "anio_ing_carr_ori", "nivel_global", "nivel_carrera_1", "cod_inst", "tipo_inst_1",
          "area_conocimiento", "area_carrera_generica")
cache <- "data/processed/mineduc_primer_anio_tecnico_area_2007_2019.rds"
if (file.exists(cache)) t <- readRDS(cache) else {
  t <- bind_rows(lapply(anios, function(y) {
    cat("MINEDUC matrícula", y, "\n")
    f <- list.files("data/raw/mineduc", pattern = paste0("Matr.cula_Ed_Superior_", y, "_PUBL_MRUN[.]csv$"), full.names = TRUE)
    hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
    read.csv2(f, colClasses = ifelse(hdr %in% cols, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) |>
      filter(nivel_global == "Pregrado", nivel_carrera_1 == "Técnico de Nivel Superior",
             as.integer(anio_ing_carr_ori) == as.integer(cat_periodo)) |>
      count(anio = as.integer(cat_periodo), area = area_conocimiento, generica = area_carrera_generica,
            cod_inst, tipo_inst_1, name = "n")
  }))
  saveRDS(t, cache)
}
mat <- t |> group_by(area, generica, anio) |> summarise(n = sum(n), inst = n_distinct(cod_inst), .groups = "drop") |>
  complete(nesting(area, generica), anio = anios, fill = list(n = 0L, inst = 0L))
tf_check <- mat |> filter(generica == TF) |> arrange(anio)
stopifnot(identical(as.integer(tf_check$n[tf_check$anio %in% c(2007, 2010, 2013, 2019)]), c(82L, 49L, 153L, 844L)))

minimos <- mat |> group_by(area, generica) |> summarise(min_n = min(n), .groups = "drop")
salud <- c(TF, minimos$generica[minimos$area == "Salud" & minimos$min_n >= 50 & minimos$generica != TF])
todas <- union(TF, minimos$generica[minimos$min_n >= 50])
stopifnot(length(salud) == 9, length(todas) == 67)

# --- Aceleración ---------------------------------------------------------------------------
acel <- function(d, var) {
  d |> mutate(v = log(.data[[var]])) |> group_by(generica) |>
    summarise(antes = mean(v[anio %in% 2007:2009]), base = mean(v[anio %in% 2011:2013]), despues = mean(v[anio %in% 2017:2019]),
              .groups = "drop") |>
    mutate(ritmo_pre = (base - antes) / 4, ritmo_post = (despues - base) / 6, acel = ritmo_post - ritmo_pre,
           crec_post = despues - base) |>
    arrange(desc(acel)) |> mutate(rango = row_number())
}

prim <- acel(mat |> filter(generica %in% salud), "n")
r_tf <- prim$rango[prim$generica == TF]
lectura <- if (r_tf == 1) "PROPIO DE FARMACIA (sin separar auge del sector de desborde desde QF)" else "NO SE DISTINGUE DE LOS TÉCNICOS DE SALUD"
cat("\n=== Primario: aceleración de la matrícula de primer año, 9 técnicos de salud ===\n")
print(as.data.frame(prim |> mutate(across(c(antes, base, despues), ~ round(exp(.x))), across(c(ritmo_pre, ritmo_post, acel, crec_post), ~ round(.x, 3)))),
      row.names = FALSE)
cat(sprintf("\nTécnico en Farmacia: rango %d de 9 | LECTURA: %s\n", r_tf, lectura))

# --- Secundario 1: las 67 carreras técnicas ------------------------------------------------
s1 <- acel(mat |> filter(generica %in% todas), "n")
r1 <- s1$rango[s1$generica == TF]
cat(sprintf("\n=== Secundario 1: entre las 67 carreras técnicas de todas las áreas: rango %d (percentil %.0f) ===\n",
            r1, 100 * (1 - (r1 - 1) / (nrow(s1) - 1))))
print(as.data.frame(head(s1 |> select(generica, acel, crec_post), 8) |> mutate(across(c(acel, crec_post), ~ round(.x, 3)))), row.names = FALSE)

# --- Secundario 2: solo crecimiento posterior ------------------------------------------------
s2 <- prim |> arrange(desc(crec_post)) |> mutate(rango_post = row_number())
cat(sprintf("\n=== Secundario 2: crecimiento posterior (base -> después) sin descontar tendencia: rango %d de 9 ===\n",
            s2$rango_post[s2$generica == TF]))

# --- Secundario 3: titulados ---------------------------------------------------------------
cache_t <- "data/processed/mineduc_titulados_tecnico_2007_2019.rds"
if (file.exists(cache_t)) tit <- readRDS(cache_t) else {
  tc <- c("cat_periodo", "nivel_global", "nivel_carrera_1", "area_generica")
  tit <- bind_rows(lapply(anios, function(y) {
    cat("MINEDUC titulados", y, "\n")
    f <- sprintf("data/raw/mineduc/20250718_Titulados_Ed_Superior_%d_WEB.csv", y)
    hdr <- names(read.csv2(f, nrows = 1, encoding = "UTF-8", check.names = FALSE))
    stopifnot(all(tc %in% hdr))
    read.csv2(f, colClasses = ifelse(hdr %in% tc, "character", "NULL"), encoding = "UTF-8", check.names = FALSE) |>
      filter(nivel_global == "Pregrado", nivel_carrera_1 == "Técnico de Nivel Superior") |>
      count(anio = as.integer(cat_periodo), generica = area_generica, name = "n")
  }))
  saveRDS(tit, cache_t)
}
tit_s <- tit |> filter(generica %in% salud) |> complete(generica = salud, anio = anios, fill = list(n = 0L))
sin_dato <- tit_s |> group_by(generica) |> summarise(ceros = sum(n == 0), .groups = "drop") |> filter(ceros > 0)
if (nrow(sin_dato)) cat("\nTitulados con años en cero (quedan fuera del secundario 3):", paste(sin_dato$generica, collapse = ", "), "\n")
s3 <- acel(tit_s |> filter(!generica %in% sin_dato$generica), "n")
cat("\n=== Secundario 3: titulados, aceleración entre técnicos de salud ===\n")
print(as.data.frame(s3 |> transmute(generica, antes = round(exp(antes)), base = round(exp(base)), despues = round(exp(despues)), acel = round(acel, 3), rango)), row.names = FALSE)

# --- Secundario 4: número de instituciones -------------------------------------------------
s4 <- acel(mat |> filter(generica %in% salud), "inst")
cat("\n=== Secundario 4: instituciones con matrícula de primer año, aceleración entre técnicos de salud ===\n")
print(as.data.frame(s4 |> transmute(generica, antes = round(exp(antes), 1), base = round(exp(base), 1), despues = round(exp(despues), 1), acel = round(acel, 3), rango)), row.names = FALSE)

# --- Secundario 5 y figura: año a año, log respecto de 2013 ---------------------------------
idx <- mat |> filter(generica %in% salud) |> group_by(generica) |> mutate(l = log(n) - log(n[anio == 2013])) |> ungroup()
brecha <- idx |> group_by(anio) |> summarise(tf_menos_mediana = l[generica == TF] - median(l[generica != TF]), .groups = "drop")
cat("\n=== Secundario 5: Técnico en Farmacia menos la mediana de los otros 8 (log, 2013 = 0) ===\n")
print(as.data.frame(brecha |> mutate(tf_menos_mediana = round(tf_menos_mediana, 3))), row.names = FALSE)

g <- ggplot(idx, aes(anio, l, group = generica)) +
  geom_hline(yintercept = 0, color = "grey60") + geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey50") +
  geom_line(data = filter(idx, generica != TF), color = "grey70", linewidth = 0.6) +
  geom_line(data = filter(idx, generica == TF), color = "grey10", linewidth = 1.1) +
  geom_point(data = filter(idx, generica == TF), color = "grey10", size = 1.8) +
  scale_x_continuous(breaks = anios) +
  labs(x = "Año", y = "Log de la matrícula de primer año, 2013 = 0",
       title = "Matrícula de primer año: Técnico en Farmacia frente a los técnicos de salud",
       subtitle = "Técnico en Farmacia en negro; en gris, los otros 8 técnicos de salud con al menos 50 matriculados cada año") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/cantidades_tecnico_farmacia.png", g, width = 9, height = 5, dpi = 150)
cat("\n[figura] output/figuras/cantidades_tecnico_farmacia.png\n")

saveRDS(list(primario = prim, lectura = lectura, todas = s1, titulados = s3, instituciones = s4, brecha = brecha, serie = idx),
        "data/processed/cantidades_tecnico_farmacia.rds")
cat("[guardado] data/processed/cantidades_tecnico_farmacia.rds\n")
