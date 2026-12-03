# ==============================================================================
# 47_ingreso_4to_anio_horizonte_fijo.R
# El eslabón de PRECIO a HORIZONTE FIJO: ingreso al 4° año de titulación, cohorte por
# cohorte, con DOS observaciones anteriores a la reforma y diez posteriores.
#
# POR QUÉ ES MEJOR QUE EL SCRIPT 46: al fijar el horizonte en el 4° año desaparece el
# perfil de ingresos por experiencia, que es lo que obligaba al diseño de cohorte placebo
# y a la diferencia triple. Acá se compara siempre el mismo punto de la carrera laboral.
#
# FUENTE: base "Estadísticas por Carrera" (data/raw/mifuturo_estadisticas_carrera/,
# descargada del sitio oficial con SHA-256 verificado):
#   - edición 2017-2018, columna de evolución, año 4 de las cohortes 2000-2001 -> ingresos 2004-2005
#   - edición 2019-2020, columna de evolución, año 4 de la cohorte 2008        -> ingreso  2012
#   - ediciones 2020-2021 a 2025-2026, columna "Evolución Ingresos al 4° año"  -> ingresos 2015-2024
# El año n de la cohorte c es el año calendario c+n (rotulado en los propios archivos).
#
# MEDICIÓN: razón entre el ingreso de cada carrera y la MEDIANA de las demás del pool
# (leave-self-out), dentro de cada edición. La razón no depende del deflactor, así que
# ediciones con distinta base monetaria son comparables.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-13):
#   Se sostiene sólo si se cumplen LAS DOS condiciones:
#     (a) la razón de QF en el bloque posterior (2015-2024) queda por encima de AMBAS
#         observaciones previas (2004-2005 y 2012); y
#     (b) el cambio de QF entre el promedio previo y el promedio posterior queda en el
#         TERCIO ALTO de las carreras del pool.
#   Si las dos observaciones previas se contradicen entre sí (una arriba y otra abajo del
#   bloque posterior), el ejercicio se declara NO INFORMATIVO, sin importar el ranking.
#   Chequeo de consistencia: cuando dos ediciones informan el mismo año de ingreso, la razón
#   debe coincidir; si difiere más de 0,05 se reporta como problema de comparabilidad.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

DIR <- "data/raw/mifuturo_estadisticas_carrera"
QF  <- "Química y Farmacia"

# Derecho no está en la edición 2017-2018; se usa el mismo pool de 17 que el script 46.
POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología",
          "Medicina Veterinaria")

archivos <- c("estadisticas_carrera_2017_2018.xlsx", "estadisticas_carrera_2019_2020.xlsx",
              "estadisticas_carrera_2020_2021.xlsx", "estadisticas_carrera_2021_2022.xlsx",
              "estadisticas_carrera_2022_2023.xlsx", "estadisticas_carrera_2023_2024.xlsx",
              "estadisticas_carrera_2025_2026.xlsx")

# ---- Lectura: devuelve carrera x año de ingreso al 4° año --------------------
leer <- function(archivo) {
  x <- suppressMessages(read_excel(file.path(DIR, archivo), sheet = 1,
                                   col_names = FALSE, col_types = "text"))
  nn <- apply(x, 1, function(r) sum(!is.na(r) & r != ""))
  h  <- which(nn >= 5)[1]
  g  <- as.character(unlist(x[h, ]))
  for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]
  s  <- as.character(unlist(x[h + 1, ]))
  d  <- x[(h + 2):nrow(x), ]
  cg <- which(str_detect(str_replace_na(s, ""), "Carrera gen"))[1]
  ti <- which(str_detect(str_replace_na(s, ""), "Tipo de institu"))[1]

  cols_4 <- which(str_detect(str_replace_na(g, ""), "Evoluci.n Ingresos al 4"))
  if (length(cols_4)) {                       # ediciones nuevas: ya vienen por año calendario
    anios <- as.integer(str_extract(s[cols_4], "20[0-9]{2}"))
  } else {                                    # ediciones viejas: trayectoria 1er a 10° año
    cols_ev <- which(str_detect(str_replace_na(g, ""), "Evoluci.n de ingresos"))
    stopifnot(length(cols_ev) == 10)
    coh <- as.integer(str_extract_all(g[cols_ev[1]], "20[0-9]{2}|19[0-9]{2}")[[1]])
    cols_4 <- cols_ev[4]                      # año 4 de la cohorte
    anios  <- min(coh) + 4                    # cohorte 2000 -> 2004; cohorte 2008 -> 2012
    if (length(coh) > 1) attr(anios, "rango") <- paste0(min(coh) + 4, "-", max(coh) + 4)
  }
  stopifnot(!anyNA(anios))

  out <- tibble(carrera = str_squish(str_remove_all(as.character(unlist(d[, cg])), "[*]")),
                tipo    = as.character(unlist(d[, ti])))
  for (k in seq_along(cols_4))
    out[[as.character(anios[k])]] <- suppressWarnings(as.numeric(unlist(d[, cols_4[k]])))
  out %>%
    filter(carrera %in% POOL, str_detect(str_replace_na(tipo, ""), "Universidad")) %>%
    select(-tipo) %>%
    pivot_longer(-carrera, names_to = "anio", values_to = "ingreso") %>%
    mutate(anio = as.integer(anio), edicion = str_remove_all(archivo, "estadisticas_carrera_|[.]xlsx"))
}

crudo <- bind_rows(lapply(archivos, leer))

cat("=== Cobertura por edición ===\n")
print(as.data.frame(crudo %>% group_by(edicion) %>%
  summarise(anios = paste(range(anio), collapse = "-"), n_anios = n_distinct(anio),
            carreras = n_distinct(carrera), vacios = sum(is.na(ingreso)), .groups = "drop")))

# ---- Razón contra la mediana de las demás, dentro de cada edición ------------
razon <- crudo %>% group_by(edicion, anio) %>%
  mutate(mediana_resto = sapply(seq_along(ingreso), function(i) median(ingreso[-i], na.rm = TRUE)),
         razon = ingreso / mediana_resto) %>% ungroup()

# ---- Chequeo de consistencia entre ediciones ---------------------------------
dup <- razon %>% filter(carrera == QF) %>% group_by(anio) %>%
  summarise(n_ed = n(), min = min(razon), max = max(razon), dif = max(razon) - min(razon), .groups = "drop") %>%
  filter(n_ed > 1)
cat("\n=== Consistencia: años informados por más de una edición (razón de QF) ===\n")
print(as.data.frame(dup %>% mutate(across(c(min, max, dif), ~ round(.x, 3)))))
problema <- any(dup$dif > 0.05)
cat(sprintf("  máxima discrepancia: %.3f -> %s\n", ifelse(nrow(dup), max(dup$dif), 0),
            ifelse(problema, "PROBLEMA de comparabilidad", "aceptable")))

# ---- Serie: se conserva la edición más reciente para cada año ----------------
serie <- razon %>% group_by(carrera, anio) %>%
  slice_max(edicion, n = 1, with_ties = FALSE) %>% ungroup()

q <- serie %>% filter(carrera == QF) %>% arrange(anio)
cat("\n=== Razón de QF contra la mediana del pool, ingreso al 4° año ===\n")
print(as.data.frame(q %>% transmute(anio, razon = round(razon, 3), edicion)))

pre  <- q %>% filter(anio <= 2014); post <- q %>% filter(anio >= 2015)
cat(sprintf("\n  previos: %s\n  posteriores: promedio %.3f (mínimo %.3f, máximo %.3f)\n",
            paste(sprintf("%d = %.3f", pre$anio, pre$razon), collapse = "; "),
            mean(post$razon), min(post$razon), max(post$razon)))

cond_a <- all(min(post$razon) > pre$razon)
contradictorio <- (max(pre$razon) > mean(post$razon)) && (min(pre$razon) < mean(post$razon))
cat(sprintf("  CONDICIÓN (a) el bloque posterior supera a AMBOS previos: %s\n",
            ifelse(cond_a, "SE CUMPLE", "NO SE CUMPLE")))
cat(sprintf("  ¿observaciones previas contradictorias?: %s\n", ifelse(contradictorio, "SÍ -> NO INFORMATIVO", "no")))

# ---- Cambio pre-post por carrera y ranking de QF -----------------------------
cambio <- serie %>% mutate(bloque = ifelse(anio <= 2014, "pre", "post")) %>%
  group_by(carrera, bloque) %>% summarise(m = mean(razon, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = bloque, values_from = m) %>%
  mutate(cambio_log = log(post / pre)) %>% arrange(desc(cambio_log))
cat("\n=== Cambio pre-post de la razón, por carrera (log) ===\n")
print(as.data.frame(cambio %>% mutate(across(where(is.numeric), ~ round(.x, 3)))))
rk <- which(cambio$carrera == QF)
cond_b <- rk <= ceiling(nrow(cambio) / 3)
cat(sprintf("\n  QF: %+.3f, rango %d de %d -> CONDICIÓN (b) tercio alto: %s\n",
            cambio$cambio_log[rk], rk, nrow(cambio), ifelse(cond_b, "SE CUMPLE", "NO SE CUMPLE")))

# ---- Ranking de QF año a año -------------------------------------------------
rk_anual <- serie %>% group_by(anio) %>%
  summarise(rank_qf = rank(-razon, ties.method = "min")[carrera == QF],
            n = n(), .groups = "drop")
cat("\n=== Rango de QF por año ===\n"); print(as.data.frame(rk_anual))

# ---- Veredicto ---------------------------------------------------------------
cat("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO ===\n")
if (contradictorio) {
  cat("  --> NO INFORMATIVO (las dos observaciones previas se contradicen)\n")
} else {
  cat(sprintf("  (a) supera a ambos previos: %s\n  (b) tercio alto: %s\n  --> %s\n",
              ifelse(cond_a, "sí", "no"), ifelse(cond_b, "sí", "no"),
              ifelse(cond_a && cond_b, "SE SOSTIENE", "NO CONCLUYENTE")))
}

# ---- Figura ------------------------------------------------------------------
p <- ggplot(serie, aes(anio, razon, group = carrera)) +
  geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2014, linetype = "dashed", colour = "grey30", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, carrera != QF), colour = "grey75", linewidth = 0.4) +
  geom_point(data = ~ filter(.x, carrera != QF), colour = "grey75", size = 0.7) +
  geom_line(data = ~ filter(.x, carrera == QF), colour = "#B22222", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, carrera == QF), colour = "#B22222", size = 1.6) +
  scale_x_continuous(breaks = sort(unique(serie$anio))) +
  labs(x = "Año en que se mide el ingreso (4° año de titulación)",
       y = "Ingreso / mediana de las otras 16 carreras") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figuras/ingreso_4to_anio_qf_vs_pool.png", p, width = 7.5, height = 4, dpi = 300)

saveRDS(list(crudo = crudo, serie = serie, qf = q, cambio = cambio, rank_anual = rk_anual,
             consistencia = dup,
             criterio = list(supera_ambos_previos = cond_a, tercio_alto = cond_b,
                             contradictorio = contradictorio)),
        "data/processed/ingreso_4to_anio_horizonte_fijo.rds")
cat("\n[guardado] data/processed/ingreso_4to_anio_horizonte_fijo.rds\n")
cat("[guardado] output/figuras/ingreso_4to_anio_qf_vs_pool.png\n")
