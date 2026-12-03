# ==============================================================================
# 36_duracion_efectiva_titulacion.R
# Duración EFECTIVA de la carrera de Química y Farmacia (ingreso -> título).
#
# MOTIVO: la revisión externa 2026-09-09 (comentario #3) observó, con razón, que
# el rezago de ~10 semestres que declaraba el manuscrito NO justifica la ventana
# de predicción de titulados: diez semestres situarían a las cohortes de 2018-19
# egresando en 2023-24, DENTRO de la ventana observada. El revisor apuntó que
# "una duración efectiva mayor o retrasos de progresión podrían reconciliar las
# fechas, pero no se documentan". Este script los documenta con los microdatos.
#
# MEDIDA: anio (de titulación) - anio_ing_carr_ori (ingreso a la carrera original).
# Es tiempo hasta el título ENTRE QUIENES SE TITULAN; no incorpora deserción, que
# es lo correcto para fechar cuándo aparece una ola de titulación.
#
# CAVEAT de censura: las cohortes de ingreso recientes solo se observan hasta 2024,
# de modo que sus shares acumulados están sesgados a la baja. Por eso los shares se
# leen sobre las cohortes 2008-2010, que se observan completas.
# ==============================================================================

suppressMessages(library(dplyr))

t <- readRDS("data/processed/titulados_microdatos_2007_2024.rds")

# Misma normalización de glosa que los scripts 01/02 (bug U. de Chile).
t <- t %>% mutate(carrera_n = if_else(
  grepl("QUIMICA Y FARMACIA", toupper(nomb_carrera)), "Quimica y Farmacia", nomb_carrera))

qf <- t %>%
  filter(carrera_n == "Quimica y Farmacia",
         !is.na(anio_ing_carr_ori), anio_ing_carr_ori > 1990) %>%
  mutate(lag = anio - anio_ing_carr_ori) %>%
  filter(lag >= 0, lag <= 25)

cat("titulados QF con año de ingreso válido:", nrow(qf), "\n\n")

cat("=== duración FORMAL declarada (dur_total_carr, semestres) ===\n")
print(summary(as.numeric(qf$dur_total_carr)))

cat("\n=== duración EFECTIVA (años ingreso -> título) ===\n")
print(summary(qf$lag))
cat("mediana:", median(qf$lag), "| media:", round(mean(qf$lag), 2), "\n")
cat("percentiles 25/50/75/90:", paste(quantile(qf$lag, c(.25, .5, .75, .9)), collapse = " / "), "\n")

por_anio <- qf %>%
  group_by(anio) %>%
  summarise(n = n(), mediana_lag = median(lag), media_lag = round(mean(lag), 2),
            p75 = quantile(lag, .75), .groups = "drop")
cat("\n=== por año de titulación (2014+) ===\n")
print(as.data.frame(filter(por_anio, anio >= 2014)), row.names = FALSE)

por_cohorte <- qf %>%
  filter(anio_ing_carr_ori %in% 2008:2014) %>%
  group_by(anio_ing_carr_ori) %>%
  summarise(n = n(),
            p_le5 = round(mean(lag <= 5), 3),
            p_le6 = round(mean(lag <= 6), 3),
            p_le7 = round(mean(lag <= 7), 3), .groups = "drop")
cat("\n=== share de titulados de cada cohorte de ingreso que lo hizo en <=5/6/7 años ===\n")
cat("(leer 2008-2010: cohortes observadas completas; 2011+ censuradas)\n")
print(as.data.frame(por_cohorte), row.names = FALSE)

# Fechado de la ola: cohortes post-reforma + mediana de duración efectiva
med <- median(qf$lag); p75 <- as.numeric(quantile(qf$lag, .75))
cat("\n=== fechado implícito de la ola de titulación ===\n")
cat("cohorte de ingreso 2018 -> mediana de titulación", 2018 + med,
    "| p75", 2018 + p75, "\n")
cat("cohorte de ingreso 2019 -> mediana de titulación", 2019 + med,
    "| p75", 2019 + p75, "\n")

saveRDS(list(lag_resumen = summary(qf$lag), mediana = med, p75 = p75,
             por_anio = por_anio, por_cohorte = por_cohorte,
             n = nrow(qf)),
        "data/processed/duracion_efectiva_qf.rds")
cat("\n[guardado] data/processed/duracion_efectiva_qf.rds\n")
