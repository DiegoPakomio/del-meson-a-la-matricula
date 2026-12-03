# ==============================================================================
# 37_sdid_demre_primeras_preferencias.R
# CONTROL SINTETICO (SDID) sobre la DEMANDA: postulaciones de 1a preferencia DEMRE.
#
# MOTIVO (revision externa 2026-09-09, obs. general #4; y critica #1 de Gemini
# 2026-08-24, que apuntaba al mismo lugar). El argumento del paper sobre demanda
# descansaba en rankings de CAMBIO y de ACELERACION. Objecion: ordenar por
# aceleracion NO separa un efecto inducido por la reforma de una REVERSION A LA
# MEDIA, porque la demanda de QF venia cayendo hasta tocar fondo en 2012-2014 y
# despues se recupera. Ademas, el excelente ajuste pre-tratamiento del SDID de
# MATRICULA se logra sobre una serie casi plana, que oculta esa trayectoria
# descendente de la demanda subyacente (la matricula se sostenia llenando cupos
# con 2as y 3as preferencias).
#
# QUE HACE ESTE SCRIPT: le exige al contrafactual reproducir la CAIDA previa. Se
# estima el mismo SDID, con el mismo pool congelado de 18 y la misma ventana, pero
# sobre log(postulaciones de 1a preferencia). Si el sintetico replica el descenso
# 2007-2013 (pre-RMSPE bajo) y QF aun asi se separa despues de 2014, la reversion a
# la media queda descartada: los donantes tienen sus propios ciclos y el sintetico
# los absorbe. Si el sintetico NO logra seguir la caida, el ejercicio no concluye y
# hay que decirlo.
#
# ESTATUS: robustez POST-HOC, NO pre-registrada (igual que el script 23 de
# incumbentes). El estimando pre-registrado sigue siendo el de matricula.
# OUTCOME DISTINTO al headline: esto es evidencia de MECANISMO (demanda revelada),
# no un segundo resultado causal principal.
#
# CONJUNTO BALANCEADO: universidades que ofrecen la carrera en LOS 13 ANIOS
# (2007-2019). Es mas exigente que el triple-balanceado del script 26 y elimina
# toda variacion por composicion: la serie no puede subir por entrada de programas.
# Para QF deja sus 7 incumbentes, de capacidad aproximadamente fija.
# ==============================================================================

suppressMessages({library(dplyr); library(synthdid); library(ggplot2)})

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf <- "QUIMICA Y FARMACIA"
stopifnot(length(setdiff(carreras_principal, qf)) == 17)

anios <- 2007:2019

panel <- readRDS("data/processed/demre_panel_programa_2007_2019.rds")
norm <- function(x){x <- toupper(iconv(x, to = "ASCII//TRANSLIT"))
                    gsub("[[:space:]]+", " ", trimws(gsub("[^A-Z ]", " ", x)))}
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
panel$grupo <- vapply(panel$cn, function(cn){
  for (r in reglas) if (grepl(r[1], cn, fixed = TRUE)) return(r[2]); NA_character_}, character(1))

uxg <- panel %>% filter(!is.na(grupo)) %>%
  group_by(grupo, universidad, anio) %>%
  summarise(post1 = sum(post_primera), .groups = "drop")

bal <- uxg %>% group_by(grupo, universidad) %>% filter(n_distinct(anio) == 13) %>%
  ungroup() %>% distinct(grupo, universidad)

serie <- uxg %>% semi_join(bal, by = c("grupo","universidad")) %>%
  group_by(grupo, anio) %>% summarise(post1 = sum(post1), .groups = "drop") %>%
  filter(grupo %in% carreras_principal) %>%
  rename(carrera = grupo)

stopifnot(nrow(serie) == length(carreras_principal) * length(anios))
stopifnot(all(serie$post1 > 0))

n_univ <- bal %>% filter(grupo %in% carreras_principal) %>% count(grupo, name = "n_univ")
cat("=== universidades por carrera en el conjunto balanceado (13 anios) ===\n")
print(as.data.frame(n_univ), row.names = FALSE)

# --------------------------------------------------------------- estimacion --
prep <- function(aa_win, dat = serie) {
  df <- dat %>% filter(anio %in% aa_win) %>%
    mutate(logp = log(post1), treat = as.integer(carrera == qf & anio >= 2014))
  panel.matrices(as.data.frame(df), unit = "carrera", time = "anio",
                 outcome = "logp", treatment = "treat")
}

S <- prep(anios)
est <- synthdid_estimate(S$Y, S$N0, S$T0)
att_primario <- as.numeric(est)

w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
Y <- S$Y; N0 <- S$N0; T0 <- S$T0
ctrl <- 1:N0; trt <- nrow(Y)
sc <- as.numeric(om %*% Y[ctrl, , drop = FALSE])
offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))
cf <- sc + offset
gap <- Y[trt, ] - cf
aa <- as.integer(colnames(Y)); names(gap) <- aa
pre_rmspe <- sqrt(mean(gap[aa <= 2013]^2))

S2 <- prep(c(2007:2013, 2016:2019))
att_secundario <- as.numeric(synthdid_estimate(S2$Y, S2$N0, S2$T0))

cat("\n=== SDID sobre log(postulaciones 1a preferencia) ===\n")
cat(sprintf("pre-RMSPE = %.4f  (el de matricula es 0,039)\n", pre_rmspe))
cat(sprintf("ATT 2014-2019 = %+.4f  (%+.1f%%)\n", att_primario, (exp(att_primario)-1)*100))
cat(sprintf("ATT 2016-2019 = %+.4f  (%+.1f%%)\n", att_secundario, (exp(att_secundario)-1)*100))

cat("\n--- DIAGNOSTICO CLAVE: el sintetico reproduce la CAIDA previa? ---\n")
comp <- data.frame(anio = aa,
                   QF_obs = round(exp(Y[trt, ])),
                   QF_sint = round(exp(cf)),
                   gap_log = round(gap, 3))
print(comp, row.names = FALSE)
cat(sprintf("\nCaida observada 2007->2013: %+.1f%% | caida del sintetico: %+.1f%%\n",
            (exp(Y[trt, "2013"] - Y[trt, "2007"]) - 1) * 100,
            (exp(cf[aa == 2013] - cf[aa == 2007]) - 1) * 100))
cat(sprintf("Alza observada 2013->2019: %+.1f%% | alza del sintetico: %+.1f%%\n",
            (exp(Y[trt, "2019"] - Y[trt, "2013"]) - 1) * 100,
            (exp(cf[aa == 2019] - cf[aa == 2013]) - 1) * 100))

cat("\npesos de unidad (omega) no despreciables:\n")
ow <- sort(setNames(round(as.numeric(om), 3), rownames(Y)[ctrl]), decreasing = TRUE)
print(ow[ow >= 0.02])

# --------------------------------------------- inferencia placebo in-space ---
# Estandar Abadie: al tratar a un donante como placebo, QF sale del pool.
placebo_att <- function(unidad, aa_win) {
  dat <- serie %>% filter(carrera != qf)
  df <- dat %>% filter(anio %in% aa_win) %>%
    mutate(logp = log(post1), treat = as.integer(carrera == unidad & anio >= 2014))
  SM <- panel.matrices(as.data.frame(df), unit = "carrera", time = "anio",
                       outcome = "logp", treatment = "treat")
  e <- synthdid_estimate(SM$Y, SM$N0, SM$T0)
  ww <- attr(e, "weights")
  Yp <- SM$Y; cp <- 1:SM$N0; tp <- nrow(Yp)
  scp <- as.numeric(ww$omega %*% Yp[cp, , drop = FALSE])
  offp <- sum(ww$lambda * (Yp[tp, 1:SM$T0] - scp[1:SM$T0]))
  gp <- Yp[tp, ] - (scp + offp)
  ap <- as.integer(colnames(Yp))
  c(att = as.numeric(e), pre_rmspe = sqrt(mean(gp[ap <= 2013]^2)))
}

donantes <- setdiff(carreras_principal, qf)
plac <- t(vapply(donantes, function(d) placebo_att(d, anios), numeric(2)))
rownames(plac) <- donantes

todos_att <- c(QF = att_primario, plac[, "att"])
todos_rms <- c(QF = pre_rmspe, plac[, "pre_rmspe"])
ratio <- abs(todos_att) / todos_rms

rank_abs <- which(order(-abs(todos_att)) == 1)
rank_rat <- which(order(-ratio) == 1)
n <- length(todos_att)

cat("\n=== inferencia placebo in-space (18 unidades) ===\n")
cat(sprintf("|ATT| dos colas      : QF rango %d/%d, p = %.3f\n", rank_abs, n, rank_abs/n))
cat(sprintf("ratio |ATT|/RMSPE pre: QF rango %d/%d, p = %.3f\n", rank_rat, n, rank_rat/n))
cat("\ntop 6 por ratio:\n")
print(round(sort(ratio, decreasing = TRUE)[1:6], 2))

# ------------------------------------------------------------------ figura ---
dfp <- data.frame(anio = rep(aa, 2),
                  valor = c(exp(Y[trt, ]), exp(cf)),
                  serie = rep(c("Quimica y Farmacia", "QF sintetico"), each = length(aa)))
p <- ggplot(dfp, aes(anio, valor, color = serie, linetype = serie)) +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey45") +
  geom_line(linewidth = 0.9) + geom_point(size = 1.6) +
  scale_color_manual(values = c("Quimica y Farmacia" = "#B22222", "QF sintetico" = "grey40")) +
  scale_linetype_manual(values = c("Quimica y Farmacia" = "solid", "QF sintetico" = "22")) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "Postulaciones de primera preferencia",
       color = NULL, linetype = NULL) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("output/figuras/sdid_demre_primeras_preferencias.png", p,
       width = 9, height = 5.6, dpi = 300)
cat("\n[guardado] output/figuras/sdid_demre_primeras_preferencias.png\n")

saveRDS(list(att_primario = att_primario, att_secundario = att_secundario,
             pre_rmspe = pre_rmspe, gap = gap, cf = cf, obs = exp(Y[trt, ]),
             omega = ow, comp = comp, n_univ = n_univ,
             placebo = list(att = todos_att, rmspe = todos_rms, ratio = ratio,
                            rank_abs = rank_abs, rank_ratio = rank_rat, n = n)),
        "data/processed/sdid_demre_primeras_preferencias.rds")
cat("[guardado] data/processed/sdid_demre_primeras_preferencias.rds\n")
