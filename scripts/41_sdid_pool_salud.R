# ==============================================================================
# 41_sdid_pool_salud.R
# ROBUSTEZ: SDID con el pool de donantes PARTIDO en salud y no-salud.
# Responde el comentario #1 de la revisión externa 2026-09-09.
#
# LA OBJECIÓN: estar en el pool no es estar en el contrafactual. En el sintético
# del Cuadro A1 el grueso del peso ω cae en carreras que no son de salud, y
# Enfermería y Fonoaudiología pesan CERO. Entonces un shock sectorial que golpee
# igual a QF y a las carreras de salud, pero no al resto, quedaría PARCIALMENTE
# en la brecha y se leería como efecto de la ley.
#
# EL TEST: reestimar con el pool restringido a donantes de SALUD. Si un auge
# sectorial de salud explicara el resultado, contra ese pool el efecto debería
# encogerse o desaparecer, porque el contrafactual ya incorpora el auge. Se
# estima además el pool complementario (NO salud) como contraste: si ambos
# sub-pools dan magnitudes parecidas, el auge sectorial no es el motor.
#
# QUÉ ES "SALUD": NO es criterio propio. Se usa la clasificación CINE-F 13 de los
# propios microdatos MINEDUC (`cine_f_13_area == "Salud y Bienestar"`), derivada
# del archivo de matrícula, no asignada a mano. Bajo ese estándar quedan 9
# donantes de salud y 8 de no-salud. Medicina Veterinaria cae en "Agricultura,
# Silvicultura, Pesca y Veterinaria" y Psicología en "Ciencias Sociales,
# Periodismo e Información": las dos van al grupo NO salud, aunque un árbitro
# podría discutirlo, así que se reporta también un pool de salud AMPLIO que las
# incluye.
#
# TODO LO DEMÁS ES IDÉNTICO a los scripts 18-19: mismo estimador (synthdid),
# misma ventana 2007-2019, misma transformación log, mismos estimandos
# (2014-2019 primario, 2016-2019 secundario), misma serie tratada.
#
# NO PRE-REGISTRADO: robustez post-hoc, etiquetada como tal. El pool congelado de
# 18 y el estimador siguen siendo los pre-registrados (commit 36cf743).
#
# TECHO DE INFERENCIA: con 9 donantes el placebo in-space tiene piso p = 1/10 =
# 0,10; con 8, piso 1/9 = 0,11. Peor que el 1/18 = 0,056 del pool completo. Eso
# es aritmética del diseño, no un resultado: NO leer un p más alto acá como
# evidencia en contra.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid); library(ggplot2); library(tidyr)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf        <- "QUIMICA Y FARMACIA"
controles <- setdiff(carreras_principal, qf)
stopifnot(length(controles) == 17)

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

# ---- Clasificación de área leída de los microdatos MINEDUC -------------------
clasificar_areas <- function() {
  mapa <- readRDS("data/processed/mapa_glosa_carrera_ampliado.rds")
  f <- list.files("data/raw/mineduc",
                  pattern = "Matr.cula_Ed_Superior_2013_PUBL_MRUN[.]csv$", full.names = TRUE)
  d <- read.csv2(f[1], encoding = "Latin1", stringsAsFactors = FALSE) %>%
    filter(nivel_global == "Pregrado",
           nivel_carrera_1 %in% c("Profesional Con Licenciatura","Profesional Sin Licenciatura")) %>%
    left_join(mapa, by = "nomb_carrera") %>%
    filter(!is.na(carrera), carrera %in% carreras_principal)
  d %>% group_by(carrera) %>%
    summarise(cine13 = names(sort(table(cine_f_13_area), decreasing = TRUE))[1], .groups = "drop")
}

areas <- clasificar_areas()
cat("=== Clasificación CINE-F 13 de las 18 carreras (leída de MINEDUC 2013) ===\n")
print(as.data.frame(areas %>% arrange(cine13, carrera)), row.names = FALSE)

salud       <- setdiff(areas$carrera[areas$cine13 == "Salud y Bienestar"], qf)
no_salud    <- setdiff(controles, salud)
salud_ampl  <- union(salud, c("MEDICINA VETERINARIA", "PSICOLOGIA"))
stopifnot(length(salud) + length(no_salud) == 17)
cat(sprintf("\ndonantes de SALUD (%d): %s\n", length(salud), paste(sort(salud), collapse = ", ")))
cat(sprintf("donantes NO salud (%d): %s\n", length(no_salud), paste(sort(no_salud), collapse = ", ")))

# ---- Utilidades idénticas a los scripts 18-19 -------------------------------
sdid_gap <- function(est, S) {
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; Ntot <- nrow(Y)
  ctrl <- 1:N0; trt <- Ntot
  sc <- as.numeric(om %*% Y[ctrl, , drop = FALSE])
  offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))
  gap <- Y[trt, ] - (sc + offset)
  yr <- as.integer(colnames(Y)); names(gap) <- yr
  list(gap = gap,
       pre_rmspe  = sqrt(mean(gap[yr <= 2013]^2)),
       post_rmspe = sqrt(mean(gap[yr >= 2014]^2)))
}

fit_att <- function(anios, treated, donors) {
  df <- panel %>%
    filter(carrera %in% c(treated, donors), anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == treated & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0)
  g <- sdid_gap(est, S)
  list(att = as.numeric(est), ratio = g$post_rmspe / g$pre_rmspe,
       pre_rmspe = g$pre_rmspe, gap = g$gap, est = est, S = S,
       omega = setNames(as.numeric(attr(est, "weights")$omega), rownames(S$Y)[1:S$N0]))
}

# ---- Estimación y placebo in-space DENTRO de cada sub-pool -------------------
correr <- function(donors, etiqueta, anios, vent) {
  real <- fit_att(anios, qf, donors)
  plac <- lapply(donors, function(d) fit_att(anios, d, setdiff(donors, d)))
  names(plac) <- donors
  att   <- c(QF = real$att,   sapply(plac, `[[`, "att"))
  ratio <- c(QF = real$ratio, sapply(plac, `[[`, "ratio"))
  n <- length(att)
  r_abs   <- sum(abs(att) >= abs(att["QF"]))
  r_ratio <- sum(ratio >= ratio["QF"])
  out <- tibble(pool = etiqueta, ventana = vent, n_donantes = length(donors),
         att = real$att, pct = 100 * (exp(real$att) - 1),
         pre_rmspe = real$pre_rmspe, ratio = real$ratio,
         rank_abs = r_abs, p_abs = r_abs / n,
         rank_ratio = r_ratio, p_ratio = r_ratio / n,
         obj = list(real))
  # el vector de ATT de todos los placebos se devuelve aparte: como columna-lista
  # de un tibble de una fila, bind_rows lo colapsa a su primer elemento
  attr(out, "att_todos") <- sort(att, decreasing = TRUE)
  out
}

pools <- list("completo (17)" = controles, "salud (9)" = salud,
              "no salud (8)"  = no_salud,  "salud amplio (11)" = salud_ampl)

corridas <- c(
  lapply(names(pools), function(p) correr(pools[[p]], p, 2007:2019, "2014-2019")),
  lapply(names(pools), function(p) correr(pools[[p]], p, c(2007:2013, 2016:2019), "2016-2019"))
)
res <- bind_rows(corridas)
placebos <- setNames(lapply(corridas, attr, "att_todos"),
                     paste(res$pool, res$ventana))

cat("\n=== SDID por composición del pool de donantes ===\n")
print(as.data.frame(res %>% select(-obj) %>%
  mutate(att = round(att, 4), pct = round(pct, 1), pre_rmspe = round(pre_rmspe, 4),
         ratio = round(ratio, 2), p_abs = round(p_abs, 3), p_ratio = round(p_ratio, 3))),
  row.names = FALSE)

# ---- Pesos del sintético en el pool de salud --------------------------------
w_salud <- res$obj[[which(res$pool == "salud (9)" & res$ventana == "2014-2019")]]$omega
w_full  <- res$obj[[which(res$pool == "completo (17)" & res$ventana == "2014-2019")]]$omega
cat("\n=== Pesos ω: pool completo vs. pool de salud (2014-2019) ===\n")
comp <- tibble(donante = names(w_full), w_completo = round(as.numeric(w_full), 3)) %>%
  full_join(tibble(donante = names(w_salud), w_salud = round(as.numeric(w_salud), 3)),
            by = "donante") %>%
  mutate(es_salud = donante %in% salud) %>% arrange(desc(w_completo))
print(as.data.frame(comp), row.names = FALSE)
cat(sprintf("\n  peso total en donantes de SALUD dentro del pool completo: %.1f%%\n",
            100 * sum(as.numeric(w_full)[names(w_full) %in% salud])))

# ---- Trayectoria del gap bajo cada pool -------------------------------------
gaps <- bind_rows(lapply(c("completo (17)", "salud (9)", "no salud (8)"), function(p) {
  g <- res$obj[[which(res$pool == p & res$ventana == "2014-2019")]]$gap
  tibble(pool = p, anio = as.integer(names(g)), gap = as.numeric(g))
}))
cat("\n=== Brecha QF menos su sintético, por año ===\n")
print(as.data.frame(gaps %>% pivot_wider(names_from = pool, values_from = gap) %>%
      mutate(across(where(is.numeric), ~round(.x, 3)))), row.names = FALSE)

p <- ggplot(gaps, aes(anio, gap, colour = pool)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
  geom_line(linewidth = 0.7) + geom_point(size = 1.5) +
  scale_colour_manual(values = c("completo (17)" = "#B22222", "salud (9)" = "#2166AC",
                                 "no salud (8)" = "grey55"), name = "Pool de donantes") +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "Brecha en log puntos") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")
ggsave("output/figuras/sdid_pool_salud.png", p, width = 6.5, height = 3.8, dpi = 300)

saveRDS(list(resultados = res %>% select(-obj), placebos = placebos,
             pesos = comp, gaps = gaps,
             salud = salud, no_salud = no_salud),
        "data/processed/sdid_pool_salud.rds")
cat("\n[guardado] data/processed/sdid_pool_salud.rds\n")
cat("[guardado] output/figuras/sdid_pool_salud.png\n")

# ---- Detalle de placebos: quién queda por encima de QF en cada sub-pool ------
sacar <- function(p, v) {
  x <- placebos[[which(res$pool == p & res$ventana == v)]]
  if (is.list(x)) x <- x[[1]]
  data.frame(unidad = names(x), att = round(as.numeric(x), 4))
}
for (p in c("salud (9)", "salud amplio (11)", "no salud (8)")) {
  cat(sprintf("\n=== Unidades por ATT — pool %s, ventana 2014-2019 ===\n", p))
  print(sacar(p, "2014-2019"), row.names = FALSE)
}
