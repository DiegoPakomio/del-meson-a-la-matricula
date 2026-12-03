# ==============================================================================
# 127_figura_cadena_afinada.R
# La cadena con placebos afinados, en lugares. No estima nada: toma de la búsqueda afinada la mejor cadena de cada carrera
# (script 123, pool de 17 con el ingreso, 1.260 especificaciones; script 124, universo de 46 con el ingreso, 630) y lee
# su lugar en cada eslabón en las tablas que guardaron los scripts 119, 121, 123 y 124.
#
# La mejor cadena de una carrera es la especificación en que su peor eslabón queda más arriba (el mayor lugar sobre el
# número de carreras, con el ajuste previo fuera del tercio peor en los cuatro), y entre empates la de mayor fuerza; si
# ninguna tiene el ajuste aceptable en los cuatro, la de mayor fuerza. Una fila por carrera, ordenadas por ese nivel, con
# el lugar en cada eslabón: la franja que exige la regla de la Sección V sombreada y el ajuste previo en el tercio peor como
# punto hueco, como en la Figura 1 (script 125). Como cada carrera tiene su propia especificación, dos carreras pueden
# compartir un lugar. En el universo se muestran las carreras con su peor eslabón en la mitad de arriba. Diseñada al ancho
# de página (6,5 pulgadas).
# Guardas: el nivel de cada carrera recalculado desde sus lugares es el que guardaron los scripts 123 y 124, y el p afinado
# es el del Cuadro 1 (1/17 en el pool y 1/46 en el universo).
# ==============================================================================

suppressMessages({library(dplyr); library(ggplot2); library(stringr)})

norm <- function(x) str_squish(gsub("[^A-Z0-9 ]", " ", toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))))
s119 <- readRDS("data/processed/cadena_placebos_afinados.rds"); tp <- s119$tablas_pool; tu <- s119$tablas_universo
s121 <- readRDS("data/processed/busqueda_afinada_estimador.rds")
s123 <- readRDS("data/processed/ingreso_4to_anio_ediciones_previas.rds")
s124 <- readRDS("data/processed/cadena_universo_ingreso_primer_anio.rds")

ING_P <- c(tp$ingreso, list(`4a` = s123$T4_17)); ING_U <- list(`1t` = s124$tabla_ingreso, `4a` = s123$A_univ$T)
tablas <- function(sp, univ) {
  if (univ) list(ING_U[[sp$ingreso]], s121$tablas_demanda_universo[[paste(sp$demanda, sp$estimador)]],
                 s121$tablas_oferta_universo[[paste(sp$oferta, sp$fecha)]], tu$matricula[[sp$fecha]])
  else list(ING_P[[sp$ingreso]], s121$tablas_demanda[[paste(sp$demanda, sp$estimador)]],
            s121$tablas_oferta[[paste(sp$oferta, sp$fecha)]], tp$matricula[[sp$fecha]])
}
# Lugar de cada carrera en cada eslabón de su mejor cadena (las tablas de Q vienen ordenadas por nivel y fuerza)
mejores <- function(C, univ, comp) {
  Q <- C$Q |> filter(!is.na(mejor))
  stopifnot(nrow(Q) == C$N)
  bind_rows(lapply(seq_len(nrow(Q)), function(i) {
    p <- strsplit(Q$mejor[i], " · ", fixed = TRUE)[[1]]
    sp <- list(fecha = p[1], oferta = p[2], demanda = p[3], estimador = p[4], ingreso = p[5])
    bind_rows(lapply(1:4, function(k) tablas(sp, univ)[[k]] |> filter(carrera == Q$carrera[i]) |>
                       transmute(nombre = carrera, r, n, fit, eslabon = k))) |>
      mutate(carrera = norm(Q$carrera[i]), Q_guardado = Q$Q[i], orden = i, spec = Q$mejor[i])
  })) |> mutate(comp = comp)
}
POOL <- "Pool: 17 carreras con el ingreso, 1.260 especificaciones"
UNIV <- "Universo: 46 carreras con el ingreso, 630 especificaciones"
D <- bind_rows(mejores(s123$C_pool, FALSE, POOL), mejores(s124$C_univ, TRUE, UNIV)) |>
  mutate(comp = factor(comp, c(POOL, UNIV)),
         top = ifelse(comp == POOL, 2, floor(0.10 * n)),
         mal_ajuste = !is.na(fit) & fit > floor(2 * n / 3),
         qf = carrera == "QUIMICA Y FARMACIA")
stopifnot(D |> count(comp, carrera) |> pull(n) |> unique() == 4)

# Guardas: el nivel recalculado es el guardado, y el p afinado es el del Cuadro 1
niv <- D |> group_by(comp, carrera) |>
  summarise(ok = all(!mal_ajuste), Q = if (ok) max(r / n) else 1, Q_guardado = first(Q_guardado), orden = first(orden),
            peor = if (ok) sprintf("%d de %d", r[which.max(r / n)], n[which.max(r / n)]) else "no cuenta",
            spec = first(spec), .groups = "drop")
stopifnot(max(abs(niv$Q - niv$Q_guardado)) < 1e-12)
pval <- niv |> group_by(comp) |> summarise(p = sum(Q <= Q[carrera == "QUIMICA Y FARMACIA"] + 1e-12) / n(), N = n())
stopifnot(isTRUE(all.equal(pval$p, c(1 / 17, 1 / 46))), identical(pval$N, c(17L, 46L)))
cat("Guardas: niveles de las", nrow(niv), "carreras iguales a los guardados; p afinado 1/17 y 1/46 (Cuadro 1)\n\n")
cat("Mejor cadena de cada carrera (lugares en ingreso, demanda, oferta y matrícula; h = ajuste previo en el tercio peor):\n")
print(as.data.frame(D |> mutate(v = paste0(r, ifelse(mal_ajuste, "h", ""))) |> select(comp, carrera, eslabon, v) |>
  tidyr::pivot_wider(names_from = eslabon, values_from = v) |> left_join(niv, by = c("comp", "carrera")) |>
  arrange(comp, orden) |> transmute(comp = substr(comp, 1, 8), carrera = substr(carrera, 1, 28), `1`, `2`, `3`, `4`, peor, spec)))

# ==============================================================================================================
# Figura
# ==============================================================================================================
# Del universo, las carreras con su peor eslabón en la mitad de arriba
muestra <- niv |> filter(comp == POOL | Q <= 0.5)
cat("\nUniverso: se muestran", sum(muestra$comp == UNIV), "de 46 carreras; las demás tienen su peor eslabón en la mitad de abajo",
    "o ninguna cadena con el ajuste aceptable (menor nivel de las que no se muestran:",
    round(min(niv$Q[niv$comp == UNIV & niv$Q > 0.5]), 3), ")\n")

# Nombres con tildes (las tablas del pool vienen en mayúsculas), abreviados si son largos
CORTO <- c("OBSTETRICIA Y PUERICULTURA" = "Obstetricia", "ADMINISTRACION TURISTICA Y HOTELERA" = "Adm. Turística y Hotelera",
           "INGENIERIA EN MEDIO AMBIENTE" = "Ing. en Medio Ambiente", "INGENIERIA CIVIL INDUSTRIAL" = "Ing. Civil Industrial",
           "INGENIERIA EN CONSTRUCCION" = "Ing. en Construcción", "INGENIERIA COMERCIAL" = "Ing. Comercial")
nombres <- D |> distinct(carrera, nombre) |> group_by(carrera) |> arrange(!grepl("[a-z]", nombre), .by_group = TRUE) |>
  slice(1) |> ungroup() |> mutate(etiqueta = ifelse(carrera %in% names(CORTO), CORTO[carrera], nombre)) |> select(carrera, etiqueta)
stopifnot(all(grepl("[a-z]", nombres$etiqueta)))

# Filas: el pool de 1 a 17 y el universo desde 101, para que cada panel tenga sus propios rótulos
F <- D |> semi_join(muestra, by = c("comp", "carrera")) |> left_join(nombres, by = "carrera") |>
  mutate(fila = orden + ifelse(comp == UNIV, 100, 0), dentro = r <= top,
         estado = case_when(qf ~ "qf", mal_ajuste ~ "hueco", TRUE ~ "lleno"))
filas <- F |> distinct(comp, fila, etiqueta, qf) |> arrange(fila)
der <- muestra |> left_join(F |> distinct(comp, carrera, fila), by = c("comp", "carrera"))
cab <- data.frame(comp = factor(c(POOL, UNIV), c(POOL, UNIV)), fila = c(0, 100)) |>
  tidyr::crossing(data.frame(x = c(1:4, 4.55), txt = c("Ingreso", "Demanda", "Oferta", "Matrícula", "Peor eslabón"),
                             hj = c(rep(0.5, 4), 0)))

der <- der |> mutate(tono = case_when(carrera == "QUIMICA Y FARMACIA" ~ "qfder", peor == "no cuenta" ~ "nc", TRUE ~ "pe"))
nom <- filas |> mutate(tono = ifelse(qf, "qfder", "pe"))

g <- ggplot(F, aes(eslabon, fila)) +
  geom_tile(data = filter(F, dentro), width = 0.62, height = 0.86, fill = "#B22222", alpha = 0.12) +
  geom_point(data = filter(F, !qf), aes(fill = mal_ajuste), shape = 21, size = 4.2, colour = "grey45", stroke = 0.45) +
  geom_point(data = filter(F, qf), shape = 21, size = 4.6, colour = "#B22222", fill = "#B22222") +
  geom_text(aes(label = r, colour = estado), size = 2.3, fontface = "bold") +
  geom_text(data = der, aes(x = 4.55, y = fila, label = peor, colour = tono), hjust = 0, size = 2.5) +
  geom_text(data = nom, aes(x = 0.5, y = fila, label = etiqueta, colour = tono), hjust = 1, size = 2.6,
            fontface = ifelse(nom$qf, "bold", "plain")) +
  geom_text(data = cab, aes(x = x, y = fila, label = txt, hjust = hj), size = 2.6, fontface = "bold", colour = "grey15",
            lineheight = 0.85) +
  scale_fill_manual(values = c(`FALSE` = "grey45", `TRUE` = "white"),
                    labels = c("Ajuste previo aceptable", "Ajuste previo en el tercio peor (no cuenta)"), name = NULL) +
  scale_colour_manual(values = c(qf = "white", lleno = "white", hueco = "grey35", qfder = "#B22222", nc = "grey55", pe = "grey15"),
                      guide = "none") +
  scale_y_reverse(expand = expansion(add = c(0.6, 0.9))) +
  scale_x_continuous(limits = c(-1.25, 5.5), expand = expansion(add = 0)) +
  facet_wrap(~comp, ncol = 1, scales = "free_y") +
  labs(x = NULL, y = NULL) +
  theme_minimal(base_size = 9) +
  theme(panel.grid = element_blank(), axis.text = element_blank(), legend.position = "bottom",
        legend.margin = margin(0, 0, 0, 0), strip.text = element_text(face = "bold", size = 9.5, hjust = 0),
        panel.spacing.y = unit(0.8, "lines"))

# Alto de cada panel proporcional a sus filas, para que una fila mida lo mismo en los dos
pdf(NULL)  # ggplotGrob abre un dispositivo; así no deja un Rplots.pdf
gt <- ggplotGrob(g)
pan <- sort(unique(gt$layout$t[grepl("^panel", gt$layout$name)]))
gt$heights[pan] <- unit(c(17, sum(muestra$comp == UNIV)) + 1.5, "null")
ggsave("output/figuras/cadena_afinada_mejores.png", gt, width = 6.5, height = 5.6, dpi = 300, bg = "white")
cat("\n[figura] output/figuras/cadena_afinada_mejores.png\n")
