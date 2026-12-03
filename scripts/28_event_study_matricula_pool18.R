# ==============================================================================
# 28_event_study_matricula_pool18.R
# Event-study formal de MATRÍCULA de primer año sobre el POOL AMPLIADO (18 carreras),
# réplica del script 03 (que usa solo 6 controles) sobre el pool congelado de SDID.
#
# DOBLE PROPÓSITO:
#   (a) Reemplaza/actualiza el event-study de 6 carreras (script 03) por el de 18
#       (revise list del referato, ítem #7: jubilar/degradar el ES de 6).
#   (b) Produce el INSUMO de HonestDiD (Rambachan-Roth 2023): el vector de
#       coeficientes event-time (betahat) y su matriz de varianza-covarianza (sigma),
#       ordenados pre->post, que el script 29 usará para la sensibilidad de
#       tendencias paralelas. Ver docs / conversación 2026-08-23.
#
# Convención IDÉNTICA al script 03:
#   - Ventana 2007-2019 (excluye pandemia y 2ª ola de aperturas).
#   - Año base omitido = 2013 (anio_relativo = -1). Todo coef se lee como la
#     diferencia QF vs. control relativa a esa diferencia en 2013.
#   - Dummies de interacción tratamiento x año construidas A MANO (no factor()),
#     para fijar 2013 como referencia y no dejar que R omita otro año.
#   - FE de carrera (within/individual) + FE de año (factor(anio)).
#
# Pool CONGELADO = carreras_principal, idéntico a scripts 11 y 18 (QF + 17 controles;
# Trabajo Social está en el panel pero NO en el pool -> se excluye).
#
# ESTE SCRIPT NO CORRE HonestDiD. Solo estima el ES y guarda betahat/sigma.
# ==============================================================================

suppressMessages({
  library(dplyr); library(plm); library(broom); library(stringr); library(ggplot2)
})

# --- Pool congelado, idéntico a scripts 11 y 18 -------------------------------
carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
stopifnot(length(setdiff(carreras_principal, qf)) == 17)

# ------------------------------------------------------------------------------
# 1. Preparar datos (mismo panel ampliado del SDID)
# ------------------------------------------------------------------------------
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

panel_es <- panel %>%
  filter(carrera %in% carreras_principal, anio <= 2019) %>%
  mutate(
    log_matricula = log(n_matricula_nueva),
    tratamiento   = as.integer(carrera == qf),
    anio_relativo = anio - 2014
  )

# Panel balanceado 18 x 13 años (2007-2019), sin log(0)
stopifnot(all(is.finite(panel_es$log_matricula)))
stopifnot(nrow(panel_es) == length(carreras_principal) * length(2007:2019))

# Dummies de interacción tratamiento x año, todas salvo el año base -1 (2013)
anios_relativos_usar <- setdiff(sort(unique(panel_es$anio_relativo)), -1)
for (ar in anios_relativos_usar) {
  nombre_var <- paste0("trat_x_t", ifelse(ar < 0, paste0("m", abs(ar)), paste0("p", ar)))
  panel_es[[nombre_var]] <- panel_es$tratamiento * as.integer(panel_es$anio_relativo == ar)
}
nombres_dummies <- paste0(
  "trat_x_t",
  ifelse(anios_relativos_usar < 0, paste0("m", abs(anios_relativos_usar)),
         paste0("p", anios_relativos_usar)))

# ------------------------------------------------------------------------------
# 2. Modelo event-study: FE carrera (within) + FE año
# ------------------------------------------------------------------------------
pdata <- pdata.frame(panel_es, index = c("carrera", "anio"))

formula_es <- as.formula(
  paste("log_matricula ~", paste(nombres_dummies, collapse = " + "), "+ factor(anio)"))

modelo_es <- plm(formula_es, data = pdata, model = "within", effect = "individual")
cat("=== Event-study de matrícula, POOL 18, resumen ===\n")
print(summary(modelo_es))

# ------------------------------------------------------------------------------
# 3. Tabla de coeficientes event-time (con IC iid, solo diagnóstico)
# ------------------------------------------------------------------------------
coeficientes <- tidy(modelo_es, conf.int = TRUE) %>%
  filter(str_detect(term, "^trat_x_t")) %>%
  mutate(
    signo = if_else(str_detect(term, "_tm"), -1, 1),
    numero = as.integer(str_extract(term, "\\d+$")),
    anio_relativo = signo * numero,
    anio = anio_relativo + 2014
  ) %>%
  select(-signo, -numero)

fila_base <- tibble(
  term = NA_character_, estimate = 0, std.error = 0,
  statistic = NA_real_, p.value = NA_real_,
  conf.low = 0, conf.high = 0, anio_relativo = -1, anio = 2013)

coeficientes_completo <- bind_rows(coeficientes, fila_base) %>% arrange(anio)
cat("\n=== Coeficientes event-time (relativos a 2013), POOL 18 ===\n")
print(as.data.frame(coeficientes_completo %>%
  select(anio, anio_relativo, estimate, std.error, p.value)), row.names = FALSE, digits = 4)

# ------------------------------------------------------------------------------
# 4. INSUMO HonestDiD: betahat + sigma ordenados pre->post, base 2013 EXCLUIDA
#
#    Orden event-time: pre  = 2007..2012 (anio_relativo -7..-2, 6 coefs)
#                      post = 2014..2019 (anio_relativo  0.. 5, 6 coefs)
#    numPrePeriods = 6, numPostPeriods = 6. El período de referencia (2013,
#    anio_relativo -1) NO entra en betahat/sigma; es la normalización a 0.
#
#    Se guardan DOS matrices sigma:
#      - sigma_iid     : vcov analítica del plm (homoscedástica). Sobre-confiada
#                        (mismo caveat de N1=1 del proyecto); es el default.
#      - sigma_cluster : cluster-robusta por carrera (Arellano HC1). Con 18
#                        clusters es más defendible que en el pool de 6, pero
#                        sigue habiendo 1 solo tratado -> usar con la misma cautela.
#    La elección de cuál alimenta HonestDiD se decide en el script 29.
# ------------------------------------------------------------------------------
orden_event <- c(paste0("trat_x_tm", 7:2),   # 2007..2012
                 paste0("trat_x_tp", 0:5))    # 2014..2019
stopifnot(all(orden_event %in% names(coef(modelo_es))))

betahat <- coef(modelo_es)[orden_event]

V_iid     <- vcov(modelo_es)[orden_event, orden_event]
V_cluster <- plm::vcovHC(modelo_es, method = "arellano", type = "HC1",
                         cluster = "group")[orden_event, orden_event]

numPrePeriods  <- 6L   # 2007..2012
numPostPeriods <- 6L   # 2014..2019
stopifnot(length(betahat) == numPrePeriods + numPostPeriods)

honestdid_input <- list(
  betahat        = as.numeric(betahat),
  sigma_iid      = as.matrix(V_iid),
  sigma_cluster  = as.matrix(V_cluster),
  numPrePeriods  = numPrePeriods,
  numPostPeriods = numPostPeriods,
  event_time     = c(-7:-2, 0:5),
  anio           = c(2007:2012, 2014:2019),
  orden          = orden_event,
  base_anio      = 2013,
  nota = paste("betahat/sigma en orden pre->post, base 2013 excluida.",
               "sigma_iid = plm analitica; sigma_cluster = Arellano HC1 por carrera.")
)

cat("\n=== Chequeo del insumo HonestDiD ===\n")
cat("  betahat (12) =", paste(round(honestdid_input$betahat, 3), collapse = ", "), "\n")
cat("  SE iid       =", paste(round(sqrt(diag(V_iid)), 3), collapse = ", "), "\n")
cat("  SE cluster   =", paste(round(sqrt(diag(V_cluster)), 3), collapse = ", "), "\n")
cat("  Post 2018 (tp4) =", round(betahat["trat_x_tp4"], 3),
    " | Post 2019 (tp5) =", round(betahat["trat_x_tp5"], 3), "\n")

# ------------------------------------------------------------------------------
# 5. Distribución placebo del event-study (la inferencia que sí vale acá)
#
# Con una sola carrera tratada, el IC iid del plm sobre-rechaza y por eso la
# figura nunca lo mostró. Pero un event-study sin ninguna medida de
# incertidumbre tampoco es legible. La solución es la misma inferencia por
# reasignación que usa el resto del proyecto: se vuelve a estimar el MISMO
# event-study tratando por turno a cada carrera de control, y la dispersión de
# esos coeficientes placebo da la banda.
#
# CONVENCIÓN DEL PROYECTO (scripts 19, 23, 68), respetarla o los números no
# replican: al tratar a una carrera de control, QF SALE del pool. Si se queda,
# su propia trayectoria contamina cada placebo y el contraste deja de ser
# comparable con el real, que sí corre sobre las 18.
# ------------------------------------------------------------------------------
controles <- setdiff(carreras_principal, qf)

estimar_es <- function(unidades, tratada) {
  d <- panel %>%
    filter(carrera %in% unidades, anio <= 2019) %>%
    mutate(log_matricula = log(n_matricula_nueva),
           tratamiento   = as.integer(carrera == tratada),
           anio_relativo = anio - 2014)
  for (ar in anios_relativos_usar) {
    nv <- paste0("trat_x_t", ifelse(ar < 0, paste0("m", abs(ar)), paste0("p", ar)))
    d[[nv]] <- d$tratamiento * as.integer(d$anio_relativo == ar)
  }
  m <- plm(formula_es, data = pdata.frame(d, index = c("carrera", "anio")),
           model = "within", effect = "individual")
  data.frame(anio = anios_relativos_usar + 2014,
             estimate = as.numeric(coef(m)[nombres_dummies]))
}

placebos <- bind_rows(lapply(controles, function(cc) {
  estimar_es(c(cc, setdiff(controles, cc)), cc) %>% mutate(carrera = cc)
}))
placebos <- bind_rows(placebos,
                      data.frame(anio = 2013, estimate = 0, carrera = controles)) %>%
  arrange(carrera, anio)

banda <- placebos %>% group_by(anio) %>%
  summarise(lo = min(estimate), hi = max(estimate),
            p10 = quantile(estimate, 0.10), p90 = quantile(estimate, 0.90),
            .groups = "drop")

# Rango de QF dentro de la distribución placebo, año por año
rangos <- coeficientes_completo %>% select(anio, qf = estimate) %>%
  left_join(placebos %>% group_by(anio) %>%
              summarise(pl = list(estimate), .groups = "drop"), by = "anio") %>%
  mutate(rango = mapply(function(q, p) sum(abs(c(q, p)) >= abs(q)), qf, pl),
         n = 18)
cat("\n=== Rango de |coef| de QF entre las 18 carreras, año por año ===\n")
print(as.data.frame(rangos %>% select(anio, qf, rango, n)), row.names = FALSE, digits = 3)

# ------------------------------------------------------------------------------
# 6. Por qué la figura NO lleva IC paramétrico
#
# Se calcularon los dos candidatos y los dos fallan, en direcciones opuestas:
#   - iid (plm analítica): SE de 0,290 en TODOS los años. Ignora la correlación
#     serial dentro de carrera, que es fuerte en series de matrícula.
#   - cluster por carrera (Arellano HC1): SE de 0,014 a 0,100, o sea entre tres y
#     veinte veces MENOR que la iid. Es la patología conocida del cluster-robusto
#     con UN solo cluster tratado: las dummies de interacción ajustan casi exacto
#     los desvíos de esa carrera, los residuos del tratado colapsan y el SE se
#     hunde. Graficarlo daría barras diminutas y sugeriría una precisión falsa.
#
# La banda de la figura es entonces la placebo (sección 5), que es la inferencia
# sobre la que descansan los números del paper. Los SE paramétricos se siguen
# guardando en el insumo de HonestDiD, que es donde se usan.
# ------------------------------------------------------------------------------
se_cluster <- sqrt(diag(plm::vcovHC(modelo_es, method = "arellano", type = "HC1",
                                    cluster = "group")))
coeficientes_completo <- coeficientes_completo %>%
  mutate(se_cl  = if_else(is.na(term), 0, unname(se_cluster[term])),
         ic_lo  = estimate - 1.96 * se_cl,
         ic_hi  = estimate + 1.96 * se_cl)

# ------------------------------------------------------------------------------
# 7. Figura
# ------------------------------------------------------------------------------
p <- ggplot() +
  geom_hline(yintercept = 0, color = "grey50", linewidth = 0.4) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey30", linewidth = 0.4) +
  geom_ribbon(data = banda, aes(anio, ymin = p10, ymax = p90), fill = "grey82") +
  geom_line(data = placebos, aes(anio, estimate, group = carrera),
            color = "grey58", linewidth = 0.3, alpha = 0.85) +
  geom_line(data = coeficientes_completo, aes(anio, estimate),
            color = "#1F4E79", linewidth = 0.9) +
  geom_point(data = coeficientes_completo, aes(anio, estimate),
             color = "#1F4E79", size = 2.2) +
  annotate("text", x = 2019.15, y = coeficientes_completo$estimate[coeficientes_completo$anio == 2019],
           label = "Química y
Farmacia", colour = "#1F4E79", size = 4, hjust = 0, lineheight = 0.9) +
  annotate("text", x = 2019.15, y = banda$p90[banda$anio == 2019],
           label = "Banda p10-p90 de
las 17 placebo", colour = "grey35", size = 3.6,
           hjust = 0, lineheight = 0.9) +
  scale_x_continuous(breaks = seq(2007, 2019, 2), expand = expansion(mult = c(0.02, 0.17))) +
  coord_cartesian(ylim = c(-0.75, 0.72)) +
  labs(x = "Año", y = "Diferencia log(matrícula) vs. control (relativa a 2013)") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank())
ggsave("output/figuras/event_study_matricula_pool18.png", p, width = 9, height = 5.4, dpi = 300)
cat("\n[figura] output/figuras/event_study_matricula_pool18.png\n")

# ------------------------------------------------------------------------------
# 8. Guardar
# ------------------------------------------------------------------------------
saveRDS(modelo_es,             "data/processed/modelo_event_study_matricula_pool18.rds")
saveRDS(coeficientes_completo, "data/processed/coeficientes_event_study_matricula_pool18.rds")
saveRDS(honestdid_input,       "data/processed/honestdid_input_matricula_pool18.rds")
cat("\n[guardado] modelo_event_study_matricula_pool18.rds\n")
cat("[guardado] coeficientes_event_study_matricula_pool18.rds\n")
cat("[guardado] honestdid_input_matricula_pool18.rds\n")
