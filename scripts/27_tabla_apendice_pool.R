# 27_tabla_apendice_pool.R
# Tabla A1 (apéndice): el pool de 18 carreras del control sintético.
# Lista QF (tratada) + 17 donantes con descriptivos: matrícula 2013/2019,
# peso omega en el sintético de QF, y RMSPE pre-tratamiento (placebo).
# Resuelve el salto 6->18 que hoy no explican los exhibits del manuscrito.
# Salida: output/tablas/tablaA1_pool_donantes.{tex,md}. Lee de data/processed/*.rds.

pp <- "data/processed"; out <- "output/tablas"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
f0 <- function(x) formatC(x, format = "f", digits = 0, big.mark = ",")
f3 <- function(x) formatC(x, format = "f", digits = 3)

amp <- readRDS(file.path(pp, "panel_matricula_ampliado_2007_2025.rds"))
sd3 <- readRDS(file.path(pp, "scm_paso3_sdid.rds"))
pl4 <- readRDS(file.path(pp, "scm_paso4_placebo.rds"))
rf  <- pl4$res_full

## --- Pool y orden de unidades (de synthdid: 17 controles + QF tratada al final) ---
setup <- attr(sd3$est_full, "setup")
units <- rownames(setup$Y)                       # 18, tratada al final
donantes <- units[seq_len(setup$N0)]             # 17 controles, en orden de omega
qf <- units[length(units)]                       # "QUIMICA Y FARMACIA"

## --- Pesos omega mapeados a nombres de donante ---
omega <- setNames(sd3$omega, donantes)

## --- RMSPE pre por unidad: QF de $real, donantes de $plac[[nombre]] ---
pre_rmspe <- setNames(numeric(length(units)), units)
pre_rmspe[qf] <- rf$real$pre_rmspe
for (d in donantes) pre_rmspe[d] <- rf$plac[[d]]$pre_rmspe

## --- Matrícula 2013 / 2019 por carrera (panel ampliado) ---
mat <- function(y) setNames(amp$n_matricula_nueva[amp$anio == y], amp$carrera[amp$anio == y])
m13 <- mat(2013); m19 <- mat(2019)

## --- Ensamblado: QF primero, luego donantes por omega descendente ---
ord <- c(qf, names(sort(omega, decreasing = TRUE)))
tab <- data.frame(
  carrera = ord,
  m2013   = m13[ord],
  m2019   = m19[ord],
  omega   = ifelse(ord == qf, NA, omega[ord]),
  rmspe   = pre_rmspe[ord],
  stringsAsFactors = FALSE, row.names = NULL)

## --- Salida Markdown ---
md <- file(file.path(out, "tablaA1_pool_donantes.md"), open = "w", encoding = "UTF-8")
w  <- function(...) cat(..., "\n", sep = "", file = md)
w("## Tabla A1 — Pool del control sintético (18 carreras)\n")
w("| Carrera | Matrícula 2013 | Matrícula 2019 | $\\omega$ | RMSPE pre |")
w("|---|--:|--:|--:|--:|")
for (i in seq_len(nrow(tab))) {
  om <- if (is.na(tab$omega[i])) "— (tratada)" else f3(tab$omega[i])
  w(sprintf("| %s | %s | %s | %s | %s |",
            tools::toTitleCase(tolower(tab$carrera[i])),
            f0(tab$m2013[i]), f0(tab$m2019[i]), om, f3(tab$rmspe[i])))
}
w("\n*Nota: pool congelado del control sintético (idéntico a Hagemann y SDID).",
  " QF es la carrera tratada; las 17 restantes son donantes. $\\omega$ = peso del",
  " donante en el sintético de QF bajo SDID (0 = no utilizado); pesos difusos, sin",
  " que ningún donante domine. RMSPE pre = error de ajuste pre-2014 cuando la unidad",
  " se trata como tratada en el placebo in-space (el de QF, 0.039, es el referente).",
  " En niveles de 2013 QF es la carrera más pequeña del pool, fuera del casco convexo,",
  " lo que motiva el SDID de-mediado en vez del control sintético clásico. MINEDUC",
  " 2007-2025; Trabajo Social está en el panel pero fuera del pool.*\n")
close(md)

## --- Salida LaTeX (booktabs, estilo AER) ---
tex <- c(
"\\begin{table}[t]\\centering",
"\\caption{El pool de donantes del control sint\\'etico (18 carreras)}",
"\\label{tab:pool}",
"\\begin{tabular}{lrrrr}",
"\\toprule",
" & Matr\\'icula 2013 & Matr\\'icula 2019 & $\\omega$ & RMSPE pre \\\\",
"\\midrule")
for (i in seq_len(nrow(tab))) {
  om <- if (is.na(tab$omega[i])) "--- (tratada)" else f3(tab$omega[i])
  tex <- c(tex, sprintf("%s & %s & %s & %s & %s \\\\",
    tools::toTitleCase(tolower(tab$carrera[i])),
    f0(tab$m2013[i]), f0(tab$m2019[i]), om, f3(tab$rmspe[i])))
}
tex <- c(tex, "\\bottomrule", "\\end{tabular}",
"\\begin{tablenotes}\\footnotesize",
"\\item Notas: pool congelado del control sint\\'etico, id\\'entico al de Hagemann y SDID.",
"QF es la carrera tratada; las 17 restantes son donantes. $\\omega$ es el peso del donante en el",
"sint\\'etico de QF bajo SDID ($0$ = no utilizado); los pesos son difusos y ning\\'un donante domina.",
"RMSPE pre es el error de ajuste pre-2014 cuando la unidad se trata como tratada en el placebo",
"in-space; el de QF ($0{,}039$) es el referente. En niveles de 2013 QF es la carrera m\\'as peque\\~na",
"del pool y cae fuera del casco convexo, lo que motiva el SDID de-mediado frente al control sint\\'etico",
"cl\\'asico en niveles. Fuente: MINEDUC 2007--2025. Trabajo Social integra el panel pero no el pool.",
"\\end{tablenotes}", "\\end{table}")
writeLines(tex, file.path(out, "tablaA1_pool_donantes.tex"))

cat("Tabla A1 escrita:", nrow(tab), "carreras (QF + 17 donantes).\n")
cat("QF matricula 2013 =", m13[qf], "| 2019 =", m19[qf], "| RMSPE pre =", f3(pre_rmspe[qf]), "\n")
