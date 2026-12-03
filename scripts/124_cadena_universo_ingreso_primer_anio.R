# ==============================================================================
# 124_cadena_universo_ingreso_primer_anio.R
# Criterio aprobado por Diego y subido antes de correr: docs/criterio_cadena_universo_ingreso_primer_anio.md (2026-10-07).
#
# El ingreso al primer año de titulación en el universo, con la medida de 1t (script 48): razón contra la mediana de las demás
# carreras de la comparación en cada edición; antes = edición 2015-2016 (ingresos 2012-2014), reconstruida con las fichas del
# sitio antiguo y los informes SIES N°5 y N°7; después = promedio de las ediciones 2017-2018, 2019-2020 y 2020-2021; cambio =
# log(después / antes). Universidades. 34 carreras del universo tienen el punto previo.
#   Parte A: el eslabón del ingreso en el universo (QF entre las tres primeras de 34).
#   Parte B: la cadena del universo con cuatro eslabones (ingreso entre 34; plan A, programas y matrícula entre 50).
#   Parte C: la búsqueda afinada del universo con las dos medidas de ingreso (esta y el cuarto año de 1cr), 630 especificaciones.
#   Sensibilidades sin lectura: promedio de las demás; después con pandemia.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(synthdid)})

norm <- function(x) str_squish(gsub("[^A-Z0-9 ]", " ", toupper(iconv(x, "UTF-8", "ASCII//TRANSLIT"))))
leer_txt <- function(f) paste(readLines(f, warn = FALSE, encoding = "latin1"), collapse = "\n")
U <- sort(unique(readRDS("data/processed/orden_de_la_cadena_universo.rds")$series$carrera)); stopifnot(length(U) == 50)
qf_g <- "Química y Farmacia"
a_U <- function(x) ifelse(norm(x) %in% norm(U), U[match(norm(x), norm(U))], NA_character_)
POOL17 <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología", "Fonoaudiología", "Terapia Ocupacional",
            "Nutrición y Dietética", "Tecnología Médica", "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
            "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología", "Medicina Veterinaria")
stopifnot(all(POOL17 %in% U))
corto <- function(x) substr(x, 1, 26)

# ==============================================================================================================
# 1. Estadísticas por Carrera: lectura (como el script 48)
# ==============================================================================================================
leer_xlsx <- function(archivo) {
  x <- suppressMessages(read_excel(file.path("data/raw/mifuturo_estadisticas_carrera", archivo), sheet = 1, col_names = FALSE, col_types = "text"))
  nn <- apply(x, 1, function(r) sum(!is.na(r) & r != "")); h <- which(nn >= 5)[1]
  g <- as.character(unlist(x[h, ])); for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]
  s <- str_squish(str_replace_na(as.character(unlist(x[h + 1, ])), ""))
  list(d = x[(h + 2):nrow(x), ], g = str_replace_na(g, ""), s = s, cg = which(str_detect(s, "Carrera gen"))[1], ti = which(str_detect(s, "Tipo de institu"))[1])
}

# --- Antes: fichas del sitio antiguo (edición 2015-2016), identificadas por su trayectoria contra la edición 2017-2018 ---
ref <- leer_xlsx("estadisticas_carrera_2017_2018.xlsx")
ev <- which(str_detect(ref$g, "Evoluci.n de ingresos")); stopifnot(length(ev) == 10)
trayect <- lapply(seq_len(nrow(ref$d)), function(i) {
  v <- suppressWarnings(as.numeric(unlist(ref$d[i, ev])))
  if (all(!is.na(v)) && all(v > 0)) tibble(carrera = str_squish(str_remove_all(as.character(ref$d[[ref$cg]][i]), "[*]")), tipo = as.character(ref$d[[ref$ti]][i]), v = list(v))
}) |> bind_rows()
nums <- function(t, fn) { m <- str_match(t, paste0(fn, "[(]([0-9., ]+)[)]"))[, 2]; if (is.na(m)) NULL else as.numeric(str_split(m, ",[ ]*")[[1]]) }
fichas <- lapply(list.files("data/raw/mifuturo_fichas_wayback", "^ficha_.*[.]html$", full.names = TRUE), function(f) {
  t <- leer_txt(f); g1 <- nums(t, "grafica1"); g4 <- nums(t, "grafica4")
  cm <- str_match_all(t, "cohortes de titulados (20[0-9][0-9])")[[1]]
  tibble(archivo = basename(f), coh_max = if (nrow(cm)) max(as.integer(cm[, 2])) else NA_integer_,
         ing5 = if (length(g1) >= 1) g1[1] else NA_real_, ing1 = if (length(g1) >= 5) g1[5] else NA_real_, g4 = list(g4))
}) |> bind_rows() |> mutate(edicion = case_when(coh_max == 2011 ~ "2015-2016", coh_max == 2012 ~ "2016-2017", TRUE ~ NA_character_))
identificar <- function(g4) {
  if (length(g4) != 10 || anyNA(g4) || any(g4 <= 0)) return(tibble(carrera = NA, tipo = NA, cv = NA, cv2 = NA, factor = NA))
  cvs <- sapply(trayect$v, function(v) { r <- v / g4; sd(r) / mean(r) }); o <- order(cvs)
  tibble(carrera = trayect$carrera[o[1]], tipo = trayect$tipo[o[1]], cv = cvs[o[1]], cv2 = cvs[o[2]], factor = mean(trayect$v[[o[1]]] / g4))
}
fichas <- bind_cols(fichas, bind_rows(lapply(fichas$g4, identificar))) |> mutate(identificada = !is.na(cv) & cv < 1e-4 & cv2 > 1e-3)
fid <- fichas |> filter(identificada, !is.na(edicion))
chk_fact <- fid |> group_by(edicion) |> summarise(rango_factor = max(factor) - min(factor), .groups = "drop")
chk_dup <- fid |> group_by(edicion, carrera, tipo) |> summarise(k = n_distinct(ing1, ing5), .groups = "drop")
stopifnot(all(chk_fact$rango_factor < 0.005), all(chk_dup$k == 1))
f1516 <- fid |> filter(edicion == "2015-2016", str_detect(tipo, "Universidad"), !is.na(ing1)) |> mutate(carrera = a_U(carrera)) |>
  filter(!is.na(carrera)) |> distinct(carrera, .keep_all = TRUE) |> select(carrera, ing1)

# --- Antes: informes SIES N°5 y N°7 ---
inf <- read.csv2("data/raw/sies_reportes/reportes_sies_2016_ingresos_universidades.csv", encoding = "UTF-8")
stopifnot(all(round(100 * (inf$ingreso_5to_anio / inf$ingreso_1er_anio - 1), 1) == inf$variacion_impresa_pct))
inf <- inf |> transmute(carrera = a_U(carrera), ing1 = ingreso_1er_anio) |> filter(!is.na(carrera))
ambos <- inner_join(inf, f1516, by = "carrera", suffix = c("_inf", "_ficha"))
cat("Carreras con informe y ficha:", paste(ambos$carrera, collapse = "; "), "| diferencia máxima:", max(abs(ambos$ing1_inf - ambos$ing1_ficha)), "pesos\n")
stopifnot(all(abs(ambos$ing1_inf - ambos$ing1_ficha) < 1))
previo <- bind_rows(inf, f1516 |> filter(!carrera %in% inf$carrera)) |> mutate(edicion = "2015-2016", momento = "antes")
cat("Carreras del universo con punto previo:", nrow(previo), "\n")
stopifnot(nrow(previo) == 34, !anyNA(previo$ing1), all(POOL17 %in% previo$carrera))
UI <- sort(previo$carrera)

# --- Después: ediciones oficiales ---
VENT <- tribble(~archivo, ~edicion, ~pandemia,
  "estadisticas_carrera_2017_2018.xlsx", "2017-2018", FALSE, "estadisticas_carrera_2019_2020.xlsx", "2019-2020", FALSE,
  "estadisticas_carrera_2020_2021.xlsx", "2020-2021", FALSE, "estadisticas_carrera_2021_2022.xlsx", "2021-2022", TRUE,
  "estadisticas_carrera_2022_2023.xlsx", "2022-2023", TRUE, "estadisticas_carrera_2023_2024.xlsx", "2023-2024", TRUE,
  "estadisticas_carrera_2025_2026.xlsx", "2025-2026", TRUE)
despues <- lapply(seq_len(nrow(VENT)), function(k) {
  z <- leer_xlsx(VENT$archivo[k]); ig <- str_detect(z$g, "Ingreso promedio bruto mensual")
  c1 <- which(ig & str_detect(z$s, "^1er"))[1]; stopifnot(!is.na(c1))
  tibble(carrera = a_U(str_squish(str_remove_all(as.character(z$d[[z$cg]]), "[*]"))), tipo = as.character(z$d[[z$ti]]),
         ing1 = suppressWarnings(as.numeric(z$d[[c1]]))) |>
    filter(!is.na(carrera), str_detect(str_replace_na(tipo, ""), "Universidad"), !is.na(ing1)) |> select(-tipo) |>
    distinct(carrera, .keep_all = TRUE) |>
    mutate(edicion = VENT$edicion[k], momento = ifelse(VENT$pandemia[k], "después con pandemia", "después"))
}) |> bind_rows()
falta_post <- previo |> select(carrera) |> crossing(edicion = VENT$edicion[!VENT$pandemia]) |> anti_join(despues, by = c("carrera", "edicion"))
cat("Carreras con punto previo sin dato en alguna edición posterior:", nrow(falta_post), "\n"); if (nrow(falta_post)) print(as.data.frame(falta_post))
stopifnot(nrow(falta_post) == 0)
obs <- bind_rows(previo, despues)

# ==============================================================================================================
# 2. El cambio (la medida de 1t) para un conjunto de carreras
# ==============================================================================================================
cambio_de <- function(unidades, estad = median, con_pandemia = FALSE) {
  post_mom <- if (con_pandemia) c("después", "después con pandemia") else "después"
  o <- obs |> filter(carrera %in% unidades, momento %in% c("antes", post_mom))
  ok <- o |> count(carrera) |> filter(n == n_distinct(o$edicion)) |> pull(carrera)
  o <- o |> filter(carrera %in% ok) |> group_by(edicion) |>
    mutate(r = sapply(seq_along(ing1), function(i) ing1[i] / estad(ing1[-i]))) |> ungroup()
  o |> mutate(b = ifelse(momento == "antes", "pre", "post")) |> group_by(carrera, b) |> summarise(m = mean(r), .groups = "drop") |>
    pivot_wider(names_from = b, values_from = m) |> mutate(cambio = log(post / pre)) |> arrange(desc(cambio))
}
lugar_en <- function(cb, cc) sum(cb$cambio >= cb$cambio[cb$carrera == cc])

# Guarda: con las 17 del pool se reproduce 1t.
g1t <- cambio_de(POOL17)
cat(sprintf("\nGuarda 1t: QF %+.3f, lugar %d de %d (razón %.3f antes y %.3f después)\n", g1t$cambio[g1t$carrera == qf_g], lugar_en(g1t, qf_g), nrow(g1t),
            g1t$pre[g1t$carrera == qf_g], g1t$post[g1t$carrera == qf_g]))
stopifnot(round(g1t$cambio[g1t$carrera == qf_g], 3) == 0.174, lugar_en(g1t, qf_g) == 1, nrow(g1t) == 17)

# ==============================================================================================================
# 3. Parte A: el eslabón del ingreso en el universo
# ==============================================================================================================
cbU <- cambio_de(UI); nU <- nrow(cbU); topU <- floor(0.10 * nU); lA <- lugar_en(cbU, qf_g)
cat(sprintf("\n=== PARTE A: ingreso al primer año en el universo, %d carreras ===\nQF %+.3f (razón %.3f antes, %.3f después), lugar %d de %d (regla: entre las %d primeras) -> %s\n",
            nU, cbU$cambio[cbU$carrera == qf_g], cbU$pre[cbU$carrera == qf_g], cbU$post[cbU$carrera == qf_g], lA, nU, topU,
            ifelse(lA <= topU, "SE CUMPLE", "NO SE CUMPLE")))
print(as.data.frame(head(cbU, 10) |> mutate(carrera = corto(carrera), across(c(pre, post, cambio), ~ round(.x, 3)))), row.names = FALSE)
cat("Últimas:\n"); print(as.data.frame(tail(cbU, 5) |> mutate(carrera = corto(carrera), across(c(pre, post, cambio), ~ round(.x, 3)))), row.names = FALSE)

# ==============================================================================================================
# 4. Parte B: la cadena del universo con cuatro eslabones
# ==============================================================================================================
s119 <- readRDS("data/processed/cadena_placebos_afinados.rds"); tu <- s119$tablas_universo
T_dem <- tu$demanda[["b"]]; T_pro <- tu$oferta[["programas 2018"]]; T_mat <- tu$matricula[["2018"]]
fila <- function(T) T[T$carrera == qf_g, ]
cat(sprintf("\nGuarda Cuadro 1 (universo): plan A %+.2f lugar %d ajuste %d | programas %+.3f lugar %d ajuste %d | matrícula %+.3f lugar %d ajuste %d\n",
            fila(T_dem)$ef, fila(T_dem)$r, fila(T_dem)$fit, fila(T_pro)$ef, fila(T_pro)$r, fila(T_pro)$fit, fila(T_mat)$ef, fila(T_mat)$r, fila(T_mat)$fit))
stopifnot(round(fila(T_dem)$ef, 2) == 5.52, fila(T_dem)$r == 2, fila(T_dem)$fit == 27, round(fila(T_pro)$ef, 3) == 0.274, fila(T_pro)$r == 2,
          fila(T_pro)$fit == 23, round(fila(T_mat)$ef, 3) == 0.296, fila(T_mat)$r == 2, fila(T_mat)$fit == 2)
F3 <- sapply(list(T_dem, T_pro, T_mat), function(T) T$z[T$carrera == qf_g]) |> sum()
cat(sprintf("Guarda fuerza de tres eslabones (VI): QF %.2f\n", F3)); stopifnot(round(F3, 2) == 7.63)

T_ing <- data.frame(carrera = cbU$carrera, ef = cbU$cambio, r = vapply(cbU$cambio, function(v) sum(cbU$cambio >= v), numeric(1)), fit = NA_real_, n = nU,
                    z = cbU$cambio / sd(cbU$cambio[cbU$carrera != qf_g]))
links <- list(ingreso = T_ing, demanda = T_dem, programas = T_pro, matricula = T_mat)
tope_fit <- function(n) floor(2 * n / 3)
cad <- bind_rows(lapply(names(links), function(k) links[[k]] |> mutate(eslabon = k))) |> filter(carrera %in% UI) |>
  group_by(carrera) |> filter(n() == 4) |>
  summarise(pasa = all(r <= floor(0.10 * n) & (is.na(fit) | fit <= tope_fit(n))), p = max(r / n), fuerza = sum(z),
            lugares = paste(paste0(r, "/", n), collapse = " | "), .groups = "drop")
q <- cad |> filter(carrera == qf_g)
cat(sprintf("\n=== PARTE B: la cadena del universo con cuatro eslabones (ingreso entre %d; plan A, programas y matrícula entre 50) ===\nQF: lugares %s; p de la cadena %.3f; %s\n",
            nU, q$lugares, q$p, ifelse(q$pasa, "SE CUMPLE", "NO SE CUMPLE")))
otras <- cad |> filter(carrera != qf_g, pasa)
cat("Otras carreras que completan la cadena:", ifelse(nrow(otras), paste(otras$carrera, collapse = "; "), "ninguna"), "\n")
fz <- cad |> arrange(desc(fuerza)) |> mutate(lugar = row_number())
cat(sprintf("Fuerza: QF %.2f, lugar %d de %d. Primeras: %s\n", q$fuerza, fz$lugar[fz$carrera == qf_g], nrow(fz),
            paste(sprintf("%s %.2f", corto(fz$carrera[1:4]), fz$fuerza[1:4]), collapse = "; ")))

# ==============================================================================================================
# 5. Parte C: búsqueda afinada del universo con las dos medidas del ingreso
# ==============================================================================================================
resumen_spec <- function(lg, top) {
  k <- n_distinct(lg$eslabon)
  lg |> group_by(carrera) |> filter(n() == k) |>
    summarise(ajuste_ok = all(is.na(fit) | fit <= floor(2 * n / 3)), q = if (ajuste_ok) max(r / n) else 1,
              cumple = ajuste_ok && all(r <= top), fuerza = sum(z), .groups = "drop")
}
afinar <- function(specs, tablas_de, top, foco, unidades) {
  etiq <- do.call(paste, c(specs, sep = " · "))
  R <- bind_rows(lapply(seq_len(nrow(specs)), function(i) {
    l <- tablas_de(specs[i, , drop = FALSE])
    resumen_spec(bind_rows(lapply(names(l), function(k) l[[k]] |> mutate(eslabon = k))), top) |> mutate(spec = i)
  })) |> mutate(etiqueta = etiq[spec])
  Q <- R |> arrange(q, desc(fuerza)) |> group_by(carrera) |>
    summarise(Q = first(q), mejor = first(etiqueta), n_cumple = sum(cumple), Fmax = max(fuerza), .groups = "drop")
  falta <- setdiff(unidades, Q$carrera)
  if (length(falta)) Q <- bind_rows(Q, data.frame(carrera = falta, Q = 1, mejor = NA_character_, n_cumple = 0L, Fmax = -Inf))
  Q <- Q |> filter(carrera %in% unidades) |> arrange(Q, desc(Fmax))
  qq <- Q$Q[Q$carrera == foco]; cuenta <- sum(Q$Q <= qq + 1e-12)
  list(R = R, Q = Q, N = length(unidades), Q_foco = qq, cuenta = cuenta, p = cuenta / length(unidades), resiste = cuenta <= top, top = top,
       cumplen = R |> filter(cumple, carrera != foco) |> select(carrera, etiqueta, q))
}
imprime <- function(A, titulo, foco) {
  cat(sprintf("\n=== %s ===\nQ de QF = %.3f (mejor: %s). Carreras con Q <= Q(QF): %d de %d -> p afinado = %.3f. %s (regla: a lo sumo %d)\n",
              titulo, A$Q_foco, A$Q$mejor[A$Q$carrera == foco], A$cuenta, A$N, A$p, ifelse(A$resiste, "RESISTE", "NO RESISTE"), A$top))
  print(as.data.frame(head(A$Q, 8) |> mutate(carrera = corto(carrera), Q = round(Q, 3), Fmax = round(Fmax, 2))), row.names = FALSE)
  cc <- A$Q |> filter(carrera != foco, n_cumple > 0)
  cat("Carreras de control que completan su cadena en alguna especificación:", ifelse(nrow(cc), paste(corto(cc$carrera), collapse = "; "), "ninguna"), "\n")
  if (nrow(A$cumplen)) print(as.data.frame(A$cumplen |> mutate(carrera = corto(carrera), q = round(q, 3))), row.names = FALSE)
}
s121 <- readRDS("data/processed/busqueda_afinada_estimador.rds"); specs <- s121$specs; stopifnot(nrow(specs) == 315)
T_demU <- s121$tablas_demanda_universo; T_ofeU <- s121$tablas_oferta_universo
tablas_univ3 <- function(s) list(demanda = T_demU[[paste(s$demanda, s$estimador)]], oferta = T_ofeU[[paste(s$oferta, s$fecha)]], matricula = tu$matricula[[as.character(s$fecha)]])
GU <- afinar(specs, tablas_univ3, 5, qf_g, U)
stopifnot(max(abs((GU$Q |> arrange(carrera))$Q - (s121$AU$Q |> arrange(carrera))$Q)) < 1e-12, GU$cuenta == s121$AU$cuenta)
cat("\nGuarda: el universo de tres eslabones reproduce 1cp (p afinado", round(GU$p, 3), ")\n")
s123 <- readRDS("data/processed/ingreso_4to_anio_ediciones_previas.rds"); T4U <- s123$A_univ$T
ING <- list(`1t` = T_ing, `4a` = T4U)
tablas_univ4 <- function(s) c(list(ingreso = ING[[s$ingreso]]), tablas_univ3(s))
G4 <- afinar(specs |> mutate(ingreso = "4a"), tablas_univ4, floor(0.10 * nrow(T4U)), qf_g, T4U$carrera)
stopifnot(G4$cuenta == s123$C_univ$cuenta, abs(G4$p - s123$C_univ$p) < 1e-12)
cat("Guarda: con el cuarto año solo se reproduce 1cr (p afinado", round(G4$p, 3), ")\n")
unid <- union(UI, T4U$carrera)
specs630 <- tidyr::crossing(specs, ingreso = c("1t", "4a")) |> as.data.frame(); stopifnot(nrow(specs630) == 630)
C_univ <- afinar(specs630, tablas_univ4, floor(0.10 * length(unid)), qf_g, unid)
imprime(C_univ, sprintf("PARTE C: universo, cuatro eslabones, dos medidas del ingreso, 630 especificaciones, %d carreras", length(unid)), qf_g)
C_1t <- afinar(specs |> mutate(ingreso = "1t"), tablas_univ4, floor(0.10 * nU), qf_g, UI)
imprime(C_1t, sprintf("Dato adicional: solo el primer año, 315 especificaciones, %d carreras", nU), qf_g)

# ==============================================================================================================
# 6. Sensibilidades, sin lectura
# ==============================================================================================================
sens <- bind_rows(lapply(list(list("promedio de las demás", mean, FALSE), list("después con pandemia", median, TRUE)), function(z) {
  cb <- cambio_de(UI, z[[2]], z[[3]]); data.frame(version = z[[1]], n = nrow(cb), cambio_QF = round(cb$cambio[cb$carrera == qf_g], 3), lugar = lugar_en(cb, qf_g))
}))
cat("\n=== SENSIBILIDADES (sin lectura) ===\n"); print(sens, row.names = FALSE)

saveRDS(list(previo = previo, despues = despues, cambio_universo = cbU, guarda_1t = g1t, tabla_ingreso = T_ing, cadena = cad,
             C_univ = C_univ[c("Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")], C_1t = C_1t[c("Q", "N", "Q_foco", "cuenta", "p", "resiste", "cumplen")],
             sensibilidades = sens), "data/processed/cadena_universo_ingreso_primer_anio.rds")
cat("\n[guardado] data/processed/cadena_universo_ingreso_primer_anio.rds\n")
