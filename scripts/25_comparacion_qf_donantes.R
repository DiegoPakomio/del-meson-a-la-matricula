# ==============================================================================
# 25_comparacion_qf_donantes.R
# COMPARACIÓN QF vs. DONANTES en selectividad y demanda (DEMRE), 2013->2019.
#
# Responde la crítica oferta-vs-demanda: ¿el corte y la demanda por QF se movieron
# distinto que en carreras comparables? El corte solo no basta (depende de la marea
# del sistema); lo válido es QF RELATIVO al pool, estilo permutación.
#
# DOS OUTCOMES CO-PRIMARIOS:
#   1. CORTE (puntaje del último admitido) = selectividad.
#   2. POSTULACIONES DE 1a PREFERENCIA = demanda revelada directa.
#      + postulaciones por cupo = demanda relativa a la oferta.
#   CAVEAT: el sistema pasó de 8 a 10 preferencias en 2012 -> las postulaciones
#   TOTALES (cualquier pref) se inflan post-2012. La 1a preferencia NO se contamina
#   (siempre hay exactamente una). Por eso se usa 1a preferencia, no el total.
#
# DISEÑO: cambio 2013->2019 sobre un conjunto BALANCEADO por carrera (universidades
# que ofrecen la carrera en AMBOS años), para no confundir cambio real con cambio de
# composición / entrada de privadas al SUA. QF se ranquea entre las 18 (permutación).
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(tidyr); library(ggplot2)})

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")

# --- Normalización y clasificación de carreras del pool -----------------------
norm <- function(x) {
  x <- toupper(iconv(x, to = "ASCII//TRANSLIT"))
  gsub("\\s+", " ", trimws(gsub("[^A-Z ]", " ", x)))
}
panel$cn <- norm(panel$carrera)

# reglas en ORDEN de prioridad (primer match gana; veterinaria antes que medicina)
reglas <- list(
  c("MEDICINA VETERINARIA","MEDICINA VETERINARIA"),
  c("QUIMICA Y FARMACIA","QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL","INGENIERIA COMERCIAL"),
  c("INGENIERIA CIVIL INDUSTRIAL","INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION","INGENIERIA EN CONSTRUCCION"),
  c("TECNOLOGIA MEDICA","TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL","TERAPIA OCUPACIONAL"),
  c("NUTRICION","NUTRICION Y DIETETICA"),
  c("OBSTETRICIA","OBSTETRICIA Y PUERICULTURA"),
  c("CONTADOR","CONTADOR AUDITOR"),
  c("MEDICINA","MEDICINA"),
  c("ODONTOLOGIA","ODONTOLOGIA"),
  c("DERECHO","DERECHO"),
  c("FONOAUDIOLOGIA","FONOAUDIOLOGIA"),
  c("ARQUITECTURA","ARQUITECTURA"),
  c("ENFERMERIA","ENFERMERIA"),
  c("KINESIOLOGIA","KINESIOLOGIA"),
  c("PSICOLOGIA","PSICOLOGIA"))
clasificar <- function(cn) {
  for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2])
  NA_character_
}
panel$grupo <- vapply(panel$cn, clasificar, character(1))

# --- Diagnóstico de emparejamiento (validar antes de confiar) -----------------
diag <- panel %>% filter(!is.na(grupo)) %>%
  group_by(grupo) %>% summarise(
    programas = n(), universidades = n_distinct(universidad),
    en_2013 = sum(anio==2013) > 0, en_2019 = sum(anio==2019) > 0, .groups="drop") %>%
  arrange(desc(grupo=="QUIMICA Y FARMACIA"), desc(programas))
cat("=== Emparejamiento de carreras del pool (18 = QF + 17) ===\n")
print(as.data.frame(diag), row.names = FALSE)
cat("Grupos matcheados:", nrow(diag), "de 18 esperados\n")

# --- Agregar a universidad x grupo x año --------------------------------------
uxg <- panel %>% filter(!is.na(grupo)) %>%
  group_by(grupo, universidad, anio) %>% summarise(
    corte = mean(corte, na.rm = TRUE),
    post1 = sum(post_primera, na.rm = TRUE),
    cupos = sum(cupos, na.rm = TRUE), .groups = "drop")

# --- Conjunto BALANCEADO por grupo: universidades presentes en 2013 y 2019 ----
cambio <- uxg %>% filter(anio %in% c(2013, 2019)) %>%
  group_by(grupo, universidad) %>% filter(all(c(2013,2019) %in% anio)) %>% ungroup()

resumen <- cambio %>% group_by(grupo, anio) %>% summarise(
    n_univ = n_distinct(universidad),
    corte = mean(corte), post1 = sum(post1), cupos = sum(cupos),
    post_x_cupo = sum(post1)/sum(cupos), .groups = "drop") %>%
  pivot_wider(names_from = anio, values_from = c(corte, post1, cupos, post_x_cupo, n_univ)) %>%
  transmute(grupo, n_univ = n_univ_2013,
    corte_2013 = round(corte_2013,1), corte_2019 = round(corte_2019,1),
    d_corte = round(corte_2019 - corte_2013,1),
    post1_2013, post1_2019, g_post1_pct = round(100*(post1_2019/post1_2013 - 1)),
    ppc_2013 = round(post_x_cupo_2013,2), ppc_2019 = round(post_x_cupo_2019,2),
    d_ppc = round(post_x_cupo_2019 - post_x_cupo_2013,2))

# --- Ranking de QF entre las carreras (permutación) ---------------------------
rk <- function(v, g) { o <- order(-v); paste0(which(resumen$grupo[o]==g), "/", length(v)) }
qf <- "QUIMICA Y FARMACIA"
cat("\n=== Cambio 2013->2019 por carrera (conjunto balanceado) ===\n")
print(as.data.frame(resumen %>% arrange(desc(d_corte))), row.names = FALSE)

cat(sprintf("\n=== Posición de QF (1 = mayor aumento) entre %d carreras ===\n", nrow(resumen)))
cat(sprintf("  Corte (Δpuntos):            rank %s\n", rk(resumen$d_corte, qf)))
cat(sprintf("  Postul. 1a pref (crec %%):    rank %s\n", rk(resumen$g_post1_pct, qf)))
cat(sprintf("  Postul. por cupo (Δ):        rank %s\n", rk(resumen$d_ppc, qf)))

saveRDS(list(diag = diag, resumen = resumen, uxg = uxg),
        "data/processed/demre_comparacion_qf_donantes.rds")
cat("\n[guardado] demre_comparacion_qf_donantes.rds\n")

# --- Figura: trayectoria del corte, QF vs donantes (indexado a 2013) ----------
traj <- uxg %>%
  semi_join(cambio %>% distinct(grupo, universidad), by = c("grupo","universidad")) %>%
  group_by(grupo, anio) %>% summarise(corte = mean(corte), .groups="drop") %>%
  group_by(grupo) %>% mutate(idx = corte - corte[anio==2013]) %>% ungroup()
p <- ggplot() +
  geom_hline(yintercept = 0, color="grey70") +
  geom_vline(xintercept = 2013.5, linetype="dashed", color="grey50") +
  geom_line(data = filter(traj, grupo != qf), aes(anio, idx, group=grupo),
            color="grey75", linewidth=0.4) +
  geom_line(data = filter(traj, grupo == qf), aes(anio, idx), color="#B22222", linewidth=1.2) +
  labs(title="Corte relativo a 2013: QF (rojo) vs. 17 donantes",
       subtitle="Cambio en puntaje de corte respecto de 2013 (conjunto balanceado por carrera)",
       x=NULL, y="Δ corte vs. 2013 (puntos)") +
  theme_minimal(base_size=12)
ggsave("output/figuras/demre_corte_qf_vs_donantes.png", p, width=8, height=5, dpi=150)
cat("[figura] output/figuras/demre_corte_qf_vs_donantes.png\n")
