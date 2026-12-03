# ==============================================================================
# 32_figuras_demanda_oferta.R
# (Diego, 2026-08-24) Tres figuras sobre demanda vs. oferta de QF:
#
#  FIG 7 (revisada): participación de QF en el pool de postulantes, INDEXADA a
#    2013=100 (antes estaba en niveles absolutos, incomparable entre carreras).
#    Opción 1A elegida: se indexa la PARTICIPACIÓN (share), que ya descuenta el
#    crecimiento general del sistema. Responde: ¿QF ganó terreno frente a las
#    demás carreras? (plana/cae antes de 2014, ~x2 después).
#
#  FIG 8 (nueva): para QF, DEMANDA (postulaciones 1a preferencia) vs. OFERTA
#    (cupos), ambas indexadas a 2013=100, sobre el conjunto de programas
#    INCUMBENTES (presentes TODOS los años 2007-2019 en el SUA). Mantener el set
#    fijo evita el artefacto de programas que se incorporan al sistema centralizado
#    en años tardíos (cupos que "aparecen" pero no son asientos nuevos reales).
#    La brecha demanda-cupos = la demanda por la carrera creció más rápido que los
#    asientos que esos programas ofrecen. Segmento SELECTIVO (margen intensivo).
#
#  FIG 9 (complemento): expansión EXTENSIVA en MINEDUC (cobertura total, no solo
#    selectivo): matrícula de primer año de QF y numero de instituciones que la
#    ofrecen, indexadas a 2013=100. Aca SI se ve entrar a las universidades nuevas.
#
# Insumos: data/processed/demre_panel_programa_2007_2019.rds (script 24)
#          data/processed/matricula_microdatos_2007_2024.rds (script 02)
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(tidyr); library(ggplot2)})

BASE <- 2013
col_qf   <- "#B22222"  # rojo QF
col_cupo <- "#2166AC"  # azul cupos/oferta
col_inst <- "#1B7837"  # verde instituciones
theme_p  <- theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "top", legend.title = element_blank())
idx <- function(x, anio, base = BASE) 100 * x / x[anio == base]

p <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")

# ------------------------------------------------------------------------------
# Clasificar programas en las 18 carreras (misma lógica que scripts 25/31)
# ------------------------------------------------------------------------------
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

tot <- p %>% group_by(anio) %>% summarise(pool = sum(post_primera, na.rm=TRUE), .groups="drop")

# ==============================================================================
# FIGURA 7 (revisada): participación indexada a 2013=100
# ==============================================================================
car <- p %>% filter(!is.na(grupo)) %>%
  group_by(grupo, anio) %>% summarise(post1 = sum(post_primera, na.rm=TRUE), .groups="drop") %>%
  left_join(tot, by="anio") %>% mutate(share = 100*post1/pool)

car_idx <- car %>% group_by(grupo) %>% arrange(anio) %>%
  filter(any(anio==BASE) && share[anio==BASE] > 0) %>%
  mutate(share_idx = idx(share, anio)) %>% ungroup()

qf_idx <- filter(car_idx, grupo=="QUIMICA Y FARMACIA")
cat("=== FIG 7: participación QF indexada (2013=100) ===\n")
print(as.data.frame(qf_idx %>% select(anio, share, share_idx) %>% mutate(across(where(is.numeric),~round(.,1)))), row.names=FALSE)

fig7 <- ggplot() +
  geom_hline(yintercept=100, color="grey85") +
  geom_vline(xintercept=2013.5, linetype="dashed", color="grey50") +
  geom_line(data=filter(car_idx, grupo!="QUIMICA Y FARMACIA"),
            aes(anio, share_idx, group=grupo), color="grey80", linewidth=0.4) +
  geom_line(data=qf_idx, aes(anio, share_idx), color=col_qf, linewidth=1.3) +
  geom_point(data=qf_idx, aes(anio, share_idx), color=col_qf, size=1.7) +
  annotate("text", x=2019, y=qf_idx$share_idx[qf_idx$anio==2019]+8, label="QF",
           color=col_qf, fontface="bold", hjust=1) +
  scale_x_continuous(breaks=seq(2007,2019,2)) +
  coord_cartesian(ylim=c(0, 260)) +
  labs(title="Demanda relativa por QF: participación en el pool de postulantes",
       subtitle="1a preferencia de cada carrera como % del pool, indexada a 2013=100. QF en rojo, 17 donantes en gris.",
       x=NULL, y="Participación en el pool (2013 = 100)") +
  theme_p
ggsave("output/figuras/demre_participacion_indexada.png", fig7, width=9, height=5.2, dpi=150)
cat("[figura] output/figuras/demre_participacion_indexada.png\n\n")

# ==============================================================================
# FIGURA 8 (nueva): QF demanda (1a pref) vs oferta (cupos), incumbentes, idx 2013
# ==============================================================================
# NOTA: el codigo 'cod' del DEMRE es especifico por año (cambia cada año), no sirve
# como llave estable. Se usa la UNIVERSIDAD: incumbentes = universidades que ofrecen
# QF en TODOS los años 2007-2019 (las 7 tradicionales selectivas). USACH, A. Bello,
# La Frontera, etc. entran mas tarde = incorporacion al SUA, se excluyen del set fijo.
qf_prog <- p %>% filter(es_qf) %>% mutate(u = norm(universidad))
n_anios <- n_distinct(qf_prog$anio)
incumb <- qf_prog %>% count(u) %>% filter(n == n_anios) %>% pull(u)
cat(sprintf("=== FIG 8: %d universidades QF incumbentes (presentes 2007-2019) ===\n", length(incumb)))

qf_bal <- qf_prog %>% filter(u %in% incumb) %>% group_by(anio) %>%
  summarise(demanda = sum(post_primera, na.rm=TRUE),
            cupos   = sum(cupos, na.rm=TRUE), .groups="drop") %>%
  arrange(anio) %>%
  mutate(demanda_idx = idx(demanda, anio), cupos_idx = idx(cupos, anio))
print(as.data.frame(qf_bal %>% mutate(across(where(is.numeric),~round(.,1)))), row.names=FALSE)

ld <- qf_bal %>% select(anio, demanda_idx, cupos_idx) %>%
  pivot_longer(-anio, names_to="serie", values_to="idx") %>%
  mutate(serie = recode(serie, demanda_idx="Demanda (postulaciones 1a preferencia)",
                                cupos_idx  ="Oferta (cupos ofrecidos)"))
fig8 <- ggplot(ld, aes(anio, idx, color=serie)) +
  geom_hline(yintercept=100, color="grey85") +
  geom_vline(xintercept=2013.5, linetype="dashed", color="grey50") +
  geom_line(linewidth=1.2) + geom_point(size=1.8) +
  scale_color_manual(values=c(col_qf, col_cupo)) +
  scale_x_continuous(breaks=seq(2007,2019,2)) +
  labs(title="La demanda por QF creció más rápido que los cupos que ofrece",
       subtitle="Universidades que ofrecen QF de forma continua 2007-2019 (admisión centralizada, DEMRE)",
       x=NULL, y="Índice (2013 = 100)") +
  theme_p
ggsave("output/figuras/demre_demanda_vs_cupos_qf.png", fig8, width=9, height=5.2, dpi=150)
cat("[figura] output/figuras/demre_demanda_vs_cupos_qf.png\n\n")

# ==============================================================================
# FIGURA 9 (relabeleada 2026-08-24): entrada de instituciones a QF = OFERTA pura.
# ANTES mezclaba matrícula (que NO es oferta, es cantidad de equilibrio). Se quita
# la matrícula: la oferta se mide por la ENTRADA de instituciones que dictan QF
# (conteo absoluto, MINEDUC = cobertura total del sistema). La matrícula ya es el
# outcome del análisis principal; repetirla acá como "oferta" confundía.
# ==============================================================================
m <- readRDS("data/processed/matricula_microdatos_2007_2024.rds")
m$cn <- norm(m$nomb_carrera)
qf_min <- m %>% filter(grepl("QUIMICA Y FARMACIA", cn, fixed=TRUE), anio <= 2019) %>%
  group_by(anio) %>% summarise(instituciones = n_distinct(nomb_inst), .groups="drop") %>%
  arrange(anio)
cat("=== FIG 9: instituciones que ofrecen QF (conteo, MINEDUC) ===\n")
print(as.data.frame(qf_min), row.names=FALSE)

fig9 <- ggplot(qf_min, aes(anio, instituciones)) +
  geom_vline(xintercept=2013.5, linetype="dashed", color="grey50") +
  geom_line(color=col_inst, linewidth=1.2) + geom_point(color=col_inst, size=2.2) +
  scale_x_continuous(breaks=seq(2007,2019,2)) +
  scale_y_continuous(breaks=seq(0,16,2), limits=c(0, NA)) +
  labs(title="La oferta se expandió: entrada de universidades a QF",
       subtitle="Número de instituciones que dictan QF (MINEDUC, cobertura total del sistema)",
       x=NULL, y="Instituciones que ofrecen QF") +
  theme_p
ggsave("output/figuras/mineduc_instituciones_qf.png", fig9, width=9, height=5.2, dpi=150)
cat("[figura] output/figuras/mineduc_instituciones_qf.png\n")

cat("\n[listo] 3 figuras en output/figuras/\n")
