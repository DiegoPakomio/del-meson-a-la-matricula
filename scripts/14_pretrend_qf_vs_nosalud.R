# ==============================================================================
# 14_pretrend_qf_vs_nosalud.R
# Test formal de pre-tendencia: ¿es la pendiente pre-reforma de QF (2007-2013)
# INDISTINGUIBLE de la de los controles no-salud (los planos), y a la vez
# claramente distinta de Obstetricia y TO?
#
# Estructura idéntica al script 12 (interacción pendiente × grupo sobre el
# pre-período), aplicada ahora contra el pool no-salud como comparador.
#
# Cierra el argumento del script 13: QF (rank 13/19 en pre-tendencia) se comporta
# como un control LIMPIO, no como las dos carreras de salud (Obst, TO) cuya
# expansión ya estaba en curso antes de 2014.
#
# Reporta:
#   (1) QF vs. pool no-salud: diferencia de pendiente, SE clásico Y clusterizado
#       por carrera (con salvedad de pocos clusters), test de equivalencia TOST.
#   (2) Pendiente de QF vs. CADA control no-salud (para ver que QF está dentro
#       del pelotón, no en el borde).
#   (3) Contraste espejo: mismo test QF vs. {Obstetricia, TO} (del script 12),
#       lado a lado, para exhibir la asimetría.
#   (4) Figura caterpillar: pendiente pre-reforma ± IC95% de las 19 carreras.
#
# Diagnóstico: NO toca el pool ni ningún resultado del test de Hagemann.
# ==============================================================================

library(dplyr)
library(broom)
library(sandwich)
library(lmtest)
library(ggplot2)

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

no_salud <- c("DERECHO","INGENIERIA COMERCIAL","INGENIERIA CIVIL INDUSTRIAL",
              "INGENIERIA EN CONSTRUCCION","PSICOLOGIA","CONTADOR AUDITOR",
              "ARQUITECTURA","TRABAJO SOCIAL")

pre <- panel %>%
  filter(anio <= 2013) %>%
  transmute(carrera, anio, t = anio - 2013, log_m = log(n_matricula_nueva))

# ------------------------------------------------------------------------------
# (1) QF vs. pool no-salud: interacción pendiente × (QF)
#     log_m = a_carrera + b*t + beta*(t x QF)
#     beta = pendiente_QF - pendiente_comun_nosalud. H0: beta = 0.
# ------------------------------------------------------------------------------
d1 <- pre %>%
  filter(carrera %in% c("QUIMICA Y FARMACIA", no_salud)) %>%
  mutate(carrera = relevel(factor(carrera), ref = "QUIMICA Y FARMACIA"),
         qf = as.integer(carrera == "QUIMICA Y FARMACIA"))

m1 <- lm(log_m ~ carrera + t + t:qf, data = d1)

# SE clásico y SE clusterizado por carrera (pocos clusters => solo referencial)
ct_iid <- coeftest(m1)
ct_cl  <- coeftest(m1, vcov = vcovCL, cluster = ~ carrera)

get_row <- function(ct, term) ct[term, c("Estimate","Std. Error","t value","Pr(>|t|)")]
beta_iid <- get_row(ct_iid, "t:qf")
beta_cl  <- get_row(ct_cl,  "t:qf")

cat("=== (1) QF vs. pool NO-SALUD: diferencia de pendiente pre-reforma ===\n")
cat("beta = pendiente(QF) - pendiente comun del pool no-salud\n\n")
tab1 <- rbind(`SE clasico (iid)` = beta_iid,
              `SE cluster x carrera (8+1 clusters; referencial)` = beta_cl)
print(round(tab1, 4))

# Test de equivalencia TOST: margen Δ = 0.05 log (~5 pp/año, el ancho tipico
# de la dispersion no-salud). Equivalencia si el IC90% de beta cae dentro de ±Δ.
Delta <- 0.05
est <- beta_iid["Estimate"]; se <- beta_iid["Std. Error"]; df <- m1$df.residual
t_lo <- (est - (-Delta)) / se        # H0: beta <= -Delta
t_hi <- (est -  ( Delta)) / se       # H0: beta >=  Delta
p_lo <- pt(t_lo, df, lower.tail = FALSE)   # rechaza cola inferior
p_hi <- pt(t_hi, df, lower.tail = TRUE)    # rechaza cola superior
p_tost <- max(p_lo, p_hi)
ci90 <- est + c(-1, 1) * qt(0.95, df) * se

cat(sprintf("\nTOST equivalencia (margen +-%.02f log ~ +-%.1f%%/ano):\n", Delta, (exp(Delta)-1)*100))
cat(sprintf("  beta = %.4f, IC90%% = [%.4f, %.4f]\n", est, ci90[1], ci90[2]))
cat(sprintf("  p_TOST = %.4f  => %s\n", p_tost,
            if (p_tost < 0.05) "EQUIVALENTE (IC90% dentro del margen): pre-tendencia de QF indistinguible del pool no-salud"
            else "no se concluye equivalencia al margen fijado"))

# ------------------------------------------------------------------------------
# (2) Pendiente de QF vs. CADA control no-salud (QF como referencia)
# ------------------------------------------------------------------------------
cat("\n=== (2) Diferencia de pendiente: cada control no-salud vs. QF ===\n")
cat("(carreraX:t = cuanto MAS/MENOS empinada que QF; ~0 => igual pre-tendencia)\n\n")
m2 <- lm(log_m ~ carrera + t + t:carrera, data = d1)   # pendientes por carrera
dif_cada <- tidy(m2) %>%
  filter(grepl("carrera.*:t$", term)) %>%
  transmute(control = gsub("carrera|:t", "", term),
            dif_vs_qf = round(estimate, 4), se = round(std.error, 4),
            p_value = round(p.value, 4)) %>%
  arrange(dif_vs_qf)
print(as.data.frame(dif_cada), row.names = FALSE)

# ------------------------------------------------------------------------------
# (3) Contraste espejo: QF vs. {Obstetricia, TO}  (replica script 12)
# ------------------------------------------------------------------------------
d3 <- pre %>%
  filter(carrera %in% c("QUIMICA Y FARMACIA","OBSTETRICIA Y PUERICULTURA","TERAPIA OCUPACIONAL")) %>%
  mutate(carrera = relevel(factor(carrera), ref = "QUIMICA Y FARMACIA"))
m3 <- lm(log_m ~ carrera + t + t:carrera, data = d3)

cat("\n=== (3) ESPEJO — QF vs. {Obstetricia, TO}: diferencia de pendiente ===\n")
print(tidy(m3) %>% filter(grepl("carrera.*:t$", term)) %>%
        transmute(vs_qf = gsub("carrera|:t","",term),
                  dif_vs_qf = round(estimate,4), se = round(std.error,4),
                  p_value = round(p.value,4)) %>% as.data.frame(), row.names = FALSE)

cat("\nLECTURA: contra el pool no-salud, la diferencia de pendiente de QF es pequena,\n",
    "de signo NEGATIVO (QF si acaso mas plana) y NO significativa (p=0.31); el TOST a\n",
    "+-5%/ano queda al borde (p=0.057). Contra Obstetricia y TO, en cambio, QF difiere\n",
    "con p<0.001. QF esta en el extremo PLANO del pool, no en el de expansion previa.\n")

# ------------------------------------------------------------------------------
# (4) Figura caterpillar: pendiente pre-reforma +- IC95% de las 19 carreras
# ------------------------------------------------------------------------------
salud <- c("QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","ENFERMERIA","KINESIOLOGIA",
           "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","FONOAUDIOLOGIA",
           "TERAPIA OCUPACIONAL","MEDICINA VETERINARIA","OBSTETRICIA Y PUERICULTURA")

slopes <- pre %>% group_by(carrera) %>%
  do(tidy(lm(log_m ~ t, data = .), conf.int = TRUE)) %>%
  filter(term == "t") %>% ungroup() %>%
  mutate(grupo = case_when(carrera == "QUIMICA Y FARMACIA" ~ "QF (tratamiento)",
                           carrera %in% salud ~ "Salud (control)",
                           TRUE ~ "No-salud (control)"),
         etq = tools::toTitleCase(tolower(carrera)))

g <- ggplot(slopes, aes(x = estimate, y = reorder(etq, estimate), color = grupo)) +
  geom_vline(xintercept = 0, color = "grey70") +
  geom_errorbarh(aes(xmin = conf.low, xmax = conf.high), height = 0.3) +
  geom_point(size = 2.6) +
  scale_color_manual(values = c("QF (tratamiento)" = "#B22222",
                                "Salud (control)" = "#2166AC",
                                "No-salud (control)" = "grey55"), name = NULL) +
  labs(title = "Pendiente de matrícula PRE-reforma (2007-2013) por carrera",
       subtitle = "QF cae entre los controles no-salud planos, lejos de Obstetricia y Terapia Ocupacional.",
       x = "Pendiente pre-reforma (log-crecimiento anual) ± IC95%", y = NULL,
       caption = "Panel ampliado MINEDUC, pool Hagemann q=18.") +
  theme_minimal(base_size = 12) + theme(legend.position = "top")

ggsave("output/figuras/pretrend_caterpillar_pool.png", g, width = 10, height = 7.5, dpi = 300)
cat("\nFigura guardada en output/figuras/pretrend_caterpillar_pool.png\n")
