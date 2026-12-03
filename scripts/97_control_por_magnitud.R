# ==============================================================================
# 97_control_por_magnitud.R
# Punto 3 de Bordón: el SDID de matrícula del paper con un grupo de control elegido
# por magnitud previa a la ley, en vez del pool congelado de 17.
#
# Criterio fijado y subido antes de correr:
# docs/criterio_control_por_magnitud.md (commit f7bf308).
#
# Candidatas: las 49 carreras (sin QF) con al menos tres universidades en el DEMRE los
# 13 años (script 91). Magnitud 2011-2013 con todos sus programas del DEMRE: (i) razón
# primeras preferencias / cupos; (ii) número de primeras preferencias. Pool = las 17 más
# cercanas a QF en |log magnitud - log magnitud de QF|. Resultado: log matrícula de
# primer año, clasificación genérica; synthdid por defecto, tratamiento 2014, 2007-2019.
# Placebo in-space dentro del pool. QF se distingue si queda 1 o 2 de 18 por |ATT| con
# ajuste previo fuera del tercio peor (rango 13 o peor = no concluyente).
# Se sostiene: en los dos pools; mixto: en uno; no se sostiene: en ninguno.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(synthdid); library(ggplot2)})

QF <- "Química y Farmacia"; anios <- 2007:2019; K <- 17
POOL_PAPER <- c("Medicina", "Odontología", "Derecho", "Ingeniería Comercial", "Ingeniería Civil Industrial",
                "Fonoaudiología", "Terapia Ocupacional", "Medicina Veterinaria", "Arquitectura", "Enfermería",
                "Kinesiología", "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura",
                "Psicología", "Contador Auditor", "Ingeniería en Construcción")

# --- Candidatas y magnitudes ---------------------------------------------------------------
mp <- readRDS("data/processed/mapeo_demre_genericas.rds")
U50 <- mp$cobertura$generica[mp$cobertura$univ_13 >= 3]
stopifnot(length(U50) == 50, QF %in% U50)
cand <- setdiff(U50, QF)

dp <- readRDS("data/processed/demre_panel_programa_2007_2019.rds") |> select(anio, cod, post_primera, cupos)
mag <- mp$mapeo |> filter(anio %in% 2011:2013, !is.na(generica), generica %in% U50) |> distinct(anio, cod, generica) |>
  inner_join(dp, by = c("anio", "cod")) |>
  group_by(generica, anio) |> summarise(pp = sum(post_primera), cupos = sum(cupos, na.rm = TRUE), .groups = "drop") |>
  group_by(generica) |> summarise(razon = mean(pp / cupos), volumen = mean(pp), .groups = "drop")
stopifnot(nrow(mag) == 50, all(is.finite(mag$razon)), all(mag$volumen > 0))
m_qf <- mag |> filter(generica == QF)
cat(sprintf("QF 2011-2013: razón %.3f | volumen %.0f primeras preferencias\n", m_qf$razon, m_qf$volumen))

elegir <- function(var, k) {
  mag |> filter(generica %in% cand) |> mutate(dist = abs(log(.data[[var]]) - log(m_qf[[var]]))) |>
    arrange(dist, generica) |> slice_head(n = k) |> pull(generica)
}

# --- Matrícula genérica (caché del script 80) -------------------------------------------------
gen <- readRDS("data/processed/matricula_genericas_2007_2019.rds") |> complete(generica, anio = anios, fill = list(n = 0L))
qf_gen <- gen |> filter(generica == QF) |> arrange(anio) |> pull(n)
qf_pan <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera == "QUIMICA Y FARMACIA", anio %in% anios) |> arrange(anio) |> pull(n_matricula_nueva)
stopifnot(identical(as.numeric(qf_gen), as.numeric(qf_pan)))
cat("Guarda: serie genérica de QF idéntica al panel del paper.\n")

# --- SDID (funciones de los scripts 19 y 80) ---------------------------------------------------
sdid_gap <- function(est, S) {
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; trt <- nrow(Y)
  sc <- as.numeric(om %*% Y[1:N0, , drop = FALSE])
  gap <- Y[trt, ] - (sc + sum(lam * (Y[trt, 1:T0] - sc[1:T0])))
  yr <- as.integer(colnames(Y))
  list(pre = sqrt(mean(gap[yr <= 2013]^2)), post = sqrt(mean(gap[yr >= 2014]^2)))
}
fit <- function(treated, donors) {
  df <- gen |> filter(generica %in% c(treated, donors), anio %in% anios) |>
    mutate(logm = log(n), treat = as.integer(generica == treated & anio >= 2014))
  stopifnot(all(is.finite(df$logm)), n_distinct(df$generica) == length(donors) + 1)
  S <- panel.matrices(as.data.frame(df), "generica", "anio", "logm", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0); g <- sdid_gap(est, S)
  tibble(carrera = treated, att = as.numeric(est), rmspe_pre = g$pre, cociente = g$post / g$pre)
}
evaluar <- function(pool, etiqueta) {
  r <- bind_rows(fit(QF, pool), bind_rows(lapply(pool, function(u) fit(u, setdiff(pool, u))))) |>
    mutate(rango_att = rank(-abs(att), ties.method = "max"), rango_ajuste = rank(rmspe_pre, ties.method = "max"),
           rango_cociente = rank(-cociente, ties.method = "max"))
  q <- r |> filter(carrera == QF); n <- nrow(r)
  dist <- q$rango_att <= 2 && q$rango_ajuste <= floor(2 * n / 3)
  estado <- if (q$rango_ajuste > floor(2 * n / 3)) "NO CONCLUYENTE (mal ajuste)" else if (q$rango_att <= 2) "SE DISTINGUE" else "NO SE DISTINGUE"
  list(etiqueta = etiqueta, tabla = r, att = q$att, rango = q$rango_att, n = n, ajuste = q$rango_ajuste,
       cociente = q$rango_cociente, distingue = dist, estado = estado, pool = pool)
}
mostrar <- function(e) cat(sprintf("%-38s ATT QF %+.3f | |ATT| %d de %d (p = %.3f) | ajuste %d de %d | cociente %d de %d | %s\n",
                                   e$etiqueta, e$att, e$rango, e$n, e$rango / e$n, e$ajuste, e$n, e$cociente, e$n, e$estado))

# --- Primario ------------------------------------------------------------------------------------
P <- list(razon = evaluar(elegir("razon", K), "Pool por razón (17)"), volumen = evaluar(elegir("volumen", K), "Pool por volumen (17)"))
cat("\n=== Primario ===\n"); invisible(lapply(P, mostrar))
n_dist <- sum(sapply(P, `[[`, "distingue"))
lectura <- c("NO SE SOSTIENE", "MIXTO", "SE SOSTIENE")[n_dist + 1]
cat(sprintf("Referencia del paper: ATT +0,239, 2 de 18.\nLECTURA: %s (se distingue en %d de 2 pools)\n", lectura, n_dist))

# --- Secundario 1: listas -------------------------------------------------------------------------
cat("\n=== Secundario 1: composición de los pools ===\n")
for (v in names(P)) {
  cat(sprintf("\n%s (comparte %d con el pool del paper):\n", P[[v]]$etiqueta, length(intersect(P[[v]]$pool, POOL_PAPER))))
  print(as.data.frame(P[[v]]$tabla |> left_join(mag, by = c("carrera" = "generica")) |> arrange(rango_att) |>
                        transmute(carrera = substr(carrera, 1, 40), razon = round(razon, 2), volumen = round(volumen),
                                  att = round(att, 3), rango_att, rango_ajuste)), row.names = FALSE)
}

# --- Secundarios 2 y 3: otros tamaños y el pool del paper con la clasificación genérica ------------
cat("\n=== Secundario 2: pools de 10 y 25 ===\n")
S2 <- list(evaluar(elegir("razon", 10), "Pool por razón (10)"), evaluar(elegir("volumen", 10), "Pool por volumen (10)"),
           evaluar(elegir("razon", 25), "Pool por razón (25)"), evaluar(elegir("volumen", 25), "Pool por volumen (25)"))
invisible(lapply(S2, mostrar))
cat("\n=== Secundario 3: pool del paper con la clasificación genérica ===\n")
stopifnot(all(POOL_PAPER %in% gen$generica))
S3 <- evaluar(POOL_PAPER, "Pool del paper, genérico (17)"); mostrar(S3)

# --- Figura ---------------------------------------------------------------------------------------
fig <- bind_rows(lapply(c(P, list(paper = S3)), function(e) e$tabla |> mutate(pool = e$etiqueta))) |>
  mutate(pool = factor(pool, c("Pool por razón (17)", "Pool por volumen (17)", "Pool del paper, genérico (17)")),
         es_qf = carrera == QF)
g <- ggplot(fig, aes(att, pool)) +
  geom_vline(xintercept = 0, color = "grey60") +
  geom_jitter(data = filter(fig, !es_qf), height = 0.12, width = 0, color = "grey55", size = 2) +
  geom_point(data = filter(fig, es_qf), color = "#B22222", size = 4) +
  labs(x = "ATT del SDID sobre log de la matrícula de primer año (cada carrera como tratada dentro de su pool)", y = NULL,
       title = "Matrícula de QF frente a controles elegidos por magnitud",
       subtitle = "QF en rojo; en gris, las otras 17 carreras de cada pool como placebos") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/control_por_magnitud.png", g, width = 9, height = 4.2, dpi = 150)
cat("\n[figura] output/figuras/control_por_magnitud.png\n")

saveRDS(list(magnitudes = mag, primario = P, lectura = lectura, tamanos = S2, pool_paper_generico = S3),
        "data/processed/control_por_magnitud.rds")
cat("[guardado] data/processed/control_por_magnitud.rds\n")
