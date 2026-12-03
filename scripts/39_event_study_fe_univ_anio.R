# ==============================================================================
# 39_event_study_fe_univ_anio.R
# EFECTOS FIJOS UNIVERSIDAD x AÑO: QF contra otras carreras DENTRO de la misma
# universidad. Responde la observación general #2 de la revisión externa 2026-09-09.
#
# LÓGICA: el SDID compara QF contra un sintético de otras CARRERAS, agregando
# sobre instituciones. Eso deja abierta la puerta a que el alza de QF venga de
# shocks INSTITUCIONALES (una universidad que se expande en todo, gratuidad que
# pega distinto por institución, acreditación, etc.). Con FE universidad x año,
# todo lo que le pasa a una universidad en un año se absorbe, y el efecto se
# identifica SOLO de la diferencia QF vs. sus carreras hermanas de la MISMA casa
# en el MISMO año.
#
# ESPECIFICACIONES (todas: event-study, base 2013, ventana 2007-2019, log):
#   (A) FE programa + FE año            -> benchmark a nivel programa
#   (B) FE programa + FE universidad x año  -> el pedido de la revisión
#   (C) = (B) sobre panel BALANCEADO de programas preexistentes (presentes los 13
#       años, en universidades que ya tenían QF en 2013) -> composición fija dura
#   (D) = (C) ponderado por matrícula media pre-reforma del programa
#
# OJO CON EL ESTIMANDO: con FE de PROGRAMA la apertura de programas nuevos deja de
# contribuir por construcción (solo cuenta el crecimiento DENTRO de programas).
# Como el 47% del alza agregada 2013-2019 es margen extensivo (script 22), estos
# coeficientes NO son comparables al ATT de +27% del SDID agregado: son la
# contraparte del margen intensivo, comparable al +16% del script 23.
#
# ADVERTENCIA DE ALCANCE: los FE univ x año compran IDENTIFICACIÓN, no INFERENCIA.
# El tratamiento sigue variando a nivel CARRERA con un solo tratado (N1=1), así
# que los errores estándar se reportan clusterizados por carrera y siguen teniendo
# el mismo techo que en el resto del paper. Mismo espíritu que HonestDiD: elige
# eje de identificación, no rescata significancia.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(sandwich); library(ggplot2)})

QF <- "QUIMICA Y FARMACIA"
anios <- 2007:2019
BASE  <- 2013

pp <- readRDS("data/processed/panel_matricula_programa_pool18.rds") %>%
  filter(anio %in% anios) %>%
  mutate(programa = paste(carrera, cod_inst, sep = "@"),
         uxa      = paste(cod_inst, anio, sep = "@"),
         y        = log(n_matricula_nueva),
         es_qf    = as.integer(carrera == QF))

# ---- Dummies de event-study construidas A MANO (convención de scripts 03/28) --
for (a in setdiff(anios, BASE)) pp[[paste0("d", a)]] <- pp$es_qf * (pp$anio == a)
dnames <- paste0("d", setdiff(anios, BASE))

# ---- Peso: matrícula media pre-reforma (2007-2013) del programa ---------------
# Sin ponderar, un programa de 20 alumnos pesa igual que uno de 300. Ponderar por
# tamaño pre acerca el estimando al agregado, que pondera por construcción.
pesos <- pp %>% filter(anio <= BASE) %>% group_by(programa) %>%
  summarise(w_pre = mean(n_matricula_nueva), .groups = "drop")
pp <- pp %>% left_join(pesos, by = "programa")

# ---- Muestras ----------------------------------------------------------------
# (B): univ-años que contienen un programa de QF. Un univ-año sin QF no tiene
# variación en el tratamiento y no identifica los beta directamente.
uxa_con_qf <- unique(pp$uxa[pp$es_qf == 1])
mB <- pp %>% filter(uxa %in% uxa_con_qf)

# (C): programas presentes los 13 años, en universidades con QF en 2013.
univ_qf13 <- unique(pp$cod_inst[pp$es_qf == 1 & pp$anio == BASE])
completos <- pp %>% filter(cod_inst %in% univ_qf13) %>%
  count(programa) %>% filter(n == length(anios)) %>% pull(programa)
mC <- pp %>% filter(programa %in% completos)

# ---- Estimador ---------------------------------------------------------------
est <- function(dat, fe2, etiqueta, ponderar = FALSE) {
  f <- as.formula(paste("y ~", paste(dnames, collapse = " + "),
                        "+ factor(programa) + factor(", fe2, ")"))
  m <- if (!ponderar) lm(f, data = dat) else lm(f, data = dat, weights = dat$w_pre)
  V <- sandwich::vcovCL(m, cluster = dat$carrera, type = "HC1")
  b <- coef(m)[dnames]; se <- sqrt(diag(V)[dnames])
  Vi <- sandwich::vcovCL(m, cluster = dat$cod_inst, type = "HC1")
  tibble(spec = etiqueta, anio = as.integer(sub("d", "", dnames)),
         beta = as.numeric(b), se_carrera = as.numeric(se),
         se_inst = as.numeric(sqrt(diag(Vi)[dnames])),
         pct = 100 * (exp(as.numeric(b)) - 1),
         n_obs = nobs(m), n_prog = n_distinct(dat$programa),
         n_univ = n_distinct(dat$cod_inst))
}

cat("=== Muestras ===\n")
cat(sprintf("  (A) todo el pool      : %5d obs, %3d programas, %2d univ\n",
            nrow(pp), n_distinct(pp$programa), n_distinct(pp$cod_inst)))
cat(sprintf("  (B) univ-años con QF  : %5d obs, %3d programas, %2d univ\n",
            nrow(mB), n_distinct(mB$programa), n_distinct(mB$cod_inst)))
cat(sprintf("  (C/D) balanceado     : %5d obs, %3d programas, %2d univ\n\n",
            nrow(mC), n_distinct(mC$programa), n_distinct(mC$cod_inst)))

rA <- est(pp, "anio", "A: FE prog + FE año")
rB <- est(mB, "uxa",  "B: FE prog + FE univ x año")
rC <- est(mC, "uxa",  "C: B, balanceado preexist.")
rD <- est(mC, "uxa",  "D: C ponderado por tamaño", ponderar = TRUE)

# ---- Sensibilidad a la muestra de (B) ----------------------------------------
# Los univ-años sin QF no identifican los beta directamente, pero los programas de
# CONTROL cruzan ambos tipos de univ-año y sus FE de programa se estiman con todos
# sus años. Por eso la muestra ampliada no da exactamente lo mismo: se reporta la
# magnitud del desvío en vez de asumirlo cero.
dif <- max(abs(est(pp, "uxa", "chk")$beta - rB$beta))
cat("=== Sensibilidad: FE univ x año sobre TODO el pool vs. solo univ-años con QF ===\n")
cat(sprintf("   máxima diferencia en beta: %.4f log puntos -> %s\n\n", dif,
            ifelse(dif < 0.01, "despreciable", "MATERIAL: revisar")))

res <- bind_rows(rA, rB, rC, rD)

cat("=== Coeficientes de event-study (log puntos; base 2013) ===\n")
print(as.data.frame(res %>% select(spec, anio, beta, se_carrera, se_inst, pct) %>%
      mutate(across(where(is.numeric), ~round(.x, 3)))), row.names = FALSE)

cat("\n=== Resumen post-reforma (promedio de beta) ===\n")
print(as.data.frame(res %>% filter(anio >= 2014) %>% group_by(spec) %>%
  summarise(b_2014_19 = round(mean(beta), 3), pct_2014_19 = round(100*(exp(mean(beta))-1), 1),
            b_2016_19 = round(mean(beta[anio >= 2016]), 3),
            pct_2016_19 = round(100*(exp(mean(beta[anio >= 2016]))-1), 1),
            b2018 = round(beta[anio == 2018], 3), b2019 = round(beta[anio == 2019], 3),
            .groups = "drop")), row.names = FALSE)

cat("\n=== Pre-tendencia 2007-2012 (referencia: el ES agregado de 18 deriva -0,324) ===\n")
print(as.data.frame(res %>% filter(anio <= 2012) %>% group_by(spec) %>%
  summarise(b_2007 = round(beta[anio == 2007], 3), b_2012 = round(beta[anio == 2012], 3),
            deriva = round(beta[anio == 2012] - beta[anio == 2007], 3),
            max_abs = round(max(abs(beta)), 3), .groups = "drop")), row.names = FALSE)

saveRDS(list(resultados = res, muestra_B = mB, muestra_C = mC),
        "data/processed/event_study_fe_univ_anio.rds")

# ---- Figura ------------------------------------------------------------------
gg <- res %>% mutate(lo = beta - 1.96*se_inst, hi = beta + 1.96*se_inst)
p <- ggplot(gg, aes(anio, beta)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
  geom_ribbon(aes(ymin = lo, ymax = hi), fill = "#B22222", alpha = 0.12) +
  geom_line(colour = "#B22222", linewidth = 0.6) +
  geom_point(colour = "#B22222", size = 1.6) +
  facet_wrap(~spec, nrow = 1) +
  scale_x_continuous(breaks = seq(2007, 2019, 3)) +
  labs(x = NULL, y = "Coeficiente (log puntos, base 2013)") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold", size = 8))
ggsave("output/figuras/event_study_fe_univ_anio.png", p, width = 10, height = 3.2, dpi = 300)
cat("\n[guardado] data/processed/event_study_fe_univ_anio.rds\n")
cat("[guardado] output/figuras/event_study_fe_univ_anio.png\n")
