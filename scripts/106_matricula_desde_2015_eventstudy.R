# ==============================================================================
# 106_matricula_desde_2015_eventstudy.R
# La matrícula con tratamiento desde 2015: event-study con base 2014, HonestDiD y test de Hagemann.
#
# Criterio fijado y subido antes de correr: docs/criterio_matricula_desde_2015.md (commit aaa3c84).
# Igual que los scripts 28, 29 y 11 salvo el año de la ley:
#  1. Event-study de las 18 carreras con efectos fijos de carrera y año, base 2014 (antes 2013), con la
#     banda de placebos (cada carrera de control como tratada) y el lugar de QF año a año.
#  2. HonestDiD (Rambachan y Roth 2023) sobre los coeficientes de 2018 y 2019: siete años previos
#     (2007-2013) y cinco posteriores (2015-2019); el mayor cambio previo se mide hasta 2014.
#  3. Test de Hagemann (2025): normalización 2011-2014 (antes 2010-2013); años 2015-2019 y agrupado
#     2018-2019; placebo previo 2007-2010.
# Guardas: con base 2013 el event-study da 0,450 en 2018 y 0,614 en 2019 (Sección VI); con la
# normalización 2010-2013, Hagemann da θ de QF 0,574 en 2018, 0,714 en 2019 y 0,644 agrupado.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(plm); library(ggplot2); library(HonestDiD)})
source("lib/hagemann_rea.R")

pool <- c("QUIMICA Y FARMACIA", "MEDICINA", "ODONTOLOGIA", "DERECHO", "INGENIERIA COMERCIAL",
          "INGENIERIA CIVIL INDUSTRIAL", "FONOAUDIOLOGIA", "TERAPIA OCUPACIONAL", "MEDICINA VETERINARIA",
          "ARQUITECTURA", "ENFERMERIA", "KINESIOLOGIA", "NUTRICION Y DIETETICA", "TECNOLOGIA MEDICA",
          "OBSTETRICIA Y PUERICULTURA", "PSICOLOGIA", "CONTADOR AUDITOR", "INGENIERIA EN CONSTRUCCION")
qf <- pool[1]; controles <- pool[-1]; ANIOS <- 2007:2019
panel <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds") |>
  filter(carrera %in% pool, anio %in% ANIOS) |> mutate(carrera = unname(carrera), logm = log(n_matricula_nueva))
stopifnot(nrow(panel) == 18 * 13, all(is.finite(panel$logm)))

# --- 1. Event-study ----------------------------------------------------------------------------
es <- function(tratada, base, unidades = pool) {
  d <- panel |> filter(carrera %in% unidades) |> mutate(tr = as.integer(carrera == tratada))
  yrs <- setdiff(ANIOS, base); vn <- paste0("d", yrs)
  for (a in yrs) d[[paste0("d", a)]] <- d$tr * as.integer(d$anio == a)
  m <- plm(as.formula(paste("logm ~", paste(vn, collapse = " + "), "+ factor(anio)")),
           data = pdata.frame(d, index = c("carrera", "anio")), model = "within", effect = "individual")
  list(m = m, b = setNames(as.numeric(coef(m)[vn]), yrs), vn = vn)
}
g13 <- es(qf, 2013)
cat(sprintf("Guarda (base 2013): 2018 = %.3f, 2019 = %.3f\n", g13$b[["2018"]], g13$b[["2019"]]))
stopifnot(round(g13$b[["2018"]], 3) == 0.450, round(g13$b[["2019"]], 3) == 0.614)

e14 <- es(qf, 2014)
pl <- lapply(controles, function(cc) es(cc, 2014)$b); names(pl) <- controles
coefs <- data.frame(anio = ANIOS, qf = c(e14$b, `2014` = 0)[as.character(ANIOS)])
rk <- sapply(ANIOS, function(a) { if (a == 2014) return(NA); v <- c(e14$b[[as.character(a)]], sapply(pl, function(x) x[[as.character(a)]]))
  sum(abs(v) >= abs(v[1])) })
coefs$lugar <- rk
se_cl <- sqrt(diag(plm::vcovHC(e14$m, method = "arellano", type = "HC1", cluster = "group")))[e14$vn]
coefs$se_cl <- c(setNames(as.numeric(se_cl), sub("d", "", e14$vn)), `2014` = 0)[as.character(ANIOS)]
cat("\n=== Event-study, base 2014: coeficiente de QF y su lugar entre 18 por |coef| ===\n")
print(coefs |> mutate(across(c(qf, se_cl), ~ round(.x, 3))), row.names = FALSE)
blq <- c(QF = mean(e14$b[c("2018", "2019")]), sapply(pl, function(x) mean(x[c("2018", "2019")])))
cat(sprintf("Bloque 2018-2019: QF %+.3f, lugar %d de 18\n", blq[["QF"]], sum(abs(blq) >= abs(blq[["QF"]]))))
pre <- e14$b[as.character(2007:2013)]
cat(sprintf("Deriva previa 2007-2013: de %+.3f a %+.3f; mayor cambio anual previo (hasta 2014): %.3f\n",
            pre[["2007"]], pre[["2013"]], max(abs(diff(c(pre, `2014` = 0))))))

# Figura (reemplazo de la Figura 1)
plac <- bind_rows(lapply(names(pl), function(cc) data.frame(carrera = cc, anio = ANIOS, b = c(pl[[cc]], `2014` = 0)[as.character(ANIOS)])))
banda <- plac |> group_by(anio) |> summarise(p10 = quantile(b, 0.10), p90 = quantile(b, 0.90), .groups = "drop")
coma <- function(x) format(x, decimal.mark = ",")
p <- ggplot() + geom_hline(yintercept = 0, color = "grey50", linewidth = 0.4) +
  geom_vline(xintercept = 2014.5, linetype = "dashed", color = "grey30", linewidth = 0.4) +
  geom_ribbon(data = banda, aes(anio, ymin = p10, ymax = p90), fill = "grey85") +
  geom_line(data = plac, aes(anio, b, group = carrera), color = "grey60", linewidth = 0.3) +
  geom_line(data = coefs, aes(anio, qf), color = "#B22222", linewidth = 1) +
  geom_point(data = coefs, aes(anio, qf), color = "#B22222", size = 2) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) + scale_y_continuous(labels = coma) +
  labs(x = NULL, y = "Diferencia en log de la matrícula (base 2014)") +
  theme_minimal(base_size = 12) + theme(panel.grid.minor = element_blank())
ggsave("output/figuras/event_study_matricula_pool18_2015.png", p, width = 9, height = 5.4, dpi = 300)

# --- 2. HonestDiD ------------------------------------------------------------------------------
ord <- paste0("d", c(2007:2013, 2015:2019))
bh <- as.numeric(coef(e14$m)[ord])
sig <- list(iid = as.matrix(vcov(e14$m)[ord, ord]),
            cluster = as.matrix(plm::vcovHC(e14$m, method = "arellano", type = "HC1", cluster = "group")[ord, ord]))
nPre <- 7L; nPost <- 5L
Mbar_grid <- c(0, 0.5, 1, 1.5, 2); M_grid <- c(0, 0.01, 0.02, 0.03, 0.05)
quiebre <- function(tab, col) { inc <- tab$lb <= 0 & tab$ub >= 0
  if (!any(inc)) return(paste0("> ", max(tab[[col]]))); paste0("~", min(tab[[col]][inc])) }
hd <- list()
for (s in names(sig)) for (a in c("2018", "2019")) {
  l <- if (a == "2018") c(0, 0, 0, 1, 0) else c(0, 0, 0, 0, 1)
  rm <- createSensitivityResults_relativeMagnitudes(betahat = bh, sigma = sig[[s]], numPrePeriods = nPre,
                                                    numPostPeriods = nPost, l_vec = l, Mbarvec = Mbar_grid)
  sd <- createSensitivityResults(betahat = bh, sigma = sig[[s]], numPrePeriods = nPre, numPostPeriods = nPost,
                                 l_vec = l, Mvec = M_grid)
  org <- constructOriginalCS(betahat = bh, sigma = sig[[s]], numPrePeriods = nPre, numPostPeriods = nPost, l_vec = l)
  hd[[paste(s, a)]] <- data.frame(sigma = s, anio = a, ic_original = sprintf("[%.3f; %.3f]", org$lb, org$ub),
                                  quiebre_Mbar = quiebre(rm, "Mbar"), quiebre_M = quiebre(sd, "M"))
}
hd <- bind_rows(hd)
cat("\n=== HonestDiD, base 2014 ===\n"); print(hd, row.names = FALSE)

# --- 3. Hagemann --------------------------------------------------------------------------------
q <- 17L; rho_grid <- seq(0.25, 8, by = 0.25); alphas <- c(0.05, 0.10)
w_tab <- array(NA_real_, dim = c(length(rho_grid), 2), dimnames = list(as.character(rho_grid), as.character(alphas)))
for (ia in 1:2) for (ir in seq_along(rho_grid))
  w_tab[ir, ia] <- tryCatch(stc.weight(q = q, alpha = alphas[ia], rho = rho_grid[ir], steps = 1e4), error = function(e) NA_real_)
w2 <- w_tab[which(rho_grid == 2), ]
dec <- function(x1, x0, w) if (is.na(w)) NA else stc(x1 = x1, x0 = x0, w = w, verbose = FALSE)
rho_max <- function(x1, x0, ia) { d <- vapply(seq_along(rho_grid), function(ir) isTRUE(dec(x1, x0, w_tab[ir, ia])), logical(1))
  if (!any(d)) NA_real_ else max(rho_grid[d]) }
rank_qf <- function(x1, x0) sum(c(x1, x0) >= x1 - 1e-12)
theta_de <- function(base_anios) {
  th <- panel |> group_by(carrera) |> mutate(theta = logm - mean(logm[anio %in% base_anios])) |> ungroup() |>
    select(carrera, anio, theta) |> pivot_wider(names_from = anio, values_from = theta) |> as.data.frame()
  rownames(th) <- th$carrera; th$carrera <- NULL; th
}
hag <- function(th, anios) bind_rows(lapply(anios, function(a) { x1 <- th[qf, as.character(a)]; x0 <- th[controles, as.character(a)]
  data.frame(anio = a, theta_QF = round(x1, 3), lugar = rank_qf(x1, x0), rechaza_05 = isTRUE(dec(x1, x0, w2["0.05"])),
             rechaza_10 = isTRUE(dec(x1, x0, w2["0.10"]))) }))
agrup <- function(th) { tp <- rowMeans(th[, c("2018", "2019")]); x1 <- tp[qf]; x0 <- tp[controles]
  data.frame(theta_QF = round(unname(x1), 3), lugar = rank_qf(x1, x0), rechaza_05 = isTRUE(dec(x1, x0, w2["0.05"])),
             rechaza_10 = isTRUE(dec(x1, x0, w2["0.10"])), rho_max_05 = rho_max(x1, x0, 1), rho_max_10 = rho_max(x1, x0, 2)) }
th13 <- theta_de(2010:2013); gh <- hag(th13, 2018:2019); ga <- agrup(th13)
cat(sprintf("\nGuarda Hagemann (2010-2013): θ 2018 %.3f, 2019 %.3f, agrupado %.3f\n", gh$theta_QF[1], gh$theta_QF[2], ga$theta_QF))
stopifnot(gh$theta_QF[1] == 0.574, gh$theta_QF[2] == 0.714, ga$theta_QF == 0.644)
th14 <- theta_de(2011:2014)
h_post <- hag(th14, 2015:2019); h_agr <- agrup(th14); h_pre <- hag(th14, 2007:2010)
cat("\n=== Hagemann, normalización 2011-2014 ===\nAños posteriores:\n"); print(h_post, row.names = FALSE)
cat("Agrupado 2018-2019:\n"); print(h_agr, row.names = FALSE)
cat("Placebo previo 2007-2010:\n"); print(h_pre, row.names = FALSE)

saveRDS(list(event_study = coefs, placebos = pl, bloque = blq, honestdid = hd,
             hagemann = list(post = h_post, agrupado = h_agr, previo = h_pre)),
        "data/processed/matricula_desde_2015_eventstudy.rds")
cat("\n[figura] output/figuras/event_study_matricula_pool18_2015.png\n[guardado] data/processed/matricula_desde_2015_eventstudy.rds\n")
