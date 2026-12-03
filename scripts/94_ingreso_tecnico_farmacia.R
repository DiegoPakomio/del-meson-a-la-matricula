# ==============================================================================
# 94_ingreso_tecnico_farmacia.R
# El ingreso del técnico en farmacia como termómetro del sector (mapa de rivales,
# fila "Auge del sector farmacia"). El técnico trabaja en las mismas farmacias bajo la
# supervisión del químico farmacéutico y el Art. 129 A no cambia su demanda: un auge
# del sector le sube el ingreso a los dos; el mandato, solo al químico farmacéutico.
#
# Criterio fijado y subido antes de correr:
# docs/criterio_ingreso_tecnico_farmacia.md (commit 756df48).
#
# Ediciones sin pandemia de 1t: 2017-2018 (ingresos 2014-2016), 2019-2020 (2016-2018)
# y 2020-2021 (2017-2019). Ingreso promedio bruto al 1er año de titulación.
# QF: razón contra la mediana de las otras 16 del pool (universidades), como 1t.
# Técnico en Farmacia: razón contra la mediana de las demás carreras de centros de
# formación técnica con dato en las tres ediciones.
# Δ = log(razón 2020-2021) - log(razón 2017-2018); θ = Δ técnico / Δ QF.
# Lectura: θ >= 0,5 apoya al rival; 0 < θ < 0,5 intermedio; θ <= 0 apoya al mandato.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

QF <- "Química y Farmacia"; TF <- "Técnico en Farmacia"
POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Ingeniería Comercial", "Ingeniería Civil Industrial",
          "Ingeniería en Construcción", "Contador Auditor", "Arquitectura", "Psicología",
          "Medicina Veterinaria")

# Lector de las ediciones oficiales (el mismo del script 48, más la columna de área)
leer_xlsx <- function(archivo) {
  x <- suppressMessages(read_excel(file.path("data/raw/mifuturo_estadisticas_carrera", archivo),
                                   sheet = 1, col_names = FALSE, col_types = "text"))
  nn <- apply(x, 1, function(r) sum(!is.na(r) & r != ""))
  h  <- which(nn >= 5)[1]
  g  <- as.character(unlist(x[h, ]))
  for (j in 2:length(g)) if (is.na(g[j])) g[j] <- g[j - 1]
  s  <- str_squish(str_replace_na(as.character(unlist(x[h + 1, ])), ""))
  list(d = x[(h + 2):nrow(x), ], g = str_replace_na(g, ""), s = s,
       cg = which(str_detect(s, "Carrera gen"))[1], ti = which(str_detect(s, "Tipo de institu"))[1],
       ar = which(s == "Área")[1])
}
VENT <- tribble(~archivo, ~edicion, ~mid, ~pandemia,
  "estadisticas_carrera_2017_2018.xlsx", "2017-2018", 2015, FALSE,
  "estadisticas_carrera_2019_2020.xlsx", "2019-2020", 2017, FALSE,
  "estadisticas_carrera_2020_2021.xlsx", "2020-2021", 2018, FALSE,
  "estadisticas_carrera_2021_2022.xlsx", "2021-2022", 2019, TRUE,
  "estadisticas_carrera_2022_2023.xlsx", "2022-2023", 2020, TRUE,
  "estadisticas_carrera_2023_2024.xlsx", "2023-2024", 2021, TRUE,
  "estadisticas_carrera_2025_2026.xlsx", "2025-2026", 2023, TRUE)
ed <- lapply(seq_len(nrow(VENT)), function(k) {
  z  <- leer_xlsx(VENT$archivo[k])
  ig <- str_detect(z$g, "Ingreso promedio bruto mensual")
  c1 <- which(ig & str_detect(z$s, "^1er"))[1]
  stopifnot(!is.na(c1), !is.na(z$ar))
  tipo <- as.character(z$d[[z$ti]])
  tibble(edicion = VENT$edicion[k], mid = VENT$mid[k], pandemia = VENT$pandemia[k],
         area = as.character(z$d[[z$ar]]),
         carrera = str_squish(str_remove_all(as.character(z$d[[z$cg]]), "[*]")),
         tipo = case_when(str_detect(str_replace_na(tipo, ""), "Universidad") ~ "U",
                          str_detect(str_replace_na(tipo, ""), "Formaci.n T.cnica") ~ "CFT",
                          str_detect(str_replace_na(tipo, ""), "Instituto") ~ "IP", TRUE ~ NA_character_),
         ing1 = suppressWarnings(as.numeric(z$d[[c1]])))
}) |> bind_rows() |> filter(!is.na(ing1), ing1 > 0)

razon <- function(x) sapply(seq_along(x), function(i) x[i] / median(x[-i]))
PRINC <- VENT$edicion[!VENT$pandemia]

# --- QF: como 1t ----------------------------------------------------------------------
qf <- ed |> filter(tipo == "U", carrera %in% POOL) |> group_by(edicion) |>
  filter(n() == length(POOL)) |> mutate(r = razon(ing1)) |> ungroup() |> filter(carrera == QF)
stopifnot(all(PRINC %in% qf$edicion))
r1t <- c("2017-2018" = 1.42, "2019-2020" = 1.54, "2020-2021" = 1.61)   # 1t, a dos decimales
g_qf <- max(abs(qf$r[match(names(r1t), qf$edicion)] - r1t))
cat(sprintf("Guarda: razones de QF %s | diferencia máxima con 1t: %.4f\n",
            paste(sprintf("%.3f", qf$r[match(names(r1t), qf$edicion)]), collapse = ", "), g_qf))
stopifnot(g_qf < 0.005)

# --- Técnico en Farmacia: frente a las carreras de CFT con dato en las tres ediciones -----
cft <- ed |> filter(tipo == "CFT", edicion %in% PRINC)
stopifnot(!anyDuplicated(cft[c("edicion", "carrera")]))
bal <- cft |> count(carrera) |> filter(n == length(PRINC)) |> pull(carrera)
stopifnot(TF %in% bal)
cft_r <- cft |> filter(carrera %in% bal) |> group_by(edicion) |> mutate(r = razon(ing1)) |> ungroup()
tf <- cft_r |> filter(carrera == TF)
cat(sprintf("Carreras de CFT con dato en las tres ediciones: %d\n", length(bal)))

delta <- function(d) log(d$r[d$edicion == "2020-2021"]) - log(d$r[d$edicion == "2017-2018"])
d_qf <- delta(qf); d_tf <- delta(tf); theta <- d_tf / d_qf
lectura <- if (theta >= 0.5) "APOYA AL RIVAL (auge del sector)" else if (theta > 0) "INTERMEDIO" else "APOYA AL MANDATO"

cat("\n=== Primario ===\n")
print(as.data.frame(bind_rows(qf |> mutate(quien = "QF (frente al pool)"), tf |> mutate(quien = "Técnico en Farmacia (frente a CFT)")) |>
  filter(edicion %in% PRINC) |> transmute(quien, edicion, ingreso = round(ing1), razon = round(r, 3))), row.names = FALSE)
cat(sprintf("\nΔ QF = %+.3f | Δ técnico = %+.3f | θ = %.2f | LECTURA: %s\n", d_qf, d_tf, theta, lectura))

# --- Secundario 1: técnicos de salud de CFT ------------------------------------------------
sal <- cft |> filter(carrera %in% bal, area == "Salud")
sal_bal <- sal |> count(carrera) |> filter(n == length(PRINC)) |> pull(carrera)
sal_r <- sal |> filter(carrera %in% sal_bal) |> group_by(edicion) |> mutate(r = razon(ing1)) |> ungroup()
d_tf_s <- delta(sal_r |> filter(carrera == TF))
cat(sprintf("\n=== Secundario 1: frente a %d técnicos de salud de CFT (%s) ===\nΔ técnico = %+.3f | θ = %.2f\n",
            length(sal_bal) - 1, paste(setdiff(sal_bal, TF), collapse = ", "), d_tf_s, d_tf_s / d_qf))

# --- Secundario 2: el Δ del técnico frente al de todas las carreras de CFT ---------------
dist <- cft_r |> group_by(carrera) |> summarise(d = log(r[edicion == "2020-2021"]) - log(r[edicion == "2017-2018"]), .groups = "drop") |>
  arrange(desc(d)) |> mutate(rango = row_number())
rk <- dist$rango[dist$carrera == TF]
cat(sprintf("\n=== Secundario 2: Δ del técnico entre las %d carreras de CFT ===\nrango %d de %d (percentil %.0f) | mediana de |Δ| de las carreras: %.3f | rango intercuartil de Δ: %+.3f a %+.3f\n",
            nrow(dist), rk, nrow(dist), 100 * (1 - (rk - 1) / (nrow(dist) - 1)), median(abs(dist$d)),
            quantile(dist$d, 0.25), quantile(dist$d, 0.75)))

# --- Secundario 3: ediciones con pandemia ----------------------------------------------
qf_all <- ed |> filter(tipo == "U", carrera %in% POOL) |> group_by(edicion) |> filter(n() == length(POOL)) |>
  mutate(r = razon(ing1)) |> ungroup() |> filter(carrera == QF) |> select(edicion, mid, r_qf = r)
tf_all <- ed |> filter(tipo == "CFT", carrera %in% bal) |> group_by(edicion) |> filter(TF %in% carrera) |>
  mutate(r = razon(ing1), n_cft = n()) |> ungroup() |> filter(carrera == TF) |> select(edicion, r_tf = r, n_cft)
serie <- qf_all |> left_join(tf_all, by = "edicion") |> arrange(mid)
cat("\n=== Secundario 3: todas las ediciones (razones) ===\n")
print(as.data.frame(serie |> mutate(across(c(r_qf, r_tf), ~ round(.x, 3)))), row.names = FALSE)

# --- Secundario 4: Futuro Laboral, cohortes 2005-2006 (8 titulados en 2007) ---------------
fl <- read_excel("data/raw/futurolaboral_wayback/edicion_dic2010/documentos_2010/futurolaboral_2010.xls",
                 sheet = "bases FL", col_names = FALSE, .name_repair = "minimal")
stopifnot(str_detect(as.character(fl[[17]][2]), "1er a.o de titulaci.n"))
fl <- tibble(carrera = as.character(fl[[1]]), tipo = as.character(fl[[2]]), area = as.character(fl[[3]]),
             tit2007 = suppressWarnings(as.numeric(fl[[10]])), ing1 = suppressWarnings(as.numeric(fl[[17]]))) |>
  filter(tipo == "Técnica", !is.na(ing1), ing1 > 0) |> mutate(r = razon(ing1))
f_tf <- fl |> filter(carrera == TF)
cat(sprintf("\n=== Secundario 4: Futuro Laboral (cohortes 2005-2006) ===\nTécnico en Farmacia: ingreso %.0f, razón %.3f frente a %d carreras técnicas (titulados 2007: %.0f). Descriptivo.\n",
            f_tf$ing1, f_tf$r, nrow(fl) - 1, f_tf$tit2007))

# --- Figura ---------------------------------------------------------------------------------
fig <- serie |> filter(!is.na(r_tf)) |>
  transmute(mid, pandemia = edicion %in% VENT$edicion[VENT$pandemia],
            `Química y Farmacia (frente al pool)` = r_qf / r_qf[edicion == "2017-2018"],
            `Técnico en Farmacia (frente a carreras de CFT)` = r_tf / r_tf[edicion == "2017-2018"]) |>
  pivot_longer(-c(mid, pandemia), names_to = "quien", values_to = "indice")
g <- ggplot(fig, aes(mid, indice, color = quien)) +
  annotate("rect", xmin = 2018.5, xmax = Inf, ymin = -Inf, ymax = Inf, fill = "grey94") +
  annotate("text", x = 2018.7, y = Inf, label = "ventanas con pandemia", hjust = 0, vjust = 1.5, size = 3.2, color = "grey45") +
  geom_hline(yintercept = 1, color = "grey60") + geom_line(linewidth = 0.9) + geom_point(size = 2.4) +
  scale_color_manual(values = c("Química y Farmacia (frente al pool)" = "#B22222",
                                "Técnico en Farmacia (frente a carreras de CFT)" = "grey25"), name = NULL) +
  scale_x_continuous(breaks = sort(unique(fig$mid))) +
  labs(x = "Año central de la ventana de ingresos", y = "Razón de ingreso, ventana 2014-2016 = 1",
       title = "Ingreso al primer año: QF frente al técnico en farmacia",
       subtitle = "Cada uno relativo a la mediana de su propio mercado (mifuturo, Estadísticas por Carrera)") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), legend.position = "top",
                                        legend.justification = "left", panel.grid.minor = element_blank(),
                                        plot.title.position = "plot")
ggsave("output/figuras/ingreso_tecnico_farmacia.png", g, width = 8.5, height = 4.8, dpi = 150)
cat("\n[figura] output/figuras/ingreso_tecnico_farmacia.png\n")

saveRDS(list(qf = qf, tf = tf, d_qf = d_qf, d_tf = d_tf, theta = theta, lectura = lectura, salud = sal_r,
             dist = dist, serie = serie, fl = fl), "data/processed/ingreso_tecnico_farmacia.rds")
cat("[guardado] data/processed/ingreso_tecnico_farmacia.rds\n")
