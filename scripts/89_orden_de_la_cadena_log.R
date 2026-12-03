# ==============================================================================
# 89_orden_de_la_cadena_log.R
# Versión POSTERIOR del orden de la cadena (hallazgo 1bl): la oferta en logaritmos
# del número de instituciones. Un solo cambio; todo lo demás idéntico al script 88.
#
# Criterio fijado y subido antes de correr: docs/criterio_orden_de_la_cadena_log.md
# (commit ffa6fec). Declarada posterior a 1bl; pesa menos que la versión fijada.
# Insumo: data/processed/orden_de_la_cadena.rds (series del script 88).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})

qf <- "QUIMICA Y FARMACIA"
cand <- 2010:2018

quiebre <- function(y, anio) {
  n <- length(y)
  r <- bind_rows(lapply(cand, function(k) {
    d <- as.integer(anio >= k)
    data.frame(k = k, ssr = sum(resid(lm(y ~ d))^2), salto = mean(y[d == 1]) - mean(y[d == 0]))
  }))
  lw <- -(n - 2) / 2 * log(r$ssr); r$peso <- exp(lw - max(lw)) / sum(exp(lw - max(lw)))
  b <- which.min(r$ssr)
  data.frame(anio_q = r$k[b], salto = r$salto[b], peso = r$peso[b])
}

s88 <- readRDS("data/processed/orden_de_la_cadena.rds")
series <- s88$series
stopifnot(all(series$valor[series$eslabon == "oferta"] > 0))
series <- series %>% mutate(valor = ifelse(eslabon == "oferta", log(valor), valor))   # EL ÚNICO CAMBIO
carreras <- sort(unique(series$carrera)); stopifnot(length(carreras) == 18)

quiebres <- bind_rows(lapply(unique(series$eslabon), function(e) {
  s <- series %>% filter(eslabon == e)
  bind_rows(lapply(carreras, function(c) {
    otras <- if (c == qf) setdiff(carreras, qf) else setdiff(carreras, c(qf, c))
    d <- s %>% group_by(anio) %>% summarise(y = valor[carrera == c] - mean(valor[carrera %in% otras]), .groups = "drop")
    cbind(data.frame(eslabon = e, carrera = c), quiebre(d$y, d$anio))
  }))
}))
# Guarda: demanda, matrícula y corte no cambian respecto del script 88.
q88 <- s88$quiebres %>% filter(eslabon != "oferta") %>% arrange(eslabon, carrera)
q89 <- quiebres %>% filter(eslabon != "oferta") %>% arrange(eslabon, carrera)
stopifnot(identical(q88$anio_q, q89$anio_q), max(abs(q88$salto - q89$salto)) < 1e-10)

tabla <- quiebres %>% select(carrera, eslabon, anio_q, salto) %>%
  pivot_wider(names_from = eslabon, values_from = c(anio_q, salto)) %>%
  mutate(c1_alza = salto_demanda > 0 & salto_oferta > 0 & salto_matricula > 0,
         c2_post = anio_q_demanda >= 2015 & anio_q_oferta >= 2015 & anio_q_matricula >= 2015,
         c3_orden = anio_q_demanda <= anio_q_oferta & anio_q_oferta <= anio_q_matricula,
         sigue = c1_alza & c2_post & c3_orden) %>% arrange(desc(sigue), carrera)

cat("=== Oferta en log: QF menos el promedio de las otras 17 ===\n")
print(as.data.frame(series %>% filter(eslabon == "oferta") %>% group_by(anio) %>%
                      summarise(log_qf = round(valor[carrera == qf], 3), prom_otras = round(mean(valor[carrera != qf]), 3),
                                dif = round(valor[carrera == qf] - mean(valor[carrera != qf]), 3), .groups = "drop")), row.names = FALSE)

cat("\n=== Año de quiebre y salto por eslabón (oferta en log) ===\n")
print(as.data.frame(tabla %>% transmute(carrera, dem = anio_q_demanda, ofe = anio_q_oferta, mat = anio_q_matricula,
                                        s_dem = round(salto_demanda, 2), s_ofe = round(salto_oferta, 3),
                                        s_mat = round(salto_matricula, 3), alza = c1_alza, post2015 = c2_post,
                                        orden = c3_orden, sigue)), row.names = FALSE)

m <- sum(tabla$sigue); qf_sigue <- tabla$sigue[tabla$carrera == qf]
lect <- if (!qf_sigue) "NO APOYA" else if (m <= 2) "APOYA LA CADENA" else "DÉBIL"
f <- tabla %>% filter(carrera == qf)
cat(sprintf("\nCarreras que siguen la cadena: %d de 18 (%s)\n", m, paste(tabla$carrera[tabla$sigue], collapse = ", ")))
cat(sprintf("QF la sigue: %s | LECTURA: %s\n", qf_sigue, lect))
cat("Condiciones de QF: al alza =", f$c1_alza, "| 2015 o después =", f$c2_post, "| en orden =", f$c3_orden, "\n")
cat("Carreras que cumplen cada condición: alza", sum(tabla$c1_alza), "| post 2015", sum(tabla$c2_post),
    "| orden", sum(tabla$c3_orden), "\n")
cat("Quiebre de la oferta de QF (log):\n"); print(as.data.frame(quiebres %>% filter(carrera == qf, eslabon == "oferta")), row.names = FALSE)

fig <- quiebres %>% filter(eslabon != "corte") %>%
  mutate(eslabon = factor(eslabon, c("demanda", "oferta", "matricula"), c("Demanda (plan A)", "Oferta (log instituciones)", "Matrícula")),
         es_qf = carrera == qf, sube = salto > 0)
g <- ggplot(fig, aes(anio_q, eslabon)) +
  annotate("rect", xmin = 2014.5, xmax = 2018.5, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_jitter(data = filter(fig, !es_qf), aes(shape = sube), height = 0.18, width = 0.12, color = "grey55", size = 2.2) +
  geom_point(data = filter(fig, es_qf), color = "#B22222", size = 4.5) +
  geom_path(data = filter(fig, es_qf) %>% arrange(eslabon), aes(group = 1), color = "#B22222", linewidth = 0.8) +
  scale_shape_manual(values = c("TRUE" = 16, "FALSE" = 1), labels = c("TRUE" = "Al alza", "FALSE" = "A la baja"), name = NULL) +
  scale_x_continuous(breaks = cand) +
  labs(x = "Año de quiebre estimado (admisión)", y = NULL, title = "El orden de la cadena, con la oferta en logaritmos",
       subtitle = "Versión posterior a 1bl. QF en rojo, las otras 17 en gris; sombreado: desde 2015") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
                                        legend.position = "top", legend.justification = "left")
ggsave("output/figuras/orden_de_la_cadena_log.png", g, width = 8, height = 4.5, dpi = 150)
cat("\n[figura] output/figuras/orden_de_la_cadena_log.png\n")

saveRDS(list(quiebres = quiebres, tabla = tabla, m = m, lectura = lect), "data/processed/orden_de_la_cadena_log.rds")
cat("[guardado] data/processed/orden_de_la_cadena_log.rds\n")
