# ==============================================================================
# 31_demre_participacion_pool.R
# Participación de QF en el POOL TOTAL de postulantes (DEMRE), 2007-2019,
# Y comparación con las 18 carreras del pool (rank de QF por razón de participación).
#
# MOTIVO (Diego, 2026-08-24): (1) el crecimiento nominal de postulaciones de 1a
# preferencia podría ser artefacto de que el pool de postulantes creciera; se
# normaliza por el pool (participación). (2) para ser consistente con el corte y
# las postulaciones por cupo (rankeadas 3/18), se rankea el CAMBIO de participación
# de QF entre las 18 carreras comparables.
#
# Cada postulante tiene UNA sola 1a preferencia -> suma de post_primera sobre TODOS
# los programas = tamaño del pool. share_carrera = post1_carrera / pool.
#
# Insumo: data/processed/demre_panel_programa_2007_2019.rds (script 24).
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(tidyr); library(ggplot2)})

p <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")

# --- Pool total del sistema por año (todas las carreras, todos los programas) --
tot <- p %>% group_by(anio) %>%
  summarise(pool = sum(post_primera, na.rm = TRUE), .groups = "drop")

# --- Serie de participación de QF (todos sus programas) ------------------------
qf <- p %>% filter(es_qf) %>% group_by(anio) %>%
  summarise(post1_qf = sum(post_primera, na.rm = TRUE), .groups = "drop")
tab_qf <- tot %>% left_join(qf, by = "anio") %>%
  mutate(share_qf_pct = round(100 * post1_qf / pool, 3))

cat("=== Participación de QF en el pool (1a preferencia), 2007-2019 ===\n")
print(as.data.frame(tab_qf), row.names = FALSE)

a <- tab_qf[tab_qf$anio==2013,]; b <- tab_qf[tab_qf$anio==2019,]
cat(sprintf("\n2013->2019: pool %+.0f%% | QF %+.0f%% | participación %.3f%%->%.3f%% (razón %.2f)\n",
            100*(b$pool/a$pool-1), 100*(b$post1_qf/a$post1_qf-1),
            a$share_qf_pct, b$share_qf_pct, b$share_qf_pct/a$share_qf_pct))

# --- Clasificar programas en las 18 carreras (lógica del script 25) -----------
norm <- function(x){ x<-toupper(iconv(x,to="ASCII//TRANSLIT")); gsub("\\s+"," ",trimws(gsub("[^A-Z ]"," ",x))) }
p$cn <- norm(p$carrera)
reglas <- list(
  c("MEDICINA VETERINARIA","MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA","QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL","INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL","INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION","INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA","TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL","TERAPIA OCUPACIONAL"), c("NUTRICION","NUTRICION Y DIETETICA"),
  c("OBSTETRICIA","OBSTETRICIA Y PUERICULTURA"), c("CONTADOR","CONTADOR AUDITOR"),
  c("MEDICINA","MEDICINA"), c("ODONTOLOGIA","ODONTOLOGIA"), c("DERECHO","DERECHO"),
  c("FONOAUDIOLOGIA","FONOAUDIOLOGIA"), c("ARQUITECTURA","ARQUITECTURA"), c("ENFERMERIA","ENFERMERIA"),
  c("KINESIOLOGIA","KINESIOLOGIA"), c("PSICOLOGIA","PSICOLOGIA"))
clasif <- function(cn){ for(r in reglas) if(grepl(r[1],cn,fixed=TRUE)) return(r[2]); NA_character_ }
p$grupo <- vapply(p$cn, clasif, character(1))

# --- Participación por carrera-año --------------------------------------------
car <- p %>% filter(!is.na(grupo)) %>%
  group_by(grupo, anio) %>% summarise(post1 = sum(post_primera, na.rm=TRUE), .groups="drop") %>%
  left_join(tot, by="anio") %>% mutate(share = 100*post1/pool)

# --- Ranking del cambio 2013->2019 --------------------------------------------
rank_tab <- car %>% filter(anio %in% c(2013,2019)) %>%
  select(grupo, anio, share) %>% pivot_wider(names_from=anio, values_from=share) %>%
  mutate(d_share = `2019`-`2013`, ratio = `2019`/`2013`) %>%
  arrange(desc(ratio))
rk_ratio <- which(rank_tab$grupo=="QUIMICA Y FARMACIA")
rk_abs   <- which(arrange(rank_tab, desc(d_share))$grupo=="QUIMICA Y FARMACIA")

cat("\n=== Cambio de participación 2013->2019 por carrera (18), orden por razón ===\n")
print(as.data.frame(rank_tab %>% mutate(across(where(is.numeric), ~round(.,3)))), row.names=FALSE)
cat(sprintf("\nQF rank por RAZÓN (2019/2013): %d/18  | por cambio absoluto (pp): %d/18\n", rk_ratio, rk_abs))

saveRDS(list(qf_serie=tab_qf, ranking=rank_tab, rank_ratio=rk_ratio, rank_abs=rk_abs),
        "data/processed/demre_participacion_pool.rds")
cat("\n[guardado] data/processed/demre_participacion_pool.rds\n")

# --- Figura: participación por carrera-año, QF vs donantes (estilo Figura 6) ---
traj <- car %>% filter(grupo %in% rank_tab$grupo)
qf_line <- filter(traj, grupo=="QUIMICA Y FARMACIA")
fig <- ggplot() +
  geom_vline(xintercept=2013.5, linetype="dashed", color="grey50") +
  geom_line(data=filter(traj, grupo!="QUIMICA Y FARMACIA"),
            aes(anio, share, group=grupo), color="grey78", linewidth=0.4) +
  geom_line(data=qf_line, aes(anio, share), color="#B22222", linewidth=1.2) +
  geom_point(data=qf_line, aes(anio, share), color="#B22222", size=1.6) +
  annotate("text", x=2019, y=qf_line$share[qf_line$anio==2019]+0.15, label="QF",
           color="#B22222", fontface="bold", hjust=1) +
  scale_x_continuous(breaks=seq(2007,2019,2)) +
  labs(title="Participación en el pool de postulantes: QF (rojo) vs. 17 donantes",
       subtitle="Postulaciones de 1a preferencia de cada carrera como % del total del sistema (DEMRE)",
       x=NULL, y="Participación en el pool (%)") +
  theme_minimal(base_size=12)
ggsave("output/figuras/demre_participacion_qf_vs_donantes.png", fig, width=8, height=5, dpi=150)
cat("[figura] output/figuras/demre_participacion_qf_vs_donantes.png\n")
