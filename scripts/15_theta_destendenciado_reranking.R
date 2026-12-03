# ==============================================================================
# 15_theta_destendenciado_reranking.R
# θ̂ DESTENDENCIADO y re-ranking del pool de Hagemann.
#
# El θ̂ preregistrado de Hagemann usa una base PLANA:
#     θ̂_k(τ) = log(m_kτ) − media_{2010-2013} log(m_k)
# Aquí se reemplaza esa base plana por la EXTRAPOLACIÓN LINEAL de la
# pre-tendencia propia de cada carrera:
#     θ̂dt_k(τ) = log(m_kτ) − [â_k + b̂_k·τ]   (â,b̂ estimados en el pre-período)
# Interpreta: desviación respecto de la trayectoria que la carrera TRAÍA.
#
# ⚠ ADVERTENCIA DE INTEGRIDAD. Esto NO es el estimador preregistrado; es un
# análisis de sensibilidad POST-HOC. Destendenciar es un grado de libertad que
# favorece mecánicamente a QF (pre-tendencia plana → extrapolación segura) y
# castiga a las carreras de pre-tendencia empinada extrapolando crecimientos
# insostenibles fuera de muestra (6 años). Del script 13 sabemos que varias
# series REVIRTIERON, así que la extrapolación lineal las malpredice. Se reporta
# junto con la magnitud de la extrapolación para juzgar si corrige o distorsiona.
# NO reemplaza el resultado de Hagemann; el pool sigue congelado.
# ==============================================================================

library(dplyr)
library(tidyr)
library(ggplot2)

panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

d <- panel %>% filter(anio <= 2019) %>%
  transmute(carrera, anio, m = n_matricula_nueva, log_m = log(m))

# θ̂ ORIGINAL (base plana media 2010-2013) -------------------------------------
base_mean <- d %>% filter(anio >= 2010, anio <= 2013) %>%
  group_by(carrera) %>% summarise(base = mean(log_m), .groups = "drop")

theta_orig <- d %>% filter(anio %in% c(2018, 2019)) %>%
  left_join(base_mean, by = "carrera") %>%
  mutate(theta = log_m - base) %>%
  select(carrera, anio, theta) %>%
  pivot_wider(names_from = anio, values_from = theta,
              names_prefix = "orig_") %>%
  mutate(orig_pool1819 = (orig_2018 + orig_2019) / 2)

# θ̂ DESTENDENCIADO: extrapola pre-tendencia lineal a 2018-2019 ----------------
# Dos ventanas de ajuste del trend: 2007-2013 (7 pts) y 2010-2013 (4 pts).
theta_dt_ventana <- function(anio_ini) {
  pre <- d %>% filter(anio >= anio_ini, anio <= 2013)
  fits <- pre %>% group_by(carrera) %>%
    summarise(mod = list(lm(log_m ~ anio)), .groups = "drop")
  pred <- lapply(seq_len(nrow(fits)), function(i) {
    nd <- data.frame(anio = c(2018, 2019))
    p <- predict(fits$mod[[i]], nd)
    data.frame(carrera = fits$carrera[i], anio = c(2018, 2019),
               pred_log = p)
  }) %>% bind_rows()
  d %>% filter(anio %in% c(2018, 2019)) %>%
    left_join(pred, by = c("carrera", "anio")) %>%
    mutate(theta_dt = log_m - pred_log,
           m_extrapolada = exp(pred_log)) %>%
    select(carrera, anio, theta_dt, m_real = m, m_extrapolada)
}

dt_0713 <- theta_dt_ventana(2007)
dt_1013 <- theta_dt_ventana(2010)

wide_dt <- function(x, suf) x %>% select(carrera, anio, theta_dt) %>%
  pivot_wider(names_from = anio, values_from = theta_dt, names_prefix = paste0(suf, "_")) %>%
  mutate(!!paste0(suf, "_pool1819") := (get(paste0(suf,"_2018")) + get(paste0(suf,"_2019")))/2)

tab <- theta_orig %>%
  left_join(wide_dt(dt_0713, "dt0713"), by = "carrera") %>%
  left_join(wide_dt(dt_1013, "dt1013"), by = "carrera")

# Rankings (mayor θ̂ = rank 1), sobre el pooled 2018-2019 ----------------------
rk <- function(x) rank(-x, ties.method = "min")
tab <- tab %>%
  mutate(rank_orig     = rk(orig_pool1819),
         rank_dt0713   = rk(dt0713_pool1819),
         rank_dt1013   = rk(dt1013_pool1819))

options(width = 170)
cat("=== θ̂ pooled 2018-2019: ORIGINAL vs DESTENDENCIADO (dos ventanas) ===\n")
cat("    (rank 1 = mayor salto; q=", nrow(tab), " carreras)\n\n", sep = "")
print(tab %>%
        transmute(carrera,
                  orig = round(orig_pool1819, 3), r_orig = rank_orig,
                  dt_0713 = round(dt0713_pool1819, 3), r_0713 = rank_dt0713,
                  dt_1013 = round(dt1013_pool1819, 3), r_1013 = rank_dt1013) %>%
        arrange(r_0713) %>% as.data.frame(), row.names = FALSE)

cat("\n--- Posición de QF ---\n")
qf <- tab %>% filter(carrera == "QUIMICA Y FARMACIA")
cat(sprintf("θ̂ original pooled: %.3f (rank %d/%d)\n", qf$orig_pool1819, qf$rank_orig, nrow(tab)))
cat(sprintf("θ̂ destend. 2007-2013: %.3f (rank %d/%d)\n", qf$dt0713_pool1819, qf$rank_dt0713, nrow(tab)))
cat(sprintf("θ̂ destend. 2010-2013: %.3f (rank %d/%d)\n", qf$dt1013_pool1819, qf$rank_dt1013, nrow(tab)))

# Chequeo de sanidad de la extrapolación (¿es creíble?) -----------------------
cat("\n=== Magnitud de la extrapolación lineal 2007-2013 → 2019 (¿creíble?) ===\n")
cat("    (si la matrícula extrapolada es absurda, el θ̂dt de esa carrera es artefacto)\n\n")
chequeo <- dt_0713 %>% filter(anio == 2019) %>%
  arrange(desc(m_extrapolada / m_real)) %>%
  transmute(carrera,
            m_real_2019 = round(m_real),
            m_extrapolada_2019 = round(m_extrapolada),
            ratio_extrap_real = round(m_extrapolada / m_real, 2))
print(as.data.frame(head(chequeo, 8)), row.names = FALSE)

# Figura: dumbbell rank original → destendenciado (2007-2013) ------------------
fig <- tab %>%
  transmute(carrera = tools::toTitleCase(tolower(carrera)),
            es_qf = carrera == "Química y Farmacia",
            r_orig = rank_orig, r_dt = rank_dt0713) %>%
  pivot_longer(c(r_orig, r_dt), names_to = "spec", values_to = "rank") %>%
  mutate(spec = recode(spec, r_orig = "θ̂ original", r_dt = "θ̂ destendenciado"))

g <- ggplot(fig, aes(x = spec, y = rank, group = carrera)) +
  geom_line(aes(color = es_qf, linewidth = es_qf), alpha = 0.7) +
  geom_point(aes(color = es_qf), size = 2.4) +
  geom_text(data = subset(fig, spec == "θ̂ destendenciado"),
            aes(label = carrera), hjust = -0.1, size = 2.7) +
  scale_y_reverse(breaks = 1:nrow(tab)) +
  scale_color_manual(values = c(`FALSE` = "grey60", `TRUE` = "#B22222"), guide = "none") +
  scale_linewidth_manual(values = c(`FALSE` = 0.5, `TRUE` = 1.3), guide = "none") +
  expand_limits(x = 3.2) +
  labs(title = "Re-ranking del pool: θ̂ original (base plana) → θ̂ destendenciado",
       subtitle = "QF (rojo) sigue rank 2 en ambas specs; cambia QUIÉN es 1º (Obstetricia → Med. Veterinaria: artefactos de pre-tendencia opuestos). Sensibilidad post-hoc.",
       x = NULL, y = "Rank (1 = mayor salto)",
       caption = "Destendenciado: extrapola pre-tendencia 2007-2013. Ver chequeo de credibilidad de la extrapolación.") +
  theme_minimal(base_size = 12)

ggsave("output/figuras/reranking_theta_destendenciado.png", g, width = 10.5, height = 7.5, dpi = 300)
cat("\nFigura guardada en output/figuras/reranking_theta_destendenciado.png\n")
