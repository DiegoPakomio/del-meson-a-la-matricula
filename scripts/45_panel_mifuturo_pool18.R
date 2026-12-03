# ==============================================================================
# 45_panel_mifuturo_pool18.R
# Panel de empleabilidad e ingresos de las 18 carreras del pool, a partir de las
# 9 ediciones oficiales del Buscador de Empleabilidad e Ingresos de mifuturo/SIES
# (data/raw/mifuturo/, descargadas 2026-09-11).
#
# PARA QUÉ SIRVE Y PARA QUÉ NO: todas las ediciones miden ingresos desde 2014, el
# año de la reforma, así que NO hay pre-período y esto NO identifica el eslabón de
# precio. Es DESCRIPTIVO: dónde estaba QF frente a las otras 17 en empleabilidad e
# ingresos, que es la señal que tenían a la vista los postulantes durante el alza
# de matrícula, y cómo evolucionó esa posición.
#
# DECISIONES DE MEDICIÓN:
#  - Carreras: por "Nombre carrera genérica", con los 18 nombres exactos del pool.
#    Se excluyen "Construcción Civil" y las carreras técnicas, que son otras. Se
#    incluyen todos los tipos de institución, igual que el panel de matrícula (que
#    filtra por nivel profesional, no por tipo de institución).
#  - Ingreso: se publica en TRAMOS. Se usa el punto medio del tramo; los tramos
#    abiertos ("Sobre $X") se fijan en su piso y se marcan como censurados.
#  - Agregación a carrera: MEDIANA entre programas, sin ponderar (el archivo no
#    trae el número de titulados por programa).
#  - Comparación: SOLO dentro de cada edición (ranking entre las 18 y razón contra
#    la mediana del pool). Cada edición tiene su propio deflactor y sus propias
#    cohortes, así que los niveles no se comparan entre ediciones.
#  - Años de ingreso de cada edición: leídos del PDF de metodología, no supuestos.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(stringr); library(ggplot2)})

POOL <- c("Química y Farmacia", "Medicina", "Odontología", "Enfermería", "Kinesiología",
          "Fonoaudiología", "Terapia Ocupacional", "Nutrición y Dietética", "Tecnología Médica",
          "Obstetricia y Puericultura", "Derecho", "Ingeniería Comercial",
          "Ingeniería Civil Industrial", "Ingeniería en Construcción", "Contador Auditor",
          "Arquitectura", "Psicología", "Medicina Veterinaria")
QF <- "Química y Farmacia"
DIR <- "data/raw/mifuturo"

ediciones <- tribble(
  ~edicion,    ~xlsx,                                                      ~pdf,
  "2018",      "buscador-empleabilidad-e-ingresos_2018.xlsx",              "metodologia-buscador-de-empleabilidad-e-ingresos_2018.pdf",
  "2018-2019", "2-buscador-empleabilidad-e-ingresos_2018-2019.xlsx",       "Metodologia-Buscador-Empleabilidad-e-Ingresos_2018-2019.pdf",
  "2019-2020", "Buscador-empleabilidad-e-ingresos_mifuturo_2020.xlsx",     "Metodologia-Buscador-Empleabilidad-e-Ingresos_2019-2020.pdf",
  "2020-2021", "Buscador-de-empleabilidad-e-ingresos_mifuturo_2021.xlsx",  "Metodologia-Buscador-Empleabilidad-e-Ingresos_2020_2021_SIES.pdf",
  "2021-2022", "Buscador_Empleabilidad_e_Ingresos_2022.xlsx",              "Metodologia_Buscador_Empleabilidad_Ingresos_2021-2022.pdf",
  "2022-2023", "Buscador_Empleabilidad_Ingresos_2022_2023_SIES.xlsx",      "Metodologia_Buscador_Empleabilidad_Ingresos_2022_2023_SIES.pdf",
  "2023-2024", "Buscador_Empleabilidad_e_Ingresos_2023_2024_SIES-1.xlsx",  "Metodologia_Buscador_Empleabilidad_e_Ingresos_2023_2024_SIES.pdf",
  "2024-2025", "Buscador_Empleabilidad_e_Ingresos_2024_2025_SIES.xlsx",    "Metodologia_Buscador_Empleabilidad_e_Ingresos_2024_2025.pdf",
  "2025-2026", "Buscador_Empleabilidad_ingresos_2025_2026_SIES.xlsx",      "Metodologia-Buscador-Empleabilidad-e-Ingresos_2025-2026.pdf"
)

# ---- Años de ingreso de cada edición, leídos de su metodología ---------------
anios_ingreso <- function(pdf) {
  t <- str_squish(paste(pdftools::pdf_text(file.path(DIR, pdf)), collapse = " "))
  m <- str_match(t, "(?i)ingreso[^.]{0,40}4[°º] a[nñ]o[^.]{0,400}?(?:correspondientes? a )?los a[nñ]os (20[0-9]{2}),? (20[0-9]{2}) y (20[0-9]{2})")
  if (is.na(m[1])) return(NA_character_)
  paste0(m[2], "-", m[4])
}
ediciones$ventana_ingresos <- vapply(ediciones$pdf, anios_ingreso, character(1))

# ---- Lectura y armonización de columnas --------------------------------------
leer <- function(f) {
  sh <- excel_sheets(file.path(DIR, f)); sh <- sh[sh != "Hoja1"][1]
  raw <- suppressMessages(read_excel(file.path(DIR, f), sheet = sh, col_names = FALSE, n_max = 6))
  hdr <- which(rowSums(!is.na(raw)) >= 5)[1]
  d <- suppressMessages(read_excel(file.path(DIR, f), sheet = sh, skip = hdr - 1, col_types = "text"))
  col <- function(p) { x <- grep(p, names(d), value = TRUE, ignore.case = TRUE); if (length(x)) d[[x[1]]] else NA_character_ }
  tibble(tipo_inst   = col("^Tipo de instituci"),
         institucion = col("^Nombre de instituci"),
         generica    = str_squish(str_remove_all(col("gen.rica"), "\\*")),
         carrera     = col("^Nombre carrera( \\(del t.tulo\\))?$"),
         empl_1      = col("Empleabilidad (al )?1"),
         empl_2      = col("Empleabilidad 2"),
         ingreso_txt = col("Ingreso|Tramos"),
         retencion   = col("Retenci"),
         duracion    = col("Duraci.n Real"))
}

# "De $1 millón 200 mil a $1 millón 300 mil" -> 1.250.000; "Sobre $3 millones" -> 3.000.000 (censurado)
monto <- function(s) {
  mill <- as.numeric(str_match(s, "([0-9]+) mill")[, 2]); mill[is.na(mill)] <- 0
  mil  <- as.numeric(str_match(s, "([0-9]+) mil(?!l)")[, 2]); mil[is.na(mil)] <- 0
  mill * 1e6 + mil * 1e3
}
parse_ingreso <- function(x) {
  x <- str_squish(x)
  partes <- str_split_fixed(str_remove(x, "^(De|Desde|Sobre) "), " a ", 2)
  lo <- monto(partes[, 1]); hi <- ifelse(partes[, 2] == "", NA, monto(partes[, 2]))
  out <- ifelse(is.na(hi), lo, (lo + hi) / 2)
  out[is.na(x) | x == "s/i" | lo == 0] <- NA
  out
}
pct <- function(x) {
  v <- suppressWarnings(as.numeric(str_replace(str_remove(x, "%"), ",", ".")))
  ifelse(!is.na(v) & v > 1, v / 100, v)
}

prog <- bind_rows(lapply(seq_len(nrow(ediciones)), function(i)
  leer(ediciones$xlsx[i]) %>% mutate(edicion = ediciones$edicion[i]))) %>%
  filter(!is.na(generica), generica %in% POOL) %>%
  mutate(ingreso = parse_ingreso(ingreso_txt),
         ingreso_censurado = str_detect(coalesce(ingreso_txt, ""), "^Sobre"),
         empl_1 = pct(empl_1), empl_2 = pct(empl_2), retencion = pct(retencion),
         duracion = suppressWarnings(as.numeric(str_replace(duracion, ",", "."))))

# ---- Chequeos ----------------------------------------------------------------
cat("=== Años de ingreso por edición (leídos de la metodología) ===\n")
print(as.data.frame(ediciones %>% select(edicion, ventana_ingresos)), row.names = FALSE)
cob <- prog %>% count(edicion, generica) %>% complete(edicion, generica = POOL, fill = list(n = 0))
faltan <- cob %>% filter(n == 0)
cat("\n=== Carrera-edición sin programas:", nrow(faltan), "===\n")
if (nrow(faltan)) print(as.data.frame(faltan), row.names = FALSE)
chk <- prog %>% filter(!is.na(ingreso_txt), ingreso_txt != "s/i", is.na(ingreso))
cat("\n=== Tramos de ingreso que no se pudieron leer:", nrow(chk), "===\n")
if (nrow(chk)) print(unique(chk$ingreso_txt))
cat(sprintf("\n  programas con ingreso censurado arriba: %d (de %d con dato)\n",
            sum(prog$ingreso_censurado), sum(!is.na(prog$ingreso))))
cat(sprintf("  rango de empleabilidad al 1er año: %.3f a %.3f\n",
            min(prog$empl_1, na.rm = TRUE), max(prog$empl_1, na.rm = TRUE)))

# ---- Agregación a carrera x edición ------------------------------------------
panel <- prog %>% group_by(edicion, generica) %>%
  summarise(n_prog = n(), n_prog_ingreso = sum(!is.na(ingreso)),
            ingreso_med = median(ingreso, na.rm = TRUE),
            share_censurado = mean(ingreso_censurado[!is.na(ingreso)]),
            empl_1_med = median(empl_1, na.rm = TRUE),
            empl_2_med = median(empl_2, na.rm = TRUE),
            retencion_med = median(retencion, na.rm = TRUE),
            duracion_med = median(duracion, na.rm = TRUE), .groups = "drop") %>%
  group_by(edicion) %>%
  mutate(rank_ingreso = rank(-ingreso_med, ties.method = "min"),
         rank_empl_1  = rank(-empl_1_med,  ties.method = "min"),
         razon_ingreso_vs_pool = ingreso_med / median(ingreso_med, na.rm = TRUE)) %>%
  ungroup() %>%
  left_join(ediciones %>% select(edicion, ventana_ingresos), by = "edicion")

cat("\n=== QF en cada edición (rank 1 = el más alto de 18) ===\n")
print(as.data.frame(panel %>% filter(generica == QF) %>%
  transmute(edicion, ventana_ingresos, n_prog, ingreso_med, rank_ingreso,
            razon_vs_pool = round(razon_ingreso_vs_pool, 2),
            empl_1 = round(empl_1_med, 3), rank_empl_1)), row.names = FALSE)

cat("\n=== Ranking de ingreso por edición (18 carreras) ===\n")
print(as.data.frame(panel %>% select(generica, edicion, rank_ingreso) %>%
  pivot_wider(names_from = edicion, values_from = rank_ingreso) %>%
  arrange(`2018`)), row.names = FALSE)

cat("\n=== Ranking de empleabilidad al 1er año por edición ===\n")
print(as.data.frame(panel %>% select(generica, edicion, rank_empl_1) %>%
  pivot_wider(names_from = edicion, values_from = rank_empl_1) %>%
  arrange(`2018`)), row.names = FALSE)

saveRDS(list(programas = prog, panel = panel, ediciones = ediciones),
        "data/processed/mifuturo_panel_pool18.rds")

# ---- Figura: razón de ingreso contra la mediana del pool, por ventana --------
fig <- panel %>% mutate(ventana = factor(ventana_ingresos, levels = ediciones$ventana_ingresos),
                        es_qf = generica == QF)
p <- ggplot(fig, aes(ventana, razon_ingreso_vs_pool, group = generica)) +
  geom_hline(yintercept = 1, colour = "grey40", linewidth = 0.3) +
  geom_line(data = ~ filter(.x, !es_qf), colour = "grey70", linewidth = 0.4) +
  geom_line(data = ~ filter(.x, es_qf), colour = "#B22222", linewidth = 0.9) +
  geom_point(data = ~ filter(.x, es_qf), colour = "#B22222", size = 1.6) +
  labs(x = "Años de ingreso que mide cada edición", y = "Ingreso al 4° año / mediana del pool") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 30, hjust = 1))
ggsave("output/figuras/mifuturo_ingreso_relativo_pool18.png", p, width = 7, height = 4, dpi = 300)

cat("\n[guardado] data/processed/mifuturo_panel_pool18.rds\n")
cat("[guardado] output/figuras/mifuturo_ingreso_relativo_pool18.png\n")
