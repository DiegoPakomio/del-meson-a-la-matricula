# ==============================================================================
# 131_figura_menu_completo.R
# Criterio: docs/criterio_menu_afinado_completo.md (aprobado por Diego el 2026-10-10, 0a21a34), sección "La figura".
# No estima nada: lee la búsqueda afinada del script 130 (menú completo).
#
# Pool con cuatro eslabones, 10.584 especificaciones. Dos figuras (Diego, 2026-10-10: la parte de las carreras, más
# explícita, como figura propia; borradores hasta que Diego las apruebe):
#   cadena_menu_completo.png (propuesta para el cuerpo): cada carrera, con sus especificaciones repartidas según qué tan
#       cerca queda de completar su cadena (completa; peor eslabón tercero o cuarto; quinto o más abajo; ajuste previo
#       entre los peores en algún eslabón), y a la derecha en cuántas la completa. Es la comparación que hace el p afinado.
#   cadena_curva_menu_completo.png (propuesta para el apéndice, en lugar de la Figura A3): la curva de QF, con las
#       especificaciones ordenadas por el nivel de su cadena (y la fuerza) y agrupadas en columnas de igual tamaño. Arriba,
#       la fracción de cada columna en que la cadena de QF se cumple y en que QF queda primera o segunda con ajuste
#       aceptable en cada eslabón; abajo, la fracción de cada columna que usa cada opción.
# Figura A4 rehecha con el menú completo: la mejor cadena de cada carrera (la lógica del script 127), en el pool (10.584) y
# el universo (7.056).
# ==============================================================================

suppressMessages({library(dplyr); library(tidyr); library(ggplot2); library(stringr); library(grid)})

M <- readRDS("data/processed/menu_afinado_completo.rds")
qf <- "QUIMICA Y FARMACIA"; qf_g <- "Química y Farmacia"
norm <- function(x) str_squish(gsub("[^A-Z0-9 ]", " ", toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))))
TP <- M$tablas_pool; TU <- M$tablas_universo
s4 <- M$specs4; R4 <- M$P4$R; stopifnot(nrow(s4) == 10584, max(R4$spec) == 10584)

# ==============================================================================================================
# 1. La figura de las carreras: el pool y el universo
# ==============================================================================================================
# Franja de la regla: en el pool, primera o segunda; en el universo con el ingreso, las cuatro primeras en cada eslabón
# (la regla de 1cs: el 10% de 46). Justo fuera: tercera o cuarta en el pool; hasta el 20% superior en el universo.
CATS <- c("Cadena completa: en la franja de la regla en los cuatro eslabones",
          "Le falta poco: su peor eslabón queda justo fuera de la franja",
          "Lejos: su peor eslabón queda más abajo",
          "No cuenta: su ajuste previo está entre los peores en algún eslabón")
categorias <- function(R, casi) R |> mutate(cat = case_when(cumple ~ CATS[1], !ajuste_ok ~ CATS[4], q <= casi + 1e-9 ~ CATS[2], TRUE ~ CATS[3]))
reparto <- function(Rc) Rc |> count(carrera, cat) |> complete(carrera, cat = CATS, fill = list(n = 0L)) |>
  group_by(carrera) |> mutate(f = n / sum(n), tot = sum(n)) |> ungroup()
NOMBRE <- c("QUIMICA Y FARMACIA" = "Química y Farmacia", "MEDICINA" = "Medicina", "ODONTOLOGIA" = "Odontología",
            "INGENIERIA COMERCIAL" = "Ing. Comercial", "INGENIERIA CIVIL INDUSTRIAL" = "Ing. Civil Industrial",
            "FONOAUDIOLOGIA" = "Fonoaudiología", "TERAPIA OCUPACIONAL" = "Terapia Ocupacional", "MEDICINA VETERINARIA" = "Medicina Veterinaria",
            "ARQUITECTURA" = "Arquitectura", "ENFERMERIA" = "Enfermería", "KINESIOLOGIA" = "Kinesiología", "NUTRICION Y DIETETICA" = "Nutrición y Dietética",
            "TECNOLOGIA MEDICA" = "Tecnología Médica", "OBSTETRICIA Y PUERICULTURA" = "Obstetricia", "PSICOLOGIA" = "Psicología",
            "CONTADOR AUDITOR" = "Contador Auditor", "INGENIERIA EN CONSTRUCCION" = "Ing. en Construcción")
orden_de <- function(A) A |> select(carrera, cat, f) |> pivot_wider(names_from = cat, values_from = f, values_fill = 0) |>
  arrange(desc(.data[[CATS[1]]]), desc(.data[[CATS[2]]]), .data[[CATS[4]]]) |> pull(carrera)
miles <- function(v) formatC(v, format = "d", big.mark = ".")
pct <- function(v) trimws(format(round(100 * v, 1), decimal.mark = ",", nsmall = 1))

# Pool: las diecisiete.
AP <- reparto(categorias(R4, 4 / 17)); stopifnot(all(AP$tot == 10584), all(unique(AP$carrera) %in% names(NOMBRE)))
oP <- orden_de(AP); stopifnot(oP[1] == qf)
AP <- AP |> mutate(etq = NOMBRE[carrera], y = c(setNames(17.4, qf), setNames(16:1, oP[-1]))[carrera], es_qf = carrera == qf)

# Universo con el ingreso: QF, las que completan su cadena o quedan justo fuera alguna vez, y las demás juntas.
R4U <- M$V4$R; AU0 <- reparto(categorias(R4U, 0.20))
cerca <- AU0 |> filter(cat %in% CATS[1:2], n > 0) |> distinct(carrera) |> pull(carrera); stopifnot(qf_g %in% cerca)
resto <- setdiff(unique(AU0$carrera), cerca); stopifnot(length(cerca) + length(resto) == M$V4$N)
AUr <- AU0 |> filter(carrera %in% resto) |> group_by(cat) |> summarise(n = sum(n), .groups = "drop") |>
  mutate(carrera = "resto", f = n / sum(n), tot = sum(n))
oU <- orden_de(AU0 |> filter(carrera %in% cerca)); stopifnot(oU[1] == qf_g)
ETQ_U <- c(setNames(oU, oU), resto = sprintf("Las otras %d, juntas", length(resto)))
ETQ_U[ETQ_U == "Obstetricia y Puericultura"] <- "Obstetricia"; ETQ_U[ETQ_U == "Ingeniería en Medio Ambiente"] <- "Ing. en Medio Ambiente"
yU <- c(setNames(length(oU) + 1.4, qf_g), setNames(seq(length(oU), 2), oU[-1]), resto = 1)
AU <- bind_rows(AU0 |> filter(carrera %in% cerca), AUr) |> mutate(etq = ETQ_U[carrera], y = yU[carrera], es_qf = carrera == qf_g)
# Las otras que completan alguna cadena: su mejor cadena queda debajo de la de QF (es lo que compara el p afinado).
peores <- M$V4$Q |> filter(carrera %in% setdiff(cerca, qf_g), n_cumple > 0)
stopifnot(all(peores$Q > M$V4$Q_foco + 1e-12))

panel <- function(A, titulo, leyenda, eje, y_sep, txt_sep) {
  A <- A |> mutate(cat = factor(cat, CATS)) |> arrange(carrera, cat) |> group_by(carrera) |>
    mutate(xmax = cumsum(f), xmin = xmax - f) |> ungroup()
  der <- A |> filter(cat == CATS[1]) |> mutate(txt = ifelse(n > 0, sprintf("%s (%s%%)", miles(n), pct(f)), "ninguna"))
  sub <- der |> filter(!es_qf, n > 0)
  izq <- A |> distinct(carrera, y, etq, es_qf) |> mutate(it = carrera == "resto")
  ytop <- max(A$y)
  ggplot(A) +
    geom_rect(aes(xmin = xmin, xmax = xmax, ymin = y - 0.36, ymax = y + 0.36, fill = cat), colour = "white", linewidth = 0.25) +
    geom_text(data = izq, aes(x = -0.015, y = y, label = etq, colour = es_qf, fontface = ifelse(es_qf, "bold", ifelse(it, "italic", "plain"))),
              hjust = 1, size = 2.9) +
    geom_text(data = der, aes(x = 1.02, y = y + ifelse(!es_qf & n > 0, 0.2, 0), label = txt, colour = es_qf,
                              fontface = ifelse(es_qf, "bold", "plain")), hjust = 0, size = 2.9) +
    geom_text(data = sub, aes(x = 1.02, y = y - 0.08), label = "su mejor cadena es\npeor que la de QF", hjust = 0, vjust = 1, size = 2.1, lineheight = 0.9, colour = "grey35") +
    annotate("text", x = 1.02, y = ytop + 0.95, label = "Cadena completa en", hjust = 0, size = 2.9, fontface = "bold", colour = "grey15") +
    annotate("text", x = 0, y = y_sep, label = txt_sep, hjust = 0, size = 2.5, fontface = "italic", colour = "grey40") +
    scale_fill_manual(values = setNames(c("#B22222", "grey35", "grey70", "grey86"), CATS), breaks = CATS, name = NULL, drop = FALSE,
                      labels = function(x) str_wrap(x, 95)) +
    scale_colour_manual(values = c(`TRUE` = "#B22222", `FALSE` = "grey15"), guide = "none") +
    guides(fill = if (leyenda) guide_legend(ncol = 1) else "none") +
    scale_x_continuous(breaks = c(0, 0.25, 0.5, 0.75, 1), labels = c("0%", "25%", "50%", "75%", "100%")) +
    scale_y_continuous(breaks = NULL) +
    coord_cartesian(xlim = c(-0.33, 1.37), ylim = c(0.5, ytop + 1.2), expand = FALSE, clip = "off") +
    labs(x = if (eje) "Porcentaje de las especificaciones de cada carrera" else NULL, y = NULL, title = titulo) +
    theme_minimal(base_size = 9) +
    theme(panel.grid = element_blank(), legend.position = "top", legend.justification = "left", legend.key.size = unit(0.32, "cm"),
          legend.text = element_text(size = 8), legend.margin = margin(0, 0, 4, 0), axis.title.x = element_text(hjust = 0.37, size = 8.5),
          plot.title = element_text(face = "bold", size = 9.5), plot.title.position = "plot")
}
pa <- panel(AP, "Pool: 17 carreras, 10.584 especificaciones
Franja: primera o segunda en cada eslabón", TRUE, FALSE, 16.72,
            "Las otras dieciséis carreras del pool")
pu <- panel(AU, sprintf("Universo: %d carreras con el ingreso, 7.056 especificaciones
Franja: las cuatro primeras en cada eslabón", M$V4$N),
            FALSE, TRUE, max(AU$y) - 0.68, "Las que más se acercan y las demás")
cat("Pool, cadenas completas:", paste(sprintf("%s %d", AP$carrera[AP$cat == CATS[1]], AP$n[AP$cat == CATS[1]])[AP$n[AP$cat == CATS[1]] > 0], collapse = "; "), "\n")
cat("Universo, filas:", paste(sprintf("%s: %d completas de %d", AU$etq[AU$cat == CATS[1]], AU$n[AU$cat == CATS[1]], AU$tot[AU$cat == CATS[1]]), collapse = "; "), "\n")
# ==============================================================================================================
# 2. Panel (b): la curva de QF, agrupada
# ==============================================================================================================
lugar_qf <- function(T) { r <- T$r[T$carrera == qf]; f <- T$fit[T$carrera == qf]; c(r = r, ok = is.na(f) || f <= floor(2 * T$n[1] / 3)) }
L <- function(tab, keys) t(sapply(keys, function(k) lugar_qf(tab[[k]])))
li <- L(TP$ingreso, s4$ingreso); ld <- L(TP$demanda, paste(s4$demanda, s4$estimador, s4$ventana))
lo <- L(TP$oferta, paste(s4$oferta, s4$fecha)); lm <- L(TP$matricula, paste(s4$matricula, s4$fecha))
C <- s4 |> mutate(spec = row_number(), ing = li[, "r"] <= 2 & li[, "ok"] == 1, dem = ld[, "r"] <= 2 & ld[, "ok"] == 1,
                  ofe = lo[, "r"] <= 2 & lo[, "ok"] == 1, mat = lm[, "r"] <= 2 & lm[, "ok"] == 1) |>
  inner_join(R4 |> filter(carrera == qf) |> select(spec, q, cumple, fuerza), by = "spec")
stopifnot(nrow(C) == 10584, all(C$cumple == (C$ing & C$dem & C$ofe & C$mat)))
NB <- 126; C <- C |> arrange(q, desc(fuerza)) |> mutate(x = row_number(), bin = ceiling(x / (n() / NB)))
cat(sprintf("\nCadena de QF: se cumple en %d de 10.584 (%.1f%%)\n", sum(C$cumple), 100 * mean(C$cumple)))

ROT <- list(
  Ingreso = c(`1t` = "primer año (el del paper)", `1q` = "primer año, cohorte 2008", `1r` = "cuarto año, horizonte fijo",
              `4a` = "cuarto año, buscador", residuo = "residuo de la reversión", propio = "ingreso propio real"),
  Demanda = c(b = "% en primera preferencia", a = "la ponen primera y la repiten", d = "puntaje de quienes la ponen primera",
              e = "seleccionados que la tenían primera", e2 = "lista de espera por cupo", f = "no quedan y la repiten primera",
              pp = "número de primeras preferencias (log)"),
  Estimador = c(SDID = "SDID", SC = "control sintético", promedios = "diferencia de promedios"),
  Ventana = c(`2015-2019` = "demanda 2015-2019", `2015-2017` = "demanda 2015-2017"),
  Oferta = c(instituciones = "instituciones", programas = "programas", `programas-umbral1` = "programas, umbral 1",
             `programas-comuna` = "programas por comuna", cupos = "cupos", aperturas = "aperturas, sin logaritmo", capacidad = "capacidad de las aperturas"),
  Fecha = c(`2016` = "2016", `2017` = "2017", `2018` = "2018"),
  Matrícula = c(log = "logaritmo", estudiantes = "estudiantes"))
COL <- c(Ingreso = "ingreso", Demanda = "demanda", Estimador = "estimador", Ventana = "ventana", Oferta = "oferta", Fecha = "fecha", Matrícula = "matricula")
filas_op <- bind_rows(lapply(names(ROT), function(p) {
  op <- names(ROT[[p]])
  C |> transmute(bin, v = as.character(.data[[COL[[p]]]])) |> count(bin, v) |> group_by(bin) |> mutate(f = n / sum(n)) |> ungroup() |>
    complete(bin = 1:NB, v = op, fill = list(f = 0)) |> filter(v %in% op) |>
    transmute(bin, panel = p, y = -match(v, op), etq = ROT[[p]][v], f, tipo = "opcion")
}))
filas_qf <- C |> group_by(bin) |> summarise(`la cadena se cumple` = mean(cumple), ingreso = mean(ing), demanda = mean(dem),
                                             oferta = mean(ofe), `matrícula` = mean(mat), .groups = "drop") |>
  pivot_longer(-bin, names_to = "etq", values_to = "f") |>
  mutate(panel = "QF", y = -match(etq, c("la cadena se cumple", "ingreso", "demanda", "oferta", "matrícula")), tipo = "qf")
PAN <- c("QF", names(ROT))
B <- bind_rows(filas_qf, filas_op) |> mutate(panel = factor(panel, PAN))
etqB <- B |> distinct(panel, y, etq)
pb <- ggplot(B, aes(bin, y)) +
  geom_tile(data = filter(B, tipo == "qf"), aes(alpha = f), fill = "#B22222", height = 0.9, width = 1) +
  geom_tile(data = filter(B, tipo == "opcion"), aes(alpha = f), fill = "grey15", height = 0.9, width = 1) +
  geom_text(data = etqB, aes(x = -1, y = y, label = etq), hjust = 1, size = 2.2, colour = "grey15") +
  scale_alpha_continuous(range = c(0, 1), limits = c(0, 1), guide = "none") +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_x_continuous(limits = c(-54, NB + 0.5), breaks = NULL, expand = expansion(add = 0)) +
  scale_y_continuous(breaks = NULL, expand = expansion(add = 0.5)) +
  labs(x = "Especificaciones de QF, de la mejor a la peor cadena (cada columna agrupa 84)", y = NULL,
       title = "(b) Química y Farmacia en cada especificación") +
  theme_minimal(base_size = 8.5) +
  theme(panel.grid = element_blank(), strip.text.y.left = element_text(angle = 0, face = "bold", size = 7.5, hjust = 1),
        strip.placement = "outside", panel.spacing.y = unit(0.25, "lines"), plot.title = element_text(face = "bold", size = 9))

# Por separado (Diego, 2026-10-10: la parte de las carreras, más explícita, como figura propia): la de las carreras para el
# cuerpo y la curva de QF para el apéndice.
png("output/figuras/cadena_menu_completo.png", width = 6.5, height = 7.3, units = "in", res = 300, bg = "white")
grid.newpage(); pushViewport(viewport(layout = grid.layout(2, 1, heights = unit(c(5.15, 2.15), "in"))))
print(pa, vp = viewport(layout.pos.row = 1, layout.pos.col = 1)); print(pu, vp = viewport(layout.pos.row = 2, layout.pos.col = 1))
invisible(dev.off())
ggsave("output/figuras/cadena_curva_menu_completo.png", pb + labs(title = NULL), width = 6.5, height = 5.6, dpi = 300, bg = "white")
cat("[figura] output/figuras/cadena_menu_completo.png y output/figuras/cadena_curva_menu_completo.png\n")

# Lo que la figura muestra de QF, por opción (para el texto): fracción de especificaciones con la cadena cumplida.
por_op <- bind_rows(lapply(names(ROT), function(p) C |> group_by(v = as.character(.data[[COL[[p]]]])) |>
  summarise(n = n(), cumple = sum(cumple), .groups = "drop") |> mutate(dimension = p, opcion = ROT[[p]][v], pct = round(100 * cumple / n, 1))))
cat("\nCadena de QF por opción:\n"); print(as.data.frame(por_op |> select(dimension, opcion, n, cumple, pct)), row.names = FALSE)
# Lo mismo en el universo con el ingreso (7.056), para el cuadro de las medidas del apéndice.
CU <- M$specsU4 |> mutate(spec = row_number()) |> inner_join(M$V4$R |> filter(carrera == qf_g) |> select(spec, cumple), by = "spec")
stopifnot(nrow(CU) == 7056, sum(CU$cumple) == 1320)
por_op_U <- bind_rows(lapply(names(ROT), function(p) CU |> group_by(v = as.character(.data[[COL[[p]]]])) |>
  summarise(n = n(), cumple = sum(cumple), .groups = "drop") |> mutate(dimension = p, opcion = ROT[[p]][v], pct = round(100 * cumple / n, 1))))
cat("\nCadena de QF por opción, universo:\n"); print(as.data.frame(por_op_U |> select(dimension, opcion, n, cumple, pct)), row.names = FALSE)

# ==============================================================================================================
# 3. Figura A4 con el menú completo: la mejor cadena de cada carrera (lógica del script 127)
# ==============================================================================================================
tablas <- function(sp, univ) {
  T <- if (univ) TU else TP
  list(T$ingreso[[sp$ingreso]], T$demanda[[paste(sp$demanda, sp$estimador, sp$ventana)]], T$oferta[[paste(sp$oferta, sp$fecha)]],
       T$matricula[[paste(sp$matricula, sp$fecha)]])
}
mejores <- function(Cq, univ, comp) {
  Q <- Cq$Q |> filter(!is.na(mejor)); stopifnot(nrow(Q) == Cq$N)
  bind_rows(lapply(seq_len(nrow(Q)), function(i) {
    p <- strsplit(Q$mejor[i], " · ", fixed = TRUE)[[1]]
    sp <- list(fecha = p[1], oferta = p[2], demanda = p[3], estimador = p[4], ventana = p[5], matricula = p[6], ingreso = p[7])
    bind_rows(lapply(1:4, function(k) tablas(sp, univ)[[k]] |> filter(carrera == Q$carrera[i]) |> transmute(nombre = carrera, r, n, fit, eslabon = k))) |>
      mutate(carrera = norm(Q$carrera[i]), Q_guardado = Q$Q[i], orden = i, spec = Q$mejor[i])
  })) |> mutate(comp = comp)
}
POOL <- "Pool: 17 carreras con el ingreso, 10.584 especificaciones"
UNIV <- sprintf("Universo: %d carreras con el ingreso, 7.056 especificaciones", M$V4$N)
D <- bind_rows(mejores(M$P4, FALSE, POOL), mejores(M$V4, TRUE, UNIV)) |>
  mutate(comp = factor(comp, c(POOL, UNIV)), top = ifelse(comp == POOL, 2, floor(0.10 * n)),
         mal_ajuste = !is.na(fit) & fit > floor(2 * n / 3), qf = carrera == qf)
stopifnot(D |> count(comp, carrera) |> pull(n) |> unique() == 4)
niv <- D |> group_by(comp, carrera) |>
  summarise(ok = all(!mal_ajuste), Q = if (ok) max(r / n) else 1, Q_guardado = first(Q_guardado), orden = first(orden),
            peor = if (ok) sprintf("%d de %d", r[which.max(r / n)], n[which.max(r / n)]) else "no cuenta", spec = first(spec), .groups = "drop")
stopifnot(max(abs(niv$Q - niv$Q_guardado)) < 1e-12)
pval <- niv |> group_by(comp) |> summarise(p = sum(Q <= Q[carrera == qf] + 1e-12) / n(), N = n())
stopifnot(abs(pval$p[1] - M$P4$p) < 1e-12, abs(pval$p[2] - M$V4$p) < 1e-12)
cat("\nGuardas A4: niveles recalculados iguales a los guardados; p afinado", paste(round(pval$p, 3), collapse = " y "), "\n")
cat("Mejor cadena de cada carrera (lugares en ingreso, demanda, oferta y matrícula; h = ajuste en el tercio peor):\n")
print(as.data.frame(D |> mutate(v = paste0(r, ifelse(mal_ajuste, "h", ""))) |> select(comp, carrera, eslabon, v) |>
  pivot_wider(names_from = eslabon, values_from = v) |> left_join(niv, by = c("comp", "carrera")) |>
  arrange(comp, orden) |> transmute(comp = substr(comp, 1, 8), carrera = substr(carrera, 1, 28), `1`, `2`, `3`, `4`, peor, spec)))

muestra <- niv |> filter(comp == POOL | Q <= 0.5)
CORTO <- c("OBSTETRICIA Y PUERICULTURA" = "Obstetricia", "ADMINISTRACION TURISTICA Y HOTELERA" = "Adm. Turística y Hotelera",
           "INGENIERIA EN MEDIO AMBIENTE" = "Ing. en Medio Ambiente", "INGENIERIA CIVIL INDUSTRIAL" = "Ing. Civil Industrial",
           "INGENIERIA EN CONSTRUCCION" = "Ing. en Construcción", "INGENIERIA COMERCIAL" = "Ing. Comercial",
           "INGENIERIA EN CONTROL DE GESTION" = "Ing. en Control de Gestión", "ADMINISTRACION PUBLICA" = "Administración Pública",
           "ARTES Y LICENCIATURA EN ARTES" = "Artes", "BIOLOGIA MARINA Y ECOLOGIA MARINA" = "Biología Marina")
nombres <- D |> distinct(carrera, nombre) |> group_by(carrera) |> arrange(!grepl("[a-z]", nombre), .by_group = TRUE) |>
  slice(1) |> ungroup() |> mutate(etiqueta = ifelse(carrera %in% names(CORTO), CORTO[carrera], nombre)) |> select(carrera, etiqueta)
nombres$etiqueta[!grepl("[a-z]", nombres$etiqueta)] <- NOMBRE[nombres$carrera[!grepl("[a-z]", nombres$etiqueta)]]
stopifnot(all(grepl("[a-z]", nombres$etiqueta)))
F <- D |> semi_join(muestra, by = c("comp", "carrera")) |> left_join(nombres, by = "carrera") |>
  mutate(fila = orden + ifelse(comp == UNIV, 100, 0), dentro = r <= top, estado = case_when(qf ~ "qf", mal_ajuste ~ "hueco", TRUE ~ "lleno"))
filas <- F |> distinct(comp, fila, etiqueta, qf) |> arrange(fila)
der <- muestra |> left_join(F |> distinct(comp, carrera, fila), by = c("comp", "carrera")) |>
  mutate(tono = case_when(carrera == qf ~ "qfder", peor == "no cuenta" ~ "nc", TRUE ~ "pe"))
nom <- filas |> mutate(tono = ifelse(qf, "qfder", "pe"))
cab <- data.frame(comp = factor(c(POOL, UNIV), c(POOL, UNIV)), fila = c(0, 100)) |>
  crossing(data.frame(x = c(1:4, 4.55), txt = c("Ingreso", "Demanda", "Oferta", "Matrícula", "Peor eslabón"), hj = c(rep(0.5, 4), 0)))
g <- ggplot(F, aes(eslabon, fila)) +
  geom_tile(data = filter(F, dentro), width = 0.62, height = 0.86, fill = "#B22222", alpha = 0.12) +
  geom_point(data = filter(F, !qf), aes(fill = mal_ajuste), shape = 21, size = 4.2, colour = "grey45", stroke = 0.45) +
  geom_point(data = filter(F, qf), shape = 21, size = 4.6, colour = "#B22222", fill = "#B22222") +
  geom_text(aes(label = r, colour = estado), size = 2.3, fontface = "bold") +
  geom_text(data = der, aes(x = 4.55, y = fila, label = peor, colour = tono), hjust = 0, size = 2.5) +
  geom_text(data = nom, aes(x = 0.5, y = fila, label = etiqueta, colour = tono), hjust = 1, size = 2.6, fontface = ifelse(nom$qf, "bold", "plain")) +
  geom_text(data = cab, aes(x = x, y = fila, label = txt, hjust = hj), size = 2.6, fontface = "bold", colour = "grey15") +
  scale_fill_manual(values = c(`FALSE` = "grey45", `TRUE` = "white"), labels = c("Ajuste previo aceptable", "Ajuste previo en el tercio peor (no cuenta)"), name = NULL) +
  scale_colour_manual(values = c(qf = "white", lleno = "white", hueco = "grey35", qfder = "#B22222", nc = "grey55", pe = "grey15"), guide = "none") +
  scale_y_reverse(expand = expansion(add = c(0.6, 0.9))) + scale_x_continuous(limits = c(-1.25, 5.5), expand = expansion(add = 0)) +
  facet_wrap(~comp, ncol = 1, scales = "free_y") + labs(x = NULL, y = NULL) + theme_minimal(base_size = 9) +
  theme(panel.grid = element_blank(), axis.text = element_blank(), legend.position = "bottom", legend.margin = margin(0, 0, 0, 0),
        strip.text = element_text(face = "bold", size = 9.5, hjust = 0), panel.spacing.y = unit(0.8, "lines"))
pdf(NULL); gt <- ggplotGrob(g)
pan <- sort(unique(gt$layout$t[grepl("^panel", gt$layout$name)]))
gt$heights[pan] <- unit(c(17, sum(muestra$comp == UNIV)) + 1.5, "null")
alto <- 1.3 + 0.25 * (17 + sum(muestra$comp == UNIV))
ggsave("output/figuras/cadena_afinada_mejores_completo.png", gt, width = 6.5, height = alto, dpi = 300, bg = "white")
cat("[figura] output/figuras/cadena_afinada_mejores_completo.png (universo: ", sum(muestra$comp == UNIV), " carreras con su peor eslabón en la mitad de arriba)\n", sep = "")
saveRDS(list(panel_pool = AP, panel_universo = AU, curva = C, por_opcion = por_op, por_opcion_universo = por_op_U, mejores = D, niveles = niv), "data/processed/figura_menu_completo.rds")
