# ==============================================================================
# 44_titulados_event_study_2025.R
# Event-study de TITULADOS sobre el pool de 18, extendido a 2025.
#
# MOTIVO: el manuscrito deja una predicción falsable: el efecto sobre titulación
# debería emerger entre 2025 y 2028, cuando egrese el grueso de las cohortes que
# ingresaron durante el alza de matrícula (duración efectiva de 7 años, script 36:
# la cohorte 2018 llega a su mediana de titulación en 2025). MINEDUC publicó los
# titulados 2025 el 2026-09-07 (versión 20260817, script 43). Este script mira el
# primer año de esa ventana.
#
# ESPECIFICACIÓN: idéntica al script 30 (plm within, efecto individual + factor
# de año, dummies tratamiento x año construidas a mano, base 2013), con la ventana
# extendida a 2007-2025. Se verifica primero que la versión 2007-2024 reproduce
# exacto los coeficientes guardados por el script 30.
#
# VERSIONES DE DATOS: dos combinaciones, para mostrar que la revisión de MINEDUC
# no mueve el resultado.
#   V1: serie 20250718 (2007-2024) + 2025 de la versión 20260817
#   V2: serie 20250718 (2007-2023) + 2024 y 2025 de la versión 20260817
#
# INFERENCIA: la del proyecto para un solo tratado. Placebo in-space: se reestima
# el event-study tratando a cada una de las 18 carreras como si fuera la tratada y
# se ubica el coeficiente de QF entre los 18. Piso p = 1/18 = 0,056. Los p-values
# iid del plm se guardan pero NO se usan para concluir.
#
# PRE-COMPROMISO, escrito antes de ver los coeficientes de 2025: la predicción del
# paper se CONFIRMA si el β de 2025 de QF es positivo y queda en el tramo alto de
# los placebos; se CONTRADICE si es negativo o queda en el tramo bajo; un β cercano
# a cero o en el tramo medio NO confirma ni contradice, por tratarse de un solo
# año de una ventana de cuatro y de una primera publicación.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(stringr); library(plm);
                  library(broom); library(ggplot2)})

qf <- "QUIMICA Y FARMACIA"

hist  <- readRDS("data/processed/titulados_pool18_event_study.rds")
v43   <- readRDS("data/processed/titulados_version_20260817.rds")
p_old <- hist$panel %>% select(carrera, anio, n_titulados)
n25   <- v43$titulados_2025 %>% transmute(carrera, anio = 2025L, n_titulados = n)
n24   <- v43$comparacion_2024 %>% transmute(carrera, anio = 2024L, n_titulados = nuevo)

versiones <- list(
  V0 = p_old,
  V1 = bind_rows(p_old, n25),
  V2 = bind_rows(p_old %>% filter(anio <= 2023), n24, n25)
)

# ---- Event-study con la especificación del script 30 ------------------------
es <- function(panel, tratada) {
  anios <- sort(unique(panel$anio))
  d <- panel %>%
    mutate(log_titulados = log(n_titulados),
           tratamiento = as.integer(carrera == tratada),
           anio_relativo = anio - 2014)
  stopifnot(all(is.finite(d$log_titulados)))
  stopifnot(nrow(d) == n_distinct(d$carrera) * length(anios))
  rel <- setdiff(sort(unique(d$anio_relativo)), -1)
  nm  <- paste0("trat_x_t", ifelse(rel < 0, paste0("m", abs(rel)), paste0("p", rel)))
  for (i in seq_along(rel)) d[[nm[i]]] <- d$tratamiento * as.integer(d$anio_relativo == rel[i])
  pd <- pdata.frame(d, index = c("carrera", "anio"))
  f  <- as.formula(paste("log_titulados ~", paste(nm, collapse = " + "), "+ factor(anio)"))
  m  <- plm(f, data = pd, model = "within", effect = "individual")
  tidy(m) %>% filter(str_detect(term, "^trat_x_t")) %>%
    mutate(anio = 2014 + ifelse(str_detect(term, "_tm"), -1, 1) *
                  as.integer(str_extract(term, "\\d+$"))) %>%
    select(anio, estimate, std.error, p.value)
}

# ---- Chequeo: V0 reproduce el script 30 --------------------------------------
c0  <- es(versiones$V0, qf)
ref <- hist$coefs %>% filter(!is.na(term)) %>% select(anio, estimate)
dif <- max(abs(c0$estimate - ref$estimate[match(c0$anio, ref$anio)]))
cat(sprintf("=== Chequeo: V0 (2007-2024) vs. coeficientes del script 30: máx. dif = %.2e ===\n\n", dif))
stopifnot(dif < 1e-10)

# ---- Coeficientes de QF y placebo in-space en V1 y V2 ------------------------
correr <- function(v) {
  panel <- versiones[[v]]
  carreras <- sort(unique(panel$carrera))
  todos <- bind_rows(lapply(carreras, function(k) es(panel, k) %>% mutate(unidad = k)))
  todos %>% group_by(anio) %>%
    mutate(rank_desc = rank(-estimate), n = n()) %>% ungroup() %>%
    mutate(version = v, es_qf = unidad == qf)
}
res <- bind_rows(correr("V1"), correr("V2"))

cat("=== β de QF por año, V1 y V2 (base 2013; rank 1 = el más alto de 18) ===\n")
print(as.data.frame(res %>% filter(es_qf, anio >= 2019) %>%
  select(version, anio, estimate, p_iid = p.value, rank_desc) %>%
  mutate(estimate = round(estimate, 3), p_iid = round(p_iid, 3),
         pct = round(100 * (exp(estimate) - 1), 1)) %>%
  pivot_wider(names_from = version, values_from = c(estimate, pct, rank_desc, p_iid))),
  row.names = FALSE)

cat("\n=== 2025: las 18 unidades ordenadas por β (V1) ===\n")
print(as.data.frame(res %>% filter(version == "V1", anio == 2025) %>% arrange(desc(estimate)) %>%
  transmute(unidad, beta_2025 = round(estimate, 3), rank_desc)), row.names = FALSE)

qf25 <- res %>% filter(es_qf, anio == 2025)
cat("\n=== Lectura contra el pre-compromiso ===\n")
for (i in seq_len(nrow(qf25))) {
  r <- qf25$rank_desc[i]; b <- qf25$estimate[i]
  veredicto <- if (b > 0 && r <= 6) "CONFIRMA (positivo y en el tercio alto)" else
               if (b < 0 || r >= 13) "CONTRADICE (negativo o en el tercio bajo)" else
               "NO CONFIRMA NI CONTRADICE (tramo medio o cercano a cero)"
  cat(sprintf("  %s: β2025 = %+.3f, rank %d/18 (p placebo una cola = %.3f) -> %s\n",
              qf25$version[i], b, r, r / 18, veredicto))
}

saveRDS(list(coefs_v0 = c0, placebos = res), "data/processed/titulados_event_study_2025.rds")

# ---- Figura: QF contra los 17 placebos, V1 ----------------------------------
fig <- bind_rows(res %>% filter(version == "V1"),
                 tibble(anio = 2013, estimate = 0, unidad = unique(res$unidad), es_qf = unique(res$unidad) == qf,
                        version = "V1"))
p <- ggplot(fig %>% arrange(es_qf), aes(anio, estimate, group = unidad)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
  annotate("rect", xmin = 2024.5, xmax = 2025.5, ymin = -Inf, ymax = Inf, alpha = 0.08, fill = "#2166AC") +
  geom_line(data = ~ filter(.x, !es_qf), colour = "grey70", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, es_qf), colour = "#2166AC", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, es_qf), colour = "#2166AC", size = 1.6) +
  scale_x_continuous(breaks = seq(2007, 2025, 2)) +
  labs(x = NULL, y = "Coeficiente (log puntos, base 2013)") +
  theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank())
ggsave("output/figuras/titulados_event_study_2025.png", p, width = 7, height = 3.8, dpi = 300)

cat("\n[guardado] data/processed/titulados_event_study_2025.rds\n")
cat("[guardado] output/figuras/titulados_event_study_2025.png\n")
