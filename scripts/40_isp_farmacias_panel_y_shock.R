# ==============================================================================
# 40_isp_farmacias_panel_y_shock.R
# Registro de establecimientos farmacéuticos del ISP (Ley de Transparencia,
# solicitado 2026-08-18, recibido 2026-09-10). Hace tres cosas:
#   (1) limpia el archivo y documenta sus vicios de medición;
#   (2) acota el STOCK de farmacias circa 2013/2014 con datos oficiales, en vez
#       de las 2.955 de prensa que usa hoy la Sección VI;
#   (3) arma la TABLA DE ESCENARIOS del shock de ~1.840 FTE que pide la
#       observación general #1 de la revisión externa 2026-09-09.
#
# LÍMITE DURO DEL ARCHIVO, declararlo siempre: el registro NO trae fecha de
# inhabilitación, ni horarios de funcionamiento, ni empleo. Entonces:
#   - el stock operativo en un año dado NO es identificable, solo ACOTABLE
#     (se sabe qué farmacias están cerradas hoy, no cuándo cerraron);
#   - la tabla de escenarios cuantifica HORAS LEGALMENTE EXIGIDAS, no EMPLEO
#     NETO. Esa brecha NO se cierra con estos datos y se deja explícita.
#
# El cálculo que usa hoy el paper es
#   FTE = N_farmacias x (horas_dia - cobertura_previa_dia) x dias_semana / 45
# con N=2.955 (prensa), horas 12, días 7, cobertura previa 8 h (D.S. 466/1984)
# y jornada legal de 45 h semanales -> 1.839 FTE. Este script lo reproduce como
# escenario central y lo abre en sus supuestos.
# ==============================================================================

suppressMessages({library(readxl); library(dplyr); library(tidyr); library(ggplot2)})

ARCHIVO <- "data/raw/ISP/farmacias_Chile_todas_09_2026.xlsx"
JORNADA <- 45   # horas semanales de jornada legal en Chile
DS466   <- 8    # horas/día del estándar previo (Decreto Supremo 466 de 1984)

# El archivo usa espacios no-separables (U+00A0) en encabezados y valores.
nb <- function(x) trimws(gsub(" ", " ", x))

d <- suppressMessages(read_excel(ARCHIVO, sheet = 1, col_types = "text"))
names(d) <- nb(names(d))
d <- d %>% mutate(across(everything(), nb))

# ------------------------------------------------------------------------------
# 1. Limpieza y diagnóstico de calidad
# ------------------------------------------------------------------------------
n0 <- nrow(d)
dups_exactos <- sum(duplicated(d))
d <- d %>% distinct()

d <- d %>%
  mutate(fecha = as.Date(`Fecha Res.`, format = "%d/%m/%Y"),
         anio  = as.integer(format(fecha, "%Y")),
         # fechas imposibles: "00/00/0000", años previos al registro moderno
         anio  = ifelse(!is.na(anio) & (anio < 1900 | anio > 2026), NA_integer_, anio),
         dir_key = paste(toupper(`Dirección`), toupper(Comuna)))

cat("=== Calidad del archivo ===\n")
cat(sprintf("  filas originales           : %d\n", n0))
cat(sprintf("  duplicados exactos quitados: %d\n", dups_exactos))
cat(sprintf("  sin fecha utilizable       : %d (%.1f%%)\n",
            sum(is.na(d$anio)), 100*mean(is.na(d$anio))))
rep_dir <- d %>% count(dir_key) %>% filter(n > 1)
cat(sprintf("  direcciones con >1 registro: %d (%d filas, %.1f%% del total)\n",
            nrow(rep_dir), sum(rep_dir$n), 100*sum(rep_dir$n)/nrow(d)))
cat("  -> el registro acumula resoluciones sin retirar la anterior (un mismo local\n")
cat("     puede aparecer varias veces HABILITADA con fechas distintas).\n")

cat("\n=== Composición por tipo y estado ===\n")
print(as.data.frame(d %>% count(Tipo, Estado) %>%
      pivot_wider(names_from = Estado, values_from = n, values_fill = 0)), row.names = FALSE)

# ------------------------------------------------------------------------------
# 2. Cotas del stock de farmacias circa 2013/2014
# ------------------------------------------------------------------------------
# El mandato del Art. 129 A recae sobre FARMACIAS. Los almacenes farmacéuticos son
# la categoría exenta (no requieren director técnico QF), así que quedan fuera del
# universo tratado y se usan más abajo como test de sustitución.
TIPOS_FARMACIA <- c("FARMACIA PRIVADA", "FARMACIA MUNICIPAL")

cotas <- function(dat, y, dedup) {
  s <- dat %>% filter(Tipo %in% TIPOS_FARMACIA, !is.na(anio), anio <= y)
  if (dedup) s <- s %>% group_by(dir_key) %>% slice_min(anio, n = 1, with_ties = FALSE) %>% ungroup()
  tibble(anio_corte = y, regla = ifelse(dedup, "una por dirección", "una por resolución"),
         cota_inf = sum(s$Estado == "HABILITADA"), cota_sup = nrow(s))
}
tab_cotas <- bind_rows(lapply(c(2013, 2014), function(y)
  bind_rows(cotas(d, y, FALSE), cotas(d, y, TRUE))))

cat("\n=== Stock de farmacias: cotas ===\n")
cat("  cota_inf = abiertas hasta ese año y AÚN habilitadas hoy (subestima: ignora\n")
cat("             las que operaban entonces y cerraron después)\n")
cat("  cota_sup = todas las resoluciones hasta ese año (sobreestima: incluye las\n")
cat("             que ya habían cerrado antes de esa fecha)\n\n")
print(as.data.frame(tab_cotas), row.names = FALSE)
cat("\n  Referencia: el paper usa hoy 2.955 farmacias (fuente de prensa).\n")

N_INF <- tab_cotas$cota_inf[tab_cotas$anio_corte == 2014 & tab_cotas$regla == "una por resolución"]
N_SUP <- tab_cotas$cota_sup[tab_cotas$anio_corte == 2014 & tab_cotas$regla == "una por resolución"]

# ------------------------------------------------------------------------------
# 3. Flujo de aperturas: ¿el mandato contrajo el parque de farmacias?
# ------------------------------------------------------------------------------
# Objeción viva contra el mecanismo: si obligar a un QF durante todo el horario
# encareció operar una farmacia, el mandato pudo autoanularse cerrando locales, y
# entonces el piso de demanda de QF no habría crecido. Test directo.
# Las farmacias MUNICIPALES van aparte: son el fenómeno de las farmacias populares,
# que arranca en 2015 y es otra política. Mezclarlas con las privadas infla el post.
flujo <- d %>% filter(!is.na(anio), anio >= 2000, anio <= 2019) %>%
  mutate(grupo = case_when(Tipo == "FARMACIA PRIVADA"     ~ "Farmacias privadas",
                           Tipo == "FARMACIA MUNICIPAL"   ~ "Farmacias municipales",
                           Tipo == "ALMACEN FARMACEUTICO" ~ "Almacenes farmacéuticos",
                           TRUE ~ "Otros")) %>%
  count(grupo, anio) %>%
  # sin completar, una categoría inexistente en un año simplemente no tiene fila y
  # los promedios pre/post se calculan sobre grillas distintas
  complete(grupo, anio = 2000:2019, fill = list(n = 0)) %>%
  arrange(grupo, anio)

cat("\n=== Aperturas por año y categoría (resoluciones) ===\n")
print(as.data.frame(flujo %>% filter(grupo != "Otros", anio >= 2007) %>%
      pivot_wider(names_from = grupo, values_from = n, values_fill = 0) %>%
      arrange(anio)), row.names = FALSE)

medias <- flujo %>% filter(grupo != "Otros") %>% group_by(grupo) %>%
  summarise(pre = mean(n[anio <= 2013]), post = mean(n[anio >= 2014]),
            razon = ifelse(pre > 0, post/pre, NA_real_), .groups = "drop")
cat("\n  Media anual pre-2014 vs 2014-2019:\n")
print(as.data.frame(medias %>% mutate(across(c(pre, post), ~round(.x, 1)),
                                      razon = round(razon, 2))), row.names = FALSE)
cat("\n  Lectura: el parque de farmacias privadas NO se contrae tras el mandato, lo que\n")
cat("  descarta la versión fuerte de 'obligar un QF todo el horario mató farmacias'.\n")
cat("  DOS CAVEATS que impiden leerlo como evidencia limpia:\n")
cat("   (a) el archivo es un snapshot y la cobertura de cohortes viejas es incompleta\n")
cat("       (8.551 filas para un registro que arranca formalmente en el siglo XIX), lo\n")
cat("       que infla mecánicamente el post respecto del pre;\n")
cat("   (b) los ALMACENES farmacéuticos, que son la categoría EXENTA de QF, crecen\n")
cat("       proporcionalmente MÁS que las farmacias privadas: es la firma que uno\n")
cat("       esperaría de sustitución hacia la figura exenta. Con N tan chicos (decenas\n")
cat("       de casos) no concluye nada, pero corta en contra y hay que declararlo.\n")

p <- ggplot(flujo %>% filter(grupo != "Otros"), aes(anio, n, colour = grupo)) +
  geom_vline(xintercept = 2014, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
  geom_line(linewidth = 0.7) + geom_point(size = 1.4) +
  scale_colour_manual(values = c("Farmacias privadas"      = "#B22222",
                                 "Farmacias municipales"   = "grey55",
                                 "Almacenes farmacéuticos" = "#2166AC"), name = NULL) +
  scale_y_log10() +
  labs(x = NULL, y = "Aperturas por año (resoluciones, escala log)") +
  theme_minimal(base_size = 10) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")
ggsave("output/figuras/isp_aperturas_farmacias.png", p, width = 6.5, height = 3.8, dpi = 300)

# ------------------------------------------------------------------------------
# 4. Tabla de escenarios del shock (observación general #1)
# ------------------------------------------------------------------------------
# PANEL A: HORAS LEGALMENTE EXIGIDAS. No es empleo. Ver PANEL B.
titulados <- readRDS("data/processed/panel_titulados_2007_2024.rds")
coh <- titulados %>% filter(nomb_carrera == "QUIMICA Y FARMACIA", anio %in% 2013:2015) %>%
  summarise(m = mean(n_titulados)) %>% pull(m)

esc <- expand_grid(
  N          = c(`cota inferior` = N_INF, `cota superior` = N_SUP),
  horas_dia  = c(10, 12, 14),
  dias_sem   = c(6, 7),
  cobertura  = c(DS466, 10, 12)   # horas/día ya cubiertas antes de la reforma
) %>%
  mutate(N_lab = names(N),
         horas_extra_sem = pmax(0, horas_dia - cobertura) * dias_sem,
         fte = N * horas_extra_sem / JORNADA,
         cohortes = fte / coh)

cat(sprintf("\n=== Tabla de escenarios del shock (cohorte de titulados QF 2013-15 = %.0f/año) ===\n", coh))
cat("  FTE = N x (horas_dia - cobertura_previa) x dias_semana / 45\n\n")
print(as.data.frame(esc %>% filter(cobertura == DS466) %>%
  select(N_lab, horas_dia, dias_sem, fte, cohortes) %>%
  mutate(fte = round(fte), cohortes = round(cohortes, 1))), row.names = FALSE)

cat("\n  Sensibilidad a la COBERTURA PREVIA (horas/día ya cubiertas antes de 2014),\n")
cat("  con 12 h/día y 7 días, que es el escenario central del paper:\n")
print(as.data.frame(esc %>% filter(horas_dia == 12, dias_sem == 7) %>%
  select(N_lab, cobertura, fte, cohortes) %>%
  mutate(fte = round(fte), cohortes = round(cohortes, 1))), row.names = FALSE)

central <- esc %>% filter(N_lab == "cota superior", horas_dia == 12, dias_sem == 7, cobertura == DS466)
cat(sprintf("\n  Escenario central replicando el del paper: %.0f FTE (%.1f cohortes).\n",
            central$fte, central$cohortes))
cat(sprintf("  El paper reporta 1.840 FTE con N=2.955 de prensa; con el registro oficial\n"))
cat(sprintf("  la MISMA fórmula da %.0f, y el rango defendible por sola incertidumbre de\n", central$fte))
cat(sprintf("  stock (manteniendo 12h x 7d x 8h de cobertura previa) es %.0f a %.0f FTE.\n",
            min(esc$fte[esc$horas_dia==12 & esc$dias_sem==7 & esc$cobertura==DS466]),
            max(esc$fte[esc$horas_dia==12 & esc$dias_sem==7 & esc$cobertura==DS466])))

cat("\n=== PANEL B: de horas exigidas a EMPLEO NETO (lo que estos datos NO cierran) ===\n")
cat("  El registro del ISP no trae horarios de funcionamiento ni empleo, así que el\n")
cat("  Panel A mide un REQUERIMIENTO REGULATORIO, no un shock laboral realizado.\n")
cat("  Cuñas que quedan sin medir, todas en dirección de reducir el número:\n")
cat("   (i)   cumplimiento efectivo del Art. 129 A (fiscalización, multas);\n")
cat("   (ii)  cobertura previa real, si ya superaba el mínimo de 8 h del D.S. 466;\n")
cat("   (iii) horarios reales por local (el supuesto de 12 h x 7 d es uniforme y grueso);\n")
cat("   (iv)  ajuste por jornadas parciales y turnos en vez de contrataciones completas;\n")
cat("   (v)   sustitución hacia la figura exenta de almacén farmacéutico.\n")
cat("  Solo (v) es contrastable con estos datos, y se testea arriba.\n")

# ------------------------------------------------------------------------------
# 5. Guardar
# ------------------------------------------------------------------------------
saveRDS(list(registro = d, cotas = tab_cotas, flujo = flujo,
             escenarios = esc, cohorte_titulados = coh),
        "data/processed/isp_farmacias_shock.rds")
cat("\n[guardado] data/processed/isp_farmacias_shock.rds\n")
cat("[guardado] output/figuras/isp_aperturas_farmacias.png\n")
