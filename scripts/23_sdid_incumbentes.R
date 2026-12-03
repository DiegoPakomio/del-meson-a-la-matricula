# ==============================================================================
# 23_sdid_incumbentes.R
# ROBUSTEZ: SDID sobre el MARGEN INTENSIVO (solo QF de programas preexistentes).
#
# Pregunta: ¿el efecto SDID sobrevive si se borra TODA la matrícula de programas
# de QF abiertos tras la reforma? Si sí, el resultado no es un artefacto de la
# expansión de cupos de universidades privadas nuevas (crítica de oferta vs.
# demanda del segundo revisor).
#
# Diseño: idéntico al script 18/19 (mismo pool congelado de 18, misma ventana,
# misma transformación log, mismo estimador synthdid), pero la serie tratada de
# QF se reemplaza por la de sus 10 instituciones INCUMBENTES (QF pre-2014).
# En el pre-período la serie incumbente == total (todo lo pre-2014 es incumbente),
# así que el ajuste sintético y los pesos quedan casi idénticos: la comparación
# es apples-to-apples y aísla el margen intensivo.
#
# NO re-pre-registrado: entra como robustez post-hoc etiquetada. El pool de 18 y
# el estimador siguen siendo los pre-registrados (commit 36cf743).
# ==============================================================================

library(dplyr)
library(synthdid)
library(ggplot2)

carreras_principal <- c(
  "QUIMICA Y FARMACIA","MEDICINA","ODONTOLOGIA","DERECHO","INGENIERIA COMERCIAL",
  "INGENIERIA CIVIL INDUSTRIAL","FONOAUDIOLOGIA","TERAPIA OCUPACIONAL",
  "MEDICINA VETERINARIA","ARQUITECTURA","ENFERMERIA","KINESIOLOGIA",
  "NUTRICION Y DIETETICA","TECNOLOGIA MEDICA","OBSTETRICIA Y PUERICULTURA",
  "PSICOLOGIA","CONTADOR AUDITOR","INGENIERIA EN CONSTRUCCION")
qf        <- "QUIMICA Y FARMACIA"
controles <- setdiff(carreras_principal, qf)
stopifnot(length(controles) == 17)

panel0 <- readRDS("data/processed/panel_matricula_ampliado_2007_2025.rds")

# ---- Serie QF incumbente (10 instituciones con QF pre-2014) -------------------
md  <- readRDS("data/processed/matricula_microdatos_2007_2024.rds")
qfm <- md %>% filter(nomb_carrera == qf)
primer <- qfm %>% count(nomb_inst, anio) %>% filter(n > 0) %>%
  group_by(nomb_inst) %>% summarise(pa = min(anio), .groups = "drop")
incumb    <- primer$nomb_inst[primer$pa <= 2013]
serie_inc <- qfm %>% filter(nomb_inst %in% incumb) %>% count(anio, name = "n_inc")

# ---- Verificación: QF total del microdato == QF total del panel ampliado ------
chk <- panel0 %>% filter(carrera == qf, anio %in% 2007:2019) %>%
  select(anio, n_panel = n_matricula_nueva) %>%
  left_join(qfm %>% count(anio, name = "n_md"), by = "anio")
if (any(chk$n_panel != chk$n_md)) stop("QF total NO calza panel vs microdato.")
cat("OK: QF total idéntico entre panel ampliado y microdato (2007-2019).\n")

# ---- Panel con QF reemplazado por QF-incumbente ------------------------------
panel <- panel0 %>% left_join(serie_inc, by = "anio") %>%
  mutate(n_matricula_nueva = if_else(carrera == qf & !is.na(n_inc),
                                     as.integer(n_inc), as.integer(n_matricula_nueva))) %>%
  select(carrera, anio, n_matricula_nueva)

# ---- Utilidades (idénticas a scripts 18-19) ----------------------------------
sdid_gap <- function(est, S) {
  w <- attr(est, "weights"); om <- w$omega; lam <- w$lambda
  Y <- S$Y; N0 <- S$N0; T0 <- S$T0; Nt <- nrow(Y); ctrl <- 1:N0; trt <- Nt
  sc <- as.numeric(om %*% Y[ctrl, , drop = FALSE])
  offset <- sum(lam * (Y[trt, 1:T0] - sc[1:T0]))
  gap <- Y[trt, ] - (sc + offset); yr <- as.integer(colnames(Y)); names(gap) <- yr
  list(gap = gap, pre_rmspe = sqrt(mean(gap[yr <= 2013]^2)),
       post_rmspe = sqrt(mean(gap[yr >= 2014]^2)))
}
fit_att <- function(anios, treated, donors) {
  df <- panel %>% filter(carrera %in% c(treated, donors), anio %in% anios) %>%
    mutate(logm = log(n_matricula_nueva),
           treat = as.integer(carrera == treated & anio >= 2014))
  stopifnot(all(is.finite(df$logm)))
  S <- panel.matrices(as.data.frame(df), "carrera", "anio", "logm", "treat")
  est <- synthdid_estimate(S$Y, S$N0, S$T0); g <- sdid_gap(est, S)
  list(att = as.numeric(est), ratio = g$post_rmspe / g$pre_rmspe,
       pre_rmspe = g$pre_rmspe, gap = g$gap, est = est)
}

# ---- Estimación + placebo in-space por ventana -------------------------------
run_window <- function(anios) {
  real <- fit_att(anios, qf, controles)
  plac <- lapply(controles, function(d) fit_att(anios, d, setdiff(controles, d)))
  att   <- c(QF = real$att,   sapply(plac, `[[`, "att"))
  ratio <- c(QF = real$ratio, sapply(plac, `[[`, "ratio")); n <- length(att)
  se <- sqrt(as.numeric(vcov(real$est, method = "placebo")))
  gaps_placebo <- do.call(rbind, lapply(seq_along(plac), function(i)
    data.frame(anio = as.integer(names(plac[[i]]$gap)),
               gap = as.numeric(plac[[i]]$gap), carrera = controles[i])))
  list(att = real$att, pct = (exp(real$att) - 1) * 100, pre_rmspe = real$pre_rmspe,
       gaps_placebo = gaps_placebo,
       p_abs = sum(abs(att) >= abs(att["QF"])) / n,
       p_ratio = sum(ratio >= ratio["QF"]) / n,
       ci = real$att + c(-1, 1) * 1.96 * se, gap = real$gap, se = se)
}
prim <- run_window(2007:2019)
sec  <- run_window(c(2007:2013, 2016:2019))

# ---- Resultados del SDID principal (para la tabla comparativa) ----------------
main3 <- readRDS("data/processed/scm_paso3_sdid.rds")
main4 <- readRDS("data/processed/scm_paso4_placebo.rds")

# ---- Reporte -----------------------------------------------------------------
cat("\n===== SDID MARGEN INTENSIVO (QF incumbentes) =====\n")
cat(sprintf("pre-RMSPE = %.4f\n", prim$pre_rmspe))
cat(sprintf("PRIMARIO   2014-2019: ATT %+.4f (%+.1f%%) | p|ATT|=%.3f | p_ratio=%.3f | IC95 [%+.3f,%+.3f]\n",
            prim$att, prim$pct, prim$p_abs, prim$p_ratio, prim$ci[1], prim$ci[2]))
cat(sprintf("SECUNDARIO 2016-2019: ATT %+.4f (%+.1f%%) | p|ATT|=%.3f | p_ratio=%.3f | IC95 [%+.3f,%+.3f]\n",
            sec$att, sec$pct, sec$p_abs, sec$p_ratio, sec$ci[1], sec$ci[2]))

# ---- Tabla de robustez (comparación total vs incumbentes) --------------------
tab <- data.frame(
  serie   = c("Total (principal)", "Total (principal)",
              "Incumbentes (intensivo)", "Incumbentes (intensivo)"),
  ventana = c("2014-2019", "2016-2019", "2014-2019", "2016-2019"),
  att     = round(c(main3$att_primario, main3$att_secundario, prim$att, sec$att), 3),
  pct     = round(c((exp(main3$att_primario)-1), (exp(main3$att_secundario)-1),
                    (exp(prim$att)-1), (exp(sec$att)-1)) * 100),
  pre_rmspe = round(c(main3$pre_rmspe, main3$pre_rmspe, prim$pre_rmspe, sec$pre_rmspe), 3),
  p_abs   = round(c(main4$res_full$p_abs, main4$res_2016$p_abs, prim$p_abs, sec$p_abs), 3),
  p_ratio = round(c(main4$res_full$p_ratio, main4$res_2016$p_ratio, prim$p_ratio, sec$p_ratio), 3))
cat("\n== TABLA DE ROBUSTEZ: efecto total vs. margen intensivo ==\n")
print(tab, row.names = FALSE)

# ---- Exportar tabla (LaTeX booktabs + Markdown) a output/tablas/ -------------
tex <- c(
  "\\begin{table}[t]\\centering",
  "\\caption{Robustez: SDID sobre el margen intensivo (programas de QF preexistentes)}",
  "\\label{tab:sdid_incumbentes}",
  "\\begin{tabular}{llccccc}",
  "\\toprule",
  "Serie & Ventana & ATT & \\% & pre-RMSPE & $p(|ATT|)$ & $p(\\text{ratio})$ \\\\",
  "\\midrule")
fmt <- function(r) sprintf("%s & %s & %+.3f & $%+d\\%%$ & %.3f & %.3f & %.3f \\\\",
                          r["serie"], r["ventana"], as.numeric(r["att"]),
                          as.integer(r["pct"]), as.numeric(r["pre_rmspe"]),
                          as.numeric(r["p_abs"]), as.numeric(r["p_ratio"]))
tex <- c(tex, apply(tab, 1, fmt),
  "\\bottomrule", "\\end{tabular}",
  "\\begin{tablenotes}\\footnotesize",
  "\\item Notas: la serie ``incumbentes'' excluye toda la matr\\'icula de programas de QF",
  "abiertos en 2014 o despu\\'es (margen extensivo). Mismo pool congelado de 18, mismo",
  "estimador y misma ventana que el resultado principal. $p(|ATT|)$ es el placebo in-space",
  "de dos colas; $p(\\text{ratio})$ es el ratio RMSPE post/pre (Abadie). El piso de resoluci\\'on",
  "del placebo es $1/18 \\approx 0.056$. El efecto se mantiene positivo ($+16\\%$/$+18\\%$) con",
  "pre-ajuste impecable; la inferencia de magnitud se ablanda al remover el margen extensivo.",
  "\\end{tablenotes}", "\\end{table}")
writeLines(tex, "output/tablas/tabla5_sdid_incumbentes.tex")

md_tab <- c(
  "### Tabla 5. Robustez: SDID sobre el margen intensivo",
  "",
  "| Serie | Ventana | ATT | % | pre-RMSPE | p(\\|ATT\\|) | p(ratio) |",
  "|---|---|---|---|---|---|---|",
  apply(tab, 1, function(r)
    sprintf("| %s | %s | %+.3f | %+d%% | %.3f | %.3f | %.3f |",
            r["serie"], r["ventana"], as.numeric(r["att"]), as.integer(r["pct"]),
            as.numeric(r["pre_rmspe"]), as.numeric(r["p_abs"]), as.numeric(r["p_ratio"]))))
writeLines(md_tab, "output/tablas/tabla5_sdid_incumbentes.md")
cat("\n[tabla] output/tablas/tabla5_sdid_incumbentes.{tex,md}\n")

# ---- Figura: gap total vs gap incumbente (el extensivo es la cuña) ------------
g_tot <- data.frame(anio = as.integer(names(main3$gap)),
                    gap = as.numeric(main3$gap), serie = "QF total")
g_inc <- data.frame(anio = as.integer(names(prim$gap)),
                    gap = as.numeric(prim$gap), serie = "QF programas preexistentes")
# Banda placebo del margen intensivo: mismo estimador, tratando por turno a cada
# una de las 17 carreras de control. Es la inferencia del proyecto y hace visible
# lo que dice el texto: el gap de incumbentes NO sale de la nube placebo.
banda <- prim$gaps_placebo %>% group_by(anio) %>%
  summarise(p10 = quantile(gap, 0.10), p90 = quantile(gap, 0.90), .groups = "drop")

p <- ggplot() +
  geom_ribbon(data = banda, aes(anio, ymin = p10, ymax = p90), fill = "grey85") +
  geom_hline(yintercept = 0, color = "grey70") +
  geom_vline(xintercept = 2013.5, linetype = "dashed", color = "grey50") +
  geom_line(data = bind_rows(g_tot, g_inc), aes(anio, gap, color = serie), linewidth = 1) +
  geom_point(data = bind_rows(g_tot, g_inc), aes(anio, gap, color = serie), size = 1.5) +
  scale_color_manual(values = c("QF total" = "#B22222",
                                "QF programas preexistentes" = "#2166AC")) +
  scale_x_continuous(breaks = seq(2007, 2019, 2)) +
  labs(x = NULL, y = "Gap (log-puntos)", color = NULL,
       caption = "Banda gris: percentiles 10 a 90 de los 17 placebo del margen intensivo.") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
ggsave("output/figuras/sdid_incumbentes_gap.png", p, width = 8, height = 5, dpi = 300)
cat("[figura] output/figuras/sdid_incumbentes_gap.png\n")

saveRDS(list(prim = prim, sec = sec, tabla = tab, incumbentes = incumb),
        "data/processed/sdid_incumbentes.rds")
cat("[guardado] data/processed/sdid_incumbentes.rds\n")
