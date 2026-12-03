# ==============================================================================
# replicacion_statspai/01_exportar_insumos.R
# Exporta a CSV los insumos y los resultados originales de las estimaciones principales, para replicarlas con
# StatsPAI (02_replicar_statspai.py). Solo lee data/processed: no modifica scripts, datos ni resultados existentes.
#
#  A. SDID por eslabón en el pool de 18 (script 118, regla de 1cd/1ch): demanda desde 2015; programas y matrícula
#     desde 2018. QF con los 17 de donantes y cada placebo con los otros 16 (QF fuera).
#  B. Lo mismo en el universo de 50 (script 113).
#  C. Control sintético con intercepto en el pool (script 115): synthdid con eta.omega = 1e-6, intercepto en omega
#     y lambda = 1/T0.
#  D. Event study de la matrícula en el pool, base 2017 (script 112): plm within con efectos de carrera, factor(anio)
#     y dummies QF x año; varianza iid y agrupada por carrera (Arellano, HC1).
#  E. Elasticidades de la matrícula y de las primeras preferencias al ingreso publicado (scripts 70 y 71): lm con
#     dummies de carrera y año, y primeras diferencias con dummies de año; vcovCL por carrera (HC1).
# Los originales salen de los .rds guardados; D y E se reestiman con el mismo código para obtener el error estándar,
# N y R², y una guarda exige que el coeficiente coincida con el guardado.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(plm); library(sandwich); library(lmtest)})
out <- "replicacion_statspai"
dir.create(file.path(out, "insumos"), showWarnings = FALSE, recursive = TRUE)
dir.create(file.path(out, "originales"), showWarnings = FALSE, recursive = TRUE)
w <- function(x, f) write.csv(x, file.path(out, f), row.names = FALSE, fileEncoding = "UTF-8")

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
ANIOS <- 2007:2019

# --- A y C: insumos del pool ------------------------------------------------------------------------
s88 <- readRDS("data/processed/orden_de_la_cadena.rds")$series
Pp <- readRDS("data/processed/cadena_universo_programas.rds")$series_programas_pool
pool_df <- bind_rows(
  s88 |> filter(eslabon == "demanda") |> transmute(eslabon = "demanda", carrera, anio, valor),
  Pp |> transmute(eslabon = "programas", carrera, anio, valor = log(prog)),
  s88 |> filter(eslabon == "matricula") |> transmute(eslabon = "matricula", carrera, anio, valor))
stopifnot(nrow(pool_df) == 3 * 18 * 13, all(is.finite(pool_df$valor)))
w(pool_df, "insumos/pool_eslabones.csv")

orig_sdid <- function(E, esl) data.frame(eslabon = esl, carrera = names(E[[esl]]$ef), att = unname(E[[esl]]$ef),
                                         pre = unname(E[[esl]]$pre))
E118 <- readRDS("data/processed/cadena_programas_falsificacion.rds")$E
w(bind_rows(lapply(c("demanda", "programas", "matricula"), orig_sdid, E = E118)), "originales/sdid_pool.csv")
E115 <- readRDS("data/processed/cadena_estimador_y_sin_cada_carrera.rds")$sc_int
w(bind_rows(lapply(c("demanda", "programas", "matricula"), orig_sdid, E = E115)), "originales/sc_int_pool.csv")

# --- B: universo de 50 -------------------------------------------------------------------------------
su <- readRDS("data/processed/orden_de_la_cadena_universo.rds")$series
cu <- readRDS("data/processed/cadena_universo_programas.rds")
uni_df <- bind_rows(
  su |> filter(eslabon == "demanda") |> transmute(eslabon = "demanda", carrera, anio, valor),
  cu$series_programas |> transmute(eslabon = "programas", carrera, anio, valor),
  su |> filter(eslabon == "matricula") |> transmute(eslabon = "matricula", carrera, anio, valor))
stopifnot(nrow(uni_df) == 3 * 50 * 13, all(is.finite(uni_df$valor)))
w(uni_df, "insumos/universo_eslabones.csv")
w(bind_rows(lapply(c("demanda", "programas", "matricula"), orig_sdid, E = cu$EU)), "originales/sdid_universo.csv")

# --- D: event study base 2017 --------------------------------------------------------------------------
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera %in% pool, anio %in% ANIOS) |> mutate(carrera = unname(carrera), logm = log(n_matricula_nueva))
stopifnot(nrow(panel) == 18 * 13)
w(panel |> select(carrera, anio, logm), "insumos/panel_event_study.csv")
qf <- pool[1]; base <- 2017; yrs <- setdiff(ANIOS, base); vn <- paste0("d", yrs)
d <- panel |> mutate(tr = as.integer(carrera == qf))
for (a in yrs) d[[paste0("d", a)]] <- d$tr * as.integer(d$anio == a)
f <- as.formula(paste("logm ~", paste(vn, collapse = " + "), "+ factor(anio)"))
m <- plm(f, data = pdata.frame(d, index = c("carrera", "anio")), model = "within", effect = "individual")
guardado <- readRDS("data/processed/cadena_calendario_honestdid.rds")$event_study
stopifnot(max(abs(coef(m)[vn] - guardado$qf[guardado$anio != base])) < 1e-10)
V_iid <- vcov(m); V_cl <- plm::vcovHC(m, method = "arellano", type = "HC1", cluster = "group")
lsdv <- lm(as.formula(paste("logm ~", paste(vn, collapse = " + "), "+ factor(anio) + factor(carrera)")), data = d)
stopifnot(max(abs(coef(lsdv)[vn] - coef(m)[vn])) < 1e-10)
w(data.frame(termino = vn, anio = yrs, coef = unname(coef(m)[vn]), se_iid = sqrt(diag(V_iid)[vn]),
             se_agrupada = sqrt(diag(V_cl)[vn]), n = nobs(m), df_resid = df.residual(m),
             r2_within = unname(summary(m)$r.squared["rsq"]), r2_lsdv = summary(lsdv)$r.squared),
  "originales/event_study.csv")

# --- E: elasticidades ----------------------------------------------------------------------------------
elas <- function(rds, y, t_anio, nombre) {
  x <- readRDS(rds); p <- x$panel
  w(p |> transmute(generica, anio_t = .data[[t_anio]], l_ing, l_y = .data[[y]]), paste0("insumos/panel_", nombre, ".csv"))
  m1 <- lm(as.formula(paste(y, "~ l_ing + carrera + anio")), data = p)
  c1 <- coeftest(m1, vcov = vcovCL, cluster = ~ carrera)
  stopifnot(abs(c1["l_ing", 1] - x$principal[["beta"]]) < 1e-10, abs(c1["l_ing", 2] - x$principal[["se"]]) < 1e-10)
  dy <- sub("^l_", "d_", y)
  dd <- p |> arrange(generica, .data[[t_anio]]) |> group_by(generica) |>
    mutate(!!dy := .data[[y]] - dplyr::lag(.data[[y]]), d_ing = l_ing - dplyr::lag(l_ing)) |>  # plm enmascara lag
    ungroup() |> filter(!is.na(.data[[dy]]))
  m2 <- lm(as.formula(paste(dy, "~ d_ing + anio")), data = dd)
  c2 <- coeftest(m2, vcov = vcovCL, cluster = ~ carrera)
  stopifnot(abs(c2["d_ing", 1] - x$diferencias[["beta"]]) < 1e-10, abs(c2["d_ing", 2] - x$diferencias[["se"]]) < 1e-10)
  G1 <- n_distinct(p$carrera); G2 <- n_distinct(dd$carrera)
  data.frame(estimacion = paste(nombre, c("efectos fijos", "primeras diferencias")),
             coef = c(c1["l_ing", 1], c2["d_ing", 1]), se_vcovCL_HC1 = c(c1["l_ing", 2], c2["d_ing", 2]),
             se_iid = c(sqrt(vcov(m1)["l_ing", "l_ing"]), sqrt(vcov(m2)["d_ing", "d_ing"])),
             n = c(nobs(m1), nobs(m2)), k = c(length(coef(m1)), length(coef(m2))), clusters = c(G1, G2),
             r2 = c(summary(m1)$r.squared, summary(m2)$r.squared))
}
w(bind_rows(elas("data/processed/elasticidad_ingreso_publicado.rds", "l_mat", "anio_matricula", "matricula"),
            elas("data/processed/elasticidad_postulaciones_ingreso_publicado.rds", "l_post", "anio_admision", "postulaciones")),
  "originales/elasticidades.csv")

cat("Insumos y originales exportados a", out, "(guardas de D y E pasan).\n")
