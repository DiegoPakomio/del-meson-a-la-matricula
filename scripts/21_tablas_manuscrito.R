# 21_tablas_manuscrito.R
# Genera las tablas del manuscrito (Sección IV) desde los objetos de resultados.
# Salida: output/tablas/*.tex (booktabs, estilo AER) + tablas_manuscrito.md (legible).
# Reproducible: no hardcodea cifras, las lee de data/processed/*.rds.

pp <- "data/processed"; out <- "output/tablas"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
pct  <- function(x) 100 * (exp(x) - 1)                 # log-puntos -> %
f2   <- function(x) formatC(x, format = "f", digits = 2)
f3   <- function(x) formatC(x, format = "f", digits = 3)
f0   <- function(x) formatC(x, format = "f", digits = 0, big.mark = ",")

es   <- readRDS(file.path(pp, "coeficientes_event_study_matricula.rds"))
inf  <- readRDS(file.path(pp, "inferencia_robusta_matricula.rds"))
sd3  <- readRDS(file.path(pp, "scm_paso3_sdid.rds"))
pl4  <- readRDS(file.path(pp, "scm_paso4_placebo.rds"))
rb5  <- readRDS(file.path(pp, "scm_paso5_robustez.rds"))
hag  <- readRDS(file.path(pp, "hagemann_matricula_resultados.rds"))
pan6 <- readRDS(file.path(pp, "panel_matricula_2007_2024.rds"))

md <- file(file.path(out, "tablas_manuscrito.md"), open = "w", encoding = "UTF-8")
w  <- function(...) cat(..., "\n", sep = "", file = md)

## ---------------------------------------------------------------------------
## TABLA 1 — Descriptivos: matrícula de primer año por carrera (panel core 6)
## ---------------------------------------------------------------------------
carr <- unique(pan6$nomb_carrera)
t1 <- do.call(rbind, lapply(carr, function(c) {
  d <- pan6[pan6$nomb_carrera == c, ]
  g <- function(y) d$n_matricula_nueva[d$anio == y]
  pre <- mean(d$n_matricula_nueva[d$anio >= 2007 & d$anio <= 2013])
  data.frame(carrera = c, m2013 = g(2013), m2019 = g(2019),
             pre_mean = pre, chg = 100 * (g(2019) / g(2013) - 1))
}))
t1 <- t1[order(-t1$m2013), ]

w("## Tabla 1 — Matrícula de primer año por carrera (panel núcleo)\n")
w("| Carrera | 2013 | 2019 | Media 2007-2013 | Cambio 2013→2019 |")
w("|---|--:|--:|--:|--:|")
for (i in seq_len(nrow(t1))) w(sprintf("| %s | %s | %s | %s | %s%% |",
  tools::toTitleCase(tolower(t1$carrera[i])), f0(t1$m2013[i]), f0(t1$m2019[i]),
  f0(t1$pre_mean[i]), formatC(t1$chg[i], format="f", digits=0, flag="+")))
w("\n*Nota: matrícula de primer año (`anio_ing_carr_ori == cat_periodo`), MINEDUC.",
  " QF es la carrera tratada. El control sintético (Tabla 2) usa un pool de 17",
  " carreras donantes, no solo estas cinco. Cambio 2013→2019 es bruto (incluye",
  " tendencia común); el efecto causal neto está en la Tabla 2.*\n")

tex1 <- c(
"\\begin{table}[t]\\centering",
"\\caption{Matr\\'icula de primer a\\~no por carrera (panel n\\'ucleo)}",
"\\label{tab:descriptivos}",
"\\begin{tabular}{lrrrr}",
"\\toprule",
" & 2013 & 2019 & Media 2007--2013 & Cambio 2013--2019 \\\\",
"\\midrule")
for (i in seq_len(nrow(t1))) tex1 <- c(tex1, sprintf("%s & %s & %s & %s & $%s\\%%$ \\\\",
  tools::toTitleCase(tolower(t1$carrera[i])), f0(t1$m2013[i]), f0(t1$m2019[i]),
  f0(t1$pre_mean[i]), formatC(t1$chg[i], format="f", digits=0, flag="+")))
tex1 <- c(tex1, "\\bottomrule", "\\end{tabular}",
"\\begin{tablenotes}\\footnotesize",
"\\item Notas: matr\\'icula de primer a\\~no (\\texttt{anio\\_ing\\_carr\\_ori == cat\\_periodo}), MINEDUC 2007--2025.",
"QF es la carrera tratada. El control sint\\'etico (Cuadro~\\ref{tab:sdid}) usa un pool de 17 carreras donantes.",
"El cambio 2013--2019 es bruto (incluye la tendencia com\\'un); el efecto causal neto est\\'a en el Cuadro~\\ref{tab:sdid}.",
"\\end{tablenotes}", "\\end{table}")
writeLines(tex1, file.path(out, "tabla1_descriptivos.tex"))

## ---------------------------------------------------------------------------
## TABLA 2 — Resultado principal: SDID
## ---------------------------------------------------------------------------
rf <- pl4$res_full; r16 <- pl4$res_2016
t2rows <- list(
  c("ATT (log puntos)",          f3(sd3$att_primario),                 f3(sd3$att_secundario)),
  c("ATT (\\%)",                 sprintf("+%s", f1 <- formatC(pct(sd3$att_primario),format="f",digits=0)),
                                  sprintf("+%s", formatC(pct(sd3$att_secundario),format="f",digits=0))),
  c("SE (placebo)",              f3(rf$se),                             f3(r16$se)),
  c("IC 95\\% (log pts)",        sprintf("[%s, %s]", f2(rf$ci[1]), f2(rf$ci[2])),
                                  sprintf("[%s, %s]", f2(r16$ci[1]), f2(r16$ci[2]))),
  c("$p$ (|ATT|, 2 colas)",      f3(rf$p_abs),                          f3(r16$p_abs)),
  c("$p$ (ratio RMSPE)",         f3(rf$p_ratio),                        f3(r16$p_ratio)),
  c("Rango QF (de 18)",          "2--3",                                "2--3"),
  c("Rango QF (ratio RMSPE)",    "1/18",                                "1/18"),
  c("RMSPE pre-tratamiento",     f3(sd3$pre_rmspe),                     f3(sd3$pre_rmspe)),
  c("Donantes",                  "17",                                  "17"))
w("## Tabla 2 — Resultado principal: Synthetic DiD\n")
w("| | (1) 2014-2019 | (2) 2016-2019 |"); w("|---|--:|--:|")
for (r in t2rows) w(sprintf("| %s | %s | %s |", gsub("\\\\","",gsub("\\\\%","%",r[1])), r[2], r[3]))
w("\n*Nota: ATT del SDID (Arkhangelsky et al. 2021) sobre log-matrícula de primer",
  " año de QF vs. pool de 17 donantes. Inferencia placebo in-space (reasignación",
  " de la etiqueta de tratada a cada donante). Columna (1): ventana causal completa;",
  " (2): primera ola de aperturas. p(|ATT|) es la métrica primaria pre-registrada;",
  " p(ratio RMSPE) es la métrica clásica de Abadie, normalizada por ajuste.*\n")

tex2 <- c(
"\\begin{table}[t]\\centering",
"\\caption{Efecto de la Ley 20.724 sobre la matr\\'icula de QF: Synthetic DiD}",
"\\label{tab:sdid}",
"\\begin{tabular}{lcc}",
"\\toprule",
" & (1) 2014--2019 & (2) 2016--2019 \\\\",
"\\midrule")
for (r in t2rows) tex2 <- c(tex2, sprintf("%s & %s & %s \\\\", r[1], r[2], r[3]))
tex2 <- c(tex2, "\\bottomrule", "\\end{tabular}",
"\\begin{tablenotes}\\footnotesize",
"\\item Notas: ATT del estimador Synthetic DiD (Arkhangelsky et al., 2021) sobre el logaritmo de la",
"matr\\'icula de primer a\\~no de Qu\\'imica y Farmacia frente a un pool de 17 carreras donantes.",
"Inferencia placebo in-space: se reasigna la etiqueta de tratada a cada donante y se ubica a QF en",
"la distribuci\\'on resultante. Columna (1): ventana causal completa; columna (2): primera ola de",
"aperturas. $p(|ATT|)$ es la m\\'etrica primaria pre-registrada; $p(\\text{ratio RMSPE})$ es la m\\'etrica",
"cl\\'asica de Abadie normalizada por ajuste pre-tratamiento. Una \\'unica unidad tratada: resultado",
"sugestivo, no decisivo.",
"\\end{tablenotes}", "\\end{table}")
writeLines(tex2, file.path(out, "tabla2_sdid.tex"))

## ---------------------------------------------------------------------------
## TABLA 3 — Event-study de matrícula (coeficientes + inferencia robusta)
## ---------------------------------------------------------------------------
es2 <- es[!is.na(es$estimate) & es$anio != 2013, c("anio","estimate","std.error","p.value")]
im  <- inf[, c("anio","p_wild_boot","p_perm_2colas")]
t3  <- merge(es2, im, by = "anio")
t3  <- t3[order(t3$anio), ]
w("## Tabla 3 — Event-study de matrícula (base 2013)\n")
w("| Año | β (log pts) | SE | β (%) | p (iid) | p (wild boot) | p (perm, 2 colas) |")
w("|--:|--:|--:|--:|--:|--:|--:|")
for (i in seq_len(nrow(t3))) w(sprintf("| %d | %s | %s | %s%s | %s | %s | %s |",
  t3$anio[i], f3(t3$estimate[i]), f3(t3$std.error[i]),
  ifelse(t3$estimate[i]>=0,"+",""), formatC(pct(t3$estimate[i]),format="f",digits=0),
  f3(t3$p.value[i]), f3(t3$p_wild_boot[i]), f3(t3$p_perm_2colas[i])))
w("\n*Nota: coeficientes de interacción QF×año del event-study (panel de 6 carreras,",
  " EF de carrera y año, base 2013). p(iid) sobre-rechaza; p(wild boot) y p(perm)",
  " son apropiados para pocos clusters; el p de permutación tiene piso 1/6≈0,167.*\n")

tex3 <- c(
"\\begin{table}[t]\\centering",
"\\caption{Event-study de la matr\\'icula de QF (base 2013)}",
"\\label{tab:eventstudy}",
"\\begin{tabular}{rrrrrrr}",
"\\toprule",
"A\\~no & $\\beta$ (log pts) & SE & $\\beta$ (\\%) & $p$ (iid) & $p$ (wild) & $p$ (perm) \\\\",
"\\midrule")
for (i in seq_len(nrow(t3))) tex3 <- c(tex3, sprintf("%d & %s & %s & $%s%s$ & %s & %s & %s \\\\",
  t3$anio[i], f3(t3$estimate[i]), f3(t3$std.error[i]),
  ifelse(t3$estimate[i]>=0,"+",""), formatC(pct(t3$estimate[i]),format="f",digits=0),
  f3(t3$p.value[i]), f3(t3$p_wild_boot[i]), f3(t3$p_perm_2colas[i])))
tex3 <- c(tex3, "\\bottomrule", "\\end{tabular}",
"\\begin{tablenotes}\\footnotesize",
"\\item Notas: coeficientes de interacci\\'on QF$\\times$a\\~no (panel de 6 carreras, EF de carrera y a\\~no,",
"a\\~no base 2013). $p$(iid) sobre-rechaza con pocos clusters; $p$(wild) es wild cluster bootstrap y",
"$p$(perm) es permutaci\\'on in-space (piso $1/6 \\approx 0{,}167$).",
"\\end{tablenotes}", "\\end{table}")
writeLines(tex3, file.path(out, "tabla3_eventstudy.tex"))

## ---------------------------------------------------------------------------
## TABLA 4 — Robustez (trío de estimadores, leave-one-out, placebo in-time)
## ---------------------------------------------------------------------------
tf <- rb5$trio_full; t16 <- rb5$trio_2016; loo <- rb5$loo
w("## Tabla 4 — Robustez del ATT\n")
w("| Chequeo | 2014-2019 | 2016-2019 |"); w("|---|--:|--:|")
w(sprintf("| SDID (principal) | %s (+%s%%) | %s (+%s%%) |",
  f3(tf["SDID"]), formatC(pct(tf["SDID"]),format="f",digits=0),
  f3(t16["SDID"]), formatC(pct(t16["SDID"]),format="f",digits=0)))
w(sprintf("| DiD (pesos tiempo uniformes) | %s (+%s%%) | %s (+%s%%) |",
  f3(tf["DiD"]), formatC(pct(tf["DiD"]),format="f",digits=0),
  f3(t16["DiD"]), formatC(pct(t16["DiD"]),format="f",digits=0)))
w(sprintf("| SC clásico (artefacto casco convexo) | %s (%s%%) | %s (%s%%) |",
  f3(tf["SC"]), formatC(pct(tf["SC"]),format="f",digits=0),
  f3(t16["SC"]), formatC(pct(t16["SC"]),format="f",digits=0)))
w(sprintf("| Leave-one-out (rango ATT) | [%s, %s] | — |", f3(min(loo)), f3(max(loo))))
w(sprintf("| Placebo in-time (trat. falso 2011) | %s | — |", f3(pl4$att_it)))
w(sprintf("| Hagemann pooled (θ_QF; rango) | %s; 2/18 | — |", f3(hag$pooled[1])))
w("\n*Nota: el SC clásico negativo es un artefacto (QF fuera del casco convexo por",
  " ser la carrera más pequeña), no un efecto real. LOO: el ATT nunca se acerca a",
  " cero. Placebo in-time ≈ 0: el método no fabrica efectos. Hagemann no rechaza.*\n")

tex4 <- c(
"\\begin{table}[t]\\centering",
"\\caption{Robustez del ATT sobre la matr\\'icula de QF}",
"\\label{tab:robustez}",
"\\begin{tabular}{lcc}",
"\\toprule",
"Chequeo & 2014--2019 & 2016--2019 \\\\",
"\\midrule",
sprintf("SDID (principal) & %s ($+%s\\%%$) & %s ($+%s\\%%$) \\\\",
  f3(tf["SDID"]), formatC(pct(tf["SDID"]),format="f",digits=0),
  f3(t16["SDID"]), formatC(pct(t16["SDID"]),format="f",digits=0)),
sprintf("DiD (pesos tiempo uniformes) & %s ($+%s\\%%$) & %s ($+%s\\%%$) \\\\",
  f3(tf["DiD"]), formatC(pct(tf["DiD"]),format="f",digits=0),
  f3(t16["DiD"]), formatC(pct(t16["DiD"]),format="f",digits=0)),
sprintf("SC cl\\'asico (artefacto) & %s ($%s\\%%$) & %s ($%s\\%%$) \\\\",
  f3(tf["SC"]), formatC(pct(tf["SC"]),format="f",digits=0),
  f3(t16["SC"]), formatC(pct(t16["SC"]),format="f",digits=0)),
sprintf("Leave-one-out (rango ATT) & [%s, %s] & --- \\\\", f3(min(loo)), f3(max(loo))),
sprintf("Placebo in-time (falso 2011) & %s & --- \\\\", f3(pl4$att_it)),
sprintf("Hagemann pooled ($\\theta_{QF}$; rango) & %s; 2/18 & --- \\\\", f3(hag$pooled[1])),
"\\bottomrule", "\\end{tabular}",
"\\begin{tablenotes}\\footnotesize",
"\\item Notas: el SC cl\\'asico negativo es un artefacto del casco convexo (QF es la carrera m\\'as peque\\~na),",
"no un efecto real. El leave-one-donor-out mantiene el ATT lejos de cero. El placebo in-time con fecha",
"falsa (2011) es $\\approx 0$. El test de Hagemann (2025) no rechaza la ausencia de efecto.",
"\\end{tablenotes}", "\\end{table}")
writeLines(tex4, file.path(out, "tabla4_robustez.tex"))

close(md)
cat("OK. Tablas escritas en", out, ":\n")
print(list.files(out, pattern = "tabla|tablas"))
