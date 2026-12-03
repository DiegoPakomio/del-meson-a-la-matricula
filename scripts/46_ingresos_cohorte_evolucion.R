# ==============================================================================
# 46_ingresos_cohorte_evolucion.R
# El eslabón de PRECIO con período previo: trayectoria de ingresos de UNA MISMA
# cohorte de titulados, seguida diez años, para las carreras del pool.
#
# FUENTE: base "Estadísticas por Carrera" de mifuturo (data/raw/mifuturo_estadisticas_carrera/,
# descargada del sitio oficial el 2026-09-12 con SHA-256 verificado). Dos ediciones
# traen la columna de evolución a diez años:
#   - edición 2019-2020: cohorte 2008  → años calendario 2009 a 2018 (incluye la reforma en su año 6)
#   - edición 2017-2018: cohortes 2000 y 2001 → años calendario 2001 a 2011 (toda pre-reforma)
# La segunda funciona como COHORTE PLACEBO: recorre los mismos años de experiencia
# laboral sin ninguna reforma en el medio.
#
# MAPEO DE AÑOS (verificado, no supuesto): en las ediciones 2023-2024 y 2025-2026 la
# columna se rotula "cohortes 2014 a 2018" con años "Ingresos al 4° año 2018 ... 2022",
# de modo que el año n de la cohorte c es el año calendario c + n. La nota metodológica
# del buscador 2015-2016 lo confirma (cohorte 2008, 4° año = 2012).
#
# DISEÑO: diferencia triple. (i) QF contra la mediana de las otras carreras, lo que
# neutraliza inflación y ciclo; (ii) segunda mitad de la trayectoria (años 6-10) contra
# la primera (1-5); (iii) cohorte 2008 contra la cohorte placebo, lo que neutraliza el
# perfil de ingresos por experiencia propio de cada carrera.
#
# CRITERIO DE LECTURA, FIJADO ANTES DE CORRER (2026-09-13, acordado con Diego):
#   El hallazgo SE SOSTIENE sólo si se cumplen LAS DOS condiciones:
#     (a) QF queda en el TERCIO ALTO de las carreras por el estimador de diferencia triple; y
#     (b) el rebote de QF queda CLARAMENTE por encima de lo que predice la reversión a la
#         media estimada en la cohorte placebo (residuo positivo y en el tercio alto).
#   Si falla cualquiera de las dos, se reporta NO CONCLUYENTE. No "parcialmente confirmado".
#
# DECLARACIÓN DE HONESTIDAD: el estimador principal y el ranking se calcularon en una
# exploración previa (se vio que QF quedaba 1/17). Lo pre-comprometido es esta batería de
# chequeos, no el estimador. Queda dicho para que nadie lo lea como análisis a ciegas.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

DIR <- "data/raw/mifuturo_estadisticas_carrera"
QF  <- "Química y Farmacia"

# Derecho no está en la edición 2017-2018: el pool comparable son 17 carreras.
POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología",
          "Medicina Veterinaria")

ediciones <- tribble(
  ~cohorte,     ~archivo,                              ~anio_1,
  "2008",       "estadisticas_carrera_2019_2020.xlsx", 2009,
  "2000-2001",  "estadisticas_carrera_2017_2018.xlsx", 2001  # promedio de dos cohortes: los años van de 2001-2010 a 2002-2011
)

# ---- Lectura de la columna de evolución --------------------------------------
leer_evolucion <- function(archivo) {
  x <- suppressMessages(read_excel(file.path(DIR, archivo), sheet = 1,
                                   col_names = FALSE, col_types = "text"))
  nn <- apply(x, 1, function(r) sum(!is.na(r) & r != ""))
  h  <- which(nn >= 5)[1]                      # fila de encabezado de grupo
  g  <- as.character(unlist(x[h, ]))
  for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]   # rellenar celdas combinadas
  s  <- as.character(unlist(x[h + 1, ]))       # sub-encabezado (1er año, 2° año, ...)
  d  <- x[(h + 2):nrow(x), ]

  cols <- which(str_detect(str_replace_na(g, ""), "Evoluci.n de ingresos"))
  stopifnot(length(cols) == 10)
  cg <- which(str_detect(str_replace_na(s, ""), "Carrera gen"))[1]
  ti <- which(str_detect(str_replace_na(s, ""), "Tipo de institu"))[1]

  out <- tibble(carrera = str_squish(str_remove_all(as.character(unlist(d[, cg])), "[*]")),
                tipo    = as.character(unlist(d[, ti])))
  for (k in 1:10) out[[paste0("y", k)]] <- suppressWarnings(as.numeric(unlist(d[, cols[k]])))
  out %>%
    filter(carrera %in% POOL, str_detect(str_replace_na(tipo, ""), "Universidad")) %>%
    select(carrera, starts_with("y"))
}

datos <- lapply(seq_len(nrow(ediciones)), function(i)
  leer_evolucion(ediciones$archivo[i]) %>% mutate(cohorte = ediciones$cohorte[i]))
names(datos) <- ediciones$cohorte

# ---- Chequeos de integridad --------------------------------------------------
cat("=== Cobertura ===\n")
for (n in names(datos)) {
  d <- datos[[n]]
  cat(sprintf("  cohorte %-10s carreras: %2d   faltan del pool: %s   celdas vacías: %d\n",
              n, nrow(d), paste(setdiff(POOL, d$carrera), collapse = ", ") ,
              sum(is.na(as.matrix(d[, paste0("y", 1:10)])))))
}
stopifnot(all(sapply(datos, nrow) == length(POOL)))

# ---- Razón contra la mediana del pool, dejando fuera a la propia carrera -----
# (leave-self-out: indispensable para que el placebo entre carreras sea simétrico)
razones <- function(d, agregador = median) {
  M <- as.matrix(d[, paste0("y", 1:10)]); rownames(M) <- d$carrera
  t(sapply(seq_len(nrow(M)), function(i) M[i, ] / apply(M[-i, , drop = FALSE], 2, agregador,
                                                        na.rm = TRUE))) -> R
  rownames(R) <- d$carrera; R
}
R <- lapply(datos, razones)

cat("\n=== Razón de QF contra la mediana del pool, por año ===\n")
for (n in names(R)) {
  a1 <- ediciones$anio_1[ediciones$cohorte == n]
  cat(sprintf("  cohorte %-10s (%d-%d): %s\n", n, a1, a1 + 9,
              paste(sprintf("%.3f", R[[n]][QF, ]), collapse = " ")))
}

# ---- Estimador principal: diferencia triple ----------------------------------
# cambio = log( promedio de años 6-10 / promedio de años 1-5 ), por carrera y cohorte
cambio <- function(r, ventana_post = 6:10, ventana_pre = 1:5)
  log(rowMeans(r[, ventana_post, drop = FALSE]) / rowMeans(r[, ventana_pre, drop = FALSE]))

did <- function(post = 6:10, agregador = median, pool = POOL) {
  Rl <- lapply(datos, function(d) razones(d %>% filter(carrera %in% pool), agregador))
  c8 <- cambio(Rl[["2008"]], post); c0 <- cambio(Rl[["2000-2001"]], post)
  sort(c8[names(c0)] - c0, decreasing = TRUE)
}

D <- did()
cat("\n=== Estimador principal (diferencia triple), ordenado ===\n")
print(round(D, 3))
rk <- which(names(D) == QF)
cat(sprintf("\n  QF: %+.3f log puntos, rango %d de %d\n", D[QF], rk, length(D)))
cond_a <- rk <= ceiling(length(D) / 3)
cat(sprintf("  CONDICIÓN (a) tercio alto: %s\n", ifelse(cond_a, "SE CUMPLE", "NO SE CUMPLE")))

# ---- CHEQUEO 1: reversión a la media -----------------------------------------
# En la cohorte PLACEBO (sin reforma) se estima cuánto rebota una carrera en función de
# cuánto cayó antes. Ese coeficiente se aplica a la cohorte 2008 y se mira el residuo.
caida  <- function(r) log(r[, 5] / r[, 1])
rebote <- function(r) log(rowMeans(r[, 6:10, drop = FALSE]) / r[, 5])
fit <- lm(rebote(R[["2000-2001"]]) ~ caida(R[["2000-2001"]]))
cat("\n=== CHEQUEO 1: reversión a la media (estimada en la cohorte placebo) ===\n")
cat(sprintf("  rebote = %.3f + %.3f x caída   (R2 = %.2f, n = %d)\n",
            coef(fit)[1], coef(fit)[2], summary(fit)$r.squared, length(rebote(R[["2000-2001"]]))))
pred <- coef(fit)[1] + coef(fit)[2] * caida(R[["2008"]])
resid <- rebote(R[["2008"]]) - pred
resid_ord <- sort(resid, decreasing = TRUE)
cat("\n  Residuos en la cohorte 2008 (rebote observado menos el que predice la reversión):\n")
print(round(resid_ord, 3))
rk_r <- which(names(resid_ord) == QF)
cat(sprintf("\n  QF: caída %+.3f, rebote observado %+.3f, predicho %+.3f, residuo %+.3f (rango %d de %d)\n",
            caida(R[["2008"]])[QF], rebote(R[["2008"]])[QF], pred[QF], resid[QF], rk_r, length(resid_ord)))
cond_b <- resid[QF] > 0 && rk_r <= ceiling(length(resid_ord) / 3)
cat(sprintf("  CONDICIÓN (b) rebote por encima de la reversión: %s\n", ifelse(cond_b, "SE CUMPLE", "NO SE CUMPLE")))

# ---- CHEQUEO 2: año por año --------------------------------------------------
# Diferencia entre cohortes en cada año de experiencia. Si la ruptura arranca ANTES del
# año 6 (2014), no es la reforma.
dif_anual <- log(R[["2008"]]) - log(R[["2000-2001"]][rownames(R[["2008"]]), ])
cat("\n=== CHEQUEO 2: diferencia entre cohortes, año por año ===\n")
cat("  año de experiencia:      ", sprintf("%6d", 1:10), "\n")
cat("  año calendario (coh. 2008)", sprintf("%6d", 2009:2018), "\n")
cat("  QF:                      ", sprintf("%6.2f", dif_anual[QF, ]), "\n")
rk_anual <- sapply(1:10, function(k) rank(-dif_anual[, k], ties.method = "min")[QF])
cat("  rango de QF entre 17:    ", sprintf("%6d", rk_anual), "\n")

# ---- CHEQUEO 3: robustez -----------------------------------------------------
cat("\n=== CHEQUEO 3: robustez del estimador de QF ===\n")
d_sin2014 <- did(post = 7:10)
cat(sprintf("  sin el año 2014 (usa 2015-2018):   %+.3f, rango %d\n",
            d_sin2014[QF], which(names(d_sin2014) == QF)))
d_media <- did(agregador = mean)
cat(sprintf("  con promedio en vez de mediana:    %+.3f, rango %d\n",
            d_media[QF], which(names(d_media) == QF)))
loo <- sapply(setdiff(POOL, QF), function(x) unname(did(pool = setdiff(POOL, x))[QF]))
cat(sprintf("  leave-one-out (16 pools):          rango [%+.3f; %+.3f], mínimo al sacar %s\n",
            min(loo), max(loo), names(which.min(loo))))

# ---- Veredicto ---------------------------------------------------------------
cat("\n=== VEREDICTO SEGÚN EL CRITERIO PRE-COMPROMETIDO ===\n")
cat(sprintf("  (a) tercio alto: %s\n  (b) por encima de la reversión a la media: %s\n",
            ifelse(cond_a, "sí", "no"), ifelse(cond_b, "sí", "no")))
cat(sprintf("  --> %s\n", ifelse(cond_a && cond_b, "SE SOSTIENE", "NO CONCLUYENTE")))

# ---- Figura ------------------------------------------------------------------
fig <- bind_rows(lapply(names(R), function(n) {
  a1 <- ediciones$anio_1[ediciones$cohorte == n]
  as_tibble(R[[n]], rownames = "carrera") %>%
    pivot_longer(-carrera, names_to = "k", values_to = "razon") %>%
    mutate(k = as.integer(str_remove(k, "y")), anio = a1 + k - 1,
           panel = ifelse(n == "2008", sprintf("Cohorte 2008 (%d-%d)", a1, a1 + 9), sprintf("Cohortes 2000-2001 (%d-%d, placebo)", a1, a1 + 9)), es_qf = carrera == QF)
}))
p <- ggplot(fig, aes(anio, razon, group = carrera)) +
  geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
  geom_line(data = ~ filter(.x, !es_qf), colour = "grey75", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, es_qf), colour = "#B22222", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, es_qf), colour = "#B22222", size = 1.4) +
  geom_vline(data = tibble(panel = sprintf("Cohorte 2008 (2009-2018)"), x = 2014),
             aes(xintercept = x), linetype = "dashed", colour = "grey30", linewidth = 0.4) +
  facet_wrap(~ panel, scales = "free_x") +
  labs(x = "Año calendario", y = "Ingreso / mediana de las otras 16 carreras") +
  theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank())
ggsave("output/figuras/ingresos_cohorte_qf_vs_pool.png", p, width = 8, height = 3.6, dpi = 300)

saveRDS(list(datos = datos, razones = R, did = D, residuos = resid, dif_anual = dif_anual,
             criterio = list(tercio_alto = cond_a, sobre_reversion = cond_b),
             loo = loo, sin2014 = d_sin2014, con_media = d_media),
        "data/processed/ingresos_cohorte_evolucion.rds")
cat("\n[guardado] data/processed/ingresos_cohorte_evolucion.rds\n")
cat("[guardado] output/figuras/ingresos_cohorte_qf_vs_pool.png\n")
