# ==============================================================================
# 87_anio_de_quiebre_plan_a.R
# Año de quiebre de "de plan B a plan A" (hallazgos 1bh-1bj). Cada explicación
# predice un año distinto: colusión 2013-2014, Ley 20.724 2015, gratuidad 2016,
# episodios de fines de 2017 en 2017-2018.
#
# Criterio fijado y subido antes de correr: docs/criterio_anio_de_quiebre_plan_a.md
# (commit 2c3f97b).
#
# Serie principal: QF menos el promedio de las 17 del pool, 2007-2019. Un solo cambio
# de nivel; candidatos 2010-2018; año estimado = mínimo error cuadrático; peso de
# cada año proporcional a SSR(k)^(-(n-2)/2).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

qf <- "QUIMICA Y FARMACIA"
cand <- 2010:2018
b <- readRDS("data/processed/demre_bateria.rds")$medidas %>% filter(medida == "b") %>% select(carrera, anio, valor)
stopifnot(n_distinct(b$carrera) == 18, n_distinct(b$anio) == 13)
pool <- setdiff(unique(b$carrera), qf)

quiebre <- function(y, anio) {
  n <- length(y)
  r <- bind_rows(lapply(cand, function(k) {
    d <- as.integer(anio >= k)
    data.frame(anio_k = k, ssr = sum(resid(lm(y ~ d))^2), salto = mean(y[d == 1]) - mean(y[d == 0]))
  }))
  lw <- -(n - 2) / 2 * log(r$ssr); r$peso <- exp(lw - max(lw)) / sum(exp(lw - max(lw)))
  r
}
lee <- function(r) {
  k <- r$anio_k[which.min(r$ssr)]
  w <- setNames(r$peso, r$anio_k)
  colusion <- sum(w[c("2013", "2014")]); grat <- w[["2016"]]
  lect <- if (k == 2015 && w[["2015"]] > colusion && w[["2015"]] > grat) "APOYA A LA LEY" else
          if (k == 2015) "AMBIGUO" else if (k %in% 2013:2014) "APUNTA A LA COLUSIÓN" else
          if (k == 2016) "APUNTA A LA GRATUIDAD" else if (k %in% 2017:2018) "APUNTA A LOS EPISODIOS DE 2017" else
          "QUIEBRE ANTERIOR A LOS EPISODIOS"
  list(k = k, peso_k = w[[as.character(k)]], colusion = colusion, gratuidad = grat, lectura = lect)
}

# --- Principal: QF menos el promedio del pool -----------------------------------
serie_qf <- b %>% group_by(anio) %>%
  summarise(qf = valor[carrera == qf], pool = mean(valor[carrera != qf]), .groups = "drop") %>%
  mutate(dif = qf - pool)
r_qf <- quiebre(serie_qf$dif, serie_qf$anio); l_qf <- lee(r_qf)
cat("=== Serie principal: QF menos el promedio del pool (pp) ===\n")
print(as.data.frame(serie_qf %>% mutate(across(-anio, ~ round(.x, 2)))), row.names = FALSE)
cat("\n=== Perfil por año candidato ===\n")
print(as.data.frame(r_qf %>% mutate(ssr = round(ssr, 1), salto = round(salto, 2), peso = round(peso, 3))), row.names = FALSE)
cat(sprintf("\nAño estimado: %d (peso %.3f) | peso colusión 2013+2014 = %.3f | peso gratuidad 2016 = %.3f\n",
            l_qf$k, l_qf$peso_k, l_qf$colusion, l_qf$gratuidad))
cat("LECTURA:", l_qf$lectura, "\n")

# --- Secundario 1: QF sin restar el pool ----------------------------------------
r_raw <- quiebre(serie_qf$qf, serie_qf$anio); l_raw <- lee(r_raw)
cat(sprintf("\n=== Secundario: QF sin restar el pool === año %d, peso %.3f, salto %+.2f | %s\n",
            l_raw$k, l_raw$peso_k, r_raw$salto[r_raw$anio_k == l_raw$k], l_raw$lectura))
print(round(setNames(r_raw$peso, r_raw$anio_k), 3))

# --- Secundario 2: las 17 carreras del pool (su serie menos las otras 16) --------
otras <- bind_rows(lapply(pool, function(c) {
  s <- b %>% filter(carrera %in% pool) %>% group_by(anio) %>%
    summarise(dif = valor[carrera == c] - mean(valor[carrera != c]), .groups = "drop")
  r <- quiebre(s$dif, s$anio); k <- r$anio_k[which.min(r$ssr)]
  data.frame(carrera = c, anio_estimado = k, salto = r$salto[r$anio_k == k], peso = r$peso[r$anio_k == k])
}))
todas <- bind_rows(data.frame(carrera = "QF", anio_estimado = l_qf$k, salto = r_qf$salto[r_qf$anio_k == l_qf$k],
                              peso = l_qf$peso_k), otras) %>% arrange(desc(abs(salto)))
cat("\n=== Secundario: año estimado y salto de cada carrera (ordenadas por |salto|) ===\n")
print(as.data.frame(todas %>% mutate(salto = round(salto, 2), peso = round(peso, 3))), row.names = FALSE)
cat(sprintf("Carreras del pool con quiebre estimado en 2015: %d de 17\n", sum(otras$anio_estimado == 2015)))
cat(sprintf("Lugar del salto de QF entre las 18: %d\n", which(todas$carrera == "QF")))
cat("Carreras del pool con quiebre en 2015 y salto positivo:", paste(otras$carrera[otras$anio_estimado == 2015 & otras$salto > 0], collapse = ", "), "\n")

# --- Figura -----------------------------------------------------------------------
k <- l_qf$k; pre <- mean(serie_qf$dif[serie_qf$anio < k]); post <- mean(serie_qf$dif[serie_qf$anio >= k])
paso <- data.frame(anio = c(2006.5, k - 0.5, k - 0.5, 2019.5), y = c(pre, pre, post, post))
g1 <- ggplot(serie_qf, aes(anio, dif)) +
  geom_hline(yintercept = 0, color = "grey70") +
  geom_line(data = paso, aes(anio, y), color = "grey40", linetype = "22", linewidth = 0.8) +
  geom_line(color = "#B22222", linewidth = 1) + geom_point(color = "#B22222", size = 2) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "QF menos el promedio del pool (pp)",
       title = "De plan B a plan A: ¿cuándo cambia de nivel?",
       subtitle = sprintf("Cambio de nivel estimado en la admisión %d (línea gris)", k)) +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
ggsave("output/figuras/plan_a_anio_de_quiebre.png", g1, width = 8, height = 4.5, dpi = 150)

etq <- c("2010" = "", "2011" = "", "2012" = "", "2013" = "colusión", "2014" = "colusión", "2015" = "ley",
         "2016" = "gratuidad", "2017" = "aperturas", "2018" = "ingreso y decreto")
g2 <- ggplot(r_qf, aes(factor(anio_k), peso, fill = anio_k == 2015)) +
  geom_col(width = 0.7) + geom_text(aes(label = etq[as.character(anio_k)]), vjust = -0.4, size = 3.2, color = "grey30") +
  scale_fill_manual(values = c("TRUE" = "#B22222", "FALSE" = "grey70"), guide = "none") +
  scale_y_continuous(labels = function(x) paste0(round(100 * x), "%"), expand = expansion(mult = c(0, 0.12))) +
  labs(x = "Año de quiebre candidato (admisión)", y = "Peso de la evidencia",
       title = "Peso de cada año como momento del cambio") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        panel.grid.major.x = element_blank())
ggsave("output/figuras/plan_a_peso_por_anio.png", g2, width = 8, height = 4.5, dpi = 150)
cat("\n[figuras] output/figuras/plan_a_anio_de_quiebre.png, output/figuras/plan_a_peso_por_anio.png\n")

saveRDS(list(serie = serie_qf, perfil = r_qf, lectura = l_qf, sin_pool = list(perfil = r_raw, lectura = l_raw),
             otras = todas), "data/processed/plan_a_anio_de_quiebre.rds")
cat("[guardado] data/processed/plan_a_anio_de_quiebre.rds\n")
