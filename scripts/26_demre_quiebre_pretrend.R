# ==============================================================================
# 26_demre_quiebre_pretrend.R
# QUIEBRE pre/post 2014 en demanda (DEMRE): neutraliza el "Obstetricia le gana".
#
# Motivo: en el cambio 2013->2019 (script 25) QF es rank 3/18 y la única que la
# supera en las 3 medidas es OBSTETRICIA. Pero Obstetricia venía subiendo de ANTES
# (pre-trend), mientras QF tiene un QUIEBRE limpio (caía antes, sube después). Un
# efecto causal se ve como QUIEBRE, no como nivel de cambio. Se ranquea a las 18
# por ACELERACIÓN = crecimiento post (2013->2019) menos pre (2007->2013).
#
# Conjunto TRIPLE-BALANCEADO: universidades que ofrecen la carrera en 2007, 2013 Y
# 2019 (para que pre y post se midan sobre la misma base). Outcome: postulaciones de
# 1a preferencia (demanda directa, no contaminada por el cambio 8->10 prefs de 2012).
# ==============================================================================

suppressMessages({library(dplyr); library(stringr); library(tidyr)})

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
norm <- function(x){x<-toupper(iconv(x,to="ASCII//TRANSLIT")); gsub("\\s+"," ",trimws(gsub("[^A-Z ]"," ",x)))}
panel$cn <- norm(panel$carrera)
reglas <- list(
  c("MEDICINA VETERINARIA","MEDICINA VETERINARIA"), c("QUIMICA Y FARMACIA","QUIMICA Y FARMACIA"),
  c("INGENIERIA COMERCIAL","INGENIERIA COMERCIAL"), c("INGENIERIA CIVIL INDUSTRIAL","INGENIERIA CIVIL INDUSTRIAL"),
  c("INGENIERIA EN CONSTRUCCION","INGENIERIA EN CONSTRUCCION"), c("TECNOLOGIA MEDICA","TECNOLOGIA MEDICA"),
  c("TERAPIA OCUPACIONAL","TERAPIA OCUPACIONAL"), c("NUTRICION","NUTRICION Y DIETETICA"),
  c("OBSTETRICIA","OBSTETRICIA Y PUERICULTURA"), c("CONTADOR","CONTADOR AUDITOR"),
  c("MEDICINA","MEDICINA"), c("ODONTOLOGIA","ODONTOLOGIA"), c("DERECHO","DERECHO"),
  c("FONOAUDIOLOGIA","FONOAUDIOLOGIA"), c("ARQUITECTURA","ARQUITECTURA"),
  c("ENFERMERIA","ENFERMERIA"), c("KINESIOLOGIA","KINESIOLOGIA"), c("PSICOLOGIA","PSICOLOGIA"))
panel$grupo <- vapply(panel$cn, function(cn){for(r in reglas) if(grepl(r[1],cn,fixed=TRUE)) return(r[2]); NA_character_}, character(1))

# universidad x grupo x año (postulaciones 1a pref + corte)
uxg <- panel %>% filter(!is.na(grupo)) %>% group_by(grupo,universidad,anio) %>%
  summarise(post1=sum(post_primera), corte=mean(corte,na.rm=TRUE), .groups="drop")

# triple-balanceado: universidades presentes en 2007, 2013 y 2019
bal <- uxg %>% filter(anio %in% c(2007,2013,2019)) %>% group_by(grupo,universidad) %>%
  filter(all(c(2007,2013,2019) %in% anio)) %>% ungroup() %>% distinct(grupo,universidad)

serie <- uxg %>% semi_join(bal, by=c("grupo","universidad")) %>%
  group_by(grupo,anio) %>% summarise(post1=sum(post1), corte=mean(corte), .groups="drop")

g <- function(df,a,b) df$post1[df$anio==b]/df$post1[df$anio==a]-1
resumen <- serie %>% group_by(grupo) %>% summarise(
  n_univ   = length(unique(bal$universidad[bal$grupo==grupo[1]])),
  pre_pct  = round(100*(post1[anio==2013]/post1[anio==2007]-1)),
  post_pct = round(100*(post1[anio==2019]/post1[anio==2013]-1)),
  aceleracion = post_pct - pre_pct,
  corte_pre  = round(corte[anio==2013]-corte[anio==2007],1),
  corte_post = round(corte[anio==2019]-corte[anio==2013],1),
  corte_acel = round(corte_post - corte_pre,1), .groups="drop")

qf <- "QUIMICA Y FARMACIA"
rk <- function(v) paste0(which(order(-v)==which(resumen$grupo==qf)),"/",length(v))

cat("=== Postulaciones 1a pref: crecimiento PRE (07-13) vs POST (13-19) y ACELERACIÓN ===\n")
print(as.data.frame(resumen %>% select(grupo,n_univ,pre_pct,post_pct,aceleracion) %>%
                      arrange(desc(aceleracion))), row.names=FALSE)
cat(sprintf("\nRank de QF por NIVEL de cambio post (13-19): %s\n", rk(resumen$post_pct)))
cat(sprintf("Rank de QF por ACELERACIÓN (quiebre pre/post): %s   <- neutraliza Obstetricia\n", rk(resumen$aceleracion)))

cat("\n=== Corte: cambio PRE vs POST y aceleración ===\n")
print(as.data.frame(resumen %>% select(grupo,corte_pre,corte_post,corte_acel) %>%
                      arrange(desc(corte_acel))), row.names=FALSE)
cat(sprintf("\nRank de QF por aceleración del corte: %s\n", rk(resumen$corte_acel)))

saveRDS(resumen, "data/processed/demre_quiebre_pretrend.rds")
cat("\n[guardado] demre_quiebre_pretrend.rds\n")
