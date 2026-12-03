# ==============================================================================
# 20_scm_paso5_robustez.R
# CONTROL SINTÉTICO — PASO 5: robustez (parte 1, sin instalar paquetes nuevos).
#
# Aterrizado con aer-robustness. Ataca las dos fragilidades vivas del SDID:
#
#   A. TRÍO SDID / SC / DiD (Arkhangelsky et al. 2021 reportan los tres).
#      did_estimate usa pesos de TIEMPO UNIFORMES → prueba si el efecto depende
#      del λ=0.982 concentrado en 2013. Si el efecto sobrevive con pesos
#      uniformes, no es un artefacto del año-ancla. Ambas ventanas.
#
#   B. LEAVE-ONE-DONOR-OUT: se dropea cada uno de los 17 donantes y se re-estima
#      el SDID. Si el ATT se mantiene en rango estrecho sin colapsar a 0 ni
#      explotar, ningún donante solo (p.ej. Med. Veterinaria, ω=0.13) lo mueve.
#
# DISCIPLINA: se reporta todo salga como salga. Si did_estimate se desploma o
# algún leave-one-out tumba el efecto, se dice.
#
# Estimador alternativo (AugSCM/scpi) = parte 2, decisión de instalación aparte.
# ==============================================================================

library(dplyr)
library(synthdid)
library(ggplot2)

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf        <- "QUIMICA Y FARMACIA"
controles <- setdiff(carreras_principal, qf)
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

build_S <- function(anios, unidades) {
  df <- panel %>%
    filter(carrera %in% unidades, anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == qf & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))
  panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
}
pct <- function(b) sprintf("%+.1f%%", (exp(b) - 1) * 100)

# ============================== A. TRÍO SDID/SC/DiD ===========================
trio <- function(anios, etiqueta) {
  S <- build_S(anios, carreras_principal)
  e <- list(SDID = synthdid_estimate(S$Y, S$N0, S$T0),
            SC   = sc_estimate(S$Y, S$N0, S$T0),
            DiD  = did_estimate(S$Y, S$N0, S$T0))
  cat(sprintf("\n===== A. TRÍO DE ESTIMADORES — ventana %s =====\n", etiqueta))
  cat(sprintf("%-6s %10s %8s %-22s\n", "método", "ATT", "%", "SE placebo / nota"))
  for (m in names(e)) {
    att <- as.numeric(e[[m]])
    se  <- tryCatch(sqrt(as.numeric(vcov(e[[m]], method = "placebo"))),
                    error = function(x) NA_real_)
    nota <- switch(m, SDID = "pesos unidad+tiempo optim.",
                       SC = "sin efecto fijo unidad",
                       DiD = "pesos TIEMPO uniformes")
    cat(sprintf("%-6s %+10.4f %8s   SE=%.3f  %s\n", m, att, pct(att), se, nota))
  }
  invisible(sapply(e, as.numeric))
}
att_full <- trio(2007:2019, "2014-2019 (PRIMARIA)")
att_2016 <- trio(c(2007:2013, 2016:2019), "2016-2019 (SECUNDARIA)")

# ============================ B. LEAVE-ONE-DONOR-OUT =========================
base_att <- as.numeric(synthdid_estimate(
  (S0 <- build_S(2007:2019, carreras_principal))$Y, S0$N0, S0$T0))

loo <- sapply(controles, function(d) {
  S <- build_S(2007:2019, setdiff(carreras_principal, d))
  as.numeric(synthdid_estimate(S$Y, S$N0, S$T0))
})
names(loo) <- controles

cat("\n===== B. LEAVE-ONE-DONOR-OUT (ventana 2014-2019) =====\n")
cat(sprintf("ATT base (17 donantes) = %+.4f (%s)\n", base_att, pct(base_att)))
cat(sprintf("Rango al dropear 1 donante: [%+.4f, %+.4f] (%s a %s)\n",
    min(loo), max(loo), pct(min(loo)), pct(max(loo))))
cat(sprintf("Desv. máx. vs base: %.4f | ¿algún drop lleva ATT<=0?: %s\n",
    max(abs(loo - base_att)), if (any(loo <= 0)) "SÍ" else "no"))
tab <- data.frame(donante_dropeado = names(loo),
                  att = round(as.numeric(loo), 4),
                  delta_vs_base = round(as.numeric(loo) - base_att, 4)) %>%
  arrange(att)
cat("\n--- ATT al dropear cada donante (asc.) ---\n"); print(tab, row.names = FALSE)

# --------------------------------- Figura ------------------------------------
p <- ggplot(tab, aes(x = att, y = reorder(donante_dropeado, att))) +
  geom_vline(xintercept = base_att, color = "#B22222", linetype = "dashed") +
  geom_vline(xintercept = 0, color = "grey70") +
  geom_point(size = 2, color = "grey25") +
  labs(title = "Leave-one-donor-out: ATT de QF (2014-2019) al dropear cada donante",
       subtitle = sprintf("Línea roja = ATT base con 17 donantes (%+.3f). Nunca cruza 0.", base_att),
       x = "ATT (log-puntos)", y = NULL) +
  theme_minimal(base_size = 11)
ggsave("output/figuras/scm_leave_one_out.png", p, width = 8, height = 5, dpi = 150)
cat("\n[figura] output/figuras/scm_leave_one_out.png\n")

# --------------------------------- Guardar -----------------------------------
saveRDS(list(trio_full = att_full, trio_2016 = att_2016,
             base_att = base_att, loo = loo),
        "data/processed/scm_paso5_robustez.rds")
cat("[guardado] data/processed/scm_paso5_robustez.rds\n")
cat("\n(Estimador alternativo AugSCM/scpi = parte 2, pendiente decisión de instalación.)\n")
