# ==============================================================================
# 144_figura1_hasta_2026.R
# Figura 1 y Figura A1 del manuscrito, con las series hasta su último dato (pedido de Diego, 2026-12-01). Descriptivo, sin
# inferencia y sin criterio previo: no entra a la cadena.
#
# Parte de las series del 136 (data/processed/evolucion_qf_2007_2026.rds) y agrega:
#  - Demanda de QF en la admisión 2026: la medida del 136 (siete universidades, ocho primeras opciones regulares), con el
#    archivo C de postulaciones del Mineduc (por MRUN) y los códigos de la oferta definitiva del DEMRE.
#  - Vacantes de QF en 2026: la base INDICES del CNED (carrera genérica "Química y Farmacia", pregrado). 2010-2025 sigue
#    con el SIES; la oferta del SIES de 2026 no está.
#  - Ingreso: la razón del 136 (QF frente a la mediana de las otras 16, sin Derecho) en las doce ediciones de Estadísticas
#    por Carrera del rds del 143. Derecho queda fuera para que la serie sea la de la Sección VII.B (1t), mientras 1dh no
#    entre al manuscrito. El punto de 2006-2009 (Futuro Laboral) es otra fuente y va sin unir.
#  - Figuras: la línea de matrícula y programas llega a 2026 (base por programa, con círculo).
# Guardas: la demanda de 2024 y 2025 con los códigos de la oferta reproduce la del 136; el archivo C de 2024 y 2025 difiere
# en menos de 0,05 puntos del Archivo D; INDICES coincide con el SIES en 2021-2025; las ocho ediciones del 136 salen iguales.
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2)})
ascii <- function(x) toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))
coma <- function(x, d = 0) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
L <- readRDS("data/processed/evolucion_qf_2007_2026.rds"); qf <- "QUIMICA Y FARMACIA"
mq <- L$matricula |> filter(carrera == qf)
stopifnot(mq$n[mq$anio == 2025] == 2946, mq$n[mq$anio == 2026] == 3831)

# --- A. Demanda 2026 ----------------------------------------------------------------------------------------------------------
bal <- c("PONTIFICIA UNIVERSIDAD CATOLICA DE CHILE", "UNIVERSIDAD ARTURO PRAT", "UNIVERSIDAD AUSTRAL DE CHILE",
         "UNIVERSIDAD CATOLICA DEL NORTE", "UNIVERSIDAD DE CHILE", "UNIVERSIDAD DE CONCEPCION", "UNIVERSIDAD DE VALPARAISO")
oferta <- function(y) {
  f <- list.files(sprintf("data/raw/demre_mineduc/PAES_%d", y), "^OFERTA_DEF.*csv$", full.names = TRUE); stopifnot(length(f) == 1)
  x <- read.csv(f, sep = if (grepl(";", readLines(f, 1, warn = FALSE))) ";" else ",", colClasses = "character",
                encoding = "UTF-8", check.names = FALSE)
  names(x) <- gsub("[^A-Z0-9_]", "", toupper(names(x)))
  cod <- trimws(x$COD_CARRERA[grepl("^QUIMICA Y FARMACIA", ascii(x$CARRERA)) & ascii(x$UNIVERSIDAD) %in% bal])
  stopifnot(length(cod) == 7, !anyDuplicated(cod)); cod
}
fraccion <- function(f, cod) {
  stopifnot(length(f) == 1); h <- names(read.csv2(f, nrows = 1, check.names = FALSE, fileEncoding = "UTF-8-BOM"))
  id <- intersect(c("ID_aux", "MRUN"), h); stopifnot(length(id) == 1)
  d <- read.csv2(f, colClasses = ifelse(h %in% c(id, "ORDEN_PREF", "COD_CARRERA_PREF", "TIPO_PREF"), "character", "NULL"),
                 check.names = FALSE, fileEncoding = "UTF-8-BOM"); names(d)[names(d) == id] <- "id"
  x <- d |> filter(TIPO_PREF == "REGULAR", as.integer(ORDEN_PREF) <= 8, trimws(COD_CARRERA_PREF) %in% cod)
  stopifnot(!anyNA(x$id), all(nzchar(trimws(x$id))))
  x <- x |> group_by(id) |> summarise(p = any(as.integer(ORDEN_PREF) == 1))
  data.frame(valor = 100 * mean(x$p), n = nrow(x))
}
arch_c <- function(y) list.files(sprintf("data/raw/demre_mineduc/PAES_%d", y), "^C_POST.*csv$", full.names = TRUE)
for (y in 2024:2025) {
  ref <- L$demanda$valor[L$demanda$anio == y]
  d <- fraccion(list.files(sprintf("data/raw/demre/%d", y), "^ArchivoD.*[.]csv$", full.names = TRUE), oferta(y)); c_ <- fraccion(arch_c(y), oferta(y))
  cat(sprintf("Demanda %d: serie del 136 %s; códigos de la oferta, Archivo D %s; archivo C %s\n", y, coma(ref, 3), coma(d$valor, 3), coma(c_$valor, 3)))
  stopifnot(abs(d$valor - ref) < 1e-6, abs(c_$valor - ref) < 0.05)
}
d26 <- fraccion(arch_c(2026), oferta(2026))
cat(sprintf("Demanda 2026: %s%% de %s postulantes\n", coma(d26$valor, 3), coma(d26$n)))
demanda <- bind_rows(L$demanda |> select(anio, valor), data.frame(anio = 2026, valor = d26$valor))

# --- B. Vacantes 2026 ---------------------------------------------------------------------------------------------------------
cache <- "data/processed/indices_farmacia_2005_2026.rds"
if (file.exists(cache)) iv <- readRDS(cache) else {
  b <- readxl::read_excel("data/raw/cned/Base-INDICES-Matricula-2005-2026.xlsx", col_types = "text")
  s <- function(p) { j <- which(ascii(trimws(names(b))) == p); if (length(j) != 1) stop("columna ", p); trimws(b[[j]]) }
  iv <- data.frame(anio = as.integer(s("ANO")), nivel = s("PREGRADO/POSGRADO"), gen = s("CARRERA GENERICA"), prog = s("NOMBRE PROGRAMA"),
                   inst = s("NOMBRE INSTITUCION"), vac = as.numeric(s("VACANTES")), mat1 = as.numeric(s("MATRICULA PRIMER ANO"))) |>
    filter(nivel == "Pregrado", grepl("FARMACIA", ascii(prog)) | gen == "Química y Farmacia")
  saveRDS(iv, cache)
}
cat("\nPregrado de 2026 con farmacia en el nombre y otra carrera genérica:\n")
print(iv |> filter(anio == 2026, gen != "Química y Farmacia") |> as.data.frame(), row.names = FALSE)
# La Serena: INDICES 2026 la clasifica en "Química y carreras similares"; se incluye por el nombre del programa.
iv <- iv |> mutate(qf = gen == "Química y Farmacia" | (ascii(prog) == qf & anio == 2026))
vi <- iv |> filter(qf) |> group_by(anio) |> summarise(programas = n(), V = sum(vac), mat1 = sum(mat1), .groups = "drop")
comp <- vi |> inner_join(L$vacantes |> filter(carrera == qf) |> select(anio, sies = V), by = "anio")
cat("\nVacantes de QF, INDICES y SIES:\n"); print(as.data.frame(comp), row.names = FALSE); print(as.data.frame(filter(vi, anio == 2026)), row.names = FALSE)
stopifnot(all(abs((comp$V - comp$sies)[comp$anio %in% 2021:2025]) < 1e-6))
v26 <- vi$V[vi$anio == 2026]; stopifnot(v26 > 0)
vac_qf <- bind_rows(L$vacantes |> filter(carrera == qf) |> select(anio, V), data.frame(anio = 2026, V = v26))

# --- C. Ingreso por edición (17 carreras) -------------------------------------------------------------------------------------
P <- readRDS("data/processed/ingreso_ediciones_oficiales.rds")$ingresos |>
  mutate(cn = gsub("[^A-Z ]", "", ascii(carrera))) |> filter(cn %in% unique(L$matricula$carrera), cn != "DERECHO", !is.na(ing1))
R17 <- P |> group_by(edicion = ed, anio = ini + 1) |> summarise(n = n(), razon = ing1[cn == qf] / median(ing1[cn != qf]), .groups = "drop") |> arrange(anio)
stopifnot(nrow(R17) == 12, all(R17$n == 17))
g <- R17 |> inner_join(L$ingreso |> select(edicion, ref = razon), by = "edicion"); stopifnot(nrow(g) == 8, all(abs(g$razon - g$ref) < 1e-4))
cat("\nRazón del ingreso, 17 carreras:\n"); print(as.data.frame(R17 |> mutate(razon = round(razon, 3))), row.names = FALSE)
ing09 <- L$ingreso |> filter(anio == 2006.5); stopifnot(nrow(ing09) == 1)

# --- D. Figuras ---------------------------------------------------------------------------------------------------------------
lin <- data.frame(x = c(2014.5, 2015.5, 2017.5, 2019.5), tipo = c("dashed", "dotted", "dotted", "solid"))
fondo <- function(p, olas = TRUE) {
  p <- p + annotate("rect", xmin = 2019.5, xmax = 2021.5, ymin = -Inf, ymax = Inf, fill = "grey90", alpha = 0.7)
  if (olas) p <- p + annotate("rect", xmin = 2022.5, xmax = 2026.5, ymin = -Inf, ymax = Inf, fill = "grey95", alpha = 0.8)
  for (i in seq_len(nrow(lin))) p <- p + geom_vline(xintercept = lin$x[i], linetype = lin$tipo[i], color = "grey35", linewidth = 0.35)
  p + scale_x_continuous(limits = c(2006, 2026.6), breaks = c(seq(2007, 2022, 3), 2026)) + theme_minimal(base_size = 9) +
    theme(panel.grid.minor = element_blank(), plot.title = element_text(size = 9, face = "bold")) + labs(x = NULL, y = NULL)
}
f26 <- function(df, y) geom_point(data = filter(df, anio == 2026), aes(anio, .data[[y]]), shape = 21, fill = "white", size = 1.8, stroke = 0.8)
d_mat <- bind_rows(mq |> transmute(anio, n, tipo = "Total"), L$qf_tipo) |>
  mutate(tipo = factor(tipo, c("Total", "Estatales del CRUCH", "Privadas del CRUCH", "Privadas fuera del CRUCH")))
p1 <- fondo(ggplot(d_mat, aes(anio, n, group = tipo))) + geom_line(aes(color = tipo, linewidth = tipo)) + f26(d_mat, "n") +
  scale_color_manual(values = c("#B22222", "grey20", "grey50", "grey70"), name = NULL) +
  scale_linewidth_manual(values = c(1, 0.5, 0.5, 0.5), name = NULL) + scale_y_continuous(labels = function(x) coma(x)) +
  labs(title = "Matrícula de primer año") + theme(legend.position = c(0.21, 0.75), legend.key.size = unit(0.28, "cm"), legend.text = element_text(size = 6))
d_prog <- L$programas |> filter(carrera == qf) |> pivot_longer(c(programas, instituciones), names_to = "serie", values_to = "n") |>
  mutate(serie = factor(serie, c("programas", "instituciones"), c("Programas", "Instituciones")))
p2 <- fondo(ggplot(d_prog, aes(anio, n, group = serie))) + geom_line(aes(linetype = serie), color = "#B22222") + f26(d_prog, "n") +
  scale_linetype_manual(values = c("solid", "longdash"), name = NULL) + labs(title = "Programas e instituciones") +
  theme(legend.position = c(0.22, 0.8), legend.text = element_text(size = 6))
p3 <- fondo(ggplot(vac_qf, aes(anio, V))) + geom_line(color = "#B22222") + f26(vac_qf, "V") +
  scale_y_continuous(labels = function(x) coma(x)) + labs(title = "Vacantes")
p4 <- fondo(ggplot(demanda, aes(anio, valor)), olas = FALSE) + geom_line(color = "#B22222") + f26(demanda, "valor") +
  scale_y_continuous(labels = function(x) coma(x)) + labs(title = "% en primera preferencia (siete universidades)")
p5 <- fondo(ggplot(R17, aes(anio, razon)), olas = FALSE) + geom_line(color = "#B22222") + geom_point(color = "#B22222", size = 1.2) +
  geom_point(data = ing09, shape = 21, fill = "white", color = "#B22222", size = 1.6) +
  scale_y_continuous(labels = function(x) coma(x, 2)) + labs(title = "Ingreso al primer año / mediana del pool")
p6 <- fondo(ggplot(L$titulados_qf, aes(anio, titulados)), olas = FALSE) + geom_line(color = "#2166AC") +
  scale_y_continuous(labels = function(x) coma(x)) + labs(title = "Titulados")
arma <- function(ps, archivo, ancho, alto, ncol = 2) {
  nrow <- ceiling(length(ps) / ncol); png(archivo, width = ancho, height = alto, units = "in", res = 300)
  grid::grid.newpage(); grid::pushViewport(grid::viewport(layout = grid::grid.layout(nrow, ncol)))
  for (i in seq_along(ps)) print(ps[[i]], vp = grid::viewport(layout.pos.row = (i - 1) %/% ncol + 1, layout.pos.col = (i - 1) %% ncol + 1))
  invisible(dev.off())
}
arma(list(p1, p2, p3, p4, p5, p6), "output/figuras/evolucion_qf_2007_2026.png", 8, 8.5)
ps_i <- lapply(c("Matrícula de primer año", "Programas", "Vacantes (SIES)", "Titulados"), function(s) {
  b_ <- L$banda |> filter(serie == s); q_ <- L$indice |> filter(serie == s, carrera == qf)
  fondo(ggplot(), olas = s %in% c("Matrícula de primer año", "Programas")) + geom_ribbon(data = b_, aes(anio, ymin = q1, ymax = q3), fill = "grey85") +
    geom_line(data = b_, aes(anio, med), color = "grey45") + geom_line(data = q_, aes(anio, i), color = "#B22222", linewidth = 0.9) + f26(q_, "i") +
    geom_hline(yintercept = 100, color = "grey60", linewidth = 0.3) + labs(title = paste0(s, " (2013 = 100)"))
})
arma(ps_i, "output/figuras/evolucion_qf_indice_pool.png", 8, 5.8)
saveRDS(list(demanda = demanda, demanda_2026 = d26, vacantes_qf = vac_qf, vacantes_comparacion = comp, vacantes_2026 = filter(vi, anio == 2026), ingreso_17 = R17),
        "data/processed/figura1_hasta_2026.rds")
cat("\nListo: figuras 1 y A1 y data/processed/figura1_hasta_2026.rds\n")
