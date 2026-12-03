# ==============================================================================
# 68_sdid_ventana_previa_corta.R
# El SDID con ventana previa 2010-2013 en lugar de 2007-2013.
#
# POR QUÉ: el referato simulado del 2026-09-20 (R1.3) observa que el ajuste previo se
# estima sobre siete años que incluyen el nivel alto de 2007, que el event-study baja de
# +0,22 en 2007 a -0,10 en 2012 (deriva de 0,32 log puntos), y que el test de Hagemann
# ya normaliza sobre 2010-2013, es decir, alguien ya consideró delicados los años
# iniciales. Falta mostrar qué pasa si el SDID ajusta solo sobre 2010-2013.
#
# QUÉ CAMBIA Y QUÉ NO: mismo pool congelado de dieciocho carreras, mismo outcome (log de
# la matrícula de primer año), mismo estimador (Arkhangelsky et al. 2021), misma ventana
# post (2014-2019 y 2016-2019). Lo único que cambia es T0: siete años pre (2007-2013) en
# la especificación del paper, cuatro (2010-2013) acá.
#
# INFERENCIA: placebo in-space, idéntica al script 19. Se reasigna la etiqueta de tratada
# a cada donante, se reestima con la misma ventana previa corta y se ubica a QF en la
# distribución por las dos métricas que usa el paper: valor absoluto del ATT (primaria) y
# cociente RMSPE post/pre.
#
# LECTURA, FIJADA ANTES DE CALCULAR (2026-09-20). Es una robustez post-hoc, pedida por el
# referato y etiquetada como tal: no reemplaza al estimando pre-registrado. Se reporta el
# ATT, el RMSPE previo y los dos rangos, y se lee así:
#   - el resultado RESISTE si el ATT de 2014-2019 se mantiene dentro de +-0,05 log puntos
#     del +0,239 del paper y QF no empeora más de dos puestos en la métrica primaria;
#   - RESISTE CON MATIZ si el ATT se mantiene en ese rango pero el rango placebo empeora
#     más de dos puestos;
#   - NO RESISTE si el ATT cae fuera de esa banda. En ese caso el texto tiene que decir
#     que el efecto depende de incluir los años iniciales del pre-período.
# Los umbrales se fijan antes de correr y no se ajustan después.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
QF <- "QUIMICA Y FARMACIA"
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") %>%
  mutate(carrera = unname(carrera))

# tratada = la carrera que recibe la etiqueta; unidades = tratada + su pool de donantes.
# En el placebo, el pool de un donante son los otros 16 controles y NO incluye a QF,
# igual que en el script 19: si QF quedara dentro, su propio salto contaminaría el
# contrafactual de cada placebo.
prep <- function(anios, tratada, unidades) {
  df <- panel %>%
    filter(carrera %in% unidades, anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == tratada & anio >= 2014))
  stopifnot(all(is.finite(df$logm)),
            nrow(df) == length(unidades) * length(anios))
  panel.matrices(as.data.frame(df), unit = "carrera", time = "anio",
                 outcome = "logm", treatment = "treat")
}

estimar <- function(anios_pre, anios_post, tratada, unidades) {
  S <- prep(c(anios_pre, anios_post), tratada, unidades)
  est <- synthdid_estimate(S$Y, S$N0, S$T0)
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; trt <- nrow(Y)
  sc <- as.numeric(om %*% Y[1:N0, , drop = FALSE])
  offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))
  gap <- Y[trt, ] - (sc + offset)
  anios <- as.integer(colnames(Y))
  list(att = as.numeric(est),
       rmspe_pre = sqrt(mean(gap[anios %in% anios_pre]^2)),
       rmspe_post = sqrt(mean(gap[anios %in% anios_post]^2)))
}

controles <- setdiff(carreras_principal, QF)

reporte <- function(anios_pre, etiqueta) {
  full <- estimar(anios_pre, 2014:2019, QF, carreras_principal)
  ola  <- estimar(anios_pre, 2016:2019, QF, carreras_principal)
  pl <- lapply(carreras_principal, function(c) {
    unidades <- if (c == QF) carreras_principal else c(c, setdiff(controles, c))
    r <- estimar(anios_pre, 2014:2019, c, unidades)
    data.frame(carrera = c, att = r$att, ratio = r$rmspe_post / r$rmspe_pre,
               rmspe_pre = r$rmspe_pre)
  })
  pl <- bind_rows(pl) %>%
    mutate(rango_att = rank(-abs(att), ties.method = "min"),
           rango_ratio = rank(-ratio, ties.method = "min"))
  q <- pl %>% filter(carrera == QF)
  cat(sprintf("\n=== %s (T0 = %d años) ===\n", etiqueta, length(anios_pre)))
  cat(sprintf("  ATT 2014-2019 : %+.4f log puntos (%+.1f%%)\n", full$att, (exp(full$att) - 1) * 100))
  cat(sprintf("  ATT 2016-2019 : %+.4f log puntos (%+.1f%%)\n", ola$att, (exp(ola$att) - 1) * 100))
  cat(sprintf("  RMSPE previo  : %.4f\n", full$rmspe_pre))
  cat(sprintf("  Placebo in-space: |ATT| rango %d/18 (p = %.3f) | cociente RMSPE rango %d/18 (p = %.3f)\n",
              q$rango_att, q$rango_att / 18, q$rango_ratio, q$rango_ratio / 18))
  cat("  Carreras que superan a QF por |ATT|:",
      paste(pl$carrera[pl$rango_att < q$rango_att], collapse = ", "), "\n")
  list(full = full, ola = ola, placebo = pl, q = q)
}

r_paper <- reporte(2007:2013, "Especificación del paper: pre 2007-2013")
r_corta <- reporte(2010:2013, "Robustez post-hoc: pre 2010-2013")

dif <- r_corta$full$att - r_paper$full$att
salto <- r_corta$q$rango_att - r_paper$q$rango_att
veredicto <- if (abs(dif) > 0.05) "NO RESISTE" else if (salto > 2) "RESISTE CON MATIZ" else "RESISTE"
cat(sprintf("\nDiferencia de ATT respecto del paper: %+.4f log puntos | cambio de rango: %+d\n",
            dif, salto))
cat("VEREDICTO (criterio fijado antes):", veredicto, "\n")

saveRDS(list(paper = r_paper, corta = r_corta, veredicto = veredicto),
        "data/processed/sdid_ventana_previa_corta.rds")
cat("\nGuardado data/processed/sdid_ventana_previa_corta.rds\n")
